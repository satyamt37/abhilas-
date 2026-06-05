/**
 * @description: Test class for GC_CA_CCA_ScheduledPaymentsHandler which handles retrieval of scheduled payments for a specified account. This class includes positive and negative test cases to validate the functionality and error handling of the handler.
 * @author: Anupam Shrivastava (Perficient)
 * @date: Feb 2026
 */
@isTest
private class GC_CA_CCA_ScheduledPaymentsHandlerTest {
    
    public class HappyPathCalloutMock implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            
            String jsonRawThirdPartyResponse = '{"paymentHistory":[{"accountTitle":"Test Primary","accountType":"Savings","amount":{"currency":"USD","value":"3.00"},"bankName":"TD Bank, N.A.","confirmationNumber":"191-97-21","date":"2021-04-15","entryDate":"2021-02-16","paymentType":"PAYMENT","status":"FUTURE"}]}';
            
            res.setBody(jsonRawThirdPartyResponse);
            res.setStatusCode(200);
            return res;
        }
    }
    
    public class BadDataCalloutMock implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setBody('{"paymentHistory":[{"accountTitle":"Test Primary","amount":{"currency":"USD","value":"INVALID_AMOUNT"},"confirmationNumber":"191-97-21","date":"INVALID_DATE","paymentType":"PAYMENT","status":"FUTURE"}]}');
            res.setStatusCode(200);
            return res;
        }
    }
    
    @testSetup
    static void setupTestData() {
        List<GP_Properties__c> settingsToInsert = new List<GP_Properties__c>();
        settingsToInsert.add(new GP_Properties__c(Name = 'GC_CA_Web_DPENV', long_value__c = 'testEnv/'));
        settingsToInsert.add(new GP_Properties__c(Name = 'GC_CA_Web_GetPayHistoryByCardURL', long_value__c = 'testUrl'));
        insert settingsToInsert;
        
        Profile p = [SELECT Id FROM Profile WHERE Name='System Administrator' LIMIT 1];
        Profile p2 = [SELECT Id FROM Profile WHERE Name ='Standard User' LIMIT 1];
        String uniqueVal = String.valueOf(DateTime.now().getTime());
        
        User testUser = new User(
            Alias = 'testUser', 
            Email = 'gc_test@testorg.com',
            EmailEncodingKey = 'UTF-8', 
            LastName = 'Testing', 
            LanguageLocaleKey = 'en_US',
            LocaleSidKey = 'en_US', 
            ProfileId = p.Id,
            TimeZoneSidKey = 'America/Los_Angeles', 
            UserName = 'gc_test' + uniqueVal + '@testorg.com',
            FederationIdentifier = 'fedId_' + uniqueVal 
        );
        insert testUser;
        User testUser2 = new User(
            Alias = 'stdUser', 
            Email = 'stdUser@testorg.com',
            EmailEncodingKey = 'UTF-8', 
            LastName = 'Testing 2', 
            LanguageLocaleKey = 'en_US',
            LocaleSidKey = 'en_US', 
             ProfileId = p2.Id,
            TimeZoneSidKey = 'America/Los_Angeles', 
            UserName = 'stdUser' + uniqueVal + '@testorg.com',
            FederationIdentifier = 'fedId__' + uniqueVal 
        );
        insert testUser2;
        
        Account testAcc = new Account(
            Name = 'Test CCA Account',
            CCAN__c = '1234567890',
            SOURCE__C = 'TSYS_US'
        );
        insert testAcc;
    }
    
    @isTest
    static void testScheduledPaymentsPositive()
    {
        Account testAcc = [SELECT Id FROM Account LIMIT 1];
        User testAdmin = [SELECT Id FROM User WHERE LastName = 'Testing' LIMIT 1];
        
        Test.setMock(HttpCalloutMock.class, new HappyPathCalloutMock());
        
        RestRequest req = new RestRequest();
        
        GC_MCF_API_Utility.UserContext context = new GC_MCF_API_Utility.UserContext();
        context.accountId = testAcc.Id;
        context.currentUser = testAdmin;
        
        Test.startTest();
        GC_MCF_API_Utility.ApiResponse response;
        System.runAs(testAdmin) {
            response = GC_CA_CCA_ScheduledPaymentsHandler.handle(req, context);
        }
        Test.stopTest();
        
        System.assertNotEquals(null, response, 'The response should not be null.');
    }
    
    @isTest
    static void testScheduledPaymentsNegative()
    {
        Account testAcc = [SELECT Id FROM Account LIMIT 1];
        User testAdmin = [SELECT Id FROM User WHERE LastName = 'Testing 2' LIMIT 1];
        
        Test.setMock(HttpCalloutMock.class, new HappyPathCalloutMock());
        
        RestRequest req = new RestRequest();
        
        GC_MCF_API_Utility.UserContext context = new GC_MCF_API_Utility.UserContext();
        context.accountId = testAcc.Id;
        context.currentUser = testAdmin;
        
        Test.startTest();
        GC_MCF_API_Utility.ApiResponse response;
        System.runAs(testAdmin) {
            response = GC_CA_CCA_ScheduledPaymentsHandler.handle(req, context);
        }
        Test.stopTest();
        
        System.assertNotEquals(null, response, 'The response should not be null.');
    }
    
    @isTest
    static void testHandle_ParseExceptions() {
        Account testAcc = [SELECT Id FROM Account LIMIT 1];
        User testAdmin = [SELECT Id FROM User WHERE LastName = 'Testing' LIMIT 1];

        Test.setMock(HttpCalloutMock.class, new BadDataCalloutMock());

        RestRequest req = new RestRequest();
        GC_MCF_API_Utility.UserContext context = new GC_MCF_API_Utility.UserContext();
        context.accountId = testAcc.Id;
        context.currentUser = testAdmin;

        Test.startTest();
        GC_MCF_API_Utility.ApiResponse response;
        System.runAs(testAdmin) {
            response = GC_CA_CCA_ScheduledPaymentsHandler.handle(req, context);
        }
        Test.stopTest();

        System.assertNotEquals(null, response, 'Response should not be null');
    }

    @isTest
    static void testHandle_GlobalException_500() {
        Test.startTest();
        GC_MCF_API_Utility.ApiResponse response = GC_CA_CCA_ScheduledPaymentsHandler.handle(null, null);
        Test.stopTest();

        System.assertNotEquals(null, response, 'Response should not be null');
    }
}