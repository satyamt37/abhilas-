/**
 * AppIntake_OCR_Helper
 * Handles OCR extraction from scanned documents using Data Cloud Document AI
 * real-time (transactional) REST API.
 *
 * Flow (hybrid sync+async):
 *   1. processDocument() — creates the Intake_Application__c record synchronously
 *      and enqueues a Queueable job that calls Document AI, parses results,
 *      creates child field records, and runs validation.
 *   2. The Queueable runs with async governor limits (12 MB heap) so large
 *      files can be base64-encoded without hitting the 6 MB sync limit.
 *
 * REST endpoint: POST /services/data/vXX.0/ssot/document-processing/actions/extract-data
 *                ?extractDataWithConfidenceScore=true
 *
 * For tests: inject a MockExtractor to bypass the callout and test the full pipeline.
 */
public with sharing class AppIntake_OCR_Helper {

    // ── Configuration ───────────────────────────────────────────────────

    private static final String API_VERSION = 'v66.0';

    // ── Inner types ─────────────────────────────────────────────────────

    public class ExtractionResult {
        public String fieldName;
        public String fieldValue;
        public Decimal confidenceScore; // 0–100
        public Integer sourcePageNumber;
        public String boundingBoxJson;

        public ExtractionResult(String fieldName, String fieldValue, Decimal confidenceScore) {
            this.fieldName = fieldName;
            this.fieldValue = fieldValue;
            this.confidenceScore = confidenceScore;
            this.sourcePageNumber = null;
            this.boundingBoxJson = null;
        }

        public ExtractionResult(
            String fieldName,
            String fieldValue,
            Decimal confidenceScore,
            Integer sourcePageNumber,
            String boundingBoxJson
        ) {
            this.fieldName = fieldName;
            this.fieldValue = fieldValue;
            this.confidenceScore = confidenceScore;
            this.sourcePageNumber = sourcePageNumber;
            this.boundingBoxJson = boundingBoxJson;
        }
    }

    private class ExtractionPayload {
        public List<ExtractionResult> results;
        public String rawResponse;
        public String generatedSchema;

        public ExtractionPayload(List<ExtractionResult> results, String rawResponse, String generatedSchema) {
            this.results = results;
            this.rawResponse = rawResponse;
            this.generatedSchema = generatedSchema;
        }
    }

    public interface IOcrExtractor {
        List<ExtractionResult> extractFields(Id contentVersionId);
    }

    // ── Mock implementation for tests ───────────────────────────────────

    public class MockExtractor implements IOcrExtractor {
        private List<ExtractionResult> mockResults;

        public MockExtractor(List<ExtractionResult> results) {
            this.mockResults = results;
        }

        public List<ExtractionResult> extractFields(Id contentVersionId) {
            return this.mockResults;
        }
    }

    @TestVisible
    private static IOcrExtractor extractor;

    // Allows unit tests to override fallback config (CMT cannot be mocked in Apex tests)
    @TestVisible
    private static Boolean testOverrideFallbackEnabled = null;
    @TestVisible
    private static String testOverrideFallbackIdpName = null;
    @TestVisible
    private static String testOverrideMlModelId = null;
    @TestVisible
    private static String testOverrideResolvedIdpName = null; // null = run real routing; '' = force no match
    @TestVisible
    private static Boolean testSuppressChaining = false;

    // ── Main entry point ────────────────────────────────────────────────

    /**
     * Processes the most recent document attached to a Case through Document AI.
     * Creates the Intake_Application__c record synchronously and enqueues a
     * Queueable job for the Document AI callout (needs 12 MB async heap for
     * base64-encoding large scans).
     *
     * @param caseId The Case with an attached scanned application
     * @return The Id of the newly created Intake_Application__c record
     */
    public static Id processDocument(Id caseId) {
        // Get ALL documents attached to the Case
        List<ContentDocumentLink> links = [
            SELECT ContentDocumentId, ContentDocument.LatestPublishedVersionId
            FROM ContentDocumentLink
            WHERE LinkedEntityId = :caseId
            ORDER BY ContentDocument.CreatedDate DESC
        ];

        // Email-to-Case links attachments to the EmailMessage, not the Case.
        // Check EmailMessage children if nothing found directly on the Case.
        if (links.isEmpty()) {
            List<Id> emailMessageIds = new List<Id>();
            for (EmailMessage em : [SELECT Id FROM EmailMessage WHERE ParentId = :caseId]) {
                emailMessageIds.add(em.Id);
            }
            if (!emailMessageIds.isEmpty()) {
                links = [
                    SELECT ContentDocumentId, ContentDocument.LatestPublishedVersionId
                    FROM ContentDocumentLink
                    WHERE LinkedEntityId IN :emailMessageIds
                    ORDER BY ContentDocument.CreatedDate DESC
                ];
            }
        }

        if (links.isEmpty()) {
            throw new AppIntakeException('No documents attached to this Case.');
        }

        // Collect all ContentVersion IDs for multi-file processing
        List<Id> contentVersionIds = new List<Id>();
        for (ContentDocumentLink cdl : links) {
            contentVersionIds.add(cdl.ContentDocument.LatestPublishedVersionId);
        }
        Id contentDocumentId = links[0].ContentDocumentId;

        // Create Application record synchronously so we can return the Id
        if (!Schema.sObjectType.Intake_Application__c.isCreateable()) {
            throw new AppIntakeException('Insufficient permissions to create Intake Application records.');
        }
        Intake_Application__c app = new Intake_Application__c(
            Case__c = caseId,
            Status__c = 'OCR Processing',
            Source_Document_Id__c = String.valueOf(contentDocumentId).left(18),
            Submission_Count__c = 1
        );
        insert app;

        // Mock path for tests — run extraction inline (no callout)
        if (extractor != null) {
            List<ExtractionResult> extracted = extractor.extractFields(contentVersionIds[0]);
            if (extracted.isEmpty()) {
                throw new AppIntakeException('Document AI returned no extracted fields.');
            }
            populateResults(app.Id, extracted, null);
            return app.Id;
        }

        // Real path — enqueue async callout (12 MB heap limit)
        // Processes each file sequentially via chained Queueables
        System.enqueueJob(new DocumentAIQueueable(app.Id, contentVersionIds, 0));
        return app.Id;
    }

    // ── Queueable for Document AI callout ───────────────────────────────

    /**
     * Runs the Document AI REST API callout asynchronously to avoid the
     * 6 MB synchronous heap limit when base64-encoding large files.
     */
    public class DocumentAIQueueable implements Queueable, Database.AllowsCallouts {
        private Id applicationId;
        private List<Id> contentVersionIds;
        private Integer fileIndex;

        // Single-file constructor (backward compatible)
        public DocumentAIQueueable(Id applicationId, Id contentVersionId) {
            this(applicationId, new List<Id>{ contentVersionId }, 0);
        }

        // Multi-file constructor: processes contentVersionIds[fileIndex], then chains to next
        public DocumentAIQueueable(Id applicationId, List<Id> contentVersionIds, Integer fileIndex) {
            this.applicationId = applicationId;
            this.contentVersionIds = contentVersionIds;
            this.fileIndex = fileIndex;
        }

        public void execute(QueueableContext ctx) {
            Id currentCvId = contentVersionIds[fileIndex];
            Boolean isLastFile = (fileIndex >= contentVersionIds.size() - 1);

            try {
                ExtractionPayload payload = callDocumentAI(currentCvId);

                // Insert field records for this file
                if (!payload.results.isEmpty()) {
                    insertFieldRecords(applicationId, payload.results, fileIndex + 1);
                }

                if (isLastFile) {
                    // Last file: finalize the application
                    Integer totalFields = [SELECT COUNT() FROM Intake_Application_Field__c WHERE Intake_Application__c = :applicationId];
                    if (totalFields == 0) {
                        updateStatusOnError(applicationId, 'Document AI returned no extracted fields.');
                        return;
                    }
                    finalizeApplication(applicationId, payload.rawResponse, payload.generatedSchema);
                } else if (!testSuppressChaining) {
                    // Chain to next file
                    System.enqueueJob(new DocumentAIQueueable(applicationId, contentVersionIds, fileIndex + 1));
                }
            } catch (Exception e) {
                if (isLastFile) {
                    // Check if prior files produced any fields
                    Integer existingFields = [SELECT COUNT() FROM Intake_Application_Field__c WHERE Intake_Application__c = :applicationId];
                    if (existingFields > 0) {
                        // Prior files succeeded — finalize with partial results
                        finalizeApplication(applicationId, null, null);
                    } else {
                        updateStatusOnError(applicationId, e.getMessage());
                    }
                } else {
                    // Intermediate file failed — log and continue to next file
                    System.debug(LoggingLevel.WARN,
                        'File ' + (fileIndex + 1) + '/' + contentVersionIds.size()
                        + ' (' + currentCvId + ') failed: ' + e.getMessage()
                        + '. Continuing to next file.');
                    if (!testSuppressChaining) {
                        System.enqueueJob(new DocumentAIQueueable(applicationId, contentVersionIds, fileIndex + 1));
                    }
                }
            }
        }
    }

    /**
     * Sets the application status to 'OCR Error' when the async callout fails.
     */
    private static void updateStatusOnError(Id applicationId, String errorMessage) {
        Intake_Application__c app = new Intake_Application__c(
            Id = applicationId,
            Status__c = 'OCR Error',
            Rejection_Reason__c = ('Document AI Error: ' + errorMessage).left(255)
        );
        update app;
    }

    // ── Document AI REST API callout ────────────────────────────────────

    /**
     * Calls the Data Cloud Document AI generate-schema REST API to produce
     * a JSON schema definition from the uploaded document.
     *
     * API: POST /services/data/vXX.0/ssot/document-processing/actions/generate-schema
     * Request:  { "mlModel": "...", "files": [ { "data": "...", "mimeType": "..." } ] }
     * Response: { "error": null, "schema": "{...JSON schema...}" }
     *
     * @return The generated JSON schema string, or null if the call fails.
     */
    @TestVisible
    private static String generateSchema(String base64Content, String mimeType,
                                          String accessToken, String baseUrl,
                                          String mlModelId) {
        Map<String, Object> fileObj = new Map<String, Object>{
            'data' => base64Content,
            'mimeType' => mimeType
        };
        Map<String, Object> requestBody = new Map<String, Object>{
            'mlModel' => mlModelId,
            'files' => new List<Object>{ fileObj }
        };

        String endpoint = baseUrl + '/services/data/' + API_VERSION
            + '/ssot/document-processing/actions/generate-schema';

        HttpRequest req = new HttpRequest();
        req.setEndpoint(endpoint);
        req.setMethod('POST');
        req.setHeader('Authorization', 'Bearer ' + accessToken);
        req.setHeader('Content-Type', 'application/json');
        req.setTimeout(120000);
        req.setBody(JSON.serialize(requestBody));

        HttpResponse resp = new Http().send(req);

        if (resp.getStatusCode() != 200 && resp.getStatusCode() != 201) {
            System.debug(LoggingLevel.WARN,
                'generate-schema API returned HTTP ' + resp.getStatusCode()
                + ': ' + resp.getBody());
            return null;
        }

        // Response shape: { "error": null, "schema": "{\"type\":\"object\",...}" }
        try {
            Map<String, Object> root = (Map<String, Object>) JSON.deserializeUntyped(resp.getBody());
            String errorMsg = (String) root.get('error');
            if (String.isNotBlank(errorMsg)) {
                System.debug(LoggingLevel.WARN,
                    'generate-schema returned error: ' + errorMsg);
                return null;
            }
            String schema = (String) root.get('schema');
            if (String.isNotBlank(schema)) {
                // Unescape HTML entities that Document AI may return in the schema JSON
                schema = schema.replace('&quot;', '"')
                    .replace('&amp;', '&')
                    .replace('&lt;', '<')
                    .replace('&gt;', '>')
                    .replace('&#39;', '\'')
                    .replace('&apos;', '\'');

                // Validate and normalise: round-trip through parse → serialize so all
                // escaping is correct.  If the HTML-unescape above broke any string
                // values (e.g. descriptions containing literal quotes), the parse will
                // fail and we fall back to the IDP configuration instead of sending
                // malformed JSON to extract-data.
                try {
                    Object parsed = JSON.deserializeUntyped(schema);
                    schema = JSON.serialize(parsed);
                } catch (Exception parseEx) {
                    System.debug(LoggingLevel.WARN,
                        'Generated schema is invalid JSON after HTML unescape: '
                        + parseEx.getMessage());
                    System.debug(LoggingLevel.WARN,
                        'Schema (first 2000 chars): ' + schema.left(2000));
                    return null;   // caller will fall back to idpConfigurationIdOrName
                }

                // Log detected document type for diagnostics
                try {
                    Map<String, Object> schemaRoot = (Map<String, Object>) JSON.deserializeUntyped(schema);
                    String docTitle = schemaRoot.containsKey('title')
                        ? String.valueOf(schemaRoot.get('title')) : '(no title)';
                    String docType  = schemaRoot.containsKey('type')
                        ? String.valueOf(schemaRoot.get('type'))  : '(no type)';
                    System.debug('generate-schema detected document — title: ' + docTitle
                        + ', type: ' + docType
                        + ', schema length: ' + schema.length() + ' chars');
                } catch (Exception logEx) {
                    System.debug('generate-schema produced schema (' + schema.length() + ' chars)');
                }
                return schema;
            }
        } catch (Exception e) {
            System.debug(LoggingLevel.WARN,
                'Failed to parse generate-schema response: ' + e.getMessage());
        }
        return null;
    }

    /**
     * Identifies the best matching IDP configuration for a document by scoring all
     * DocAI_Config__mdt records with Signature_Fields__c populated.
     *
     * Scoring (Option C — hybrid):
     *   1. Title keyword match (each keyword found in schema title = +1 point)
     *   2. Signature field match (each field name found in schema properties = +1 point)
     *   3. Winner = record with highest combined score above Match_Threshold__c
     *      (threshold is treated as a percentage of total signals: keywords + sig fields)
     *
     * @param schemaJson  The raw JSON string returned by generate-schema
     * @return            IDP config API name, or null if no record scores above threshold
     */
    @TestVisible
    private static String resolveIdpConfig(String schemaJson) {
        if (testOverrideResolvedIdpName != null) {
            return String.isBlank(testOverrideResolvedIdpName) ? null : testOverrideResolvedIdpName;
        }

        if (String.isBlank(schemaJson)) {
            return null;
        }

        // Parse the schema to extract title and top-level property names
        String schemaTitle = '';
        Set<String> schemaPropertyNames = new Set<String>();
        try {
            Object parsed = JSON.deserializeUntyped(schemaJson);
            if (parsed instanceof List<Object>) {
                List<Object> asList = (List<Object>) parsed;
                parsed = asList.isEmpty() ? null : asList[0];
            }
            if (parsed instanceof Map<String, Object>) {
                Map<String, Object> schemaMap = (Map<String, Object>) parsed;
                if (schemaMap.containsKey('title')) {
                    schemaTitle = String.valueOf(schemaMap.get('title')).toLowerCase();
                }
                if (schemaMap.containsKey('properties') && schemaMap.get('properties') instanceof Map<String, Object>) {
                    schemaPropertyNames = ((Map<String, Object>) schemaMap.get('properties')).keySet();
                }
            }
        } catch (Exception e) {
            System.debug(LoggingLevel.WARN, 'resolveIdpConfig: could not parse schema — ' + e.getMessage());
            return null;
        }

        // Score every CMT record that has Signature_Fields__c populated
        String bestConfig = null;
        Decimal bestScore = -1;

        for (DocAI_Config__mdt rec : DocAI_Config__mdt.getAll().values()) {
            String sigFieldsRaw = null;
            String titleKeywordsRaw = null;
            Decimal threshold = 60.0;
            try { sigFieldsRaw     = (String)  rec.get('Signature_Fields__c'); }  catch (Exception e) {}
            try { titleKeywordsRaw = (String)  rec.get('Title_Keywords__c'); }     catch (Exception e) {}
            try {
                Object tv = rec.get('Match_Threshold__c');
                if (tv != null) threshold = Decimal.valueOf(String.valueOf(tv));
            } catch (Exception e) {}

            if (String.isBlank(sigFieldsRaw)) continue; // routing records must have signature fields

            List<String> sigFields   = sigFieldsRaw.trim().split(',');
            List<String> titleKws    = String.isBlank(titleKeywordsRaw)
                ? new List<String>()
                : titleKeywordsRaw.trim().split(',');

            Integer totalSignals = sigFields.size() + titleKws.size();
            if (totalSignals == 0) continue;

            Integer matchedSig = 0;
            Integer matchedKw  = 0;

            // Score title keywords
            for (String kw : titleKws) {
                String kwTrimmed = kw.trim().toLowerCase();
                if (String.isNotBlank(kwTrimmed) && schemaTitle.contains(kwTrimmed)) {
                    matchedKw++;
                }
            }

            // Score signature fields (case-insensitive key comparison)
            Set<String> lowerSchemaProps = new Set<String>();
            for (String p : schemaPropertyNames) {
                lowerSchemaProps.add(p.toLowerCase());
            }
            for (String sf : sigFields) {
                String sfTrimmed = sf.trim().toLowerCase();
                if (String.isNotBlank(sfTrimmed) && lowerSchemaProps.contains(sfTrimmed)) {
                    matchedSig++;
                }
            }

            // Weighted score: signature fields = 70%, title keywords = 30%
            // If no keywords configured, put full weight on signature fields
            Decimal sigScore = sigFields.size() > 0
                ? (Decimal.valueOf(matchedSig) / Decimal.valueOf(sigFields.size())) * (titleKws.size() > 0 ? 70 : 100)
                : 0;
            Decimal kwScore = titleKws.size() > 0
                ? (Decimal.valueOf(matchedKw) / Decimal.valueOf(titleKws.size())) * 30
                : 0;
            Decimal scorePercent = sigScore + kwScore;
            System.debug('resolveIdpConfig: ' + rec.DeveloperName
                + ' scored ' + scorePercent + '% (sigFields=' + matchedSig + '/' + sigFields.size()
                + ', keywords=' + matchedKw + '/' + titleKws.size()
                + '), threshold=' + threshold);

            if (scorePercent >= threshold && scorePercent > bestScore) {
                bestScore  = scorePercent;
                bestConfig = (String) rec.get('Fallback_IDP_Config_Name__c');
                // If the record itself IS the routing record its DeveloperName is the IDP config name
                if (String.isBlank(bestConfig)) {
                    bestConfig = rec.DeveloperName;
                }
            }
        }

        System.debug('resolveIdpConfig: resolved IDP config = ' + bestConfig);
        return bestConfig;
    }

    /**
     * Calls the Data Cloud Document AI REST APIs:
     *   1. generate-schema → produces a JSON schema from the document
     *   2. resolveIdpConfig → identifies the best IDP configuration by scoring CMT records
     *   3a. If IDP resolved → extract-data with idpConfigurationIdOrName (confidence scores)
     *   3b. Else → extract-data with dynamic schemaConfig (fallback path)
     * Throws AppIntakeException if schema generation fails or cannot be parsed.
     */
    private static ExtractionPayload callDocumentAI(Id contentVersionId) {
        // Fetch file content and metadata
        ContentVersion cv = [
            SELECT VersionData, FileExtension, Title
            FROM ContentVersion
            WHERE Id = :contentVersionId
            LIMIT 1
        ];

        if (cv.VersionData == null) {
            throw new AppIntakeException('Document has no content.');
        }

        String base64Content = EncodingUtil.base64Encode(cv.VersionData);
        String mimeType = getMimeType(cv.FileExtension);
        cv = null; // release blob early — base64 string can be 4× the file size

        // Read configuration (ML model, and optional IDP fallback settings)
        DocAI_Config__mdt config = DocAI_Config__mdt.getInstance('Default');
        String mlModelId = null;
        Boolean fallbackEnabled = false;
        String fallbackIdpName = null;
        if (config != null) {
            try {
                // ML_Model_Id__c stores the LLM gateway model for generate-schema
                mlModelId = (String) config.get('ML_Model_Id__c');
            } catch (Exception e) {
                System.debug(LoggingLevel.WARN, 'ML_Model_Id__c not found on DocAI_Config__mdt: ' + e.getMessage());
            }
            try {
                Object v = config.get('Fallback_Schema_Enabled__c');
                fallbackEnabled = v instanceof Boolean ? (Boolean) v : false;
            } catch (Exception e) {
                System.debug(LoggingLevel.WARN, 'Fallback_Schema_Enabled__c not found on DocAI_Config__mdt: ' + e.getMessage());
            }
            try {
                fallbackIdpName = (String) config.get('Fallback_IDP_Config_Name__c');
            } catch (Exception e) {
                System.debug(LoggingLevel.WARN, 'Fallback_IDP_Config_Name__c not found on DocAI_Config__mdt: ' + e.getMessage());
            }
        }
        // Allow unit tests to override fallback config (CMT is not mockable in Apex tests)
        if (testOverrideFallbackEnabled != null) {
            fallbackEnabled = testOverrideFallbackEnabled;
            fallbackIdpName = testOverrideFallbackIdpName;
        }
        if (testOverrideMlModelId != null) {
            mlModelId = testOverrideMlModelId.equals('') ? null : testOverrideMlModelId;
        }

        // Authenticate once — reuse token for both API calls
        Map<String, String> oauthResult = getOAuthToken();
        String accessToken = oauthResult.get('access_token');
        String baseUrl = oauthResult.get('instance_url');

        // Build file object — shared by schema path and IDP fallback path
        Map<String, Object> fileObj = new Map<String, Object>{
            'data' => base64Content,
            'mimeType' => mimeType
        };

        if (String.isBlank(mlModelId)) {
            if (fallbackEnabled && String.isNotBlank(fallbackIdpName)) {
                System.debug(LoggingLevel.WARN,
                    'ML_Model_Id__c is not configured — falling back to IDP config: ' + fallbackIdpName);
                String fbResponse = callExtractDataWithIdp(fileObj, baseUrl, accessToken, fallbackIdpName);
                return new ExtractionPayload(parseExtractionResponse(fbResponse), fbResponse, null);
            }
            throw new AppIntakeException('ML_Model_Id__c is not configured on DocAI_Config__mdt — cannot generate schema.');
        }

        // Step 1: Generate schema from the document
        String generatedSchema = generateSchema(base64Content, mimeType, accessToken, baseUrl, mlModelId);
        if (String.isBlank(generatedSchema)) {
            if (fallbackEnabled && String.isNotBlank(fallbackIdpName)) {
                System.debug(LoggingLevel.WARN,
                    'generate-schema returned no schema — falling back to IDP config: ' + fallbackIdpName);
                String fbResponse = callExtractDataWithIdp(fileObj, baseUrl, accessToken, fallbackIdpName);
                return new ExtractionPayload(parseExtractionResponse(fbResponse), fbResponse, null);
            }
            throw new AppIntakeException('generate-schema API returned no schema — cannot proceed with extraction.');
        }

        // Step 2: Identify the best IDP config for this document type (Option C routing)
        String resolvedIdpConfig = resolveIdpConfig(generatedSchema);
        if (String.isNotBlank(resolvedIdpConfig)) {
            System.debug('resolveIdpConfig matched — using IDP config: ' + resolvedIdpConfig
                + ' for extract-data (will produce confidence scores on array sub-fields)');
            String idpResponse = callExtractDataWithIdp(fileObj, baseUrl, accessToken, resolvedIdpConfig);
            return new ExtractionPayload(parseExtractionResponse(idpResponse), idpResponse, generatedSchema);
        }

        // Step 3: No IDP match — extract data using the dynamically generated schema
        // Parse and sanitize the schema — strip array-valued constructs the API rejects
        // (e.g. "type": ["string","null"], "enum": [...], "anyOf": [...]).
        Object parsed = JSON.deserializeUntyped(generatedSchema);
        // Unwrap if generate-schema returned an array wrapper
        if (parsed instanceof List<Object>) {
            List<Object> asList = (List<Object>) parsed;
            parsed = asList.isEmpty() ? null : asList[0];
        }
        if (!(parsed instanceof Map<String, Object>)) {
            throw new AppIntakeException('Generated schema is not a JSON object — cannot proceed with extraction.');
        }
        Map<String, Object> schemaObj = sanitizeSchemaForExtraction((Map<String, Object>) parsed);
        System.debug('Sanitized schemaConfig top-level keys: ' + schemaObj.keySet());

        try {
            String responseBody = callExtractData(schemaObj, fileObj, baseUrl, accessToken, mlModelId);
            return new ExtractionPayload(parseExtractionResponse(responseBody), responseBody, generatedSchema);
        } catch (AppIntakeException e) {
            if (fallbackEnabled && String.isNotBlank(fallbackIdpName)) {
                System.debug(LoggingLevel.WARN,
                    'extract-data with schema failed — falling back to IDP config: ' + fallbackIdpName
                    + '. Error: ' + e.getMessage());
                String fbResponse = callExtractDataWithIdp(fileObj, baseUrl, accessToken, fallbackIdpName);
                return new ExtractionPayload(parseExtractionResponse(fbResponse), fbResponse, null);
            }
            throw e;
        }
    }

    /**
     * Calls the extract-data API using the dynamically generated schemaConfig.
     * Throws AppIntakeException on any non-200 response.
     */
    private static String callExtractData(Map<String, Object> schemaObj,
                                          Map<String, Object> fileObj,
                                          String baseUrl, String accessToken,
                                          String mlModelId) {
        String endpoint = baseUrl + '/services/data/' + API_VERSION
            + '/ssot/document-processing/actions/extract-data'
            + '?extractDataWithConfidenceScore=true';

        // Build bodies lazily to avoid holding two ~5 MB strings in heap at once
        String bodyStr = buildExtractDataRequestBody(schemaObj, fileObj, mlModelId);
        HttpRequest req = buildExtractRequest(endpoint, accessToken, bodyStr);
        HttpResponse resp = new Http().send(req);
        Integer sc = resp.getStatusCode();
        if (sc == 200 || sc == 201) {
            return resp.getBody();
        }

        String bodyPrefix = bodyStr.length() > 200 ? bodyStr.substring(0, 200) : bodyStr;
        String lastError = 'Document AI extract-data [files=array] error (HTTP ' + sc + '): ' + resp.getBody() + ' \nBodyPrefix: ' + bodyPrefix;
        bodyStr = null; // release before building alternate body

        if (isUnexpectedArrayParseError(sc, resp.getBody())) {
            System.debug(LoggingLevel.WARN,
                'extract-data attempt 1 (files=array) failed with JSON_PARSER_ERROR unexpected array. Retrying with alternate file payload shape.');
            bodyStr = buildExtractDataRequestBodySingleFile(schemaObj, fileObj, mlModelId);
            req = buildExtractRequest(endpoint, accessToken, bodyStr);
            resp = new Http().send(req);
            sc = resp.getStatusCode();
            if (sc == 200 || sc == 201) {
                return resp.getBody();
            }
            bodyPrefix = bodyStr.length() > 200 ? bodyStr.substring(0, 200) : bodyStr;
            lastError = 'Document AI extract-data [files=object] error (HTTP ' + sc + '): ' + resp.getBody() + ' \nBodyPrefix: ' + bodyPrefix;
        }

        throw new AppIntakeException(lastError);
    }

    /**
     * Calls extract-data using a static IDP configuration name instead of a dynamic schema.
     * Used as fallback when generate-schema fails and Fallback_Schema_Enabled__c is true.
     */
    @TestVisible
    private static String callExtractDataWithIdp(Map<String, Object> fileObj,
                                                  String baseUrl, String accessToken,
                                                  String idpConfigName) {
        String endpoint = baseUrl + '/services/data/' + API_VERSION
            + '/ssot/document-processing/actions/extract-data'
            + '?extractDataWithConfidenceScore=true';

        JSONGenerator gen = JSON.createGenerator(false);
        gen.writeStartObject();
        gen.writeStringField('idpConfigurationIdOrName', idpConfigName);
        gen.writeFieldName('files');
        gen.writeStartArray();
        gen.writeObject(fileObj);
        gen.writeEndArray();
        gen.writeEndObject();
        String body = gen.getAsString();

        HttpRequest req = buildExtractRequest(endpoint, accessToken, body);
        HttpResponse resp = new Http().send(req);
        Integer sc = resp.getStatusCode();
        if (sc == 200 || sc == 201) {
            return resp.getBody();
        }
        throw new AppIntakeException(
            'Document AI extract-data [IDP fallback: ' + idpConfigName + '] error (HTTP ' + sc + '): ' + resp.getBody());
    }

    @TestVisible
    private static String buildExtractDataRequestBody(Map<String, Object> schemaObj,
                                                      Map<String, Object> fileObj,
                                                      String mlModelId) {
        JSONGenerator gen = JSON.createGenerator(false);
        gen.writeStartObject();
        // Extract-data API requires mlModel 
        gen.writeStringField('mlModel', mlModelId);
        // Extract-data API strictly requires schemaConfig to be a STRINGIFIED JSON string, not a nested object
        gen.writeStringField('schemaConfig', JSON.serialize(schemaObj));
        gen.writeFieldName('files');
        gen.writeStartArray();
        gen.writeObject(fileObj);
        gen.writeEndArray();
        gen.writeEndObject();
        return gen.getAsString();
    }

    @TestVisible
    private static String buildExtractDataRequestBodySingleFile(Map<String, Object> schemaObj,
                                                                Map<String, Object> fileObj,
                                                                String mlModelId) {
        JSONGenerator gen = JSON.createGenerator(false);
        gen.writeStartObject();
        gen.writeStringField('mlModel', mlModelId);
        gen.writeStringField('schemaConfig', JSON.serialize(schemaObj));
        gen.writeFieldName('files');
        gen.writeObject(fileObj);
        gen.writeEndObject();
        return gen.getAsString();
    }

    private static Boolean isUnexpectedArrayParseError(Integer statusCode, String responseBody) {
        return statusCode == 400
            && String.isNotBlank(responseBody)
            && responseBody.contains('JSON_PARSER_ERROR')
            && responseBody.toLowerCase().contains('unexpected array');
    }

    private static HttpRequest buildExtractRequest(String endpoint, String accessToken, String body) {
        HttpRequest req = new HttpRequest();
        req.setEndpoint(endpoint);
        req.setMethod('POST');
        req.setHeader('Authorization', 'Bearer ' + accessToken);
        req.setHeader('Content-Type', 'application/json');
        req.setTimeout(120000);
        req.setBody(body);
        return req;
    }

    /**
     * Strips JSON Schema constructs that the extract-data API rejects:
     *   - Array "type" like ["string","null"] → first non-null scalar type
     *   - "enum", "anyOf", "oneOf", "allOf", "items", "$ref", "default" — removed
     * Returns a clean { type, title, properties } object safe for schemaConfig.
     */
    @TestVisible
    private static Map<String, Object> sanitizeSchemaForExtraction(Map<String, Object> schema) {
        Map<String, Object> safe = new Map<String, Object>();

        // Top-level type
        safe.put('type', resolveType(schema.get('type')));

        // title (optional)
        if (schema.containsKey('title') && schema.get('title') instanceof String) {
            safe.put('title', schema.get('title'));
        }

        // properties — recurse into each property definition
        if (schema.containsKey('properties') && schema.get('properties') instanceof Map<String, Object>) {
            Map<String, Object> props = (Map<String, Object>) schema.get('properties');
            Map<String, Object> safeProps = new Map<String, Object>();
            for (String key : props.keySet()) {
                Object propVal = props.get(key);
                if (propVal instanceof Map<String, Object>) {
                    safeProps.put(key, sanitizePropertyDef((Map<String, Object>) propVal));
                }
                // skip non-map property definitions entirely
            }
            safe.put('properties', safeProps);
        }

        return safe;
    }

    /** Sanitises a single property definition — keeps only type and description. */
    private static Map<String, Object> sanitizePropertyDef(Map<String, Object> prop) {
        Map<String, Object> safe = new Map<String, Object>();
        safe.put('type', resolveType(prop.get('type')));
        if (prop.containsKey('description') && prop.get('description') instanceof String) {
            safe.put('description', prop.get('description'));
        }
        return safe;
    }

    /**
     * Resolves a JSON Schema "type" value to a plain string.
     * Handles:  "string"  →  "string"
     *           ["string","null"]  →  "string"  (first non-"null" element)
     *           null / anything else  →  "string"  (safe default)
     */
    private static String resolveType(Object typeVal) {
        if (typeVal instanceof String) {
            return (String) typeVal;
        }
        if (typeVal instanceof List<Object>) {
            for (Object t : (List<Object>) typeVal) {
                if (t instanceof String && (String) t != 'null') {
                    return (String) t;
                }
            }
        }
        return 'string'; // safe default
    }

    // ── Response parser ─────────────────────────────────────────────────

    /**
     * Parses the Document AI extract-data response JSON into ExtractionResult list.
     * Actual response shape: { "data": [ { "data": "<JSON string>" } ] }
     * Inner JSON: { "fieldName": { "type": "string", "value": "...", "confidence_score": 0.95 }, ... }
     */
    @TestVisible
    private static List<ExtractionResult> parseExtractionResponse(String responseBody) {
        List<ExtractionResult> results = new List<ExtractionResult>();

        Map<String, Object> root = (Map<String, Object>) JSON.deserializeUntyped(responseBody);
        List<Object> dataList = (List<Object>) root.get('data');

        if (dataList == null || dataList.isEmpty()) {
            return results;
        }

        // The API returns data[0].data as a JSON string containing the extracted fields
        Map<String, Object> firstItem = (Map<String, Object>) dataList[0];
        Object innerData = firstItem.get('data');
        Map<String, Object> extractedFields;

        if (innerData instanceof String) {
            // data is a JSON string — unescape HTML entities then parse
            String jsonStr = ((String) innerData)
                .replace('&quot;', '"')
                .replace('&amp;', '&')
                .replace('&lt;', '<')
                .replace('&gt;', '>')
                .replace('&#39;', '\'');
            extractedFields = (Map<String, Object>) JSON.deserializeUntyped(jsonStr);
        } else if (innerData instanceof Map<String, Object>) {
            // data is already a map
            extractedFields = (Map<String, Object>) innerData;
        } else {
            // Fall back: treat the first item itself as the fields map
            extractedFields = firstItem;
        }

        for (String fieldName : extractedFields.keySet()) {
            Object fieldData = extractedFields.get(fieldName);

            if (fieldData instanceof Map<String, Object>) {
                Map<String, Object> fieldMap = (Map<String, Object>) fieldData;

                // Extract page and bounding box from outer wrapper (shared by sub-fields)
                Integer sourcePageNumber = extractSourcePageNumber(fieldMap);
                String boundingBoxJson = extractBoundingBoxJson(fieldMap, sourcePageNumber);

                String value = '';
                if (fieldMap.containsKey('value')) {
                    Object rawValue = fieldMap.get('value');

                    // Nested arrays → explode into individual fields per sub-field
                    // e.g. bankFinanceReferences → bankFinanceReferences_1_institutionName
                    if (rawValue instanceof List<Object>) {
                        flattenArrayField(fieldName, (List<Object>) rawValue,
                            sourcePageNumber, boundingBoxJson, results);
                        continue;
                    } else if (rawValue instanceof Map<String, Object>) {
                        flattenObjectField(fieldName, (Map<String, Object>) rawValue,
                            sourcePageNumber, boundingBoxJson, results);
                        continue;
                    } else {
                        String strVal = String.valueOf(rawValue);
                        value = (strVal == null || strVal == 'null') ? '' : strVal;
                    }
                }
                Decimal confidence = null;
                // API uses confidence_score (0.0–1.0); treat 0.0 as null (no score available)
                if (fieldMap.containsKey('confidence_score')) {
                    Decimal raw = ((Decimal) fieldMap.get('confidence_score')) * 100;
                    confidence = (raw == 0) ? null : raw;
                } else if (fieldMap.containsKey('confidence')) {
                    Decimal raw = ((Decimal) fieldMap.get('confidence')) * 100;
                    confidence = (raw == 0) ? null : raw;
                }
                results.add(new ExtractionResult(fieldName, value, confidence, sourcePageNumber, boundingBoxJson));
            } else if (fieldData != null) {
                results.add(new ExtractionResult(fieldName, String.valueOf(fieldData), null));
            }
        }

        return results;
    }

    /**
     * Strips Document AI metadata from nested objects, keeping only the 'value' of each sub-field.
     * Turns { "accountNumber": { "value": "123", "confidence_score": 1.0, "type": "string" } }
     * into  { "accountNumber": "123" }
     */
    private static Map<String, Object> simplifyMap(Map<String, Object> raw) {
        Map<String, Object> simplified = new Map<String, Object>();
        for (String key : raw.keySet()) {
            Object val = raw.get(key);
            if (val instanceof Map<String, Object>) {
                Map<String, Object> subMap = (Map<String, Object>) val;
                if (subMap.containsKey('value')) {
                    simplified.put(key, subMap.get('value'));
                } else {
                    simplified.put(key, simplifyMap(subMap));
                }
            } else if (val instanceof List<Object>) {
                simplified.put(key, simplifyList((List<Object>) val));
            } else {
                simplified.put(key, val);
            }
        }
        return simplified;
    }

    private static List<Object> simplifyList(List<Object> raw) {
        List<Object> simplified = new List<Object>();
        for (Object item : raw) {
            if (item instanceof Map<String, Object>) {
                Map<String, Object> itemMap = (Map<String, Object>) item;
                // Unwrap Document AI wrapper: {"value": {...}, "type": "object"}
                if (itemMap.containsKey('value')) {
                    Object innerVal = itemMap.get('value');
                    if (innerVal instanceof Map<String, Object>) {
                        simplified.add(simplifyMap((Map<String, Object>) innerVal));
                    } else if (innerVal instanceof List<Object>) {
                        simplified.add(simplifyList((List<Object>) innerVal));
                    } else {
                        simplified.add(innerVal);
                    }
                } else {
                    simplified.add(simplifyMap(itemMap));
                }
            } else {
                simplified.add(item);
            }
        }
        return simplified;
    }

    /**
     * Formats a simplified nested value as human-readable text.
     * List of maps → numbered entries with key: value pairs.
     * Single map → key: value pairs on separate lines.
     */
    private static String formatNestedValue(Object simplified) {
        if (simplified instanceof List<Object>) {
            List<Object> items = (List<Object>) simplified;
            List<String> parts = new List<String>();
            Integer idx = 1;
            for (Object item : items) {
                if (item instanceof Map<String, Object>) {
                    parts.add('(' + idx + ') ' + formatMapEntries((Map<String, Object>) item));
                } else {
                    parts.add('(' + idx + ') ' + String.valueOf(item));
                }
                idx++;
            }
            return String.join(parts, '\n');
        } else if (simplified instanceof Map<String, Object>) {
            return formatMapEntries((Map<String, Object>) simplified);
        }
        return String.valueOf(simplified);
    }

    private static String formatMapEntries(Map<String, Object> m) {
        List<String> entries = new List<String>();
        for (String key : m.keySet()) {
            entries.add(key + ': ' + String.valueOf(m.get(key)));
        }
        return String.join(entries, ', ');
    }

    /**
     * Explodes an array field (e.g. bankFinanceReferences) into individual
     * ExtractionResult records per sub-field per array item.
     * bankFinanceReferences[0].institutionName → bankFinanceReferences_1_institutionName
     */
    private static void flattenArrayField(String parentName, List<Object> items,
            Integer pageNumber, String boundingBoxJson, List<ExtractionResult> results) {
        Integer idx = 1;
        for (Object item : items) {
            if (item instanceof Map<String, Object>) {
                Map<String, Object> itemWrapper = (Map<String, Object>) item;
                // Unwrap Document AI wrapper: {"value": {...}, "type": "object"}
                Object innerObj = itemWrapper.containsKey('value') ? itemWrapper.get('value') : item;
                if (innerObj instanceof Map<String, Object>) {
                    flattenObjectField(parentName + '_' + idx,
                        (Map<String, Object>) innerObj, pageNumber, boundingBoxJson, results);
                } else {
                    // Scalar value unwrapped from {"value": "...", "confidence_score": X}
                    // — read confidence from the outer item wrapper, not hardcode 0
                    String val = (innerObj == null || String.valueOf(innerObj) == 'null')
                        ? '' : String.valueOf(innerObj);
                    Decimal conf = null;
                    if (itemWrapper.containsKey('confidence_score')) {
                        Decimal raw = ((Decimal) itemWrapper.get('confidence_score')) * 100;
                        conf = (raw == 0) ? null : raw;
                    } else if (itemWrapper.containsKey('confidence')) {
                        Decimal raw = ((Decimal) itemWrapper.get('confidence')) * 100;
                        conf = (raw == 0) ? null : raw;
                    }
                    results.add(new ExtractionResult(
                        parentName + '_' + idx, val, conf, pageNumber, boundingBoxJson));
                }
            } else {
                String val = (item == null) ? '' : String.valueOf(item);
                results.add(new ExtractionResult(
                    parentName + '_' + idx, val, null, pageNumber, boundingBoxJson));
            }
            idx++;
        }
    }

    /**
     * Explodes an object field into individual ExtractionResult records per sub-field,
     * each with its own confidence score from the Document AI response.
     */
    private static void flattenObjectField(String parentName, Map<String, Object> fields,
            Integer pageNumber, String boundingBoxJson, List<ExtractionResult> results) {
        for (String key : fields.keySet()) {
            Object subFieldData = fields.get(key);
            String subValue = '';
            Decimal subConfidence = null;

            if (subFieldData instanceof Map<String, Object>) {
                Map<String, Object> subFieldMap = (Map<String, Object>) subFieldData;
                if (subFieldMap.containsKey('value')) {
                    Object subRaw = subFieldMap.get('value');
                    // If the sub-field value is itself nested, flatten to text
                    if (subRaw instanceof Map<String, Object>) {
                        subValue = formatNestedValue(simplifyMap((Map<String, Object>) subRaw));
                    } else if (subRaw instanceof List<Object>) {
                        subValue = formatNestedValue(simplifyList((List<Object>) subRaw));
                    } else {
                        subValue = (subRaw == null || String.valueOf(subRaw) == 'null')
                            ? '' : String.valueOf(subRaw);
                    }
                    if (subFieldMap.containsKey('confidence_score')) {
                        Decimal raw = ((Decimal) subFieldMap.get('confidence_score')) * 100;
                        subConfidence = (raw == 0) ? null : raw;
                    } else if (subFieldMap.containsKey('confidence')) {
                        Decimal raw = ((Decimal) subFieldMap.get('confidence')) * 100;
                        subConfidence = (raw == 0) ? null : raw;
                    }
                } else {
                    // No value key — treat as plain nested object
                    subValue = formatNestedValue(simplifyMap(subFieldMap));
                }
            } else {
                subValue = (subFieldData == null) ? '' : String.valueOf(subFieldData);
            }
            results.add(new ExtractionResult(
                parentName + '_' + key, subValue, subConfidence, pageNumber, boundingBoxJson));
        }
    }

    private static Integer extractSourcePageNumber(Map<String, Object> fieldMap) {
        Object pageValue = findFirstValueByKeys(
            fieldMap,
            new Set<String>{ 'page', 'page_number', 'pageNumber', 'pageIndex', 'page_index' }
        );
        if (pageValue == null) {
            return null;
        }
        try {
            return Integer.valueOf(String.valueOf(pageValue));
        } catch (Exception e) {
            return null;
        }
    }

    private static String extractBoundingBoxJson(Map<String, Object> fieldMap, Integer sourcePageNumber) {
        Object geometryValue = findFirstValueByKeys(
            fieldMap,
            new Set<String>{
                'bounding_box',
                'boundingBox',
                'polygon',
                'normalized_polygon',
                'normalizedPolygon',
                'coordinates',
                'vertices'
            }
        );
        if (geometryValue == null && sourcePageNumber == null) {
            return null;
        }

        Map<String, Object> payload = new Map<String, Object>();
        if (sourcePageNumber != null) {
            payload.put('page', sourcePageNumber);
        }
        if (geometryValue != null) {
            payload.put('geometry', geometryValue);
        }
        return JSON.serialize(payload);
    }

    private static Object findFirstValueByKeys(Object node, Set<String> keys) {
        if (node == null) {
            return null;
        }
        if (node instanceof Map<String, Object>) {
            Map<String, Object> nodeMap = (Map<String, Object>) node;
            for (String key : nodeMap.keySet()) {
                if (keys.contains(key) && nodeMap.get(key) != null) {
                    return nodeMap.get(key);
                }
            }
            for (String key : nodeMap.keySet()) {
                Object match = findFirstValueByKeys(nodeMap.get(key), keys);
                if (match != null) {
                    return match;
                }
            }
        } else if (node instanceof List<Object>) {
            for (Object item : (List<Object>) node) {
                Object match = findFirstValueByKeys(item, keys);
                if (match != null) {
                    return match;
                }
            }
        }
        return null;
    }

    // ── Multi-file helper methods ───────────────────────────────────────

    /**
     * Creates Intake_Application_Field__c records from extraction results
     * WITHOUT finalizing the application. Used by the chained Queueable
     * to persist each file's fields independently.
     */
    private static void insertFieldRecords(Id applicationId, List<ExtractionResult> results, Integer documentNumber) {
        if (results == null || results.isEmpty()) return;

        if (!Schema.sObjectType.Intake_Application_Field__c.isCreateable()) {
            throw new AppIntakeException('Insufficient permissions to create field records.');
        }

        List<Intake_Application_Field__c> fields = new List<Intake_Application_Field__c>();
        for (ExtractionResult result : results) {
            fields.add(new Intake_Application_Field__c(
                Intake_Application__c = applicationId,
                Field_Name__c = result.fieldName,
                Field_Value__c = result.fieldValue,
                Original_Value__c = result.fieldValue,
                Confidence_Score__c = result.confidenceScore,
                Source_Page_Number__c = result.sourcePageNumber,
                Bounding_Box_JSON__c = result.boundingBoxJson,
                Source_Document_Number__c = documentNumber,
                Manually_Verified__c = false
            ));
        }
        insert fields;
    }

    /**
     * Finalizes the application after all files have been processed.
     * Computes aggregate confidence from ALL field records across all files,
     * updates status to 'Pending Validation', and triggers validation.
     */
    @TestVisible
    private static void finalizeApplication(Id applicationId, String rawResponse, String generatedSchema) {
        if (!Schema.sObjectType.Intake_Application__c.isUpdateable()) {
            throw new AppIntakeException('Insufficient permissions to update Intake Application records.');
        }

        // Compute aggregate confidence from ALL fields (across all processed files)
        List<AggregateResult> agg = [
            SELECT AVG(Confidence_Score__c) avgConf
            FROM Intake_Application_Field__c
            WHERE Intake_Application__c = :applicationId
            AND Confidence_Score__c != null
        ];
        Decimal avgConfidence = null;
        if (!agg.isEmpty() && agg[0].get('avgConf') != null) {
            avgConfidence = (Decimal) agg[0].get('avgConf');
        }

        Intake_Application__c app = new Intake_Application__c(
            Id = applicationId,
            OCR_Confidence_Score__c = avgConfidence,
            OCR_Raw_Response__c = rawResponse,
            OCR_Generated_Schema__c = generatedSchema,
            Status__c = 'Pending Validation'
        );
        update app;

        // Auto-trigger validation
        AppIntake_Validation_Helper.validateApplication(applicationId);
    }

    /**
     * One-time backfill: sets Source_Document_Number__c = 1 on all field
     * records that currently have it null (created before multi-file support).
     */
    public static void backfillDocumentNumbers() {
        List<Intake_Application_Field__c> fields = [
            SELECT Id FROM Intake_Application_Field__c
            WHERE Source_Document_Number__c = null
        ];
        for (Intake_Application_Field__c f : fields) {
            f.Source_Document_Number__c = 1;
        }
        if (!fields.isEmpty()) {
            update fields;
            System.debug('Backfilled ' + fields.size() + ' records with Source_Document_Number__c = 1');
        } else {
            System.debug('No records to backfill — all already have Source_Document_Number__c');
        }
    }

    /** Diagnostic: dump Source_Document_Number__c for a specific application */
    public static void diagnoseDocNumbers(Id applicationId) {
        List<Intake_Application_Field__c> fields = [
            SELECT Id, Field_Name__c, Source_Document_Number__c
            FROM Intake_Application_Field__c
            WHERE Intake_Application__c = :applicationId
            ORDER BY Source_Document_Number__c ASC NULLS LAST, Field_Name__c ASC
        ];
        Integer nullCount = 0;
        for (Intake_Application_Field__c f : fields) {
            if (f.Source_Document_Number__c == null) nullCount++;
            System.debug(f.Field_Name__c + ' => Doc#: ' + f.Source_Document_Number__c);
        }
        System.debug('Total: ' + fields.size() + ', Null: ' + nullCount);
    }

    /** Diagnostic: dump application details + attached files */
    public static void diagnoseApplication(Id applicationId) {
        Intake_Application__c app = [
            SELECT Status__c, Rejection_Reason__c, OCR_Confidence_Score__c,
                   Source_Document_Id__c, Case__c
            FROM Intake_Application__c
            WHERE Id = :applicationId
        ];
        System.debug('Status: ' + app.Status__c);
        System.debug('Rejection: ' + app.Rejection_Reason__c);
        System.debug('Confidence: ' + app.OCR_Confidence_Score__c);
        System.debug('Source Doc Id: ' + app.Source_Document_Id__c);
        System.debug('Case: ' + app.Case__c);

        List<ContentDocumentLink> cdls = [
            SELECT ContentDocument.LatestPublishedVersionId, ContentDocument.Title,
                   ContentDocument.FileType, ContentDocument.CreatedDate
            FROM ContentDocumentLink
            WHERE LinkedEntityId = :app.Case__c
            ORDER BY ContentDocument.CreatedDate ASC
        ];
        System.debug('Attached files: ' + cdls.size());
        for (Integer i = 0; i < cdls.size(); i++) {
            System.debug('  File ' + (i+1) + ': ' + cdls[i].ContentDocument.Title
                + ' (' + cdls[i].ContentDocument.FileType + ')'
                + ' cvId=' + cdls[i].ContentDocument.LatestPublishedVersionId);
        }
    }

    // ── Populate results ────────────────────────────────────────────────

    /**
     * Creates Intake_Application_Field__c records from extraction results,
     * updates aggregate confidence on the parent, and triggers validation.
     */
    public static void populateResults(Id applicationId, List<ExtractionResult> results) {
        populateResults(applicationId, results, null, null);
    }

    public static void populateResults(Id applicationId, List<ExtractionResult> results, String rawResponse) {
        populateResults(applicationId, results, rawResponse, null);
    }

    public static void populateResults(Id applicationId, List<ExtractionResult> results, String rawResponse, String generatedSchema) {
        if (results == null || results.isEmpty()) {
            throw new AppIntakeException('No extraction results to populate.');
        }

        if (!Schema.sObjectType.Intake_Application_Field__c.isCreateable()) {
            throw new AppIntakeException('Insufficient permissions to create field records.');
        }

        List<Intake_Application_Field__c> fields = new List<Intake_Application_Field__c>();
        Decimal totalConfidence = 0;
        Integer confidenceCount = 0;

        for (ExtractionResult result : results) {
            fields.add(new Intake_Application_Field__c(
                Intake_Application__c = applicationId,
                Field_Name__c = result.fieldName,
                Field_Value__c = result.fieldValue,
                Original_Value__c = result.fieldValue,
                Confidence_Score__c = result.confidenceScore,
                Source_Page_Number__c = result.sourcePageNumber,
                Bounding_Box_JSON__c = result.boundingBoxJson,
                Source_Document_Number__c = 1,
                Manually_Verified__c = false
            ));
            if (result.confidenceScore != null) {
                totalConfidence += result.confidenceScore;
                confidenceCount++;
            }
        }
        insert fields;

        // Update aggregate confidence and advance status
        if (!Schema.sObjectType.Intake_Application__c.isUpdateable()) {
            throw new AppIntakeException('Insufficient permissions to update Intake Application records.');
        }
        Decimal avgConfidence = (confidenceCount > 0) ? (totalConfidence / confidenceCount) : null;
        Intake_Application__c app = new Intake_Application__c(
            Id = applicationId,
            OCR_Confidence_Score__c = avgConfidence,
            OCR_Raw_Response__c = rawResponse,
            OCR_Generated_Schema__c = generatedSchema,
            Status__c = 'Pending Validation'
        );
        update app;

        // Auto-trigger validation
        AppIntake_Validation_Helper.validateApplication(applicationId);
    }

    // ── OAuth token via Client Credentials flow ───────────────────────

    /**
     * Gets an OAuth access token using the Client Credentials flow.
     * Reads the Connected App credentials from DocAI_Config__mdt custom metadata.
     */
    private static Map<String, String> getOAuthToken() {
        DocAI_Config__mdt config = DocAI_Config__mdt.getInstance('Default');
        if (config == null) {
            throw new AppIntakeException('DocAI_Config__mdt "Default" record not found. Configure Client Id and Secret.');
        }
        if (String.isBlank(config.Client_Id__c) || config.Client_Id__c == 'REPLACE_WITH_CONSUMER_KEY') {
            throw new AppIntakeException('DocAI_Config__mdt Client_Id__c not configured. Copy the Consumer Key from the DocAI_Integration Connected App.');
        }

        HttpRequest req = new HttpRequest();
        req.setEndpoint(config.Token_Endpoint__c);
        req.setMethod('POST');
        req.setHeader('Content-Type', 'application/x-www-form-urlencoded');
        req.setBody(
            'grant_type=client_credentials'
            + '&client_id=' + EncodingUtil.urlEncode(config.Client_Id__c, 'UTF-8')
            + '&client_secret=' + EncodingUtil.urlEncode(config.Client_Secret__c, 'UTF-8')
        );
        req.setTimeout(30000);

        HttpResponse resp = new Http().send(req);
        if (resp.getStatusCode() != 200) {
            throw new AppIntakeException('OAuth token request failed (HTTP ' + resp.getStatusCode() + '): ' + resp.getBody());
        }

        Map<String, Object> tokenResp = (Map<String, Object>) JSON.deserializeUntyped(resp.getBody());
        String accessToken = (String) tokenResp.get('access_token');
        String instanceUrl = (String) tokenResp.get('instance_url');
        if (String.isBlank(accessToken)) {
            throw new AppIntakeException('OAuth response did not contain an access_token.');
        }
        return new Map<String, String>{
            'access_token' => accessToken,
            'instance_url' => instanceUrl
        };
    }

    // ── Utility ─────────────────────────────────────────────────────────

    private static String getMimeType(String fileExtension) {
        if (String.isBlank(fileExtension)) {
            return 'application/octet-stream';
        }
        String ext = fileExtension.toLowerCase();
        if (ext == 'pdf') return 'application/pdf';
        if (ext == 'png') return 'image/png';
        if (ext == 'jpg' || ext == 'jpeg') return 'image/jpeg';
        if (ext == 'tif' || ext == 'tiff') return 'image/tiff';
        return 'application/octet-stream';
    }

    // ── Custom exception ────────────────────────────────────────────────

    public class AppIntakeException extends Exception {}
}