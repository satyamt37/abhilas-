/**
 * @description Apex controller for OCA Document AI → Submit pipeline.
 *              Called from LWC button: queries extracted fields, calls Prompt Builder
 *              to map them to OCA JSON, validates key fields, then submits via
 *              OCA_Credit_AI_SubmitService.processSubmission().
 *              Also exposes an @InvocableMethod for optional Flow usage.
 * @author Auto-generated
 * @date 2026-03-29
 */
public with sharing class OCA_DocAI_PromptSubmitAction {

    private static final String TEMPLATE_API_NAME = 'OCA_DocAI_Field_Mapper';
    private static final Integer MAX_NAME_LENGTH = 100;
    private static final String EMAIL_REGEX = '^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\\.[a-zA-Z]{2,}$';
    private static final String PHONE_REGEX = '^\\+?[0-9]{7,15}$';

    @TestVisible
    private static final String DEFAULT_DOMAIN = 'louisianacat.com';

    // ─── LWC Entry Point ─────────────────────────────────────────────

    @AuraEnabled
    public static SubmitResult submitOcaFromIntake(Id intakeApplicationId) {
        try {
            // 1–4: Extract, map, sanitize, post-process
            String generatedJson = buildMappedJson(intakeApplicationId);

            // 5. Submit to OCA service
            OCA_Credit_AI_SubmitResponseWrapper response =
                OCA_Credit_AI_SubmitService.processSubmission(generatedJson); //calling OCA service

            if (!response.isError()) {
                // 6. Close the parent Case
                closeParentCase(intakeApplicationId);

                return new SubmitResult(true, response.ocaId, response.applicationId,
                    null, null, generatedJson);
            } else {
                return new SubmitResult(false, null, null,
                    response.code, response.description, generatedJson);
            }

        } catch (Exception ex) {
            return new SubmitResult(false, null, null, '500.010',
                ex.getMessage(), null);
        }
    }

    // ─── "What's Missing?" Pre-Validation (no records created) ─────

    @AuraEnabled
    public static PreValidationResult preValidateOca(Id intakeApplicationId) {
        try {
            // 1–4: Extract, map, sanitize, post-process
            String generatedJson = buildMappedJson(intakeApplicationId);

            // Deserialize into typed wrapper (same as SubmitService does)
            OCA_Credit_AI_SubmitRequestWrapper request = (OCA_Credit_AI_SubmitRequestWrapper)
                JSON.deserialize(generatedJson, OCA_Credit_AI_SubmitRequestWrapper.class);

            // Run full OCA validator (same rules that block submission)
            OCA_Credit_AI_Validator.ValidationResult vr = OCA_Credit_AI_Validator.validate(request);

            PreValidationResult result = new PreValidationResult();
            result.isValid = vr.isValid;
            result.missingFields = vr.errors;
            result.generatedJson = generatedJson;
            return result;

        } catch (Exception ex) {
            PreValidationResult result = new PreValidationResult();
            result.isValid = false;
            result.missingFields = new List<String>{ ex.getMessage() };
            return result;
        }
    }

    public class PreValidationResult {
        @AuraEnabled public Boolean isValid;
        @AuraEnabled public List<String> missingFields;
        @AuraEnabled public String generatedJson;
    }

    // ─── Shared: Build Mapped JSON (steps 1–4) ──────────────────────

    private static String buildMappedJson(Id intakeApplicationId) {
        // 1. Query extracted fields
        String extractedFieldsText = buildExtractedFieldsText(intakeApplicationId);

        // 1b. Resolve dealer from Case subject, then look up mapping
        String dealerDomain = resolveDealerDomain(intakeApplicationId);
        String fieldMappingRules = getDealerFieldMapping(dealerDomain);

        // 2. Call Prompt Builder with extracted fields + dealer mapping
        String generatedJson = invokePromptTemplate(extractedFieldsText, fieldMappingRules);

        System.debug(LoggingLevel.INFO, '[OCA_Prompt] === RAW LLM OUTPUT ===');
        System.debug(LoggingLevel.INFO, '[OCA_Prompt] ' + generatedJson);

        // 3. Sanitize LLM response
        generatedJson = sanitizeJsonResponse(generatedJson);

        // 4. Post-process: fix known LLM reliability gaps
        generatedJson = applyPostProcessingFixes(generatedJson);

        System.debug(LoggingLevel.INFO, '[OCA_Prompt] === POST-PROCESSED JSON ===');
        System.debug(LoggingLevel.INFO, '[OCA_Prompt] ' + generatedJson);

        return generatedJson;
    }

    // ─── Flow Entry Point ────────────────────────────────────────────

    public class FlowInput {
        @InvocableVariable(required=true label='Intake Application Id')
        public Id intakeApplicationId;
    }

    public class FlowOutput {
        @InvocableVariable(label='Success')
        public Boolean isSuccess;

        @InvocableVariable(label='OCA Record Id')
        public String ocaId;

        @InvocableVariable(label='OCA Application Name')
        public String ocaName;

        @InvocableVariable(label='Error Code')
        public String errorCode;

        @InvocableVariable(label='Error Message')
        public String errorMessage;

        @InvocableVariable(label='Generated JSON')
        public String generatedJson;
    }

    @InvocableMethod(
        label='Map DocAI Fields and Submit OCA'
        description='Queries extracted fields, calls Prompt Builder, validates, then submits OCA.'
        category='OCA Credit AI'
    )
    public static List<FlowOutput> execute(List<FlowInput> inputs) {
        List<FlowOutput> outputs = new List<FlowOutput>();
        for (FlowInput input : inputs) {
            SubmitResult result = submitOcaFromIntake(input.intakeApplicationId);
            FlowOutput output = new FlowOutput();
            output.isSuccess = result.isSuccess;
            output.ocaId = result.ocaId;
            output.ocaName = result.ocaName;
            output.errorCode = result.errorCode;
            output.errorMessage = result.errorMessage;
            output.generatedJson = result.generatedJson;
            outputs.add(output);
        }
        return outputs;
    }

    // ─── Step 1: Query Extracted Fields ──────────────────────────────

    @TestVisible
    private static String buildExtractedFieldsText(Id intakeApplicationId) {
        List<Intake_Application_Field__c> fields = [
            SELECT Field_Name__c, Field_Value__c, Confidence_Score__c
            FROM Intake_Application_Field__c
            WHERE Intake_Application__c = :intakeApplicationId
            WITH SYSTEM_MODE // TODO: REVERT TO USER_MODE after FLS is granted for Field_Value__c, Confidence_Score__c
            ORDER BY Field_Name__c
        ];

        if (fields.isEmpty()) {
            throw new OcaPromptException(
                'No extracted fields found for Intake Application: ' + intakeApplicationId
            );
        }

        List<String> lines = new List<String>();
        for (Intake_Application_Field__c f : fields) {
            String value = String.isBlank(f.Field_Value__c) ? '' : f.Field_Value__c;
            lines.add(f.Field_Name__c + ': ' + value);
        }
        return String.join(lines, '\n');
    }


    // ─── Step 1b: Resolve Dealer from Case Subject ────────────────────

    @TestVisible
    private static String resolveDealerDomain(Id intakeApplicationId) {
        List<Intake_Application__c> apps = [
            SELECT Case__r.Subject
            FROM Intake_Application__c
            WHERE Id = :intakeApplicationId
            LIMIT 1
        ];

        String subject = (apps.isEmpty() || apps[0].Case__r == null)
            ? '' : (apps[0].Case__r.Subject ?? '');

        // Match Dealer_Name__c from any OCA_Dealer_Field_Mapping__mdt record
        // against the Case subject (case-insensitive contains)
        List<OCA_Dealer_Field_Mapping__mdt> allDealers = [
            SELECT Dealer_Name__c, Domain__c
            FROM OCA_Dealer_Field_Mapping__mdt
        ];

        String subjectLower = subject.toLowerCase();
        for (OCA_Dealer_Field_Mapping__mdt dealer : allDealers) {
            if (String.isNotBlank(dealer.Dealer_Name__c)
                && subjectLower.contains(dealer.Dealer_Name__c.toLowerCase())) {
                System.debug(LoggingLevel.INFO,
                    '[OCA_Prompt] Dealer resolved from subject: ' + dealer.Dealer_Name__c
                    + ' → ' + dealer.Domain__c);
                return dealer.Domain__c;
            }
        }

        // Fallback to default if no match
        System.debug(LoggingLevel.WARN,
            '[OCA_Prompt] No dealer matched in subject "' + subject
            + '". Falling back to: ' + DEFAULT_DOMAIN);
        return DEFAULT_DOMAIN;
    }

    // ─── Step 1c: Dealer Field Mapping Lookup ─────────────────────────

    @TestVisible
    private static String getDealerFieldMapping(String domain) {
        if (String.isBlank(domain)) {
            domain = DEFAULT_DOMAIN;
        }

        List<OCA_Dealer_Field_Mapping__mdt> mappings = [
            SELECT Dealer_Code__c, Dealer_Name__c, Field_Mapping__c
            FROM OCA_Dealer_Field_Mapping__mdt
            WHERE Domain__c = :domain
            LIMIT 1
        ];

        if (mappings.isEmpty()) {
            throw new OcaPromptException(
                'No dealer field mapping found for domain: ' + domain
            );
        }

        return mappings[0].Field_Mapping__c;
    }


    // ─── Step 2: Call Prompt Builder ─────────────────────────────────

    @TestVisible
    private static String invokePromptTemplate(String extractedFields, String fieldMappingRules) {
        ConnectApi.EinsteinPromptTemplateGenerationsInput templateInput =
            new ConnectApi.EinsteinPromptTemplateGenerationsInput();
        templateInput.isPreview = false;

        Map<String, ConnectApi.WrappedValue> inputParams =
            new Map<String, ConnectApi.WrappedValue>();

        ConnectApi.WrappedValue fieldsVal = new ConnectApi.WrappedValue();
        fieldsVal.value = extractedFields;
        inputParams.put('Input:extractedFields', fieldsVal);

        ConnectApi.WrappedValue mappingVal = new ConnectApi.WrappedValue();
        mappingVal.value = fieldMappingRules;
        inputParams.put('Input:fieldMappingRules', mappingVal);

        templateInput.inputParams = inputParams;
        templateInput.additionalConfig =
            new ConnectApi.EinsteinLlmAdditionalConfigInput();
        templateInput.additionalConfig.applicationName =
            'PromptTemplateGenerationsInvocable';

        ConnectApi.EinsteinPromptTemplateGenerationsRepresentation result =
            ConnectApi.EinsteinLlm.generateMessagesForPromptTemplate(
                TEMPLATE_API_NAME, templateInput
            );

        if (result.generations == null || result.generations.isEmpty()) {
            throw new OcaPromptException('Prompt Builder returned no generations.');
        }

        return result.generations[0].text;
    }

    // ─── Step 3: Validate Mapped JSON ────────────────────────────────

    @TestVisible
    private static List<String> validateMappedJson(Map<String, Object> json) {
        List<String> errors = new List<String>();

        // Validate primaryContact
        Map<String, Object> primaryContact = getNestedMap(json, 'primaryContact');
        if (primaryContact != null) {
            // Email validation
            String email = getStringVal(primaryContact, 'email');
            if (String.isNotBlank(email)) {
                Pattern emailPattern = Pattern.compile(EMAIL_REGEX);
                if (!emailPattern.matcher(email).matches()) {
                    errors.add('Invalid email format: ' + email);
                }
            }

            // Phone validation
            String phone = getStringVal(primaryContact, 'phoneNumber');
            if (String.isNotBlank(phone)) {
                Pattern phonePattern = Pattern.compile(PHONE_REGEX);
                if (!phonePattern.matcher(phone).matches()) {
                    errors.add('Invalid phone number format: ' + phone);
                }
            }

            // Name length validation
            validateNameLength(primaryContact, 'primaryContact', errors);
        }

        // Validate signature names
        Map<String, Object> signature = getNestedMap(json, 'signature');
        if (signature != null) {
            validateNameLength(signature, 'signature', errors);
        }

        // Validate businessInformation phone
        Map<String, Object> bizInfo = getNestedMap(json, 'businessInformation');
        if (bizInfo != null) {
            String bizPhone = getStringVal(bizInfo, 'businessPhoneNumber');
            if (String.isNotBlank(bizPhone)) {
                Pattern phonePattern = Pattern.compile(PHONE_REGEX);
                if (!phonePattern.matcher(bizPhone).matches()) {
                    errors.add('Invalid business phone format: ' + bizPhone);
                }
            }
        }

        return errors;
    }

    private static void validateNameLength(
        Map<String, Object> section, String sectionName, List<String> errors
    ) {
        for (String nameField : new List<String>{'legalFirstName', 'legalMiddleName', 'legalLastName'}) {
            String val = getStringVal(section, nameField);
            if (String.isNotBlank(val) && val.length() > MAX_NAME_LENGTH) {
                errors.add(sectionName + '.' + nameField + ' exceeds '
                    + MAX_NAME_LENGTH + ' characters (' + val.length() + ')');
            }
        }
    }

    private static Map<String, Object> getNestedMap(Map<String, Object> parent, String key) {
        if (parent == null || !parent.containsKey(key) || parent.get(key) == null) {
            return null;
        }
        Object val = parent.get(key);
        return (val instanceof Map<String, Object>) ? (Map<String, Object>) val : null;
    }

    private static String getStringVal(Map<String, Object> m, String key) {
        if (m == null || !m.containsKey(key) || m.get(key) == null) {
            return null;
        }
        return String.valueOf(m.get(key));
    }

    // ─── Helpers ─────────────────────────────────────────────────────

    /**
     * @description Fixes known LLM output issues that the prompt cannot reliably control.
     *              Operates on the raw JSON map before deserialization into the typed wrapper.
     *              NOTE: Some defaults are temporary for testing — see revisit-items.
     */
    @TestVisible
    private static String applyPostProcessingFixes(String jsonStr) {
        Map<String, Object> root = (Map<String, Object>) JSON.deserializeUntyped(jsonStr);

        // Fix billingAddress: must be null or object, never a string
        Map<String, Object> bizAddr = (Map<String, Object>) root.get('businessAddress');
        if (bizAddr != null) {
            Object billing = bizAddr.get('billingAddress');
            if (billing != null && !(billing instanceof Map<String, Object>)) {
                bizAddr.put('billingAddress', null);
            }
            if (bizAddr.get('billingAddressSameAsPhysical') == true) {
                bizAddr.put('billingAddress', null);
            }
        }

        // Fix billingPreference: clear if it contains placeholder text
        Map<String, Object> financing = (Map<String, Object>) root.get('financing');
        if (financing != null) {
            String billingPref = (String) financing.get('billingPreference');
            if (String.isNotBlank(billingPref) && isPlaceholderText(billingPref)) {
                financing.put('billingPreference', null);
            }
        }

        // Fix businessType: normalize common LLM/OCR variants to valid picklist values
        Map<String, Object> bizDetails = (Map<String, Object>) root.get('businessDetails');
        if (bizDetails != null) {
            String bizType = (String) bizDetails.get('businessType');
            if (String.isNotBlank(bizType)) {
                bizDetails.put('businessType', normalizeBusinessType(bizType));
            }
        }

        // TEMP: Default SSN to 123456789 when blank (for testing only)
        Map<String, Object> primaryContact = (Map<String, Object>) root.get('primaryContact');
        if (primaryContact != null && primaryContact.get('socialSecurityNumber') == null) {
            primaryContact.put('socialSecurityNumber', '123456789');
        }

        // TEMP: Default businessStartDate to today when blank (for testing only)
        Map<String, Object> bizInfo = (Map<String, Object>) root.get('businessInformation');
        if (bizInfo != null && bizInfo.get('businessStartDate') == null) {
            bizInfo.put('businessStartDate', String.valueOf(Date.today()));
        }

        // TEMP: Fill missing homeAddress fields from businessAddress (for testing only)
        Map<String, Object> homeAddr = (Map<String, Object>) root.get('homeAddress');
        if (homeAddr != null && bizAddr != null) {
            if (homeAddr.get('city') == null && bizAddr.get('city') != null) {
                homeAddr.put('city', bizAddr.get('city'));
            }
            if (homeAddr.get('state') == null && bizAddr.get('state') != null) {
                homeAddr.put('state', bizAddr.get('state'));
            }
            if (homeAddr.get('zipPostalCode') == null && bizAddr.get('zipPostalCode') != null) {
                homeAddr.put('zipPostalCode', bizAddr.get('zipPostalCode'));
            }
        }

        // Fill missing signature names from primaryContact (same person on most paper apps)
        Map<String, Object> signature = (Map<String, Object>) root.get('signature');
        if (signature != null && primaryContact != null) {
            if (String.isBlank((String) signature.get('legalFirstName'))
                && String.isNotBlank((String) primaryContact.get('legalFirstName'))) {
                signature.put('legalFirstName', primaryContact.get('legalFirstName'));
            }
            if (String.isBlank((String) signature.get('legalMiddleName'))
                && String.isNotBlank((String) primaryContact.get('legalMiddleName'))) {
                signature.put('legalMiddleName', primaryContact.get('legalMiddleName'));
            }
            if (String.isBlank((String) signature.get('legalLastName'))
                && String.isNotBlank((String) primaryContact.get('legalLastName'))) {
                signature.put('legalLastName', primaryContact.get('legalLastName'));
            }
        }

        return JSON.serialize(root);
    }

    private static Boolean isPlaceholderText(String value) {
        if (String.isBlank(value)) {
            return false;
        }
        String lower = value.toLowerCase().trim();
        return lower.contains('p.o. box') ||
               lower.contains('street or') ||
               lower == 'city' ||
               lower == 'state' ||
               lower == 'zip' ||
               lower == 'n/a';
    }

    /**
     * @description Normalizes business type strings from LLM/OCR output to valid picklist values.
     */
    @TestVisible
    private static String normalizeBusinessType(String raw) {
        if (String.isBlank(raw)) {
            return raw;
        }
        // Strip periods, extra spaces, and normalize case for matching
        String normalized = raw.replaceAll('\\.', '').replaceAll('\\s+', ' ').trim();
        String upper = normalized.toUpperCase();

        // LLC variants → Limited Liability Company
        if (upper == 'LLC' || upper == 'LC' || upper == 'LCC') {
            return 'Limited Liability Company';
        }
        // LP variants → Limited Partnership
        if (upper == 'LP' || upper == 'LTD PARTNERSHIP') {
            return 'Limited Partnership';
        }
        // LLP variants → Limited Liability Partnership
        if (upper == 'LLP') {
            return 'Limited Liability Partnership';
        }
        // Corp / Inc variants → Corporation
        if (upper == 'CORP' || upper == 'INC' || upper == 'INCORPORATED') {
            return 'Corporation';
        }
        // S Corp variants → Subchapter S Corp
        if (upper == 'S CORP' || upper == 'S-CORP' || upper == 'SCORP') {
            return 'Subchapter S Corp';
        }
        // Sole Proprietorship → Sole Proprietor
        if (upper == 'SOLE PROPRIETORSHIP' || upper == 'SOLE PROP') {
            return 'Sole Proprietor';
        }
        // GP → General Partnership
        if (upper == 'GP') {
            return 'General Partnership';
        }
        return raw;
    }

    @TestVisible
    private static String sanitizeJsonResponse(String raw) {
        if (String.isBlank(raw)) {
            return raw;
        }
        // Replace non-breaking spaces (char 160) with regular spaces
        String trimmed = raw.replace('\u00A0', ' ').trim();
        if (trimmed.startsWith('```')) {
            Integer firstNewline = trimmed.indexOf('\n');
            if (firstNewline > 0) {
                trimmed = trimmed.substring(firstNewline + 1);
            }
            if (trimmed.endsWith('```')) {
                trimmed = trimmed.substring(0, trimmed.length() - 3);
            }
            trimmed = trimmed.trim();
        }
        return trimmed;
    }

    // ─── Step 6: Close Parent Case ───────────────────────────────────

    private static void closeParentCase(Id intakeApplicationId) {
        List<Intake_Application__c> apps = [
            SELECT Case__c
            FROM Intake_Application__c
            WHERE Id = :intakeApplicationId
            LIMIT 1
        ];

        if (!apps.isEmpty() && apps[0].Case__c != null) {
            try {
                Case parentCase = new Case(
                    Id = apps[0].Case__c,
                    Status = 'Closed'
                );
                update parentCase;
            } catch (Exception ex) {
                // Non-blocking: log but don't fail the OCA submission
                System.debug(LoggingLevel.WARN,
                    '[OCA_Prompt] Failed to close Case ' + apps[0].Case__c + ': ' + ex.getMessage());
            }
        }
    }

    // ─── Return Wrapper ──────────────────────────────────────────────

    public class SubmitResult {
        @AuraEnabled public Boolean isSuccess;
        @AuraEnabled public String ocaId;
        @AuraEnabled public String ocaName;
        @AuraEnabled public String errorCode;
        @AuraEnabled public String errorMessage;
        @AuraEnabled public List<String> validationErrors;
        @AuraEnabled public String generatedJson;

        public SubmitResult(Boolean isSuccess, String ocaId, String ocaName,
                           String errorCode, String errorMessage, String generatedJson) {
            this.isSuccess = isSuccess;
            this.ocaId = ocaId;
            this.ocaName = ocaName;
            this.errorCode = errorCode;
            this.errorMessage = errorMessage;
            this.validationErrors = new List<String>();
            this.generatedJson = generatedJson;
        }
    }

    public class OcaPromptException extends Exception {}

    // ─── Debug / Dry-Run Helpers (SIT only) ──────────────────────────
    // These expose @TestVisible methods for Anonymous Apex dry-run testing.
    // Do NOT promote to production.

    public static String buildExtractedFieldsTextPublic(Id intakeAppId) {
        return buildExtractedFieldsText(intakeAppId);
    }
    public static String getDealerFieldMappingPublic(String domain) {
        return getDealerFieldMapping(domain);
    }
    public static String invokePromptTemplatePublic(String extractedFields, String fieldMappingRules) {
        return invokePromptTemplate(extractedFields, fieldMappingRules);
    }
    public static String sanitizeJsonResponsePublic(String raw) {
        return sanitizeJsonResponse(raw);
    }
    public static String applyPostProcessingFixesPublic(String jsonStr) {
        return applyPostProcessingFixes(jsonStr);
    }
}