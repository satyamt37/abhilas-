/**
 * AppIntake_DocAI_API_Test
 * Test coverage for the Document AI REST API pipeline:
 * - OAuth token acquisition
 * - generate-schema API call
 * - extract-data API call (schemaConfig dynamic path only)
 * - Full DocumentAIQueueable end-to-end with HTTP callout mocks
 * - Error handling for API failures
 */
@IsTest
private class AppIntake_DocAI_API_Test {

    // ── Mock HTTP responses ─────────────────────────────────────────────

    /**
     * Multi-request mock that simulates the full three-call pipeline:
     *   1. OAuth token request → returns access_token + instance_url
     *   2. generate-schema    → returns a JSON schema
     *   3. extract-data       → returns extracted field data
     */
    private class FullPipelineMock implements HttpCalloutMock {
        private String schemaResponse;
        private String extractResponse;
        private Integer schemaStatusCode;
        private Integer extractStatusCode;

        public FullPipelineMock() {
            this.schemaStatusCode = 200;
            this.extractStatusCode = 200;
            this.schemaResponse = '{"error":null,"schema":"{\\"type\\":\\"object\\",\\"properties\\":{\\"Applicant_Name\\":{\\"type\\":\\"string\\"},\\"Business_Phone\\":{\\"type\\":\\"string\\"}}}"}';
            this.extractResponse = '{"data":[{"data":"{\\"Applicant_Name\\":{\\"value\\":\\"GRACED FARMS LLC\\",\\"confidence_score\\":0.92,\\"type\\":\\"string\\"},\\"Business_Phone\\":{\\"value\\":\\"337-794-0667\\",\\"confidence_score\\":0.88,\\"type\\":\\"string\\"}}"}]}';
        }

        public FullPipelineMock withSchemaFailure(Integer statusCode, String body) {
            this.schemaStatusCode = statusCode;
            this.schemaResponse = body;
            return this;
        }

        public FullPipelineMock withExtractFailure(Integer statusCode, String body) {
            this.extractStatusCode = statusCode;
            this.extractResponse = body;
            return this;
        }

        public HttpResponse respond(HttpRequest req) {
            HttpResponse resp = new HttpResponse();
            resp.setHeader('Content-Type', 'application/json');
            String endpoint = req.getEndpoint();

            if (endpoint.contains('/oauth2/token') || endpoint.contains('/services/oauth2')) {
                // OAuth token response
                resp.setStatusCode(200);
                resp.setBody('{"access_token":"mock_token_abc123","instance_url":"https://mock.salesforce.com","token_type":"Bearer"}');
            } else if (endpoint.contains('/actions/generate-schema')) {
                resp.setStatusCode(this.schemaStatusCode);
                resp.setBody(this.schemaResponse);
            } else if (endpoint.contains('/actions/extract-data')) {
                resp.setStatusCode(this.extractStatusCode);
                resp.setBody(this.extractResponse);
                // Validate request body structure
                validateExtractDataRequest(req);
            } else {
                resp.setStatusCode(404);
                resp.setBody('{"error":"Unknown endpoint: ' + endpoint + '"}');
            }
            return resp;
        }

        private void validateExtractDataRequest(HttpRequest req) {
            String rawBody = req.getBody();

            System.assert(rawBody.startsWith('{"mlModel":'),
                'extract-data body must begin with mlModel, but was: ' + rawBody.left(Math.min(120, rawBody.length())));
            System.assert(
                rawBody.indexOf('"schemaConfig"') < rawBody.indexOf('"files"'),
                'extract-data body must serialize schemaConfig before files: ' + rawBody.left(Math.min(400, rawBody.length()))
            );

            // Parse the request body to verify correct parameter usage
            Map<String, Object> body = (Map<String, Object>) JSON.deserializeUntyped(rawBody);

            // Must always have files
            System.assert(body.containsKey('files'), 'extract-data request must contain files');
            Object filesObj = body.get('files');
            if (filesObj instanceof List<Object>) {
                List<Object> files = (List<Object>) filesObj;
                System.assert(!files.isEmpty(), 'files array must not be empty');
            } else {
                System.assert(filesObj instanceof Map<String, Object>,
                    'files must be either an array or a single file object: ' + filesObj);
            }

            // Must include mlModel
            System.assert(
                body.containsKey('mlModel'),
                'extract-data must include mlModel. Keys: ' + body.keySet()
            );

            // Must always use dynamic schemaConfig path — no IDP config fallback
            System.assert(
                body.containsKey('schemaConfig'),
                'extract-data must use schemaConfig (dynamic schema). Body keys: ' + body.keySet()
            );
            System.assert(
                !body.containsKey('idpConfigurationIdOrName'),
                'extract-data must NOT use idpConfigurationIdOrName. Only dynamic schema is supported.'
            );
            // schemaConfig must always be a JSON-encoded string (the API requires stringified JSON)
            System.assert(
                body.get('schemaConfig') instanceof String,
                'schemaConfig must be a JSON string, not ' + body.get('schemaConfig')
            );
        }
    }

    /**
     * Mock that simulates generate-schema failure (returns HTTP 500).
     * Used to test that the pipeline sets OCR Error status when schema generation fails.
     */
    private class SchemaFailureMock implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest req) {
            HttpResponse resp = new HttpResponse();
            resp.setHeader('Content-Type', 'application/json');
            String endpoint = req.getEndpoint();

            if (endpoint.contains('/oauth2/token') || endpoint.contains('/services/oauth2')) {
                resp.setStatusCode(200);
                resp.setBody('{"access_token":"mock_token","instance_url":"https://mock.salesforce.com"}');
            } else if (endpoint.contains('/actions/generate-schema')) {
                // Schema generation fails
                resp.setStatusCode(500);
                resp.setBody('{"error":"Internal server error"}');
            } else {
                resp.setStatusCode(404);
                resp.setBody('{}');
            }
            return resp;
        }
    }

    /**
     * Mock that simulates OAuth failure.
     */
    private class OAuthFailureMock implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest req) {
            HttpResponse resp = new HttpResponse();
            resp.setHeader('Content-Type', 'application/json');
            resp.setStatusCode(401);
            resp.setBody('{"error":"invalid_client","error_description":"client identifier invalid"}');
            return resp;
        }
    }

    /**
     * Mock that simulates extract-data returning HTTP 400.
     */
    private class ExtractDataFailureMock implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest req) {
            HttpResponse resp = new HttpResponse();
            resp.setHeader('Content-Type', 'application/json');
            String endpoint = req.getEndpoint();

            if (endpoint.contains('/oauth2/token') || endpoint.contains('/services/oauth2')) {
                resp.setStatusCode(200);
                resp.setBody('{"access_token":"mock_token","instance_url":"https://mock.salesforce.com"}');
            } else if (endpoint.contains('/actions/generate-schema')) {
                resp.setStatusCode(200);
                resp.setBody('{"error":null,"schema":"{\\"type\\":\\"object\\"}"}');
            } else if (endpoint.contains('/actions/extract-data')) {
                resp.setStatusCode(400);
                resp.setBody('{"errorCode":"BAD_REQUEST","message":"Invalid request"}');
            } else {
                resp.setStatusCode(404);
                resp.setBody('{}');
            }
            return resp;
        }
    }

    private class ExtractDataUnexpectedArrayThenSingleFileSuccessMock implements HttpCalloutMock {
        private Integer extractAttempts = 0;

        public HttpResponse respond(HttpRequest req) {
            HttpResponse resp = new HttpResponse();
            resp.setHeader('Content-Type', 'application/json');
            String endpoint = req.getEndpoint();

            if (endpoint.contains('/oauth2/token') || endpoint.contains('/services/oauth2')) {
                resp.setStatusCode(200);
                resp.setBody('{"access_token":"mock_token","instance_url":"https://mock.salesforce.com"}');
            } else if (endpoint.contains('/actions/generate-schema')) {
                resp.setStatusCode(200);
                resp.setBody('{"error":null,"schema":"{\\"type\\":\\"object\\",\\"properties\\":{\\"license_number\\":{\\"type\\":\\"string\\"}}}"}');
            } else if (endpoint.contains('/actions/extract-data')) {
                extractAttempts++;
                String rawBody = req.getBody();
                if (extractAttempts == 1) {
                    System.assert(rawBody.contains('"files":['),
                        'First attempt should send files as an array: ' + rawBody);
                    resp.setStatusCode(400);
                    resp.setBody('[{"errorCode":"JSON_PARSER_ERROR","message":"Can not deserialize: unexpected array at [line:1, column:2]"}]');
                } else {
                    System.assert(rawBody.contains('"files":{'),
                        'Second attempt should send files as a single object: ' + rawBody);
                    System.assert(rawBody.contains('"schemaConfig":'),
                        'Second attempt must still include schemaConfig: ' + rawBody);
                    resp.setStatusCode(200);
                    resp.setBody('{"data":[{"data":"{\\"license_number\\":{\\"value\\":\\"D1234567\\",\\"confidence_score\\":0.97,\\"type\\":\\"string\\"}}"}]}');
                }
            } else {
                resp.setStatusCode(404);
                resp.setBody('{}');
            }
            return resp;
        }
    }

    // ── Test data setup ─────────────────────────────────────────────────

    @TestSetup
    static void setupTestData() {
        Case testCase = new Case(Subject = 'DocAI API Test Case', Origin = 'Web');
        insert testCase;

        ContentVersion cv = new ContentVersion(
            Title = 'Test_Scanned_App',
            PathOnClient = 'Test_Scanned_App.pdf',
            VersionData = Blob.valueOf('fake pdf content for testing'),
            IsMajorVersion = true
        );
        insert cv;

        Id contentDocumentId = [SELECT ContentDocumentId FROM ContentVersion WHERE Id = :cv.Id].ContentDocumentId;
        ContentDocumentLink cdl = new ContentDocumentLink(
            LinkedEntityId = testCase.Id,
            ContentDocumentId = contentDocumentId,
            ShareType = 'V'
        );
        insert cdl;
    }

    private static Case getTestCase() {
        return [SELECT Id FROM Case WHERE Subject = 'DocAI API Test Case' LIMIT 1];
    }

    private static Id getContentVersionId() {
        Case c = getTestCase();
        ContentDocumentLink cdl = [
            SELECT ContentDocument.LatestPublishedVersionId
            FROM ContentDocumentLink
            WHERE LinkedEntityId = :c.Id
            LIMIT 1
        ];
        return cdl.ContentDocument.LatestPublishedVersionId;
    }

    // ── Test: Full pipeline — schema + extract with schemaConfig ────────

    @IsTest
    static void testFullPipeline_SchemaConfigPath() {
        Case testCase = getTestCase();

        // Create the Intake Application that DocumentAIQueueable expects
        Intake_Application__c app = new Intake_Application__c(
            Case__c = testCase.Id,
            Status__c = 'OCR Processing',
            Submission_Count__c = 1
        );
        insert app;

        Id cvId = getContentVersionId();

        // Pin to known values so test is independent of CMT state in the org
        AppIntake_OCR_Helper.testOverrideMlModelId = 'VertexAIGemini25Flash';
        AppIntake_OCR_Helper.testOverrideFallbackEnabled = false;

        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new FullPipelineMock());

        // Run the Queueable directly
        AppIntake_OCR_Helper.DocumentAIQueueable job =
            new AppIntake_OCR_Helper.DocumentAIQueueable(app.Id, cvId);
        job.execute(null);
        Test.stopTest();

        AppIntake_OCR_Helper.testOverrideMlModelId = null;
        AppIntake_OCR_Helper.testOverrideFallbackEnabled = null;

        // Verify application was updated
        Intake_Application__c updatedApp = [
            SELECT Status__c, OCR_Confidence_Score__c, OCR_Raw_Response__c,
                   OCR_Generated_Schema__c, Rejection_Reason__c
            FROM Intake_Application__c
            WHERE Id = :app.Id
        ];

        System.assertNotEquals('OCR Error', updatedApp.Status__c,
            'Should not be in error state. Rejection: ' + updatedApp.Rejection_Reason__c);
        System.assertNotEquals('OCR Processing', updatedApp.Status__c,
            'Status should advance past OCR Processing');
        System.assertNotEquals(null, updatedApp.OCR_Raw_Response__c,
            'Raw API response should be stored');
        System.assertNotEquals(null, updatedApp.OCR_Generated_Schema__c,
            'Generated schema should be stored');
        System.assert(updatedApp.OCR_Generated_Schema__c.contains('Applicant_Name'),
            'Schema should contain field definitions');

        // Verify confidence score calculated
        System.assertNotEquals(null, updatedApp.OCR_Confidence_Score__c,
            'Confidence score should be populated');
        // Average of 92 and 88 = 90
        System.assertEquals(90.0, updatedApp.OCR_Confidence_Score__c,
            'Confidence should be average of extracted fields');

        // Verify extraction field records created
        List<Intake_Application_Field__c> fields = [
            SELECT Field_Name__c, Field_Value__c, Confidence_Score__c
            FROM Intake_Application_Field__c
            WHERE Intake_Application__c = :app.Id
            ORDER BY Field_Name__c
        ];
        System.assertEquals(2, fields.size(), 'Should create 2 field records');
        System.assertEquals('Applicant_Name', fields[0].Field_Name__c);
        System.assertEquals('GRACED FARMS LLC', fields[0].Field_Value__c);
        System.assertEquals(92.0, fields[0].Confidence_Score__c);
        System.assertEquals('Business_Phone', fields[1].Field_Name__c);
        System.assertEquals('337-794-0667', fields[1].Field_Value__c);
    }

    // ── Test: Schema generation fails → sets OCR Error status ───────────

    @IsTest
    static void testPipeline_SchemaFailure_SetsOCRError() {
        Case testCase = getTestCase();

        Intake_Application__c app = new Intake_Application__c(
            Case__c = testCase.Id,
            Status__c = 'OCR Processing',
            Submission_Count__c = 1
        );
        insert app;

        Id cvId = getContentVersionId();

        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new SchemaFailureMock());

        AppIntake_OCR_Helper.DocumentAIQueueable job =
            new AppIntake_OCR_Helper.DocumentAIQueueable(app.Id, cvId);
        job.execute(null);
        Test.stopTest();

        Intake_Application__c updatedApp = [
            SELECT Status__c, OCR_Generated_Schema__c, Rejection_Reason__c
            FROM Intake_Application__c
            WHERE Id = :app.Id
        ];

        System.assertEquals('OCR Error', updatedApp.Status__c,
            'Should set OCR Error when schema generation fails');
        System.assertEquals(null, updatedApp.OCR_Generated_Schema__c,
            'Schema should be null when generation failed');
        System.assert(String.isNotBlank(updatedApp.Rejection_Reason__c),
            'Rejection reason should be populated with the error message');
    }

    // ── Test: OAuth failure → OCR Error status ──────────────────────────

    @IsTest
    static void testPipeline_OAuthFailure_SetsErrorStatus() {
        Case testCase = getTestCase();

        Intake_Application__c app = new Intake_Application__c(
            Case__c = testCase.Id,
            Status__c = 'OCR Processing',
            Submission_Count__c = 1
        );
        insert app;

        Id cvId = getContentVersionId();

        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new OAuthFailureMock());

        AppIntake_OCR_Helper.DocumentAIQueueable job =
            new AppIntake_OCR_Helper.DocumentAIQueueable(app.Id, cvId);
        job.execute(null);
        Test.stopTest();

        Intake_Application__c updatedApp = [
            SELECT Status__c, Rejection_Reason__c
            FROM Intake_Application__c
            WHERE Id = :app.Id
        ];

        System.assertEquals('OCR Error', updatedApp.Status__c,
            'Should set OCR Error on OAuth failure');
        System.assert(updatedApp.Rejection_Reason__c.contains('OAuth') ||
                       updatedApp.Rejection_Reason__c.contains('token') ||
                       updatedApp.Rejection_Reason__c.contains('401'),
            'Rejection should mention auth failure: ' + updatedApp.Rejection_Reason__c);
    }

    // ── Test: extract-data API failure → OCR Error status ───────────────

    @IsTest
    static void testPipeline_ExtractDataFailure_SetsErrorStatus() {
        Case testCase = getTestCase();

        Intake_Application__c app = new Intake_Application__c(
            Case__c = testCase.Id,
            Status__c = 'OCR Processing',
            Submission_Count__c = 1
        );
        insert app;

        Id cvId = getContentVersionId();

        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new ExtractDataFailureMock());

        AppIntake_OCR_Helper.DocumentAIQueueable job =
            new AppIntake_OCR_Helper.DocumentAIQueueable(app.Id, cvId);
        job.execute(null);
        Test.stopTest();

        Intake_Application__c updatedApp = [
            SELECT Status__c, Rejection_Reason__c
            FROM Intake_Application__c
            WHERE Id = :app.Id
        ];

        System.assertEquals('OCR Error', updatedApp.Status__c,
            'Should set OCR Error when extract-data fails');
        System.assert(updatedApp.Rejection_Reason__c.contains('400') ||
                       updatedApp.Rejection_Reason__c.contains('Document AI'),
            'Rejection should mention API error: ' + updatedApp.Rejection_Reason__c);
    }

    // ── Test: generateSchema parses response correctly ──────────────────

    @IsTest
    static void testGenerateSchema_ParsesSchemaResponse() {
        String base64Content = EncodingUtil.base64Encode(Blob.valueOf('test'));
        String mimeType = 'application/pdf';
        String accessToken = 'mock_token';
        String baseUrl = 'https://mock.salesforce.com';
        String mlModelId = 'VertexAIGemini25Flash';

        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new FullPipelineMock());

        String schema = AppIntake_OCR_Helper.generateSchema(
            base64Content, mimeType, accessToken, baseUrl, mlModelId
        );
        Test.stopTest();

        System.assertNotEquals(null, schema, 'Should return a schema string');
        System.assert(schema.contains('Applicant_Name'),
            'Schema should contain field definitions: ' + schema);
    }

    // ── Test: generateSchema returns null on API error ──────────────────

    @IsTest
    static void testGenerateSchema_ReturnsNullOnError() {
        String base64Content = EncodingUtil.base64Encode(Blob.valueOf('test'));

        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new SchemaFailureMock());

        String schema = AppIntake_OCR_Helper.generateSchema(
            base64Content, 'application/pdf', 'mock_token',
            'https://mock.salesforce.com', 'VertexAIGemini25Flash'
        );
        Test.stopTest();

        System.assertEquals(null, schema,
            'Should return null when generate-schema API fails');
    }

    // ── Test: generateSchema returns null when error field is set ────────

    @IsTest
    static void testGenerateSchema_ReturnsNullOnErrorField() {
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new SingleResponseMock(
            200, '{"error":"Model not available","schema":null}'
        ));

        String schema = AppIntake_OCR_Helper.generateSchema(
            EncodingUtil.base64Encode(Blob.valueOf('test')),
            'application/pdf', 'mock_token',
            'https://mock.salesforce.com', 'BadModel'
        );
        Test.stopTest();

        System.assertEquals(null, schema,
            'Should return null when API returns an error message');
    }

    @IsTest
    static void testBuildExtractDataRequestBodySingleFile_SerializesSchemaFirst() {
        Map<String, Object> schemaObj = new Map<String, Object>{
            'type' => 'object',
            'properties' => new Map<String, Object>{
                'license_number' => new Map<String, Object>{ 'type' => 'string' }
            }
        };
        Map<String, Object> fileObj = new Map<String, Object>{
            'mimeType' => 'image/jpeg',
            'data' => 'abc123'
        };

        String body = AppIntake_OCR_Helper.buildExtractDataRequestBodySingleFile(schemaObj, fileObj, 'VertexAIGemini25Flash');

        System.assert(body.startsWith('{"mlModel":'),
            'Single-file request body must start with mlModel: ' + body);
        System.assert(
            body.indexOf('"schemaConfig"') < body.indexOf('"files"'),
            'schemaConfig must be serialized before files: ' + body
        );

        Map<String, Object> parsed = (Map<String, Object>) JSON.deserializeUntyped(body);
        System.assert(parsed.get('files') instanceof Map<String, Object>,
            'Single-file shape must serialize files as an object');
    }

    @IsTest
    static void testPipeline_ExtractDataUnexpectedArray_RetriesSingleFileShape() {
        Case testCase = getTestCase();

        Intake_Application__c app = new Intake_Application__c(
            Case__c = testCase.Id,
            Status__c = 'OCR Processing',
            Submission_Count__c = 1
        );
        insert app;

        Id cvId = getContentVersionId();

        // Pin to known values so test is independent of CMT state in the org
        AppIntake_OCR_Helper.testOverrideMlModelId = 'VertexAIGemini25Flash';
        AppIntake_OCR_Helper.testOverrideFallbackEnabled = false;

        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new ExtractDataUnexpectedArrayThenSingleFileSuccessMock());

        AppIntake_OCR_Helper.DocumentAIQueueable job =
            new AppIntake_OCR_Helper.DocumentAIQueueable(app.Id, cvId);
        job.execute(null);
        Test.stopTest();

        AppIntake_OCR_Helper.testOverrideMlModelId = null;
        AppIntake_OCR_Helper.testOverrideFallbackEnabled = null;

        Intake_Application__c updatedApp = [
            SELECT Status__c, OCR_Raw_Response__c, Rejection_Reason__c
            FROM Intake_Application__c
            WHERE Id = :app.Id
        ];

        System.assertNotEquals('OCR Error', updatedApp.Status__c,
            'Should recover from JSON_PARSER_ERROR by retrying alternate file shape. Rejection: ' + updatedApp.Rejection_Reason__c);
        System.assertNotEquals(null, updatedApp.OCR_Raw_Response__c,
            'Should store raw response after successful retry');

        List<Intake_Application_Field__c> fields = [
            SELECT Field_Name__c, Field_Value__c
            FROM Intake_Application_Field__c
            WHERE Intake_Application__c = :app.Id
        ];
        System.assertEquals(1, fields.size(), 'Should create field from successful retry');
        System.assertEquals('license_number', fields[0].Field_Name__c);
        System.assertEquals('D1234567', fields[0].Field_Value__c);
    }

    @IsTest
    static void testBuildExtractDataRequestBody_SerializesSchemaFirst() {
        Map<String, Object> schemaObj = new Map<String, Object>{
            'type' => 'object',
            'properties' => new Map<String, Object>{
                'license_number' => new Map<String, Object>{ 'type' => 'string' }
            }
        };
        Map<String, Object> fileObj = new Map<String, Object>{
            'mimeType' => 'image/jpeg',
            'data' => 'abc123'
        };

        String body = AppIntake_OCR_Helper.buildExtractDataRequestBody(schemaObj, fileObj, 'VertexAIGemini25Flash');

        System.assert(body.startsWith('{"mlModel":'),
            'Request body must start with mlModel: ' + body);
        System.assert(
            body.indexOf('"schemaConfig"') < body.indexOf('"files"'),
            'schemaConfig must be serialized before files: ' + body
        );

        Map<String, Object> parsed = (Map<String, Object>) JSON.deserializeUntyped(body);
        System.assert(parsed.containsKey('schemaConfig'), 'Body must contain schemaConfig');
        System.assert(parsed.containsKey('files'), 'Body must contain files');
    }

    // ── Test: parseExtractionResponse with data[0].data as JSON string ──

    @IsTest
    static void testParseResponse_NestedDataJsonString() {
        String responseJson = '{"data":[{"data":"{\\"Company_Name\\":{\\"value\\":\\"GRACED FARMS LLC\\",\\"confidence_score\\":0.95,\\"type\\":\\"string\\"},\\"Phone\\":{\\"value\\":\\"337-794-0667\\",\\"confidence_score\\":0.88,\\"type\\":\\"string\\"}}"}]}';

        Test.startTest();
        List<AppIntake_OCR_Helper.ExtractionResult> results =
            AppIntake_OCR_Helper.parseExtractionResponse(responseJson);
        Test.stopTest();

        System.assertEquals(2, results.size(), 'Should parse 2 fields');

        // Find specific fields
        Map<String, AppIntake_OCR_Helper.ExtractionResult> byName =
            new Map<String, AppIntake_OCR_Helper.ExtractionResult>();
        for (AppIntake_OCR_Helper.ExtractionResult r : results) {
            byName.put(r.fieldName, r);
        }

        System.assert(byName.containsKey('Company_Name'), 'Should have Company_Name');
        System.assertEquals('GRACED FARMS LLC', byName.get('Company_Name').fieldValue);
        System.assertEquals(95.0, byName.get('Company_Name').confidenceScore);

        System.assert(byName.containsKey('Phone'), 'Should have Phone');
        System.assertEquals('337-794-0667', byName.get('Phone').fieldValue);
        System.assertEquals(88.0, byName.get('Phone').confidenceScore);
    }

    // ── Test: processDocument → Queueable enqueue (integration) ─────────

    @IsTest
    static void testProcessDocument_EnqueuesQueueable() {
        Case testCase = getTestCase();

        // Clear mock extractor to exercise the real Queueable path
        AppIntake_OCR_Helper.extractor = null;

        // Pin to known values so test is independent of CMT state in the org
        AppIntake_OCR_Helper.testOverrideMlModelId = 'VertexAIGemini25Flash';
        AppIntake_OCR_Helper.testOverrideFallbackEnabled = false;

        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new FullPipelineMock());

        Id appId = AppIntake_OCR_Helper.processDocument(testCase.Id);
        Test.stopTest();

        AppIntake_OCR_Helper.testOverrideMlModelId = null;
        AppIntake_OCR_Helper.testOverrideFallbackEnabled = null;

        System.assertNotEquals(null, appId, 'Should return application Id');

        Intake_Application__c app = [
            SELECT Status__c, OCR_Confidence_Score__c, OCR_Raw_Response__c,
                   OCR_Generated_Schema__c, Rejection_Reason__c
            FROM Intake_Application__c
            WHERE Id = :appId
        ];

        System.assertNotEquals('OCR Error', app.Status__c,
            'Should not error. Rejection: ' + app.Rejection_Reason__c);
        System.assertNotEquals('OCR Processing', app.Status__c,
            'Status should advance past OCR Processing');
        System.assertNotEquals(null, app.OCR_Raw_Response__c,
            'Should persist raw response');
    }

    // ── Test: populateResults stores generatedSchema ────────────────────

    @IsTest
    static void testPopulateResults_StoresGeneratedSchema() {
        Case testCase = getTestCase();
        Intake_Application__c app = new Intake_Application__c(
            Case__c = testCase.Id,
            Status__c = 'OCR Processing',
            Submission_Count__c = 1
        );
        insert app;

        String mockSchema = '{"type":"object","properties":{"Name":{"type":"string"}}}';
        String mockRawResponse = '{"data":[]}';

        Test.startTest();
        AppIntake_OCR_Helper.populateResults(
            app.Id,
            new List<AppIntake_OCR_Helper.ExtractionResult>{
                new AppIntake_OCR_Helper.ExtractionResult('Test_Field', 'Test Value', 85.0)
            },
            mockRawResponse,
            mockSchema
        );
        Test.stopTest();

        Intake_Application__c updated = [
            SELECT OCR_Generated_Schema__c, OCR_Raw_Response__c
            FROM Intake_Application__c
            WHERE Id = :app.Id
        ];
        System.assertEquals(mockSchema, updated.OCR_Generated_Schema__c,
            'Should store the generated schema');
        System.assertEquals(mockRawResponse, updated.OCR_Raw_Response__c,
            'Should store the raw response');
    }

    // ── Test: 2-arg and 3-arg populateResults delegation overloads ──────

    @IsTest
    static void testPopulateResults_DelegationOverloads() {
        Case testCase = getTestCase();
        Intake_Application__c app = new Intake_Application__c(
            Case__c = testCase.Id,
            Status__c = 'OCR Processing',
            Submission_Count__c = 1
        );
        insert app;

        List<AppIntake_OCR_Helper.ExtractionResult> results =
            new List<AppIntake_OCR_Helper.ExtractionResult>{
                new AppIntake_OCR_Helper.ExtractionResult('Field1', 'Value1', 80.0)
            };

        Test.startTest();
        // Covers the 2-arg overload (delegates to 4-arg with null, null)
        AppIntake_OCR_Helper.populateResults(app.Id, results);

        // Need a fresh app for the 3-arg overload
        Intake_Application__c app2 = new Intake_Application__c(
            Case__c = testCase.Id,
            Status__c = 'OCR Processing',
            Submission_Count__c = 1
        );
        insert app2;
        // Covers the 3-arg overload (delegates to 4-arg with rawResponse, null)
        AppIntake_OCR_Helper.populateResults(app2.Id, results, '{"data":[]}');
        Test.stopTest();

        List<Intake_Application__c> apps = [
            SELECT Status__c FROM Intake_Application__c WHERE Id IN (:app.Id, :app2.Id)
        ];
        for (Intake_Application__c a : apps) {
            System.assertNotEquals('OCR Error', a.Status__c,
                'Both delegation overloads should succeed');
        }
    }

    // ── Tests: resolveIdpConfig routing ─────────────────────────────────

    @IsTest
    static void testResolveIdpConfig_MatchBySignatureFields() {
        // Schema has bankFinanceReferences + tradeReferences + federalIdNumber → should score high
        String schema = '{"type":"object","title":"Cat Financial Credit Application",'
            + '"properties":{"bankFinanceReferences":{"type":"array"},"tradeReferences":{"type":"array"},'
            + '"federalIdNumber":{"type":"string"},"applicantName":{"type":"string"},'
            + '"tradeName":{"type":"string"},"entityType":{"type":"string"}}}';

        Test.startTest();
        String resolved = AppIntake_OCR_Helper.resolveIdpConfig(schema);
        Test.stopTest();

        // Should resolve to the Louisiana Cat Paper App IDP config
        System.assertNotEquals(null, resolved,
            'Should resolve an IDP config when signature fields match');
        System.debug('testResolveIdpConfig_MatchBySignatureFields resolved: ' + resolved);
    }

    @IsTest
    static void testResolveIdpConfig_NoMatchReturnsNull() {
        // Schema with completely unrelated fields (e.g., an invoice)
        String schema = '{"type":"object","title":"Commercial Invoice",'
            + '"properties":{"invoiceNumber":{"type":"string"},"lineItems":{"type":"array"},'
            + '"vendorAddress":{"type":"string"},"totalAmount":{"type":"number"}}}';

        Test.startTest();
        String resolved = AppIntake_OCR_Helper.resolveIdpConfig(schema);
        Test.stopTest();

        System.assertEquals(null, resolved,
            'Should return null when no CMT record scores above threshold');
    }

    @IsTest
    static void testResolveIdpConfig_BlankSchemaReturnsNull() {
        Test.startTest();
        String resolved = AppIntake_OCR_Helper.resolveIdpConfig(null);
        Test.stopTest();

        System.assertEquals(null, resolved, 'Blank schema should return null');
    }

    @IsTest
    static void testPipeline_IdpRouting_UsesResolvedConfig() {
        // When resolveIdpConfig returns a match, extract-data must use idpConfigurationIdOrName
        Case testCase = getTestCase();
        Intake_Application__c app = new Intake_Application__c(
            Case__c = testCase.Id,
            Status__c = 'OCR Processing',
            Submission_Count__c = 1
        );
        insert app;

        Id cvId = getContentVersionId();

        AppIntake_OCR_Helper.testOverrideMlModelId      = 'VertexAIGemini25Flash';
        AppIntake_OCR_Helper.testOverrideFallbackEnabled = false;
        AppIntake_OCR_Helper.testOverrideResolvedIdpName = 'Louisiana_Cat_Paper_app';

        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new IdpRoutedExtractionMock());

        AppIntake_OCR_Helper.DocumentAIQueueable job =
            new AppIntake_OCR_Helper.DocumentAIQueueable(app.Id, cvId);
        job.execute(null);
        Test.stopTest();

        AppIntake_OCR_Helper.testOverrideMlModelId       = null;
        AppIntake_OCR_Helper.testOverrideFallbackEnabled  = null;
        AppIntake_OCR_Helper.testOverrideResolvedIdpName  = null;

        Intake_Application__c updatedApp = [
            SELECT Status__c, Rejection_Reason__c, OCR_Generated_Schema__c
            FROM Intake_Application__c
            WHERE Id = :app.Id
        ];

        System.assertNotEquals('OCR Error', updatedApp.Status__c,
            'Should succeed via IDP routing. Rejection: ' + updatedApp.Rejection_Reason__c);
        System.assertNotEquals(null, updatedApp.OCR_Generated_Schema__c,
            'Generated schema should still be stored even when IDP routing is used');
    }

    private class IdpRoutedExtractionMock implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest req) {
            HttpResponse resp = new HttpResponse();
            resp.setHeader('Content-Type', 'application/json');
            String endpoint = req.getEndpoint();
            if (endpoint.contains('/oauth2/token') || endpoint.contains('/services/oauth2')) {
                resp.setStatusCode(200);
                resp.setBody('{"access_token":"mock_token","instance_url":"https://mock.salesforce.com"}');
            } else if (endpoint.contains('/actions/generate-schema')) {
                resp.setStatusCode(200);
                resp.setBody('{"error":null,"schema":"{\\"type\\":\\"object\\",'
                    + '\\"properties\\":{\\"bankFinanceReferences\\":{\\"type\\":\\"array\\"},'
                    + '\\"applicantName\\":{\\"type\\":\\"string\\"}}}"}');
            } else if (endpoint.contains('/actions/extract-data')) {
                String rawBody = req.getBody();
                System.assert(rawBody.contains('"idpConfigurationIdOrName"'),
                    'IDP-routed extract-data must use idpConfigurationIdOrName, body was: ' + rawBody);
                System.assert(!rawBody.contains('"schemaConfig"'),
                    'IDP-routed extract-data must NOT include schemaConfig, body was: ' + rawBody);
                resp.setStatusCode(200);
                resp.setBody('{"data":[{"data":"{\\"applicantName\\":{\\"value\\":\\"GRACED FARMS LLC\\",'
                    + '\\"confidence_score\\":0.95},'
                    + '\\"bankFinanceReferences_1_institutionName\\":{\\"value\\":\\"Merchant and Farmer\\",'
                    + '\\"confidence_score\\":0.88}}"}]}');
            } else {
                resp.setStatusCode(404);
                resp.setBody('{}');
            }
            return resp;
        }
    }

    // ── Helper: Single-response mock ────────────────────────────────────

    private class SingleResponseMock implements HttpCalloutMock {
        private Integer statusCode;
        private String body;

        public SingleResponseMock(Integer statusCode, String body) {
            this.statusCode = statusCode;
            this.body = body;
        }

        public HttpResponse respond(HttpRequest req) {
            HttpResponse resp = new HttpResponse();
            resp.setHeader('Content-Type', 'application/json');
            resp.setStatusCode(this.statusCode);
            resp.setBody(this.body);
            return resp;
        }
    }

    // ── Test: nested array fields are exploded into individual records ──

    @IsTest
    static void testParseResponse_FlattenNestedArrayFields() {
        // Simulate Document AI response with bankFinanceReferences as an array
        // of objects, each sub-field having its own confidence_score.
        String innerJson = '{'
            + '"applicantName":{"value":"GRACED FARMS LLC","confidence_score":1.0,"type":"string"},'
            + '"bankFinanceReferences":{"value":[{'
            +     '"value":{'
            +         '"institutionName":{"value":"Merchant and Farmer","confidence_score":0.95,"type":"string"},'
            +         '"accountNumber":{"value":"7324553","confidence_score":0.90,"type":"string"},'
            +         '"checkingBalance":{"value":"$10,000.00","confidence_score":0.85,"type":"string"}'
            +     '},"type":"object"'
            + '}],"type":"array","confidence_score":0.0},'
            + '"tradeReferences":{"value":[{'
            +     '"value":{'
            +         '"accountNumber":{"value":"2255","confidence_score":0.80,"type":"string"},'
            +         '"address":{"value":"Sulphu, LA","confidence_score":0.75,"type":"string"}'
            +     '},"type":"object"'
            + '},{'
            +     '"value":{'
            +         '"accountNumber":{"value":"121450","confidence_score":0.92,"type":"string"},'
            +         '"address":{"value":"Sulphur, LA","confidence_score":0.88,"type":"string"}'
            +     '},"type":"object"'
            + '}],"type":"array","confidence_score":0.0}'
            + '}';

        String responseJson = '{"data":[{"data":' + JSON.serialize(innerJson) + '}]}';

        Test.startTest();
        List<AppIntake_OCR_Helper.ExtractionResult> results =
            AppIntake_OCR_Helper.parseExtractionResponse(responseJson);
        Test.stopTest();

        Map<String, AppIntake_OCR_Helper.ExtractionResult> byName =
            new Map<String, AppIntake_OCR_Helper.ExtractionResult>();
        for (AppIntake_OCR_Helper.ExtractionResult r : results) {
            byName.put(r.fieldName, r);
        }

        // applicantName should be a normal flat field
        System.assert(byName.containsKey('applicantName'), 'Should have applicantName');
        System.assertEquals('GRACED FARMS LLC', byName.get('applicantName').fieldValue);
        System.assertEquals(100.0, byName.get('applicantName').confidenceScore);

        // bankFinanceReferences should be exploded (no parent field)
        System.assert(!byName.containsKey('bankFinanceReferences'),
            'Parent bankFinanceReferences should NOT exist as a single field');

        System.assert(byName.containsKey('bankFinanceReferences_1_institutionName'),
            'Should have bankFinanceReferences_1_institutionName');
        System.assertEquals('Merchant and Farmer',
            byName.get('bankFinanceReferences_1_institutionName').fieldValue);
        System.assertEquals(95.0,
            byName.get('bankFinanceReferences_1_institutionName').confidenceScore);

        System.assert(byName.containsKey('bankFinanceReferences_1_accountNumber'),
            'Should have bankFinanceReferences_1_accountNumber');
        System.assertEquals('7324553',
            byName.get('bankFinanceReferences_1_accountNumber').fieldValue);
        System.assertEquals(90.0,
            byName.get('bankFinanceReferences_1_accountNumber').confidenceScore);

        System.assert(byName.containsKey('bankFinanceReferences_1_checkingBalance'),
            'Should have bankFinanceReferences_1_checkingBalance');
        System.assertEquals(85.0,
            byName.get('bankFinanceReferences_1_checkingBalance').confidenceScore);

        // tradeReferences should be exploded — 2 items
        System.assert(!byName.containsKey('tradeReferences'),
            'Parent tradeReferences should NOT exist as a single field');

        System.assert(byName.containsKey('tradeReferences_1_accountNumber'),
            'Should have tradeReferences_1_accountNumber');
        System.assertEquals('2255',
            byName.get('tradeReferences_1_accountNumber').fieldValue);
        System.assertEquals(80.0,
            byName.get('tradeReferences_1_accountNumber').confidenceScore);

        System.assert(byName.containsKey('tradeReferences_2_accountNumber'),
            'Should have tradeReferences_2_accountNumber');
        System.assertEquals('121450',
            byName.get('tradeReferences_2_accountNumber').fieldValue);
        System.assertEquals(92.0,
            byName.get('tradeReferences_2_accountNumber').confidenceScore);

        System.assert(byName.containsKey('tradeReferences_2_address'),
            'Should have tradeReferences_2_address');
        System.assertEquals('Sulphur, LA',
            byName.get('tradeReferences_2_address').fieldValue);
        System.assertEquals(88.0,
            byName.get('tradeReferences_2_address').confidenceScore);
    }

    // ── Test: schema with broken JSON after HTML unescape → returns null ─

    @IsTest
    static void testGenerateSchema_ReturnsNullOnInvalidJsonAfterUnescape() {
        // Simulate a schema where &quot; inside a string value (description)
        // causes broken JSON after blanket HTML-entity replacement.
        // The schema value contains: "description":"The driver&quot;s license"
        // After unescape: "description":"The driver"s license" → invalid JSON
        String brokenSchemaResponse =
            '{"error":null,"schema":"{\\"type\\":\\"object\\",\\"properties\\":{\\"dlNumber\\":{\\"type\\":\\"string\\",\\"description\\":\\"The driver&quot;s license number&quot;\\"}}}"}';

        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new SingleResponseMock(200, brokenSchemaResponse));

        String schema = AppIntake_OCR_Helper.generateSchema(
            EncodingUtil.base64Encode(Blob.valueOf('test')),
            'application/pdf', 'mock_token',
            'https://mock.salesforce.com', 'VertexAIGemini25Flash'
        );
        Test.stopTest();

        System.assertEquals(null, schema,
            'Should return null when schema JSON is broken after HTML unescape');
    }

    // ── Test: sanitizeSchemaForExtraction strips arrays from schema ──────

    @IsTest
    static void testSanitizeSchema_StripsArrayConstructs() {
        // Build a schema that mimics what generate-schema returns for a driver's license:
        // - type as array ["string","null"]
        // - enum array on a property
        // - anyOf on a property
        // - nested descriptions should be preserved
        Map<String, Object> rawSchema = new Map<String, Object>{
            'type' => 'object',
            'title' => 'Driver License',
            'properties' => new Map<String, Object>{
                'license_number' => new Map<String, Object>{
                    'type' => new List<Object>{ 'string', 'null' },
                    'description' => 'The DL number'
                },
                'sex' => new Map<String, Object>{
                    'type' => 'string',
                    'enum' => new List<Object>{ 'M', 'F', 'X' }
                },
                'date_of_birth' => new Map<String, Object>{
                    'anyOf' => new List<Object>{
                        new Map<String, Object>{ 'type' => 'string', 'format' => 'date' },
                        new Map<String, Object>{ 'type' => 'null' }
                    }
                }
            }
        };

        Test.startTest();
        Map<String, Object> safe = AppIntake_OCR_Helper.sanitizeSchemaForExtraction(rawSchema);
        Test.stopTest();

        // Top-level type preserved
        System.assertEquals('object', safe.get('type'));
        System.assertEquals('Driver License', safe.get('title'));

        Map<String, Object> props = (Map<String, Object>) safe.get('properties');

        // license_number: array type resolved to "string", description kept
        Map<String, Object> licProp = (Map<String, Object>) props.get('license_number');
        System.assertEquals('string', licProp.get('type'), 'Array type should resolve to string');
        System.assertEquals('The DL number', licProp.get('description'));
        System.assert(!licProp.containsKey('enum'), 'enum should be stripped');

        // sex: enum stripped, type preserved
        Map<String, Object> sexProp = (Map<String, Object>) props.get('sex');
        System.assertEquals('string', sexProp.get('type'));
        System.assert(!sexProp.containsKey('enum'), 'enum should be stripped');

        // date_of_birth: anyOf stripped, defaults to "string"
        Map<String, Object> dobProp = (Map<String, Object>) props.get('date_of_birth');
        System.assertEquals('string', dobProp.get('type'), 'anyOf property should default to string');
        System.assert(!dobProp.containsKey('anyOf'), 'anyOf should be stripped');
    }

    // ── Test: callExtractDataWithIdp — success path ──────────────────────

    /**
     * Mock that handles oauth + extract-data via IDP config name.
     */
    private class IdpExtractMock implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest req) {
            HttpResponse resp = new HttpResponse();
            resp.setHeader('Content-Type', 'application/json');
            String endpoint = req.getEndpoint();
            if (endpoint.contains('/oauth2/token') || endpoint.contains('/services/oauth2')) {
                resp.setStatusCode(200);
                resp.setBody('{"access_token":"mock_token","instance_url":"https://mock.salesforce.com"}');
            } else if (endpoint.contains('/actions/extract-data')) {
                String rawBody = req.getBody();
                System.assert(rawBody.contains('"idpConfigurationIdOrName"'),
                    'IDP fallback request must include idpConfigurationIdOrName: ' + rawBody);
                System.assert(!rawBody.contains('"schemaConfig"'),
                    'IDP fallback request must NOT include schemaConfig: ' + rawBody);
                resp.setStatusCode(200);
                resp.setBody('{"data":[{"data":"{\\"Applicant_Name\\":{\\"value\\":\\"IDP Corp\\",\\"confidence_score\\":0.80}}"}]}');
            } else {
                resp.setStatusCode(404);
                resp.setBody('{}');
            }
            return resp;
        }
    }

    @IsTest
    static void testCallExtractDataWithIdp_Success() {
        Map<String, Object> fileObj = new Map<String, Object>{
            'data' => EncodingUtil.base64Encode(Blob.valueOf('test pdf')),
            'mimeType' => 'application/pdf'
        };

        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new IdpExtractMock());

        String result = AppIntake_OCR_Helper.callExtractDataWithIdp(
            fileObj, 'https://mock.salesforce.com', 'mock_token', 'Louisiana_Cat_Paper_app'
        );
        Test.stopTest();

        System.assertNotEquals(null, result, 'Should return a response body');
        System.assert(result.contains('IDP Corp'), 'Should return extracted data');
    }

    // ── Test: fallback path — schema failure + fallback enabled ──────────

    /**
     * Mock that fails generate-schema but succeeds on IDP extract-data.
     */
    private class SchemaFailIdpSuccessMock implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest req) {
            HttpResponse resp = new HttpResponse();
            resp.setHeader('Content-Type', 'application/json');
            String endpoint = req.getEndpoint();
            if (endpoint.contains('/oauth2/token') || endpoint.contains('/services/oauth2')) {
                resp.setStatusCode(200);
                resp.setBody('{"access_token":"mock_token","instance_url":"https://mock.salesforce.com"}');
            } else if (endpoint.contains('/actions/generate-schema')) {
                resp.setStatusCode(500);
                resp.setBody('{"error":"Model unavailable"}');
            } else if (endpoint.contains('/actions/extract-data')) {
                String rawBody = req.getBody();
                System.assert(rawBody.contains('"idpConfigurationIdOrName"'),
                    'Fallback extract-data must use IDP config: ' + rawBody);
                resp.setStatusCode(200);
                resp.setBody('{"data":[{"data":"{\\"Applicant_Name\\":{\\"value\\":\\"Fallback Farm LLC\\",\\"confidence_score\\":0.75}}"}]}');
            } else {
                resp.setStatusCode(404);
                resp.setBody('{}');
            }
            return resp;
        }
    }

    @IsTest
    static void testPipeline_SchemaFailure_FallbackEnabled_UsesIdp() {
        Case testCase = getTestCase();

        Intake_Application__c app = new Intake_Application__c(
            Case__c = testCase.Id,
            Status__c = 'OCR Processing',
            Submission_Count__c = 1
        );
        insert app;

        Id cvId = getContentVersionId();

        // Enable fallback via test override (CMT cannot be mocked in Apex tests)
        AppIntake_OCR_Helper.testOverrideFallbackEnabled = true;
        AppIntake_OCR_Helper.testOverrideFallbackIdpName = 'Louisiana_Cat_Paper_app';

        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new SchemaFailIdpSuccessMock());

        AppIntake_OCR_Helper.DocumentAIQueueable job =
            new AppIntake_OCR_Helper.DocumentAIQueueable(app.Id, cvId);
        job.execute(null);
        Test.stopTest();

        // Reset overrides
        AppIntake_OCR_Helper.testOverrideFallbackEnabled = null;
        AppIntake_OCR_Helper.testOverrideFallbackIdpName = null;

        Intake_Application__c updatedApp = [
            SELECT Status__c, OCR_Raw_Response__c, OCR_Generated_Schema__c, Rejection_Reason__c
            FROM Intake_Application__c
            WHERE Id = :app.Id
        ];

        System.assertNotEquals('OCR Error', updatedApp.Status__c,
            'Should not error when fallback is enabled and IDP succeeds. Rejection: ' + updatedApp.Rejection_Reason__c);
        System.assertNotEquals(null, updatedApp.OCR_Raw_Response__c,
            'Should store IDP extraction response');
        System.assertEquals(null, updatedApp.OCR_Generated_Schema__c,
            'Generated schema should be null when schema generation failed and IDP fallback was used');

        List<Intake_Application_Field__c> fields = [
            SELECT Field_Name__c, Field_Value__c
            FROM Intake_Application_Field__c
            WHERE Intake_Application__c = :app.Id
        ];
        System.assertEquals(1, fields.size(), 'Should create field from IDP fallback extraction');
        System.assertEquals('Applicant_Name', fields[0].Field_Name__c);
        System.assertEquals('Fallback Farm LLC', fields[0].Field_Value__c);
    }

    // ── Test: blank mlModelId + fallback enabled → IDP path ─────────────

    @IsTest
    static void testPipeline_BlankMlModel_FallbackEnabled_UsesIdp() {
        Case testCase = getTestCase();

        Intake_Application__c app = new Intake_Application__c(
            Case__c = testCase.Id,
            Status__c = 'OCR Processing',
            Submission_Count__c = 1
        );
        insert app;

        Id cvId = getContentVersionId();

        // Force mlModelId blank so we hit that branch, enable fallback
        AppIntake_OCR_Helper.testOverrideMlModelId = '';
        AppIntake_OCR_Helper.testOverrideFallbackEnabled = true;
        AppIntake_OCR_Helper.testOverrideFallbackIdpName = 'Louisiana_Cat_Paper_app';

        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new IdpExtractMock());

        AppIntake_OCR_Helper.DocumentAIQueueable job =
            new AppIntake_OCR_Helper.DocumentAIQueueable(app.Id, cvId);
        job.execute(null);
        Test.stopTest();

        AppIntake_OCR_Helper.testOverrideMlModelId = null;
        AppIntake_OCR_Helper.testOverrideFallbackEnabled = null;
        AppIntake_OCR_Helper.testOverrideFallbackIdpName = null;

        Intake_Application__c updatedApp = [
            SELECT Status__c, OCR_Generated_Schema__c, Rejection_Reason__c
            FROM Intake_Application__c
            WHERE Id = :app.Id
        ];

        System.assertNotEquals('OCR Error', updatedApp.Status__c,
            'Should not error when mlModelId blank but fallback enabled. Rejection: ' + updatedApp.Rejection_Reason__c);
        System.assertEquals(null, updatedApp.OCR_Generated_Schema__c,
            'No schema should be stored when mlModelId was blank');
    }

    // ── Test: IDP extract-data returns non-200 → OCR Error ───────────────

    private class IdpExtractFailureMock implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest req) {
            HttpResponse resp = new HttpResponse();
            resp.setHeader('Content-Type', 'application/json');
            String endpoint = req.getEndpoint();
            if (endpoint.contains('/oauth2/token') || endpoint.contains('/services/oauth2')) {
                resp.setStatusCode(200);
                resp.setBody('{"access_token":"mock_token","instance_url":"https://mock.salesforce.com"}');
            } else if (endpoint.contains('/actions/generate-schema')) {
                resp.setStatusCode(500);
                resp.setBody('{"error":"Model unavailable"}');
            } else if (endpoint.contains('/actions/extract-data')) {
                resp.setStatusCode(500);
                resp.setBody('{"error":"IDP config not found"}');
            } else {
                resp.setStatusCode(404);
                resp.setBody('{}');
            }
            return resp;
        }
    }

    @IsTest
    static void testPipeline_FallbackEnabled_IdpFails_SetsOCRError() {
        Case testCase = getTestCase();

        Intake_Application__c app = new Intake_Application__c(
            Case__c = testCase.Id,
            Status__c = 'OCR Processing',
            Submission_Count__c = 1
        );
        insert app;

        Id cvId = getContentVersionId();

        AppIntake_OCR_Helper.testOverrideFallbackEnabled = true;
        AppIntake_OCR_Helper.testOverrideFallbackIdpName = 'Louisiana_Cat_Paper_app';

        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new IdpExtractFailureMock());

        AppIntake_OCR_Helper.DocumentAIQueueable job =
            new AppIntake_OCR_Helper.DocumentAIQueueable(app.Id, cvId);
        job.execute(null);
        Test.stopTest();

        AppIntake_OCR_Helper.testOverrideFallbackEnabled = null;
        AppIntake_OCR_Helper.testOverrideFallbackIdpName = null;

        Intake_Application__c updatedApp = [
            SELECT Status__c, Rejection_Reason__c
            FROM Intake_Application__c
            WHERE Id = :app.Id
        ];

        System.assertEquals('OCR Error', updatedApp.Status__c,
            'Should set OCR Error when IDP fallback also fails');
        System.assert(updatedApp.Rejection_Reason__c.contains('IDP fallback') ||
                       updatedApp.Rejection_Reason__c.contains('500'),
            'Rejection reason should mention IDP failure: ' + updatedApp.Rejection_Reason__c);
    }

    // ── Test: empty extraction result → OCR Error ────────────────────────

    // Mock: schema succeeds, extract-data fails → should fall back to IDP
    private class ExtractFailIdpSuccessMock implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest req) {
            HttpResponse resp = new HttpResponse();
            resp.setHeader('Content-Type', 'application/json');
            String endpoint = req.getEndpoint();
            if (endpoint.contains('/oauth2/token') || endpoint.contains('/services/oauth2')) {
                resp.setStatusCode(200);
                resp.setBody('{"access_token":"mock_token","instance_url":"https://mock.salesforce.com"}');
            } else if (endpoint.contains('/actions/generate-schema')) {
                resp.setStatusCode(200);
                resp.setBody('{"error":null,"schema":"{\\"type\\":\\"object\\",\\"properties\\":{\\"Applicant_Name\\":{\\"type\\":\\"string\\"}}}"}');
            } else if (endpoint.contains('/actions/extract-data')) {
                String rawBody = req.getBody();
                if (rawBody.contains('"schemaConfig"')) {
                    // Schema-based extract fails
                    resp.setStatusCode(500);
                    resp.setBody('{"errorCode":"FIELD_EXTRACTION_FAILED","message":"Schema extraction error"}');
                } else {
                    // IDP-based extract succeeds
                    System.assert(rawBody.contains('"idpConfigurationIdOrName"'),
                        'Fallback extract-data must use IDP config: ' + rawBody);
                    resp.setStatusCode(200);
                    resp.setBody('{"data":[{"data":"{\\"Applicant_Name\\":{\\"value\\":\\"IDP Fallback Farm\\",\\"confidence_score\\":0.82}}"}]}');
                }
            } else {
                resp.setStatusCode(404);
                resp.setBody('{}');
            }
            return resp;
        }
    }

    @IsTest
    static void testPipeline_ExtractFails_FallbackEnabled_UsesIdp() {
        Case testCase = getTestCase();

        Intake_Application__c app = new Intake_Application__c(
            Case__c = testCase.Id,
            Status__c = 'OCR Processing',
            Submission_Count__c = 1
        );
        insert app;

        Id cvId = getContentVersionId();

        AppIntake_OCR_Helper.testOverrideFallbackEnabled = true;
        AppIntake_OCR_Helper.testOverrideFallbackIdpName = 'Louisiana_Cat_Paper_app';

        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new ExtractFailIdpSuccessMock());

        AppIntake_OCR_Helper.DocumentAIQueueable job =
            new AppIntake_OCR_Helper.DocumentAIQueueable(app.Id, cvId);
        job.execute(null);
        Test.stopTest();

        AppIntake_OCR_Helper.testOverrideFallbackEnabled = null;
        AppIntake_OCR_Helper.testOverrideFallbackIdpName = null;

        Intake_Application__c updatedApp = [
            SELECT Status__c
            FROM Intake_Application__c
            WHERE Id = :app.Id
        ];

        System.assertNotEquals('OCR Error', updatedApp.Status__c,
            'Should succeed via IDP fallback when schema-based extract fails');

        List<Intake_Application_Field__c> fields = [
            SELECT Field_Name__c, Field_Value__c
            FROM Intake_Application_Field__c
            WHERE Intake_Application__c = :app.Id
        ];
        System.assert(!fields.isEmpty(), 'IDP fallback should produce extracted fields');
    }

    // ── Test: empty extraction result → OCR Error ────────────────────────

    private class EmptyExtractionMock implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest req) {
            HttpResponse resp = new HttpResponse();
            resp.setHeader('Content-Type', 'application/json');
            String endpoint = req.getEndpoint();
            if (endpoint.contains('/oauth2/token') || endpoint.contains('/services/oauth2')) {
                resp.setStatusCode(200);
                resp.setBody('{"access_token":"mock_token","instance_url":"https://mock.salesforce.com"}');
            } else if (endpoint.contains('/actions/generate-schema')) {
                resp.setStatusCode(200);
                resp.setBody('{"error":null,"schema":"{\\"type\\":\\"object\\",\\"properties\\":{}}"}');
            } else if (endpoint.contains('/actions/extract-data')) {
                // Return valid 200 but with no fields extracted
                resp.setStatusCode(200);
                resp.setBody('{"data":[{"data":"{}"}]}');
            } else {
                resp.setStatusCode(404);
                resp.setBody('{}');
            }
            return resp;
        }
    }

    @IsTest
    static void testPipeline_EmptyExtraction_SetsOCRError() {
        Case testCase = getTestCase();

        Intake_Application__c app = new Intake_Application__c(
            Case__c = testCase.Id,
            Status__c = 'OCR Processing',
            Submission_Count__c = 1
        );
        insert app;

        Id cvId = getContentVersionId();

        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new EmptyExtractionMock());

        AppIntake_OCR_Helper.DocumentAIQueueable job =
            new AppIntake_OCR_Helper.DocumentAIQueueable(app.Id, cvId);
        job.execute(null);
        Test.stopTest();

        Intake_Application__c updatedApp = [
            SELECT Status__c, Rejection_Reason__c
            FROM Intake_Application__c
            WHERE Id = :app.Id
        ];

        System.assertEquals('OCR Error', updatedApp.Status__c,
            'Should set OCR Error when extraction returns no fields');
        System.assert(updatedApp.Rejection_Reason__c.contains('no extracted fields'),
            'Rejection reason should mention empty extraction: ' + updatedApp.Rejection_Reason__c);
    }

    // ── Multi-file tests ────────────────────────────────────────────────

    /**
     * Mock that returns different schemas and extracted fields based on
     * which file is being processed (identified by call sequence).
     * File 1 (credit app): Applicant_Name, Business_Phone
     * File 2 (driver license): license_number, date_of_birth
     */
    private class MultiFileMock implements HttpCalloutMock {
        private Integer schemaCallCount = 0;
        private Integer extractCallCount = 0;

        public HttpResponse respond(HttpRequest req) {
            HttpResponse resp = new HttpResponse();
            resp.setHeader('Content-Type', 'application/json');
            String endpoint = req.getEndpoint();

            if (endpoint.contains('/oauth2/token') || endpoint.contains('/services/oauth2')) {
                resp.setStatusCode(200);
                resp.setBody('{"access_token":"mock_token","instance_url":"https://mock.salesforce.com"}');
            } else if (endpoint.contains('/actions/generate-schema')) {
                schemaCallCount++;
                resp.setStatusCode(200);
                if (schemaCallCount == 1) {
                    resp.setBody('{"error":null,"schema":"{\\"type\\":\\"object\\",\\"properties\\":{\\"Applicant_Name\\":{\\"type\\":\\"string\\"},\\"Business_Phone\\":{\\"type\\":\\"string\\"}}}"}');
                } else {
                    resp.setBody('{"error":null,"schema":"{\\"type\\":\\"object\\",\\"properties\\":{\\"license_number\\":{\\"type\\":\\"string\\"},\\"date_of_birth\\":{\\"type\\":\\"string\\"}}}"}');
                }
            } else if (endpoint.contains('/actions/extract-data')) {
                extractCallCount++;
                resp.setStatusCode(200);
                if (extractCallCount == 1) {
                    resp.setBody('{"data":[{"data":"{\\"Applicant_Name\\":{\\"value\\":\\"GRACED FARMS LLC\\",\\"confidence_score\\":0.92,\\"type\\":\\"string\\"},\\"Business_Phone\\":{\\"value\\":\\"337-794-0667\\",\\"confidence_score\\":0.88,\\"type\\":\\"string\\"}}"}]}');
                } else {
                    resp.setBody('{"data":[{"data":"{\\"license_number\\":{\\"value\\":\\"D1234567\\",\\"confidence_score\\":0.97,\\"type\\":\\"string\\"},\\"date_of_birth\\":{\\"value\\":\\"1985-03-15\\",\\"confidence_score\\":0.95,\\"type\\":\\"string\\"}}"}]}');
                }
            } else {
                resp.setStatusCode(404);
                resp.setBody('{}');
            }
            return resp;
        }
    }

    @IsTest
    static void testMultiFile_ProcessesBothFiles() {
        Case testCase = getTestCase();

        // Attach a second file (first was created in @TestSetup)
        ContentVersion cv2 = new ContentVersion(
            Title = 'Test_DL_Image',
            PathOnClient = 'Test_DL_Image.jpg',
            VersionData = Blob.valueOf('fake driver license image'),
            IsMajorVersion = true
        );
        insert cv2;
        Id cd2Id = [SELECT ContentDocumentId FROM ContentVersion WHERE Id = :cv2.Id].ContentDocumentId;
        insert new ContentDocumentLink(
            LinkedEntityId = testCase.Id,
            ContentDocumentId = cd2Id,
            ShareType = 'V'
        );

        Intake_Application__c app = new Intake_Application__c(
            Case__c = testCase.Id,
            Status__c = 'OCR Processing',
            Submission_Count__c = 1
        );
        insert app;

        // Get both ContentVersion IDs
        List<ContentDocumentLink> cdls = [
            SELECT ContentDocument.LatestPublishedVersionId
            FROM ContentDocumentLink
            WHERE LinkedEntityId = :testCase.Id
            ORDER BY ContentDocument.CreatedDate DESC
        ];
        List<Id> cvIds = new List<Id>();
        for (ContentDocumentLink cdl : cdls) {
            cvIds.add(cdl.ContentDocument.LatestPublishedVersionId);
        }
        System.assertEquals(2, cvIds.size(), 'Should have 2 attached files');

        AppIntake_OCR_Helper.testOverrideMlModelId = 'VertexAIGemini25Flash';
        AppIntake_OCR_Helper.testOverrideFallbackEnabled = false;
        AppIntake_OCR_Helper.testSuppressChaining = true;

        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MultiFileMock());

        // Execute file 1 (not last — suppress chaining so we control the flow)
        AppIntake_OCR_Helper.DocumentAIQueueable job1 =
            new AppIntake_OCR_Helper.DocumentAIQueueable(app.Id, cvIds, 0);
        job1.execute(null);

        // Verify intermediate state: fields created but app not finalized
        Intake_Application__c midApp = [
            SELECT Status__c FROM Intake_Application__c WHERE Id = :app.Id
        ];
        System.assertEquals('OCR Processing', midApp.Status__c,
            'App should still be OCR Processing after first file');

        // Execute file 2 (last — triggers finalization)
        AppIntake_OCR_Helper.DocumentAIQueueable job2 =
            new AppIntake_OCR_Helper.DocumentAIQueueable(app.Id, cvIds, 1);
        job2.execute(null);

        Test.stopTest();

        AppIntake_OCR_Helper.testOverrideMlModelId = null;
        AppIntake_OCR_Helper.testOverrideFallbackEnabled = null;
        AppIntake_OCR_Helper.testSuppressChaining = false;

        // Verify: should have fields from BOTH files
        List<Intake_Application_Field__c> fields = [
            SELECT Field_Name__c, Field_Value__c, Confidence_Score__c, Source_Document_Number__c
            FROM Intake_Application_Field__c
            WHERE Intake_Application__c = :app.Id
            ORDER BY Field_Name__c
        ];
        System.assertEquals(4, fields.size(), 'Should create 4 field records (2 per file)');

        // Verify specific fields from both files are present
        Map<String, Intake_Application_Field__c> byName = new Map<String, Intake_Application_Field__c>();
        for (Intake_Application_Field__c f : fields) {
            byName.put(f.Field_Name__c, f);
        }
        System.assert(byName.containsKey('Applicant_Name'), 'Should have Applicant_Name from file 1');
        System.assert(byName.containsKey('Business_Phone'), 'Should have Business_Phone from file 1');
        System.assert(byName.containsKey('license_number'), 'Should have license_number from file 2');
        System.assert(byName.containsKey('date_of_birth'), 'Should have date_of_birth from file 2');

        System.assertEquals('GRACED FARMS LLC', byName.get('Applicant_Name').Field_Value__c);
        System.assertEquals('D1234567', byName.get('license_number').Field_Value__c);

        // Verify Source_Document_Number__c identifies the source attachment
        System.assertEquals(1, byName.get('Applicant_Name').Source_Document_Number__c,
            'File 1 fields should have Source_Document_Number = 1');
        System.assertEquals(1, byName.get('Business_Phone').Source_Document_Number__c,
            'File 1 fields should have Source_Document_Number = 1');
        System.assertEquals(2, byName.get('license_number').Source_Document_Number__c,
            'File 2 fields should have Source_Document_Number = 2');
        System.assertEquals(2, byName.get('date_of_birth').Source_Document_Number__c,
            'File 2 fields should have Source_Document_Number = 2');

        // App should be finalized
        Intake_Application__c updatedApp = [
            SELECT Status__c, OCR_Confidence_Score__c, OCR_Raw_Response__c,
                   OCR_Generated_Schema__c, Rejection_Reason__c
            FROM Intake_Application__c
            WHERE Id = :app.Id
        ];

        System.assertNotEquals('OCR Error', updatedApp.Status__c,
            'Should not be in error state. Rejection: ' + updatedApp.Rejection_Reason__c);
        System.assertNotEquals('OCR Processing', updatedApp.Status__c,
            'Status should advance past OCR Processing');
        System.assertNotEquals(null, updatedApp.OCR_Raw_Response__c,
            'Raw response should be stored');
        System.assertNotEquals(null, updatedApp.OCR_Generated_Schema__c,
            'Generated schema should be stored');

        // Aggregate confidence: avg of 92, 88, 97, 95 = 93.0
        System.assertEquals(93.0, updatedApp.OCR_Confidence_Score__c,
            'Confidence should be average across all files');
    }

    @IsTest
    static void testMultiFile_FirstFileFails_SecondSucceeds() {
        Case testCase = getTestCase();

        // Attach a second file
        ContentVersion cv2 = new ContentVersion(
            Title = 'Test_DL_Image',
            PathOnClient = 'Test_DL_Image.jpg',
            VersionData = Blob.valueOf('fake driver license image'),
            IsMajorVersion = true
        );
        insert cv2;
        Id cd2Id = [SELECT ContentDocumentId FROM ContentVersion WHERE Id = :cv2.Id].ContentDocumentId;
        insert new ContentDocumentLink(
            LinkedEntityId = testCase.Id,
            ContentDocumentId = cd2Id,
            ShareType = 'V'
        );

        Intake_Application__c app = new Intake_Application__c(
            Case__c = testCase.Id,
            Status__c = 'OCR Processing',
            Submission_Count__c = 1
        );
        insert app;

        List<ContentDocumentLink> cdls = [
            SELECT ContentDocument.LatestPublishedVersionId
            FROM ContentDocumentLink
            WHERE LinkedEntityId = :testCase.Id
            ORDER BY ContentDocument.CreatedDate DESC
        ];
        List<Id> cvIds = new List<Id>();
        for (ContentDocumentLink cdl : cdls) {
            cvIds.add(cdl.ContentDocument.LatestPublishedVersionId);
        }

        AppIntake_OCR_Helper.testOverrideMlModelId = 'VertexAIGemini25Flash';
        AppIntake_OCR_Helper.testOverrideFallbackEnabled = false;
        AppIntake_OCR_Helper.testSuppressChaining = true;

        Test.startTest();

        // File 1: OAuth failure (will throw exception, caught by Queueable)
        Test.setMock(HttpCalloutMock.class, new OAuthFailureMock());
        AppIntake_OCR_Helper.DocumentAIQueueable job1 =
            new AppIntake_OCR_Helper.DocumentAIQueueable(app.Id, cvIds, 0);
        job1.execute(null);

        // App should still be in OCR Processing (intermediate failure, not last file)
        Intake_Application__c midApp = [
            SELECT Status__c FROM Intake_Application__c WHERE Id = :app.Id
        ];
        System.assertEquals('OCR Processing', midApp.Status__c,
            'Should still be OCR Processing after intermediate file failure');

        // File 2: Succeeds
        Test.setMock(HttpCalloutMock.class, new FullPipelineMock());
        AppIntake_OCR_Helper.DocumentAIQueueable job2 =
            new AppIntake_OCR_Helper.DocumentAIQueueable(app.Id, cvIds, 1);
        job2.execute(null);

        Test.stopTest();

        AppIntake_OCR_Helper.testOverrideMlModelId = null;
        AppIntake_OCR_Helper.testOverrideFallbackEnabled = null;
        AppIntake_OCR_Helper.testSuppressChaining = false;

        // Should have 2 fields from the successful second file only
        List<Intake_Application_Field__c> fields = [
            SELECT Field_Name__c, Source_Document_Number__c
            FROM Intake_Application_Field__c
            WHERE Intake_Application__c = :app.Id
        ];
        System.assertEquals(2, fields.size(),
            'Should create 2 field records from the successful file');
        // Fields from the second file should have Source_Document_Number = 2
        for (Intake_Application_Field__c f : fields) {
            System.assertEquals(2, f.Source_Document_Number__c,
                'Second file fields should have Source_Document_Number = 2');
        }

        Intake_Application__c updatedApp = [
            SELECT Status__c, Rejection_Reason__c
            FROM Intake_Application__c
            WHERE Id = :app.Id
        ];
        System.assertNotEquals('OCR Error', updatedApp.Status__c,
            'Should not error when at least one file succeeded. Rejection: ' + updatedApp.Rejection_Reason__c);
    }

    @IsTest
    static void testSingleFile_BackwardCompatible() {
        // Verify the old 2-arg constructor still works identically
        Case testCase = getTestCase();

        Intake_Application__c app = new Intake_Application__c(
            Case__c = testCase.Id,
            Status__c = 'OCR Processing',
            Submission_Count__c = 1
        );
        insert app;

        Id cvId = getContentVersionId();

        AppIntake_OCR_Helper.testOverrideMlModelId = 'VertexAIGemini25Flash';
        AppIntake_OCR_Helper.testOverrideFallbackEnabled = false;

        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new FullPipelineMock());

        // Use old 2-arg constructor
        AppIntake_OCR_Helper.DocumentAIQueueable job =
            new AppIntake_OCR_Helper.DocumentAIQueueable(app.Id, cvId);
        job.execute(null);
        Test.stopTest();

        AppIntake_OCR_Helper.testOverrideMlModelId = null;
        AppIntake_OCR_Helper.testOverrideFallbackEnabled = null;

        Intake_Application__c updatedApp = [
            SELECT Status__c, OCR_Confidence_Score__c, OCR_Raw_Response__c,
                   OCR_Generated_Schema__c
            FROM Intake_Application__c
            WHERE Id = :app.Id
        ];

        System.assertNotEquals('OCR Error', updatedApp.Status__c);
        System.assertNotEquals('OCR Processing', updatedApp.Status__c);
        System.assertEquals(90.0, updatedApp.OCR_Confidence_Score__c,
            'Confidence should be average of extracted fields');
        System.assertNotEquals(null, updatedApp.OCR_Raw_Response__c);
        System.assertNotEquals(null, updatedApp.OCR_Generated_Schema__c);

        List<Intake_Application_Field__c> fields = [
            SELECT Field_Name__c, Source_Document_Number__c FROM Intake_Application_Field__c
            WHERE Intake_Application__c = :app.Id
        ];
        System.assertEquals(2, fields.size(), 'Should create 2 field records');
        // Single-file via old constructor should default to Document 1
        for (Intake_Application_Field__c f : fields) {
            System.assertEquals(1, f.Source_Document_Number__c,
                'Single-file fields should have Source_Document_Number = 1');
        }
    }
}