/**
 * @description Centralized validation logic for the OCA Submit API.
 *              Validates all incoming request data before record creation.
 *              Supports SSN, email, phone, date, percentage, and required field validation.
 * @author Auto-generated
 * @date 2026-02-15
 * @modified 2026-02-24 - Enhanced industry validation to use country-specific values from TA_Country__c
 *                        Industry values now validated against businessAddress.country by directly
 *                        querying TA_Country__c and parsing semicolon-separated OCA_Industry__c values
 */
public with sharing class OCA_Credit_AI_Validator {

    // ─── Constants ───────────────────────────────────────────────────
    private static final Pattern SSN_PATTERN = Pattern.compile('^\\d{9}$');
    private static final Pattern EMAIL_PATTERN = Pattern.compile('^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\\.[a-zA-Z]{2,}$');
    private static final Pattern PHONE_PATTERN = Pattern.compile('^[\\+]?[0-9()\\s\\-\\.]{7,20}$');
    private static final Pattern DATE_PATTERN = Pattern.compile('^\\d{4}-\\d{2}-\\d{2}$');
    private static final Pattern FEDERAL_TAX_ID_PATTERN = Pattern.compile('^\\d{9}$|^\\d{2}-\\d{7}$');

    // ─── Cached Picklist Values (retrieved dynamically) ──────────────
    private static Set<String> cachedBusinessTypes;
    private static Set<String> cachedBillingPreferences;
    private static Set<String> cachedReasonsForCatCard;
    private static Set<String> cachedProductsOfInterest;
    private static Set<String> cachedOcaOriginations;
    // ─── Dynamic Picklist Value Retrieval ────────────────────────────

    /**
     * @description Retrieves valid business types from Account.Business_Type__c picklist
     * @return Set of valid business type values
     */
    private static Set<String> getValidBusinessTypes() {
        if (cachedBusinessTypes == null) {
            cachedBusinessTypes = getPicklistValues(
                Account.SObjectType,
                'Business_Type__c',
                new Set<String>{
                    'Sole Proprietor', 'Sole Proprietorship', 'Partnership', 'Corporation',
                    'Limited Liability Partnership', 'SA ou SAS', 'EURL- EARL - SASU',
                    'SARL', 'Artisan ou Commercant', 'Private Limited Company',
                    'Limited Liability Corporation', 'Municipality', 'Trust', 'Other',
                    'Limited Partnership', 'Individual with business activity',
                    'Joint Venture', 'Private Limited Company (LTD)',
                    'Subchapter S Corporation', 'Trust or Foundation',
                    'Municipality (Government-Local)', 'Native Band', 'General Partnership',
                    'Publicly Traded Company',
                    'ESOP Corporation (Employee Stock Ownership Plan)',
                    'Non-Profit Organization', 'Cooperative Organization (Co-op)',
                    'Private Corporation (No owners with 50% or more ownership interest)',
                    'Limited Liability Company'
                }
            );
        }
        return cachedBusinessTypes;
    }

    /**
     * @description Retrieves valid billing preferences from OCA.Billing_Preference__c picklist
     * @return Set of valid billing preference values
     */
    private static Set<String> getValidBillingPreferences() {
        if (cachedBillingPreferences == null) {
            cachedBillingPreferences = getPicklistValues(
                Online_Credit_Application__c.SObjectType,
                'Billing_Preference__c',
                new Set<String>{ 'Statement Billing', 'Invoice Billing' }
            );
        }
        return cachedBillingPreferences;
    }

    /**
     * @description Retrieves valid reasons for Cat Card from OCA.Reason_for_Cat_Card__c picklist
     * @return Set of valid reason values
     */
    private static Set<String> getValidReasonsForCatCard() {
        if (cachedReasonsForCatCard == null) {
            cachedReasonsForCatCard = getPicklistValues(
                Online_Credit_Application__c.SObjectType,
                'Reason_for_Cat_Card__c',
                new Set<String>{
                    'Equipment Purchase', 'Parts Purchase', 'Service and Maintenance', 'Rental', 'Other'
                }
            );
        }
        return cachedReasonsForCatCard;
    }

    /**
     * @description Retrieves valid products of interest
     * @return Set of valid product values
     */
    private static Set<String> getValidProductsOfInterest() {
        if (cachedProductsOfInterest == null) {
            // Use hardcoded values as these come from request array, not a picklist
            cachedProductsOfInterest = new Set<String>{
                'Work Tools', 'Rental', 'Parts and Service', 'Equipment'
            };
        }
        return cachedProductsOfInterest;
    }

    /**
     * @description Retrieves the semicolon-separated industry string from TA_Country__c for a specific country
     * @param countryCode The country code (e.g., 'US', 'CA', 'AU')
     * @return Semicolon-separated industry string, or null if not found
     * @note Alternative: This functionality could be handled using GC_OCA_CommonUtils.getOCAIndustry()
     *       which returns a List<GC_OCA_Screen_Wrapper.SelectOption> with the same data
     */
    private static String getCountryIndustryString(String countryCode) {
        if (String.isBlank(countryCode)) {
            return null;
        }
        
        try {
            List<TA_Country__c> countrySettings = [
                SELECT OCA_Industry__c 
                FROM TA_Country__c 
                WHERE Country_Code__c = :countryCode 
                   OR Name = :countryCode
                WITH USER_MODE
                LIMIT 1
            ];
            
            return countrySettings.isEmpty() ? null : countrySettings[0].OCA_Industry__c;
        } catch (Exception e) {
            return null;
        }
    }

    /**
     * @description Retrieves valid industries from TA_Country__c custom setting for a specific country
     * @param countryCode The country code (e.g., 'US', 'CA', 'AU')
     * @return Set of valid industry values for the specified country
     */
    private static Set<String> getValidIndustries(String countryCode) {
        Set<String> industryValues = new Set<String>();
        
        String industryString = getCountryIndustryString(countryCode);
        if (String.isBlank(industryString)) {
            return industryValues;
        }
        
        for (String industry : industryString.split(';')) {
            if (String.isNotBlank(industry.trim())) {
                industryValues.add(industry.trim());
            }
        }
        
        return industryValues;
    }

    /**
     * @description Retrieves valid Application Type values from OCA.Application_Type__c picklist
     * @return Set of valid Application Type values
     */
    private static Set<String> getValidOcaOriginations() {
        if (cachedOcaOriginations == null) {
            cachedOcaOriginations = getPicklistValues(
                Online_Credit_Application__c.SObjectType,
                'Application_Type__c',
                new Set<String>{ 'OCA', 'Paper', 'NewAccount' }
            );
        }
        return cachedOcaOriginations;
    }

    /**
     * @description Generic method to retrieve picklist values from a field using Schema Describe.
     *              Falls back to provided default values if field doesn't exist or isn't a picklist.
     * @param objectType The SObjectType to describe
     * @param fieldName The API name of the picklist field
     * @param defaultValues Fallback values if describe fails
     * @return Set of picklist values (active only)
     */
    @TestVisible
    private static Set<String> getPicklistValues(
        Schema.SObjectType objectType,
        String fieldName,
        Set<String> defaultValues
    ) {
        try {
            Schema.DescribeSObjectResult objDescribe = objectType.getDescribe();
            Map<String, Schema.SObjectField> fieldMap = objDescribe.fields.getMap();
            
            if (!fieldMap.containsKey(fieldName)) {
                return defaultValues;
            }
            
            Set<String> values = extractActivePicklistValues(fieldMap.get(fieldName).getDescribe());
            return values.isEmpty() ? defaultValues : values;
            
        } catch (Exception e) {
            return defaultValues;
        }
    }

    /**
     * @description Extracts active picklist values from a field describe result
     * @param fieldDescribe The field describe result
     * @return Set of active picklist values, or empty set if not a picklist
     */
    private static Set<String> extractActivePicklistValues(Schema.DescribeFieldResult fieldDescribe) {
        Set<String> values = new Set<String>();
        
        Schema.DisplayType fieldType = fieldDescribe.getType();
        
        if (fieldType != Schema.DisplayType.PICKLIST && fieldType != Schema.DisplayType.MULTIPICKLIST) {
            return values;
        }
        
        for (Schema.PicklistEntry entry : fieldDescribe.getPicklistValues()) {
            if (entry.isActive()) {
                values.add(entry.getValue());
            }
        }
        
        return values;
    }

    // ─── Validation Result ───────────────────────────────────────────
    
    /**
     * @description Wrapper class to hold validation results and error messages
     */
    public class ValidationResult {
        public Boolean isValid;
        public List<String> errors;

        /**
         * @description Constructor initializing a valid result with empty error list
         */
        public ValidationResult() {
            this.isValid = true;
            this.errors = new List<String>();
        }

        /**
         * @description Adds an error message and marks the result as invalid
         * @param errorMessage The error message to add
         */
        public void addError(String errorMessage) {
            this.isValid = false;
            this.errors.add(errorMessage);
        }

        /**
         * @description Returns all errors as a single semicolon-separated string
         * @return Semicolon-separated error messages
         */
        public String getErrorString() {
            return String.join(this.errors, '; ');
        }
    }

    // ─── Main Validation Entry Point ─────────────────────────────────

    /**
     * @description Validates the entire OCA submit request
     * @param request The deserialized request wrapper
     * @return ValidationResult containing any errors found
     */
    public static ValidationResult validate(OCA_Credit_AI_SubmitRequestWrapper request) {
        ValidationResult result = new ValidationResult();

        if (request == null) {
            result.addError('Request body cannot be null');
            return result;
        }

        validateBusinessDetails(request.businessDetails, result);
        validatePreliminaryQuestions(request.preliminaryQuestions, result);
        validateFinancing(request.financing, result);
        validatePrimaryContact(request.primaryContact, result);
        validateHomeAddress(request.homeAddress, result);
        validateBusinessAddress(request.businessAddress, result);
        
        // Pass businessAddress.country to validate industry against country-specific values
        String countryCode = request.businessAddress?.country;
        validateBusinessInformation(request.businessInformation, countryCode, result);
        
        validateSignature(request.signature, result);
        validateCoApplicants(request.coApplicants, result);

        return result;
    }

    // ─── Section Validators ──────────────────────────────────────────

    /**
     * @description Validates business details section
     * @param details The business details to validate
     * @param result ValidationResult to add errors to
     */
    private static void validateBusinessDetails(
        OCA_Credit_AI_SubmitRequestWrapper.SubmitBusinessDetails details,
        ValidationResult result
    ) {
        if (details == null) {
            result.addError('businessDetails is required');
            return;
        }
        
        validateRequired(details.legalBusinessName, 'businessDetails.legalBusinessName', result);
        validateRequired(details.country, 'businessDetails.country', result);
        validateRequired(details.businessType, 'businessDetails.businessType', result);
        validateRequired(details.ocaLocale, 'businessDetails.ocaLocale', result);
        validateRequired(details.ocaApplicationType, 'businessDetails.ocaApplicationType', result);

        validateEnumValue(details.businessType, getValidBusinessTypes(), 'businessDetails.businessType', result);
        validateEnumValue(details.ocaApplicationType, getValidOcaOriginations(), 'businessDetails.ocaApplicationType', result);
    }

    /**
     * @description Validates preliminary questions section
     * @param questions The preliminary questions to validate
     * @param result ValidationResult to add errors to
     */
    private static void validatePreliminaryQuestions(
        OCA_Credit_AI_SubmitRequestWrapper.SubmitPreliminaryQuestions questions,
        ValidationResult result
    ) {
        if (questions == null) {
            result.addError('preliminaryQuestions is required');
            return;
        }
        
        validateRequired(questions.dealer, 'preliminaryQuestions.dealer', result);
        if (questions.wasReceivedFromCatDealer == null) {
            result.addError('preliminaryQuestions.wasReceivedFromCatDealer is required');
        }
    }

    /**
     * @description Validates financing section
     * @param financing The financing information to validate
     * @param result ValidationResult to add errors to
     */
    private static void validateFinancing(
        OCA_Credit_AI_SubmitRequestWrapper.SubmitFinancing financing,
        ValidationResult result
    ) {
        if (financing == null) {
            result.addError('financing is required');
            return;
        }
        
        validateRequired(financing.currencyCode, 'financing.currencyCode', result);
        validateEnumValue(financing.billingPreference, getValidBillingPreferences(), 'financing.billingPreference', result);
        validateEnumValue(financing.reasonForCatCard, getValidReasonsForCatCard(), 'financing.reasonForCatCard', result);
        validateProductOfInterest(financing.productOfInterest, result);
    }

    /**
     * @description Validates product of interest values
     * @param products List of product values to validate
     * @param result ValidationResult to add errors to
     */
    private static void validateProductOfInterest(List<String> products, ValidationResult result) {
        if (products == null) {
            return;
        }
        
        if (products.size() > 10) {
            result.addError('financing.productOfInterest cannot exceed 10 items');
        }
        
        Set<String> validProducts = getValidProductsOfInterest();
        for (String product : products) {
            if (!validProducts.contains(product)) {
                result.addError('financing.productOfInterest contains invalid value: ' + product);
            }
        }
    }

    /**
     * @description Validates primary contact section
     * @param contact The primary contact to validate
     * @param result ValidationResult to add errors to
     */
    private static void validatePrimaryContact(
        OCA_Credit_AI_SubmitRequestWrapper.SubmitPrimaryContact contact,
        ValidationResult result
    ) {
        if (contact == null) {
            result.addError('primaryContact is required');
            return;
        }
        
        validateRequired(contact.legalFirstName, 'primaryContact.legalFirstName', result);
        validateRequired(contact.legalLastName, 'primaryContact.legalLastName', result);
        validateRequired(contact.email, 'primaryContact.email', result);
        validateRequired(contact.dateOfBirth, 'primaryContact.dateOfBirth', result);
        validateRequired(contact.socialSecurityNumber, 'primaryContact.socialSecurityNumber', result);
        validateRequired(contact.currencyCode, 'primaryContact.currencyCode', result);

        if (contact.businessOwnershipPercentage == null) {
            result.addError('primaryContact.businessOwnershipPercentage is required');
        }

        validatePrimaryContactFormats(contact, result);
    }

    /**
     * @description Validates primary contact format fields
     * @param contact The primary contact to validate
     * @param result ValidationResult to add errors to
     */
    private static void validatePrimaryContactFormats(
        OCA_Credit_AI_SubmitRequestWrapper.SubmitPrimaryContact contact,
        ValidationResult result
    ) {
        validateEmailIfNotBlank(contact.email, 'primaryContact.email', result);
        validatePhoneIfNotBlank(contact.phoneNumber, 'primaryContact.phoneNumber', result);
        validateDateIfNotBlank(contact.dateOfBirth, 'primaryContact.dateOfBirth', result);
        validateSSNIfNotBlank(contact.socialSecurityNumber, 'primaryContact.socialSecurityNumber', result);
        
        if (contact.businessOwnershipPercentage != null) {
            validatePercentage(contact.businessOwnershipPercentage, 'primaryContact.businessOwnershipPercentage', result);
        }
    }

    /**
     * @description Validates home address section
     * @param address The home address to validate
     * @param result ValidationResult to add errors to
     */
    private static void validateHomeAddress(
        OCA_Credit_AI_SubmitRequestWrapper.SubmitHomeAddress address,
        ValidationResult result
    ) {
        if (address == null) {
            result.addError('homeAddress is required');
            return;
        }
        
        validateRequired(address.country, 'homeAddress.country', result);
        validateRequired(address.street, 'homeAddress.street', result);
        validateRequired(address.city, 'homeAddress.city', result);
        validateRequired(address.zipPostalCode, 'homeAddress.zipPostalCode', result);
    }

    /**
     * @description Validates business address section
     * @param address The business address to validate
     * @param result ValidationResult to add errors to
     */
    private static void validateBusinessAddress(
        OCA_Credit_AI_SubmitRequestWrapper.SubmitBusinessAddress address,
        ValidationResult result
    ) {
        if (address == null) {
            result.addError('businessAddress is required');
            return;
        }
        
        validateRequired(address.country, 'businessAddress.country', result);
        validateRequired(address.state, 'businessAddress.state', result);
        validateRequired(address.street, 'businessAddress.street', result);
        validateRequired(address.city, 'businessAddress.city', result);
        validateRequired(address.zipPostalCode, 'businessAddress.zipPostalCode', result);

        if (address.billingAddressSameAsPhysical == null) {
            result.addError('businessAddress.billingAddressSameAsPhysical is required');
            return;
        }

        validateBillingAddress(address, result);
    }

    /**
     * @description Validates billing address when it differs from physical address
     * @param address The business address containing billing address details
     * @param result ValidationResult to add errors to
     */
    private static void validateBillingAddress(
        OCA_Credit_AI_SubmitRequestWrapper.SubmitBusinessAddress address,
        ValidationResult result
    ) {
        if (address.billingAddressSameAsPhysical) {
            return;
        }
        if (address.billingAddress == null) {
            result.addError('businessAddress.billingAddress is required when billingAddressSameAsPhysical is false');
        }
    }

    /**
     * @description Validates business information section
     * @param info The business information to validate
     * @param countryCode The country code for industry validation
     * @param result ValidationResult to add errors to
     */
    private static void validateBusinessInformation(
        OCA_Credit_AI_SubmitRequestWrapper.SubmitBusinessInformation info,
        String countryCode,
        ValidationResult result
    ) {
        if (info == null) {
            result.addError('businessInformation is required');
            return;
        }
        
        validateRequired(info.legalBusinessName, 'businessInformation.legalBusinessName', result);
        validateRequired(info.industry, 'businessInformation.industry', result);
        validateRequired(info.businessStartDate, 'businessInformation.businessStartDate', result);
        validateRequired(info.businessPhoneNumber, 'businessInformation.businessPhoneNumber', result);
        validateRequired(info.federalTaxId, 'businessInformation.federalTaxId', result);

        if (info.priorBankruptcy == null) {
            result.addError('businessInformation.priorBankruptcy is required');
        }

        // Validate industry against country-specific values from TA_Country__c
        validateIndustryForCountry(info.industry, countryCode, result);
        
        validateDateIfNotBlank(info.businessStartDate, 'businessInformation.businessStartDate', result);
        validatePhoneIfNotBlank(info.businessPhoneNumber, 'businessInformation.businessPhoneNumber', result);
        validateFederalTaxIdIfNotBlank(info.federalTaxId, 'businessInformation.federalTaxId', result);
    }

    /**
     * @description Validates industry value against country-specific values from TA_Country__c
     * @param industry The industry value to validate
     * @param countryCode The country code for validation
     * @param result ValidationResult to add errors to
     */
    private static void validateIndustryForCountry(String industry, String countryCode, ValidationResult result) {
        if (String.isBlank(countryCode)) {
            return;
        }
        
        Set<String> validIndustries = getValidIndustries(countryCode);
        if (validIndustries.isEmpty()) {
            return;
        }
        
        validateEnumValue(industry, validIndustries, 'businessInformation.industry', result);
    }

    /**
     * @description Validates signature is present and consented
     * @param sig The signature information to validate
     * @param result ValidationResult to add errors to
     */
    private static void validateSignature(
        OCA_Credit_AI_SubmitRequestWrapper.SubmitSignature sig,
        ValidationResult result
    ) {
        if (sig == null) {
            result.addError('signature is required');
            return;
        }
        
        validateRequired(sig.legalFirstName, 'signature.legalFirstName', result);
        validateRequired(sig.legalLastName, 'signature.legalLastName', result);
        
        if (sig.isConsentedToSign == null) {
            result.addError('signature.isConsentedToSign is required');
        } else if (!sig.isConsentedToSign) {
            result.addError('signature.isConsentedToSign must be true to submit an application');
        }
    }

    /**
     * @description Validates all co-applicants in the request
     * @param coApplicants List of co-applicants to validate
     * @param result ValidationResult to add errors to
     */
    private static void validateCoApplicants(
        List<OCA_Credit_AI_SubmitRequestWrapper.SubmitCoApplicant> coApplicants,
        ValidationResult result
    ) {
        if (coApplicants == null || coApplicants.isEmpty()) {
            return; // Co-applicants are optional
        }

        for (Integer i = 0; i < coApplicants.size(); i++) {
            validateSingleCoApplicant(coApplicants[i], i, result);
        }
    }

    /**
     * @description Validates a single co-applicant
     * @param coApp The co-applicant to validate
     * @param index The index of the co-applicant in the list
     * @param result ValidationResult to add errors to
     */
    private static void validateSingleCoApplicant(
        OCA_Credit_AI_SubmitRequestWrapper.SubmitCoApplicant coApp,
        Integer index,
        ValidationResult result
    ) {
        String prefix = 'coApplicants[' + index + '].';

        validateRequired(coApp.legalFirstName, prefix + 'legalFirstName', result);
        validateRequired(coApp.legalLastName, prefix + 'legalLastName', result);
        validateRequired(coApp.email, prefix + 'email', result);

        if (coApp.isAuthorizedUser == null) {
            result.addError(prefix + 'isAuthorizedUser is required');
        }

        validateEmailIfNotBlank(coApp.email, prefix + 'email', result);
        
        if (coApp.businessOwnershipPercentage != null) {
            validatePercentage(coApp.businessOwnershipPercentage, prefix + 'businessOwnershipPercentage', result);
        }
    }

    // ─── Field-Level Validators ──────────────────────────────────────

    /**
     * @description Validates that a required field is not blank
     * @param value The value to validate
     * @param fieldName The name of the field for error messages
     * @param result ValidationResult to add errors to
     */
    private static void validateRequired(String value, String fieldName, ValidationResult result) {
        if (String.isBlank(value)) {
            result.addError(fieldName + ' is required');
        }
    }

    /**
     * @description Validates an enum value against a set of valid values
     * @param value The value to validate
     * @param validValues Set of valid values
     * @param fieldName The name of the field for error messages
     * @param result ValidationResult to add errors to
     */
    private static void validateEnumValue(String value, Set<String> validValues, String fieldName, ValidationResult result) {
        if (String.isBlank(value) || validValues.contains(value)) {
            return;
        }
        result.addError(fieldName + ' must be one of: ' + String.join(new List<String>(validValues), ', '));
    }

    // ─── Conditional Format Validators ──────────────────────────────────────

    /**
     * @description Validates email format if value is not blank
     * @param value The value to validate
     * @param fieldName The name of the field for error messages
     * @param result ValidationResult to add errors to
     */
    private static void validateEmailIfNotBlank(String value, String fieldName, ValidationResult result) {
        if (String.isNotBlank(value)) {
            validateEmail(value, fieldName, result);
        }
    }

    /**
     * @description Validates phone format if value is not blank
     * @param value The value to validate
     * @param fieldName The name of the field for error messages
     * @param result ValidationResult to add errors to
     */
    private static void validatePhoneIfNotBlank(String value, String fieldName, ValidationResult result) {
        if (String.isNotBlank(value)) {
            validatePhone(value, fieldName, result);
        }
    }

    /**
     * @description Validates date format if value is not blank
     * @param value The value to validate
     * @param fieldName The name of the field for error messages
     * @param result ValidationResult to add errors to
     */
    private static void validateDateIfNotBlank(String value, String fieldName, ValidationResult result) {
        if (String.isNotBlank(value)) {
            validateDate(value, fieldName, result);
        }
    }

    /**
     * @description Validates SSN format if value is not blank
     * @param value The value to validate
     * @param fieldName The name of the field for error messages
     * @param result ValidationResult to add errors to
     */
    private static void validateSSNIfNotBlank(String value, String fieldName, ValidationResult result) {
        if (String.isNotBlank(value)) {
            validateSSN(value, fieldName, result);
        }
    }

    /**
     * @description Validates federal tax ID format if value is not blank
     * @param value The value to validate
     * @param fieldName The name of the field for error messages
     * @param result ValidationResult to add errors to
     */
    private static void validateFederalTaxIdIfNotBlank(String value, String fieldName, ValidationResult result) {
        if (String.isNotBlank(value)) {
            validateFederalTaxId(value, fieldName, result);
        }
    }

    /**
     * @description Validates SSN format (9-digit number)
     * @param ssn The SSN to validate
     * @param fieldName The name of the field for error messages
     * @param result ValidationResult to add errors to
     */
    public static void validateSSN(String ssn, String fieldName, ValidationResult result) {
        if (!SSN_PATTERN.matcher(ssn).matches()) {
            result.addError(fieldName + ' must be a 9-digit number');
        }
    }

    /**
     * @description Validates email format
     * @param email The email to validate
     * @param fieldName The name of the field for error messages
     * @param result ValidationResult to add errors to
     */
    public static void validateEmail(String email, String fieldName, ValidationResult result) {
        if (!EMAIL_PATTERN.matcher(email).matches()) {
            result.addError(fieldName + ' is not a valid email address');
        }
    }

    /**
     * @description Validates phone number format
     * @param phone The phone number to validate
     * @param fieldName The name of the field for error messages
     * @param result ValidationResult to add errors to
     */
    public static void validatePhone(String phone, String fieldName, ValidationResult result) {
        if (!PHONE_PATTERN.matcher(phone).matches()) {
            result.addError(fieldName + ' is not a valid phone number');
        }
    }

    /**
     * @description Validates date format (YYYY-MM-DD)
     * @param dateStr The date string to validate
     * @param fieldName The name of the field for error messages
     * @param result ValidationResult to add errors to
     */
    public static void validateDate(String dateStr, String fieldName, ValidationResult result) {
        if (!DATE_PATTERN.matcher(dateStr).matches()) {
            result.addError(fieldName + ' must be in YYYY-MM-DD format');
            return;
        }
        try {
            Date.valueOf(dateStr);
        } catch (Exception e) {
            result.addError(fieldName + ' is not a valid date');
        }
    }

    /**
     * @description Validates percentage is between 0 and 100
     * @param value String representation of the percentage value
     * @param fieldName Name of the field being validated
     * @param result ValidationResult to add errors to
     */
    public static void validatePercentage(String value, String fieldName, ValidationResult result) {
        if (String.isBlank(value)) {
            return;
        }
        try {
            Decimal numValue = Decimal.valueOf(value);
            if (numValue < 0 || numValue > 100) {
                result.addError(fieldName + ' must be between 0 and 100');
            }
        } catch (Exception e) {
            result.addError(fieldName + ' must be a valid number');
        }
    }

    /**
     * @description Validates Federal Tax ID format (XX-XXXXXXX)
     * @param taxId The tax ID to validate
     * @param fieldName The name of the field for error messages
     * @param result ValidationResult to add errors to
     */
    public static void validateFederalTaxId(String taxId, String fieldName, ValidationResult result) {
        if (!FEDERAL_TAX_ID_PATTERN.matcher(taxId).matches()) {
            result.addError(fieldName + ' must be 9 digits or in format XX-XXXXXXX');
        }
    }
}