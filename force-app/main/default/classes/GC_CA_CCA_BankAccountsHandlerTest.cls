/**
 * @description: Test class for GC_CA_CCA_BankAccountsHandler which handles retrieval of payment accounts for a specified account. This class includes positive and negative test cases to validate the functionality and error handling of the handler.
 * @author: Anupam Shrivastava (Perficient)
 * @date: Feb 2026
 */
@isTest
private class GC_CA_CCA_BankAccountsHandlerTest {

    private class GetPayorsSuccessMock implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setStatusCode(200); 
            
            String jsonBody = '{"payors": [{' +
                '"routingNumber": "123456789",' +
                '"address": {"city": "Bhopal", "postalCode": "462001", "stateProvince": "MP", "line1": "123 Tech Lane"},' +
                '"accountTitle": "Test Primary",' +
                '"accountType": "CHECKING",' +
                '"name": "Test User",' +
                '"bankName": "Bank of Perficient",' +
                '"isBusinessAccount": true,' + 
                '"accountNumber": "98787681"' +
            '}]}';
            
            res.setBody(jsonBody);
            return res;
        }
    }

    private class GetPayorsFailedMock implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setStatusCode(200); 
            
            String jsonBody = '';
            
            res.setBody(jsonBody);
            return res;
        }
    }

    @TestSetup
    static void setupTestData() {
        List<GP_Properties__c> props = new List<GP_Properties__c>();
        props.add(new GP_Properties__c(Name = 'GC_CA_Web_DPENV', long_value__c = '/env'));
        props.add(new GP_Properties__c(Name = 'GC_CA_Web_RetrPayorsByPmtSrcURL', long_value__c = '/getPayors'));
        insert props;

        Account testAcc = new Account(
            Name = 'Happy Path Account',
            SOURCE__C = 'TSYS_US' // Adjust to match an existing GC_CA_GlobalSettings__mdt record in your org
        );
        insert testAcc;
    }

    @isTest
    static void testGetBankAccounts() {
        Account testAcc = [SELECT Id, SOURCE__C FROM Account LIMIT 1];
        
        RestRequest req = new RestRequest();
        req.requestURI = '/services/apexrest/payments/accounts';
        req.httpMethod = 'GET';
        
        GC_MCF_API_Utility.UserContext context = new GC_MCF_API_Utility.UserContext();
        context.accountId = testAcc.Id;
        context.currentUser = new User(Id = UserInfo.getUserId()); 

        Test.setMock(HttpCalloutMock.class, new GetPayorsSuccessMock());
        
        Test.startTest();
        GC_MCF_API_Utility.ApiResponse response = GC_CA_CCA_BankAccountsHandler.handle(req, context);
        Test.stopTest();

        System.assertNotEquals(null, response, 'The API response should not be null');
        System.assertEquals(true, GC_CA_CCA_BankAccountsHandler.isAPIRequest, 'isAPIRequest flag should be set to true');
        
    }

     @isTest
    static void testGetBankAccountsNegative() {
        Account testAcc = [SELECT Id, SOURCE__C FROM Account LIMIT 1];
        
        RestRequest req = new RestRequest();
        req.requestURI = '/services/apexrest/payments/accounts';
        req.httpMethod = 'GET';
        
        GC_MCF_API_Utility.UserContext context = new GC_MCF_API_Utility.UserContext();
        // context.accountId = testAcc.Id;
        // context.currentUser = new User(Id = UserInfo.getUserId()); 

        Test.setMock(HttpCalloutMock.class, new GetPayorsSuccessMock());
        
        Test.startTest();
        GC_MCF_API_Utility.ApiResponse response = GC_CA_CCA_BankAccountsHandler.handle(req, context);
        Test.stopTest();

        System.assertNotEquals(null, response, 'The API response should not be null');
        // System.assertEquals(true, GC_CA_CCA_BankAccountsHandler.isAPIRequest, 'isAPIRequest flag should be set to true');
        
    }

     @isTest
    static void testGetBankAccountsWithoutAccount() {
        Account testAcc = [SELECT Id, SOURCE__C FROM Account LIMIT 1];
        
        RestRequest req = new RestRequest();
        req.requestURI = '/services/apexrest/payments/accounts';
        req.httpMethod = 'GET';
        
        GC_MCF_API_Utility.UserContext context = new GC_MCF_API_Utility.UserContext();
        context.accountId = '123';
        context.currentUser = new User(Id = UserInfo.getUserId()); 

        Test.setMock(HttpCalloutMock.class, new GetPayorsSuccessMock());
        
        Test.startTest();
        GC_MCF_API_Utility.ApiResponse response = GC_CA_CCA_BankAccountsHandler.handle(req, context);
        Test.stopTest();

        System.assertNotEquals(null, response, 'The API response should not be null');
        // System.assertEquals(true, GC_CA_CCA_BankAccountsHandler.isAPIRequest, 'isAPIRequest flag should be set to true');
        
    }

     @isTest
    static void testGetBankAccountsWithNullResponse() {
        Account testAcc = [SELECT Id, SOURCE__C FROM Account LIMIT 1];
        
        RestRequest req = new RestRequest();
        req.requestURI = '/services/apexrest/payments/accounts';
        req.httpMethod = 'GET';
        
        GC_MCF_API_Utility.UserContext context = new GC_MCF_API_Utility.UserContext();
        context.accountId = testAcc.Id;
        context.currentUser = new User(Id = UserInfo.getUserId()); 

        Test.setMock(HttpCalloutMock.class, new GetPayorsFailedMock());
        
        Test.startTest();
        GC_MCF_API_Utility.ApiResponse response = GC_CA_CCA_BankAccountsHandler.handle(req, context);
        Test.stopTest();

        System.assertNotEquals(null, response, 'The API response should not be null');
        // System.assertEquals(true, GC_CA_CCA_BankAccountsHandler.isAPIRequest, 'isAPIRequest flag should be set to true');
        
    }
}