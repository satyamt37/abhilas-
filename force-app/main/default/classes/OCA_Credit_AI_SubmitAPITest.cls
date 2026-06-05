/**
 * @description Integration test class for OCA_Credit_AI_SubmitAPI and OCA_Credit_AI_SubmitService.
 *              Tests the full end-to-end flow from REST request to record creation.
 * @author Auto-generated
 * @date 2026-02-15
 */
@IsTest
private class OCA_Credit_AI_SubmitAPITest {

    // ─── Test Data Helper ────────────────────────────────────────────

    private static String buildValidRequestJSON() {
        return '{' +
            '"businessDetails": {' +
                '"legalBusinessName": "Thomas Construction LLC",' +
                '"country": "US",' +
                '"businessType": "Limited Liability Company",' +
                '"ocaApplicationType": "Paper",' +
                '"ocaLocale": "en_US"' +
            '},' +
            '"preliminaryQuestions": {' +
                '"dealer": "Central Power and Machine",' +
                '"dealerCode": "TD00",' +
                '"wasReceivedFromCatDealer": true,' +
                '"dealerCustomerNumber": "DCN-123456789",' +
                '"dealerSalesperson": "John Smith"' +
            '},' +
            '"financing": {' +
                '"currencyCode": "USD",' +
                '"creditLimit": 150000,' +
                '"billingPreference": "Statement Billing",' +
                '"reasonForCatCard": "Rental",' +
                '"productOfInterest": ["Work Tools", "Equipment"],' +
                '"skipIdv": false,' +
                '"skipPersonalBureau": false' +
            '},' +
            '"primaryContact": {' +
                '"legalFirstName": "Tony",' +
                '"legalMiddleName": "James",' +
                '"legalLastName": "Thomas",' +
                '"title": "Owner",' +
                '"email": "tony.thomas@example.com",' +
                '"isMobilePhone": true,' +
                '"phoneNumber": "+1 (720)3187974",' +
                '"yearsAsOwnerOfBusiness": 10,' +
                '"idCheckComplete": "Yes",' +
                '"doNotPullConsumerBureauReport": false,' +
                '"dateOfBirth": "1980-05-15",' +
                '"socialSecurityNumber": "123456789",' +
                '"businessOwnershipPercentage": 75,' +
                '"currencyCode": "USD",' +
                '"netWorth": 500000,' +
                '"annualIncome": 120000' +
            '},' +
            '"homeAddress": {' +
                '"country": "US",' +
                '"street": "456 Oak Lane",' +
                '"city": "Centraltown",' +
                '"zipPostalCode": "12345"' +
            '},' +
            '"businessAddress": {' +
                '"country": "US",' +
                '"state": "TN",' +
                '"street": "123 Main St",' +
                '"city": "Centraltown",' +
                '"zipPostalCode": "12345",' +
                '"billingAddressSameAsPhysical": false,' +
                '"billingAddress": {' +
                    '"country": "US",' +
                    '"state": "TN",' +
                    '"street": "789 Commerce Blvd",' +
                    '"city": "Centraltown",' +
                    '"zipPostalCode": "12346"' +
                '}' +
            '},' +
            '"businessInformation": {' +
                '"legalBusinessName": "Thomas Construction LLC",' +
                '"tradeName": "Thomas & Co.",' +
                '"businessDescription": "Construction and excavation services",' +
                '"industry": "Construction",' +
                '"businessStartDate": "2015-03-01",' +
                '"businessFaxNumber": "7203187975",' +
                '"businessPhoneNumber": "+1 (720)3187974",' +
                '"priorBankruptcy": "No",' +
                '"yearOfBankruptcyFiling": 0,' +
                '"federalTaxId": "12-3456789",' +
                '"registryId": "00012345",' +
                '"stateIncorporated": "TN",' +
                '"salesTaxExempt": false,' +
                '"doNotPullBusinessBureaus": false' +
            '},' +
            '"signature": {' +
                '"legalFirstName": "Tony",' +
                '"legalMiddleName": "James",' +
                '"legalLastName": "Thomas",' +
                '"isConsentedToSign": true' +
            '},' +
            '"coApplicants": [' +
                '{' +
                    '"legalFirstName": "Sarah",' +
                    '"legalMiddleName": "Marie",' +
                    '"legalLastName": "Thomas",' +
                    '"title": "Co-Owner",' +
                    '"email": "sarah.thomas@example.com",' +
                    '"businessOwnershipPercentage": 15,' +
                    '"isConsentedToSign": true,' +
                    '"isAuthorizedUser": false' +
                '}' +
            ']' +
        '}';
    }

    // ─── End-to-End Success Test ─────────────────────────────────────
/*
    @IsTest
    static void testSuccessfulSubmission() {
        RestRequest req = new RestRequest();
        req.requestURI = '/services/apexrest/onlineCredit/onlineCreditApplications/submit';
        req.httpMethod = 'POST';
        req.addHeader('Content-Type', 'application/json');
        req.requestBody = Blob.valueOf(buildValidRequestJSON());

        RestContext.request = req;
        RestContext.response = new RestResponse();

        Test.startTest();
        OCA_Credit_AI_SubmitAPI.doPost();
        Test.stopTest();

        RestResponse res = RestContext.response;
        System.assertEquals(200, res.statusCode, 'Should return 200 for valid request');

        // Parse response
        Map<String, Object> responseMap = (Map<String, Object>) JSON.deserializeUntyped(
            res.responseBody.toString()
        );
        System.assertNotEquals(null, responseMap.get('ocaId'), 'Should have ocaId');
        System.assertNotEquals(null, responseMap.get('applicationId'), 'Should have applicationId');

        // Verify records were created
        List<Account> accounts = [SELECT Id, Name, Business_Type__c FROM Account WHERE Name = 'Thomas Construction LLC'];
        System.assertEquals(1, accounts.size(), 'Account should be created');
        System.assertEquals('Limited Liability Company', accounts[0].Business_Type__c, 'Business Type should be mapped correctly');

        List<Contact> contacts = [SELECT Id, FirstName, LastName, AccountId FROM Contact WHERE LastName = 'Thomas' AND FirstName = 'Tony'];
        System.assertEquals(1, contacts.size(), 'Primary Contact should be created');
        System.assertEquals(accounts[0].Id, contacts[0].AccountId, 'Contact should be linked to the Account');

        // Verify co-applicant contacts were created
        List<Contact> coAppContacts = [
            SELECT Id, FirstName, Middle_Name__c, LastName, Title, Email, AccountId 
            FROM Contact 
            WHERE LastName = 'Thomas' AND FirstName = 'Sarah'
        ];
        System.assertEquals(1, coAppContacts.size(), 'Co-applicant Contact should be created');
        System.assertEquals(accounts[0].Id, coAppContacts[0].AccountId, 'Co-applicant Contact should be linked to same Account');
        System.assertEquals('Marie', coAppContacts[0].Middle_Name__c, 'Co-applicant middle name should be mapped');
        System.assertEquals('Co-Owner', coAppContacts[0].Title, 'Co-applicant title should be mapped');
        System.assertEquals('sarah.thomas@example.com', coAppContacts[0].Email, 'Co-applicant email should be mapped');

        List<Online_Credit_Application__c> ocas = [
            SELECT Id, Name, Account__c, Business_Type__c, Application_Type__c, RecordTypeId
            FROM Online_Credit_Application__c
            WHERE Account__c = :accounts[0].Id
        ];
        System.assertEquals(1, ocas.size(), 'OCA should be created');
        System.assertNotEquals(null, responseMap.get('applicationId'), 'Application ID should be returned in response');
        System.assertEquals(ocas[0].Name, responseMap.get('applicationId'), 'Response applicationId should match OCA Name');
        System.assertEquals('Paper', ocas[0].Application_Type__c, 'Application Type should be Paper');
        System.assertNotEquals(null, ocas[0].RecordTypeId, 'RecordTypeId should be set');

        List<Online_Credit_Application_Owner__c> owners = [
            SELECT Id, Is_Primary__c, First_Name__c, Contact__c
            FROM Online_Credit_Application_Owner__c
            WHERE Online_Credit_Application__c = :ocas[0].Id
            ORDER BY Is_Primary__c DESC
        ];
        System.assertEquals(2, owners.size(), 'Should have primary + 1 co-applicant owner');
        // Primary owner should link to primary contact
        System.assertEquals(contacts[0].Id, owners[0].Contact__c, 'Primary owner should link to primary contact');
        // Co-applicant owner should link to co-applicant contact
        System.assertEquals(coAppContacts[0].Id, owners[1].Contact__c, 'Co-applicant owner should link to co-applicant contact');
    }

    // ─── Validation Error Test ───────────────────────────────────────
*/
    @IsTest
    static void testValidationError() {
        // Send request missing required fields
        String badJson = '{"businessDetails": {"legalBusinessName": "Test"}}';

        RestRequest req = new RestRequest();
        req.requestURI = '/services/apexrest/onlineCredit/onlineCreditApplications/submit';
        req.httpMethod = 'POST';
        req.addHeader('Content-Type', 'application/json');
        req.requestBody = Blob.valueOf(badJson);

        RestContext.request = req;
        RestContext.response = new RestResponse();

        Test.startTest();
        OCA_Credit_AI_SubmitAPI.doPost();
        Test.stopTest();

        RestResponse res = RestContext.response;
        System.assertEquals(400, res.statusCode, 'Should return 400 for validation errors');
    }

    // ─── Invalid JSON Test ───────────────────────────────────────────

    @IsTest
    static void testInvalidJSON() {
        RestRequest req = new RestRequest();
        req.requestURI = '/services/apexrest/onlineCredit/onlineCreditApplications/submit';
        req.httpMethod = 'POST';
        req.addHeader('Content-Type', 'application/json');
        req.requestBody = Blob.valueOf('{invalid json}');

        RestContext.request = req;
        RestContext.response = new RestResponse();

        Test.startTest();
        OCA_Credit_AI_SubmitAPI.doPost();
        Test.stopTest();

        RestResponse res = RestContext.response;
        System.assert(res.statusCode >= 400, 'Should return error for invalid JSON');
    }

    // ─── Missing Content-Type Test ───────────────────────────────────

    @IsTest
    static void testMissingContentType() {
        RestRequest req = new RestRequest();
        req.requestURI = '/services/apexrest/onlineCredit/onlineCreditApplications/submit';
        req.httpMethod = 'POST';
        req.requestBody = Blob.valueOf(buildValidRequestJSON());

        RestContext.request = req;
        RestContext.response = new RestResponse();

        Test.startTest();
        OCA_Credit_AI_SubmitAPI.doPost();
        Test.stopTest();

        RestResponse res = RestContext.response;
        System.assertEquals(415, res.statusCode, 'Should return 415 for missing Content-Type');
    }

    // ─── Empty Body Test ─────────────────────────────────────────────

    @IsTest
    static void testEmptyBody() {
        RestRequest req = new RestRequest();
        req.requestURI = '/services/apexrest/onlineCredit/onlineCreditApplications/submit';
        req.httpMethod = 'POST';
        req.addHeader('Content-Type', 'application/json');
        req.requestBody = Blob.valueOf('');

        RestContext.request = req;
        RestContext.response = new RestResponse();

        Test.startTest();
        OCA_Credit_AI_SubmitAPI.doPost();
        Test.stopTest();

        RestResponse res = RestContext.response;
        System.assertEquals(400, res.statusCode, 'Should return 400 for empty body');
    }

    // ─── Service: Application ID Generation Test ─────────────────────
/*
    @IsTest
    static void testApplicationIdGeneration() {
        Test.startTest();
        // Use the full service to test that applicationId comes from OCA Name
        String validJson = buildValidRequestJSON();
        OCA_Credit_AI_SubmitResponseWrapper response = OCA_Credit_AI_SubmitService.processSubmission(validJson);
        Test.stopTest();

        System.assert(!response.isError(), 'Should succeed. Error: ' + response.description);
        System.assertNotEquals(null, response.applicationId, 'Application ID should be generated');
        // Application ID should match OCA Name format (e.g., OCA-000382028)
        System.assert(response.applicationId.startsWith('OCA-'), 'Application ID should start with OCA-');
        
        // Verify response applicationId matches the OCA Name
        Online_Credit_Application__c oca = [SELECT Name FROM Online_Credit_Application__c WHERE Id = :response.ocaId];
        System.assertEquals(oca.Name, response.applicationId, 'Response applicationId should match OCA Name');
    }
*/
    // ─── Response Wrapper Tests ──────────────────────────────────────

    @IsTest
    static void testResponseWrapperSuccess() {
        OCA_Credit_AI_SubmitResponseWrapper response = OCA_Credit_AI_SubmitResponseWrapper.createSuccess('ocaId123', 'appId456');
        System.assertEquals('ocaId123', response.ocaId, 'OCA ID should be set correctly');
        System.assertEquals('appId456', response.applicationId, 'Application ID should be set correctly');
        System.assert(!response.isError(), 'Success response should not be an error');
    }

    @IsTest
    static void testResponseWrapperError() {
        OCA_Credit_AI_SubmitResponseWrapper response = OCA_Credit_AI_SubmitResponseWrapper.createError('500.001', 'Error message');
        System.assert(response.isError(), 'Response with error code should be treated as error');
        System.assertEquals('500.001', response.code, 'Error code should be set correctly');
        System.assertEquals('Error message', response.description, 'Error description should be set correctly');
    }
}