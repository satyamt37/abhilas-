/**
 * @description Test class for OCA_Credit_AI_Validator.
 *              Tests all validation rules including required fields, format validations,
 *              enum validations, and edge cases.
 * @author Auto-generated
 * @date 2026-02-15
 */
@IsTest
private class OCA_Credit_AI_ValidatorTest {

    // ─── Test Setup ───────────────────────────────────────────────────
    @TestSetup
    static void setupTestData() {
        // Create TA_Country__c record for US with valid industries
        TA_Country__c usCountry = new TA_Country__c(
            Name = 'US',
            Country_Code__c = 'US',
            OCA_Industry__c = 'Agriculture;Construction;Manufacturing;Retail;Transportation;AGRICULTURE'
        );
        insert usCountry;
    }

    // ─── Helper: Build Valid Request ─────────────────────────────────
    private static OCA_Credit_AI_SubmitRequestWrapper buildValidRequest() {
        OCA_Credit_AI_SubmitRequestWrapper request = new OCA_Credit_AI_SubmitRequestWrapper();

        request.businessDetails = new OCA_Credit_AI_SubmitRequestWrapper.SubmitBusinessDetails();
        request.businessDetails.legalBusinessName = 'Thomas Construction LLC';
        request.businessDetails.country = 'US';
        request.businessDetails.businessType = 'Limited Liability Company';
        request.businessDetails.ocaLocale = 'en_US';
        request.businessDetails.ocaApplicationType = 'Paper';

        request.preliminaryQuestions = new OCA_Credit_AI_SubmitRequestWrapper.SubmitPreliminaryQuestions();
        request.preliminaryQuestions.dealer = 'Central Power and Machine';
        request.preliminaryQuestions.wasReceivedFromCatDealer = true;
        request.preliminaryQuestions.dealerCode = 'TD00';

        request.financing = new OCA_Credit_AI_SubmitRequestWrapper.SubmitFinancing();
        request.financing.currencyCode = 'USD';
        request.financing.creditLimit = 150000;
        request.financing.billingPreference = 'Statement Billing';

        request.primaryContact = new OCA_Credit_AI_SubmitRequestWrapper.SubmitPrimaryContact();
        request.primaryContact.legalFirstName = 'Tony';
        request.primaryContact.legalLastName = 'Thomas';
        request.primaryContact.email = 'tony.thomas@example.com';
        request.primaryContact.dateOfBirth = '1980-05-15';
        request.primaryContact.socialSecurityNumber = '123456789';
        request.primaryContact.businessOwnershipPercentage = '75';
        request.primaryContact.currencyCode = 'USD';
        request.primaryContact.phoneNumber = '+1 (720)3187974';

        request.homeAddress = new OCA_Credit_AI_SubmitRequestWrapper.SubmitHomeAddress();
        request.homeAddress.country = 'US';
        request.homeAddress.street = '456 Oak Lane';
        request.homeAddress.city = 'Centraltown';
        request.homeAddress.zipPostalCode = '12345';

        request.businessAddress = new OCA_Credit_AI_SubmitRequestWrapper.SubmitBusinessAddress();
        request.businessAddress.country = 'US';
        request.businessAddress.state = 'TN';
        request.businessAddress.street = '123 Main St';
        request.businessAddress.city = 'Centraltown';
        request.businessAddress.zipPostalCode = '12345';
        request.businessAddress.billingAddressSameAsPhysical = true;

        request.businessInformation = new OCA_Credit_AI_SubmitRequestWrapper.SubmitBusinessInformation();
        request.businessInformation.legalBusinessName = 'Thomas Construction LLC';
        request.businessInformation.industry = 'Construction';
        request.businessInformation.businessStartDate = '2015-03-01';
        request.businessInformation.businessPhoneNumber = '+1 (720)3187974';
        request.businessInformation.federalTaxId = '12-3456789';
        request.businessInformation.priorBankruptcy = 'false';

        request.signature = new OCA_Credit_AI_SubmitRequestWrapper.SubmitSignature();
        request.signature.legalFirstName = 'Tony';
        request.signature.legalLastName = 'Thomas';
        request.signature.isConsentedToSign = true;

        return request;
    }

    // ─── Valid Request Tests ─────────────────────────────────────────

    @IsTest
    static void testValidRequest() {
        OCA_Credit_AI_SubmitRequestWrapper request = buildValidRequest();

        Test.startTest();
        OCA_Credit_AI_Validator.ValidationResult result = OCA_Credit_AI_Validator.validate(request);
        Test.stopTest();

        System.assert(result.isValid, 'Valid request should pass validation. Errors: ' + result.getErrorString());
        System.assertEquals(0, result.errors.size(), 'No errors expected');
    }

    @IsTest
    static void testNullRequest() {
        Test.startTest();
        OCA_Credit_AI_Validator.ValidationResult result = OCA_Credit_AI_Validator.validate(null);
        Test.stopTest();

        System.assert(!result.isValid, 'Null request should fail');
        System.assert(result.errors.size() > 0, 'Should have error messages');
    }

    // ─── Business Details Validation ─────────────────────────────────

    @IsTest
    static void testMissingBusinessDetails() {
        OCA_Credit_AI_SubmitRequestWrapper request = buildValidRequest();
        request.businessDetails = null;

        OCA_Credit_AI_Validator.ValidationResult result = OCA_Credit_AI_Validator.validate(request);
        System.assert(!result.isValid, 'Missing businessDetails should fail');
    }

    @IsTest
    static void testInvalidBusinessType() {
        OCA_Credit_AI_SubmitRequestWrapper request = buildValidRequest();
        request.businessDetails.businessType = 'InvalidType';

        OCA_Credit_AI_Validator.ValidationResult result = OCA_Credit_AI_Validator.validate(request);
        System.assert(!result.isValid, 'Invalid business type should fail');
    }

    @IsTest
    static void testInvalidOcaApplicationType() {
        OCA_Credit_AI_SubmitRequestWrapper request = buildValidRequest();
        request.businessDetails.ocaApplicationType = 'InvalidType';

        OCA_Credit_AI_Validator.ValidationResult result = OCA_Credit_AI_Validator.validate(request);
        System.assert(!result.isValid, 'Invalid OCA application type should fail');
        System.assert(result.getErrorString().contains('ocaApplicationType'), 'Error should mention ocaApplicationType');
    }

    // ─── Primary Contact Validation ──────────────────────────────────

    @IsTest
    static void testMissingPrimaryContact() {
        OCA_Credit_AI_SubmitRequestWrapper request = buildValidRequest();
        request.primaryContact = null;

        OCA_Credit_AI_Validator.ValidationResult result = OCA_Credit_AI_Validator.validate(request);
        System.assert(!result.isValid, 'Missing primaryContact should fail');
    }

    @IsTest
    static void testInvalidEmail() {
        OCA_Credit_AI_SubmitRequestWrapper request = buildValidRequest();
        request.primaryContact.email = 'not-an-email';

        OCA_Credit_AI_Validator.ValidationResult result = OCA_Credit_AI_Validator.validate(request);
        System.assert(!result.isValid, 'Invalid email should fail');
    }

    @IsTest
    static void testInvalidSSN() {
        OCA_Credit_AI_SubmitRequestWrapper request = buildValidRequest();
        request.primaryContact.socialSecurityNumber = '12345678'; // Only 8 digits - invalid

        OCA_Credit_AI_Validator.ValidationResult result = OCA_Credit_AI_Validator.validate(request);
        System.assert(!result.isValid, 'Invalid SSN format should fail');
    }

    @IsTest
    static void testInvalidDateOfBirth() {
        OCA_Credit_AI_SubmitRequestWrapper request = buildValidRequest();
        request.primaryContact.dateOfBirth = '05/15/1980';

        OCA_Credit_AI_Validator.ValidationResult result = OCA_Credit_AI_Validator.validate(request);
        System.assert(!result.isValid, 'Invalid date format should fail');
    }

    @IsTest
    static void testOwnershipPercentageOutOfRange() {
        OCA_Credit_AI_SubmitRequestWrapper request = buildValidRequest();
        request.primaryContact.businessOwnershipPercentage = '150';

        OCA_Credit_AI_Validator.ValidationResult result = OCA_Credit_AI_Validator.validate(request);
        System.assert(!result.isValid, 'Ownership percentage > 100 should fail');
    }

    // ─── Signature Validation ────────────────────────────────────────

    @IsTest
    static void testSignatureNotConsented() {
        OCA_Credit_AI_SubmitRequestWrapper request = buildValidRequest();
        request.signature.isConsentedToSign = false;

        OCA_Credit_AI_Validator.ValidationResult result = OCA_Credit_AI_Validator.validate(request);
        System.assert(!result.isValid, 'Unsigned signature should fail');
    }

    // ─── Financing Validation ────────────────────────────────────────

    @IsTest
    static void testInvalidBillingPreference() {
        OCA_Credit_AI_SubmitRequestWrapper request = buildValidRequest();
        request.financing.billingPreference = 'FedEx';

        OCA_Credit_AI_Validator.ValidationResult result = OCA_Credit_AI_Validator.validate(request);
        System.assert(!result.isValid, 'Invalid billing preference should fail');
    }

    @IsTest
    static void testInvalidProductOfInterest() {
        OCA_Credit_AI_SubmitRequestWrapper request = buildValidRequest();
        request.financing.productOfInterest = new List<String>{ 'InvalidProduct' };

        OCA_Credit_AI_Validator.ValidationResult result = OCA_Credit_AI_Validator.validate(request);
        System.assert(!result.isValid, 'Invalid product of interest should fail');
    }

    // ─── Business Information Validation ─────────────────────────────

    @IsTest
    static void testInvalidIndustry() {
        OCA_Credit_AI_SubmitRequestWrapper request = buildValidRequest();
        // 'Tech' is not a valid industry for any country in TA_Country__c
        request.businessInformation.industry = 'Tech';

        OCA_Credit_AI_Validator.ValidationResult result = OCA_Credit_AI_Validator.validate(request);
        System.assert(!result.isValid, 'Invalid industry should fail validation');
        System.assert(result.getErrorString().contains('businessInformation.industry'), 
            'Error should mention industry field');
    }

    @IsTest
    static void testValidIndustryForCountry() {
        OCA_Credit_AI_SubmitRequestWrapper request = buildValidRequest();
        // Set businessAddress.country to US
        request.businessAddress.country = 'US';
        // Use a common industry value that should exist in TA_Country__c for US
        request.businessInformation.industry = 'AGRICULTURE';

        OCA_Credit_AI_Validator.ValidationResult result = OCA_Credit_AI_Validator.validate(request);
        // If TA_Country__c is properly configured, this should pass
        // Note: Test may fail if TA_Country__c doesn't have industry values configured for US
        System.assert(result.isValid || !result.getErrorString().contains('businessInformation.industry'), 
            'Valid industry for country should pass or not show industry error: ' + result.getErrorString());
    }

    @IsTest
    static void testInvalidFederalTaxId() {
        OCA_Credit_AI_SubmitRequestWrapper request = buildValidRequest();
        request.businessInformation.federalTaxId = '12345678'; // Only 8 digits - invalid

        OCA_Credit_AI_Validator.ValidationResult result = OCA_Credit_AI_Validator.validate(request);
        System.assert(!result.isValid, 'Invalid federal tax ID format should fail');
    }

    @IsTest
    static void testValidFederalTaxIdWithoutHyphen() {
        OCA_Credit_AI_SubmitRequestWrapper request = buildValidRequest();
        request.businessInformation.federalTaxId = '123456789'; // 9 digits without hyphen

        OCA_Credit_AI_Validator.ValidationResult result = OCA_Credit_AI_Validator.validate(request);
        System.assert(result.isValid, 'Should accept 9 digits without hyphen: ' + result.getErrorString());
    }

    @IsTest
    static void testValidFederalTaxIdWithHyphen() {
        OCA_Credit_AI_SubmitRequestWrapper request = buildValidRequest();
        request.businessInformation.federalTaxId = '12-3456789'; // With hyphen format

        OCA_Credit_AI_Validator.ValidationResult result = OCA_Credit_AI_Validator.validate(request);
        System.assert(result.isValid, 'Should accept XX-XXXXXXX format: ' + result.getErrorString());
    }

    // ─── Co-Applicant Validation ─────────────────────────────────────

    @IsTest
    static void testCoApplicantValidation() {
        OCA_Credit_AI_SubmitRequestWrapper request = buildValidRequest();
        OCA_Credit_AI_SubmitRequestWrapper.SubmitCoApplicant coApp = new OCA_Credit_AI_SubmitRequestWrapper.SubmitCoApplicant();
        coApp.legalFirstName = 'Sarah';
        coApp.legalLastName = 'Thomas';
        coApp.email = 'sarah.thomas@example.com';
        coApp.isAuthorizedUser = false;
        coApp.businessOwnershipPercentage = '15';
        request.coApplicants = new List<OCA_Credit_AI_SubmitRequestWrapper.SubmitCoApplicant>{ coApp };

        OCA_Credit_AI_Validator.ValidationResult result = OCA_Credit_AI_Validator.validate(request);
        System.assert(result.isValid, 'Valid co-applicant should pass. Errors: ' + result.getErrorString());
    }

    @IsTest
    static void testCoApplicantInvalidEmail() {
        OCA_Credit_AI_SubmitRequestWrapper request = buildValidRequest();
        OCA_Credit_AI_SubmitRequestWrapper.SubmitCoApplicant coApp = new OCA_Credit_AI_SubmitRequestWrapper.SubmitCoApplicant();
        coApp.legalFirstName = 'Sarah';
        coApp.legalLastName = 'Thomas';
        coApp.email = 'bad-email';
        coApp.isAuthorizedUser = false;
        request.coApplicants = new List<OCA_Credit_AI_SubmitRequestWrapper.SubmitCoApplicant>{ coApp };

        OCA_Credit_AI_Validator.ValidationResult result = OCA_Credit_AI_Validator.validate(request);
        System.assert(!result.isValid, 'Invalid co-applicant email should fail');
    }

    // ─── Business Address Validation ─────────────────────────────────

    @IsTest
    static void testBillingAddressRequiredWhenNotSame() {
        OCA_Credit_AI_SubmitRequestWrapper request = buildValidRequest();
        request.businessAddress.billingAddressSameAsPhysical = false;
        request.businessAddress.billingAddress = null;

        OCA_Credit_AI_Validator.ValidationResult result = OCA_Credit_AI_Validator.validate(request);
        System.assert(!result.isValid, 'Billing address required when not same as physical');
    }

    // ─── Validation Result Tests ─────────────────────────────────────

    @IsTest
    static void testValidationResultErrorString() {
        OCA_Credit_AI_Validator.ValidationResult result = new OCA_Credit_AI_Validator.ValidationResult();
        result.addError('Error 1');
        result.addError('Error 2');

        System.assertEquals('Error 1; Error 2', result.getErrorString(), 'Error string should concatenate errors with semicolon delimiter');
        System.assertEquals(false, result.isValid, 'ValidationResult should be invalid when errors are present');
    }

    // ─── Dynamic Picklist Retrieval Tests ────────────────────────────

    @IsTest
    static void testGetPicklistValues() {
        // Test retrieving actual picklist values from Account.Business_Type__c
        Set<String> defaultValues = new Set<String>{ 'Default1', 'Default2' };
        
        Test.startTest();
        Set<String> values = OCA_Credit_AI_Validator.getPicklistValues(
            Account.SObjectType,
            'Business_Type__c',
            defaultValues
        );
        Test.stopTest();
        
        System.assertNotEquals(null, values, 'Should return a non-null Set');
        System.assert(!values.isEmpty(), 'Should return non-empty values');
        // Values will be either from picklist or defaults, both are valid
    }

    @IsTest
    static void testGetPicklistValuesNonExistentField() {
        // Test with a non-existent field - should return defaults
        Set<String> defaultValues = new Set<String>{ 'Default1', 'Default2' };
        
        Test.startTest();
        Set<String> values = OCA_Credit_AI_Validator.getPicklistValues(
            Account.SObjectType,
            'NonExistentField__c',
            defaultValues
        );
        Test.stopTest();
        
        System.assertEquals(defaultValues, values, 'Should return default values for non-existent field');
    }

    @IsTest
    static void testDynamicValidationStillWorks() {
        // Ensure validation with dynamic picklist retrieval still works correctly
        OCA_Credit_AI_SubmitRequestWrapper request = buildValidRequest();
        request.businessDetails.businessType = 'Corporation';
        
        Test.startTest();
        OCA_Credit_AI_Validator.ValidationResult result = OCA_Credit_AI_Validator.validate(request);
        Test.stopTest();
        
        System.assert(result.isValid, 'Valid business type should pass: ' + result.getErrorString());
    }
}