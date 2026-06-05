@isTest
public class GC_OCA_DitKountCalloutTest {
    
    @testSetup
    static void setupTestData() {
        GP_Properties__c envProperty = new GP_Properties__c(
            Name = 'GC_CA_Web_CredEIDCallOut',
            long_value__c = '/test/env'
        );
        insert envProperty;
        
        GP_Properties__c endpointProperty = new GP_Properties__c(
            Name = 'GC_CA_DIT_Kount_Endpoint',
            long_value__c = '/dit/kount/endpoint'
        );
        insert endpointProperty;
        
        Account testAccount = new Account(
            Name = 'Test Account'
        );
        insert testAccount;
        
        Contact testContact = new Contact(
            FirstName = 'TestFirst',
            LastName = 'TestLast',
            Email = 'test.user@testdomain.com',
            MailingStreet = '123 Test St',
            MailingCity = 'Test City',
            MailingState = 'CA',
            MailingPostalCode = '12345',
            MailingCountry = 'US',
            MobilePhone = '5551234567'
        );
        insert testContact;
        
        Online_Credit_Application__c testOCA = new Online_Credit_Application__c(
            Account__c = testAccount.Id,
            Business_Contact__c = testContact.Id,
            Primary_Applicant_Email__c = 'test.primary@testdomain.com'
        );
        insert testOCA;
        
        Online_Credit_Application_Owner__c testOwner = new Online_Credit_Application_Owner__c(
            Online_Credit_Application__c = testOCA.Id,
            Date_of_Birth__c = '1990-01-15',
            Social_Security_Number__c = '999999999',
            Business_Email__c = 'test.owner@testdomain.com'
        );
        insert testOwner;
    }
    
    @isTest
    static void testDitKountCallout_Success() {
        Online_Credit_Application__c testOCA = [SELECT Id, Name, Account__c, Business_Contact__c, Business_Contact__r.FirstName, 
                                                Business_Contact__r.LastName, Business_Contact__r.Email, Business_Contact__r.MailingStreet,
                                                Business_Contact__r.MailingCity, Business_Contact__r.MailingState, Business_Contact__r.MailingPostalCode,
                                                Business_Contact__r.MailingCountry, Business_Contact__r.MobilePhone, Business_Contact__r.Mobile_Country_Code__c,
                                                Primary_Applicant_Email__c FROM Online_Credit_Application__c LIMIT 1];
        
        List<Online_Credit_Application_Owner__c> ownerList = [SELECT Id, Date_of_Birth__c, Social_Security_Number__c, Business_Email__c 
                                                              FROM Online_Credit_Application_Owner__c LIMIT 1];
        
        String mockResponseBody = '{"status":{"statusCode":"200"},"ditDecision":"Approve","kountDecision":"ALLOW","correlationId":"test-correlation-id"}';
        
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator(200, mockResponseBody));
        
        Test.startTest();
        GC_OCA_DITKountResponseWrapper response = GC_OCA_DitKountCallout.ditKountCallout(
            testOCA, 
            ownerList, 
            'test-settings', 
            'test-component', 
            'test-session-id', 
            '1990-01-15', 
            '999999999',
            'TestFirst',        // ownerFirstname
            'TestLast',         // ownerLastname
            'US',               // ownermailingCountry
            '123 Test St',      // ownermailingStreet
            'Test City',        // ownermailingCity
            'CA',               // ownermailingState
            '12345'             // ownermailingPostal
        );
        Test.stopTest();
        
        System.assertNotEquals(null, response);
        System.assertEquals('200', response.status.statusCode);
        System.assertEquals('Approve', response.ditDecision);
        System.assertEquals('ALLOW', response.kountDecision);
    }
    
    @isTest
    static void testDitKountCallout_GuestUser() {
        Online_Credit_Application__c testOCA = [SELECT Id, Name, Account__c, Business_Contact__c, Business_Contact__r.FirstName, 
                                                Business_Contact__r.LastName, Business_Contact__r.Email, Business_Contact__r.MailingStreet,
                                                Business_Contact__r.MailingCity, Business_Contact__r.MailingState, Business_Contact__r.MailingPostalCode,
                                                Business_Contact__r.MailingCountry, Business_Contact__r.MobilePhone, Business_Contact__r.Mobile_Country_Code__c,
                                                Primary_Applicant_Email__c FROM Online_Credit_Application__c LIMIT 1];
        
        List<Online_Credit_Application_Owner__c> ownerList = [SELECT Id, Date_of_Birth__c, Social_Security_Number__c, Business_Email__c 
                                                              FROM Online_Credit_Application_Owner__c LIMIT 1];
        
        String mockResponseBody = '{"status":{"statusCode":"200"},"ditDecision":"Deny","kountDecision":"BLOCK"}';
        
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator(200, mockResponseBody));
        
        Test.startTest();
        GC_OCA_DITKountResponseWrapper response = GC_OCA_DitKountCallout.ditKountCallout(
            testOCA, 
            ownerList, 
            'test-settings', 
            'test-component', 
            'test-session-id', 
            '1990-01-15', 
            '999999999',
            'GuestFirst',       // ownerFirstname
            'GuestLast',        // ownerLastname
            'US',               // ownermailingCountry
            '456 Guest Ave',    // ownermailingStreet
            'Guest City',       // ownermailingCity
            'NY',               // ownermailingState
            '54321'             // ownermailingPostal
        );
        Test.stopTest();
        
        System.assertNotEquals(null, response);
    }
    
    @isTest
    static void testDitKountCallout_ErrorResponse() {
        Online_Credit_Application__c testOCA = [SELECT Id, Name, Account__c, Business_Contact__c, Business_Contact__r.FirstName, 
                                                Business_Contact__r.LastName, Business_Contact__r.Email, Business_Contact__r.MailingStreet,
                                                Business_Contact__r.MailingCity, Business_Contact__r.MailingState, Business_Contact__r.MailingPostalCode,
                                                Business_Contact__r.MailingCountry, Business_Contact__r.MobilePhone, Business_Contact__r.Mobile_Country_Code__c,
                                                Primary_Applicant_Email__c FROM Online_Credit_Application__c LIMIT 1];
        
        List<Online_Credit_Application_Owner__c> ownerList = [SELECT Id, Date_of_Birth__c, Social_Security_Number__c, Business_Email__c 
                                                              FROM Online_Credit_Application_Owner__c LIMIT 1];
        
        String mockResponseBody = '{"status":{"statusCode":"500"},"errorMessage":"Service unavailable"}';
        
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator(500, mockResponseBody));
        
        Test.startTest();
        GC_OCA_DITKountResponseWrapper response = GC_OCA_DitKountCallout.ditKountCallout(
            testOCA, 
            ownerList, 
            'test-settings', 
            'test-component', 
            'test-session-id', 
            '1990-01-15', 
            '999999999',
            'TestFirst',        // ownerFirstname
            'TestLast',         // ownerLastname
            'US',               // ownermailingCountry
            '123 Test St',      // ownermailingStreet
            'Test City',        // ownermailingCity
            'CA',               // ownermailingState
            '12345'             // ownermailingPostal
        );
        Test.stopTest();
        
        System.assertNotEquals(null, response);
        System.assertEquals('500', response.status.statusCode);
    }
    
    @isTest
    static void testGenerateCorrelationId() {
        Test.startTest();
        String correlationId1 = GC_OCA_DitKountCallout.generateCorrelationId();
        String correlationId2 = GC_OCA_DitKountCallout.generateCorrelationId();
        Test.stopTest();
        
        System.assertNotEquals(null, correlationId1);
        System.assertNotEquals(null, correlationId2);
        System.assertNotEquals(correlationId1, correlationId2);
        System.assert(correlationId1.length() > 0);
    }
    
    @isTest
    static void testGC_OCA_DITKountCalloutbody_WithAllData() {
        Online_Credit_Application__c testOCA = [SELECT Id, Name, Account__c, Business_Contact__c, Business_Contact__r.FirstName, 
                                                Business_Contact__r.LastName, Business_Contact__r.Email, Business_Contact__r.MailingStreet,
                                                Business_Contact__r.MailingCity, Business_Contact__r.MailingState, Business_Contact__r.MailingPostalCode,
                                                Business_Contact__r.MailingCountry, Business_Contact__r.MobilePhone, Business_Contact__r.Mobile_Country_Code__c,
                                                Primary_Applicant_Email__c FROM Online_Credit_Application__c LIMIT 1];
        
        List<Online_Credit_Application_Owner__c> ownerList = [SELECT Id, Date_of_Birth__c, Social_Security_Number__c, Business_Email__c 
                                                              FROM Online_Credit_Application_Owner__c LIMIT 1];
        
        Test.startTest();
        String requestBody = GC_OCA_DitKountCallout.GC_OCA_DITKountCalloutbody(
            testOCA, 
            ownerList, 
            'test-settings', 
            'test-component', 
            'test-session-id', 
            '1990-01-15', 
            '999999999',
            'TestFirst',        // ownerFirstname
            'TestLast',         // ownerLastname
            'US',               // ownermailingCountry
            '123 Test St',      // ownermailingStreet
            'Test City',        // ownermailingCity
            'CA',               // ownermailingState
            '12345'             // ownermailingPostal
        );
        Test.stopTest();
        
        System.assertNotEquals(null, requestBody);
        System.assert(requestBody.length() > 0);
        System.assert(requestBody.contains('caterpillar'));
        System.assert(requestBody.contains('ditenhanced'));
        System.assert(requestBody.contains('TestFirst'));
        System.assert(requestBody.contains('TestLast'));
    }
    
    @isTest
    static void testGC_OCA_DITKountCalloutbody_WithNullValues() {
        Online_Credit_Application__c testOCA = [SELECT Id, Name, Account__c, Business_Contact__c, Business_Contact__r.FirstName, 
                                                Business_Contact__r.LastName, Business_Contact__r.Email, Business_Contact__r.MailingStreet,
                                                Business_Contact__r.MailingCity, Business_Contact__r.MailingState, Business_Contact__r.MailingPostalCode,
                                                Business_Contact__r.MailingCountry, Business_Contact__r.MobilePhone, Business_Contact__r.Mobile_Country_Code__c,
                                                Primary_Applicant_Email__c FROM Online_Credit_Application__c LIMIT 1];
        
        List<Online_Credit_Application_Owner__c> ownerList = [SELECT Id, Date_of_Birth__c, Social_Security_Number__c, Business_Email__c 
                                                              FROM Online_Credit_Application_Owner__c LIMIT 1];
        
        ownerList[0].Social_Security_Number__c = null;
        
        Test.startTest();
        String requestBody = GC_OCA_DitKountCallout.GC_OCA_DITKountCalloutbody(
            testOCA, 
            ownerList, 
            'test-settings', 
            'test-component', 
            'test-session-id', 
            null,
            null,
            null,               // ownerFirstname
            null,               // ownerLastname
            null,               // ownermailingCountry
            null,               // ownermailingStreet
            null,               // ownermailingCity
            null,               // ownermailingState
            null                // ownermailingPostal
        );
        Test.stopTest();
        
        System.assertNotEquals(null, requestBody);
        System.assert(requestBody.length() > 0);
    }
    
    @isTest
    static void testCheckStatusCode_WithAllValues() {
        GC_OCA_DITKountResponseWrapper response = new GC_OCA_DITKountResponseWrapper();
        response.ditDecision = 'Approve';
        response.kountDecision = 'ALLOW';
        response.status = new GC_OCA_DITKountResponseWrapper.Status();
        response.status.statusCode = '200';
        
        Test.startTest();
        Map<String, String> statusMap = GC_OCA_DitKountCallout.checkStatusCode(response);
        Test.stopTest();
        
        System.assertEquals(3, statusMap.size(), 'Status map should have 3 entries');
        System.assertEquals('Approve', statusMap.get('dit_decision'), 'DIT decision should be Approve');
        System.assertEquals('ALLOW', statusMap.get('kount_decision'), 'Kount decision should be ALLOW');
        System.assertEquals('200', statusMap.get('status_code'), 'Status code should be 200');
    }
    
    @isTest
    static void testCheckStatusCode_WithNullValues() {
        Test.startTest();
        Map<String, String> statusMap1 = GC_OCA_DitKountCallout.checkStatusCode(null);
        Test.stopTest();
        
        System.assertEquals(0, statusMap1.size());
        
        GC_OCA_DITKountResponseWrapper response = new GC_OCA_DITKountResponseWrapper();
        response.ditDecision = 'Approve';
        response.kountDecision = 'ALLOW';
        response.status = null;
        
        Map<String, String> statusMap2 = GC_OCA_DitKountCallout.checkStatusCode(response);
        
        System.assertEquals(0, statusMap2.size());
    }
    
    @isTest
    static void testParse_ValidJson() {
        String jsonResponse = '{"status":{"statusCode":"200"},"ditDecision":"Approve","kountDecision":"ALLOW","correlationId":"test-id"}';
        
        Test.startTest();
        GC_OCA_DITKountResponseWrapper response = GC_OCA_DitKountCallout.parse(jsonResponse);
        Test.stopTest();
        
        System.assertNotEquals(null, response, 'Response should not be null');
        System.assertEquals('200', response.status.statusCode, 'Status code should be 200');
        System.assertEquals('Approve', response.ditDecision, 'DIT decision should be Approve');
        System.assertEquals('ALLOW', response.kountDecision, 'Kount decision should be ALLOW');
    }
    
    // Mock HTTP Response Generator
    public class MockHttpResponseGenerator implements HttpCalloutMock {
        private Integer statusCode;
        private String responseBody;
        
        public MockHttpResponseGenerator(Integer statusCode, String responseBody) {
            this.statusCode = statusCode;
            this.responseBody = responseBody;
        }
        
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(statusCode);
            res.setBody(responseBody);
            res.setHeader('Content-Type', 'application/json');
            return res;
        }
    }
}