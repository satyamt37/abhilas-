@isTest
public class GC_OCA_BusinessVerificationCalloutTest {

    // Mock HTTP Response class
    private class BusinessVerificationMock implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setBody('{' +
                '"status": {"statusCode": "200"},' +
                '"commercialBusinessVerificationReport": {' +
                    '"verificationStatus": "VERIFIED",' +
                    '"businessRegistration": {"corporateStatus": "ACTIVE"}' +
                '}' +
            '}');
            res.setStatusCode(200);
            return res;
        }
    }

    @testSetup
    static void setupTestData() {
        // Simulate property settings
        GP_Properties__c prop1 = new GP_Properties__c(Name='GC_CA_Web_CredEIDCallOut', long_value__c='/PRE');
        GP_Properties__c prop2 = new GP_Properties__c(Name='GC_CA_Web_Business_KYB_Endpoint', long_value__c='/verifybusinesskyb');
        insert new List<GP_Properties__c>{ prop1, prop2 };
    }

    @isTest
    static void testBusinessVerificationCallout() {
        Test.setMock(HttpCalloutMock.class, new BusinessVerificationMock());
        
         User testUser = [SELECT Id, Email, ContactId FROM User WHERE Profile.Name = 'FPD-Global Portal Manager Overage' And IsActive = true limit 1];
         Online_Credit_Application__c oca = GC_OCA_TestDataGenerator.getOCARecord();
         Account testAcc =  [SELECT Id from Account LIMIT 1];
         Contact testCont =  [Select Id FROM Contact LIMIT 1];
         Online_Credit_Application_Owner__c Owner = GC_OCA_TestDataGenerator.createOwner(oca.Id, testCont.Id, true);
         List<Online_Credit_Application_Owner__c> ocaOwner = [SELECT Id FROM Online_Credit_Application_Owner__c WHERE Online_Credit_Application__c = :oca.Id];       	

        Test.startTest();
        GC_OCA_BusinessVerifyResponseWrapper response = GC_OCA_BusinessVerificationCallout.businessVerificationCallout(oca, ocaOwner,'someSettings', 'GC_OCA_EQF_Business_Verification');
        Map<String, String> statusMap = GC_OCA_BusinessVerificationCallout.checkStatusCode(response);
        Test.stopTest();

        System.assertNotEquals(null, response);
        System.assertEquals('VERIFIED', statusMap.get('verification_status'));
        System.assertEquals('200', statusMap.get('status_code'));
        System.assertEquals('Active', statusMap.get('sos_status'));
    }

    @isTest
    static void testBodyGeneration() {
        // Get OCA record
         Online_Credit_Application__c oca = GC_OCA_TestDataGenerator.getOCARecord();
         Account testAcc =  [SELECT Id from Account LIMIT 1];
         Contact testCont =  [Select Id FROM Contact LIMIT 1];
         Online_Credit_Application_Owner__c Owner = GC_OCA_TestDataGenerator.createOwner(oca.Id, testCont.Id, true);       
         List<Online_Credit_Application_Owner__c> ocaOwner = [SELECT Id FROM Online_Credit_Application_Owner__c WHERE Online_Credit_Application__c = :oca.Id];       	

        String body = GC_OCA_BusinessVerificationCallout.GC_OCA_BusinessVerificationCalloutbody(oca,ocaOwner, 'someSettings', 'GC_OCA_EQF_Business_Verification');
        System.debug('Generated Request Body: ' + body);
        System.assert(body.contains('businessName'));
        System.assert(body.contains('addressLine1'));
        System.assert(body.contains('identityNumber'));
    }
}