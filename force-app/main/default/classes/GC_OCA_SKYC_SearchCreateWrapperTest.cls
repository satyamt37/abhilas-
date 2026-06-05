/*
***********************************************************************
Apex Class Name    : GC_OCA_SKYC_SearchCreateWrapperTest
Created Date       : Oct 07, 2025
@description       : Task - 81491
@author            : Aishwarya Chinchkhede
Modification Log:
Ver   Date         	Author                               Modification
1.0   Oct 07, 2025  Aishwarya C                        Initial Version
***********************************************************************
*/
@isTest
private class GC_OCA_SKYC_SearchCreateWrapperTest {
    
    // Mock class for HTTP callout
    private class MockSKYCCallout implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setStatusCode(200);
            res.setBody('{' +
                '"transactionId": "OCA-000267258",' +
                '"matchRank": "1",' +
                '"applicationId": "4927-8225-7470-8910",' +
                '"treeURL": "https://blue-uat.simplekyc.com/",' +
                '"isSuccess": "true",' +
                '"status": {' +
                    '"statusCode": "200",' +
                    '"message": "OK. New application created successfully",' +
                    '"severity": "INFO"' +
                '}' +
            '}');
            return res;
        }
    }

    @isTest
    static void testSkycCalloutAsyncSuccess() {
        // Setup test data
        Account acc = new Account(Name='Test Account', ShippingState='INBA', ShippingCountry='AU', Account_AR_State__c='IN');
        insert acc;

        Online_Credit_Application__c oca = new Online_Credit_Application__c(
            Federal_Tax_ID_Number__c='123456789',
            Account__c=acc.Id
        );
        insert oca;
		
        Online_Credit_Application_Owner__c owner = new Online_Credit_Application_Owner__c(
            Online_Credit_Application__c = oca.Id
        );
        insert owner;
        
        OCA_Decision__c decision = new OCA_Decision__c(
            OCA__c=oca.Id
        );
        insert decision;
        
        GP_Properties__c envProp = new GP_Properties__c(Name='GC_CA_Web_CLEARID_DPENV', long_value__c='/env/');
        GP_Properties__c urlProp = new GP_Properties__c(Name='GC_OCA_Web_SKYC_URL', long_value__c='create');
        insert new List<GP_Properties__c>{envProp, urlProp};

        Test.setMock(HttpCalloutMock.class, new MockSKYCCallout());

        Test.startTest();
        GC_OCA_SKYC_SearchCreateWrapper.skycCalloutAsync(oca.Id, oca.Name, owner.Id);
        Test.stopTest();

        OCA_Decision__c updatedDecision = [SELECT ExternalApplicationID__c FROM OCA_Decision__c WHERE Id = :decision.Id];
        System.assertEquals('4927-8225-7470-8910', updatedDecision.ExternalApplicationID__c);
    }
    @IsTest
   static void testResponseWrapperParseMethod() {
       String jsonBody = '{' +
           '"transactionId": "OCA-0001",' +
           '"matchRank": "1",' +
           '"applicationId": "4927-8225-7470-8910",' +
           '"treeURL": "https://blue-uat.simplekyc.com/",' +
           '"isSuccess": "true",' +
           '"status": {' +
               '"statusCode": "200",' +
               '"message": "OK. New application created successfully",' +
               '"severity": "INFO"' +
           '}' +
       '}';
       GC_OCA_SKYC_SearchCreateResponseWrapper resp = GC_OCA_SKYC_SearchCreateResponseWrapper.parse(jsonBody);
       // Assertions
       System.assertEquals('OCA-0001', resp.transactionId);
       System.assertEquals('200', resp.status.statusCode);
       System.assertEquals('INFO', resp.status.severity);
   }
 }