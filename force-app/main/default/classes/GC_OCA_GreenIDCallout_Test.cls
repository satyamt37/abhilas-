/*
***********************************************************************
Apex Class Name    : GC_OCA_GreenIDCallout_Test
Created Date       : Oct 10, 2025
@description       : US-65062
@author            : Spandana Shekar
Modification Log:
Ver   Date            Author                               Modification
1.0   10-10-2025   Spandana Shekar                        Initial Version
***********************************************************************
*/
@isTest
public class GC_OCA_GreenIDCallout_Test {
    // Mock class for HTTP callout
    private class MockGreenIdCCallout implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setStatusCode(200);
            res.setBody('{' +
                        '"transactionId": "OCA-000267258",' +
                        '"applicationId": "4927-8225-7470-8910",' +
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
    static void testGreenIdCalloutAsyncSuccess() {
        // Setup test data
        Account acc = new Account(Name='Test Account', ShippingState='INBA', ShippingCountry='AU', Account_AR_State__c='IN');
        insert acc;
        
        Online_Credit_Application__c oca = new Online_Credit_Application__c(
            Federal_Tax_ID_Number__c='123456789',
            Account__c=acc.Id
        );
        insert oca;
        Contact con = New Contact(AccountId = acc.Id, MailingState = 'AUTest',MailingCountry='AU',
                                 firstname ='Con',LastName = 'Test', email='test12345@test.com');
        insert con;
        Online_Credit_Application_Owner__c owner = new Online_Credit_Application_Owner__c(
            Online_Credit_Application__c = oca.Id,
            Contact__c = con.Id
        );
        insert owner;
        GP_Properties__c envProp = new GP_Properties__c(Name='GC_OCA_Web_GreenID_PRE', long_value__c='/env/');
        GP_Properties__c urlProp = new GP_Properties__c(Name='GC_OCA_Web_GreenID_URL', long_value__c='create');
        insert new List<GP_Properties__c>{envProp, urlProp};

        Test.setMock(HttpCalloutMock.class, new MockGreenIdCCallout());
        
        Test.startTest();
        System.enqueueJob(new GC_OCA_GreenIDCallout(oca.Id, owner.Id));
       // GC_OCA_GreenIDCallout.greenIdCalloutAsync(oca.Id, owner.Id);
        Test.stopTest();
    }
}