@IsTest
public with sharing class GC_CA_CCA_DocumentContentHandlerTest {
    @TestSetup static void setup() {
        //For TSYS
        Account mexicoUserAccount = GC_TestUtil.createUserAccount('mxnUserAccount', '54545');
        Contact mxCustomerContact = GC_TestUtil.createUserContact('Customer', 'Mexico', mexicoUserAccount.Id, 'mexico_customer_test@cat.com.invalid');
        User mexicoCustomerUser = GC_TestUtil.createCustomerUser(mxCustomerContact, 'es_MX', 'MX');
        Account mxCardAccount = GC_TestUtil.createCardAccount('cardAccountMX', '12345', 'Commercial_Account_Type', 'MX', '12345', mexicoCustomerUser.Id);
        mxCardAccount.SIC_Code__c = 'IBU';
        mxCardAccount.Account_Classification_TSYS__c = API_POS_Constants.CORPORATE;
        mxCardAccount.CCAN__c = '123456789';
        update mxCardAccount;
        TA_Country__c countryMX = GC_TestUtil.createTestCountry('Mexico', 'MX', 'MXN');
        
        //For Fiserv
        Account auUserAccount = GC_TestUtil.createUserAccount('auUserAccount', '22222');
        Contact auCustomerContact = GC_TestUtil.createUserContact('Customer', 'Australia', auUserAccount.Id, 'australia_customer_test@cat.com.invalid');
        User auCustomerUser = GC_TestUtil.createCustomerUser(auCustomerContact, 'en_AU', 'AU');
        Account auCardAccount = GC_TestUtil.createCardAccount('cardAccountAU', '22222', 'Commercial_Account_Type', 'AU', '12345', auCustomerUser.Id);
        auCardAccount.SIC_Code__c = 'IBU';
        auCardAccount.Account_Classification_TSYS__c = API_POS_Constants.CORPORATE;
        auCardAccount.CCAN__c = '987654321';
        auCardAccount.Company_Number_TSYS__c = '1234567890';
        update auCardAccount;
        TA_Country__c countryAU = GC_TestUtil.createTestCountry('Australia', 'AU', 'AUD');
        
        List<GP_Properties__c> gpProperties = new List<GP_Properties__c>();
        gpProperties.add(new GP_Properties__c(Name = 'GC_CA_Statements_DWH_Fiserv_Non_Prod', value__c = 'test'));
        gpProperties.add(new GP_Properties__c(Name = 'GC_CA_Statements_DWH_Fiserv_Prod', value__c = 'test'));
        gpProperties.add(new GP_Properties__c(Name = 'GC_CA_Web_DPENV', value__c = 'test'));
        gpProperties.add(new GP_Properties__c(Name = 'GC_CA_Web_GetStmtByCardURL', value__c = 'test'));
        insert gpProperties;
        
        // Insert GP_Properties used to build endpoint
        List<GP_Properties__c> propLst = new List<GP_Properties__c>();
        GP_Properties__c prop1 = new GP_Properties__c();
        prop1.Name = 'GC_CA_Web_DPENV';
        prop1.Long_Value__c = '/TST';
        propLst.add(prop1);
        
        GP_Properties__c prop2 = new GP_Properties__c();
        prop2.Name = 'GC_CA_Web_GetStmtDataByIdURL';
        prop2.Long_Value__c = '/getstatementbystatementid';
        propLst.add(prop2);
        
        GP_Properties__c propertySetting = new GP_Properties__c();
        propertySetting.Name = 'GC_CA_Statements_DWH_Fiserv_Prod';
        propertySetting.value__c = 'FPDWP';
        propLst.add(propertySetting);
        
        GP_Properties__c propertySetting1 = new GP_Properties__c();
        propertySetting1.Name = 'GC_CA_Statements_DWH_Fiserv_Non_Prod';
        propertySetting1.value__c = 'FPDWD';
        propLst.add(propertySetting1);
        insert propLst;
    }
    private static GC_MCF_API_Utility.UserContext createUserContext(Id accountId, String countryCode, User u) {
        TA_Country__c countryConfig = [SELECT Id, Name, Country_Code__c, GP_Currency_Code__c FROM TA_Country__c WHERE Country_Code__c = :countryCode LIMIT 1];
        GC_MCF_API_Utility.UserContext userContext = new GC_MCF_API_Utility.UserContext();
        userContext.accountId = accountId;
        userContext.currentUser = u;
        userContext.countryConfig = countryConfig;
        return userContext;
    }
    @isTest
    static void testTSYSSuccess() {
        User usr = [SELECT Id FROM User WHERE Email = 'mexico_customer_test@cat.com.invalid' LIMIT 1];
        Account accountOne = [SELECT Id FROM Account WHERE Name = 'cardAccountMX' LIMIT 1];
        
        RestRequest req = new RestRequest();
        req.params.put('documentId', 'TSYS-12345');
        req.params.put('documentDate', '2023-01-01');
        
        String mockResponseBody = '{ "content": "JVBERi0xLjQKJ..."}';
        Test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(mockResponseBody, 200));
        
        System.runAs(usr) {
            GC_MCF_API_Utility.UserContext userContext = createUserContext(accountOne.Id, 'MX', usr);
            
            Test.startTest();
            GC_MCF_API_Utility.ApiResponse apiResponse = GC_CA_CCA_DocumentContentHandler.handle(req, userContext);
            Test.stopTest();
            
            Assert.areNotEqual(null, apiResponse, 'Response should not be null');
        }
    }
    @isTest
    static void testTSYSdocumentIdMissing() {
        User usr = [SELECT Id FROM User WHERE Email = 'mexico_customer_test@cat.com.invalid' LIMIT 1];
        Account accountOne = [SELECT Id FROM Account WHERE Name = 'cardAccountMX' LIMIT 1];
        
        
        RestRequest req = new RestRequest();
        req.params.put('documentDate', '2023-01-01');
        
        String mockResponseBody = '{ "content": "JVBERi0xLjQKJ..."}';
        Test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(mockResponseBody, 200));
        
        
        System.runAs(usr) {
            GC_MCF_API_Utility.UserContext userContext = createUserContext(accountOne.Id, 'MX', usr);
            
            Test.startTest();
            GC_MCF_API_Utility.ApiResponse apiResponse = GC_CA_CCA_DocumentContentHandler.handle(req, userContext);
            Test.stopTest();
            
            Assert.areEqual(GC_MCF_API_Constants.HTTP_400, apiResponse.statusCode, 'Should return 400 for missing params');
        }
    }
      @isTest
    static void testdocumentDateBlank() {
        User usr = [SELECT Id FROM User WHERE Email = 'mexico_customer_test@cat.com.invalid' LIMIT 1];
        Account accountOne = [SELECT Id FROM Account WHERE Name = 'cardAccountMX' LIMIT 1];
        
        
        RestRequest req = new RestRequest();
        req.params.put('documentId', 'vcsdbv12345');
        req.params.put('documentDate', '');
        
        String mockResponseBody = '{ "content": "JVBERi0xLjQKJ..."}';
        Test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(mockResponseBody, 200));
        
        
        System.runAs(usr) {
            GC_MCF_API_Utility.UserContext userContext = createUserContext(accountOne.Id, 'MX', usr);
            
            Test.startTest();
            GC_MCF_API_Utility.ApiResponse apiResponse = GC_CA_CCA_DocumentContentHandler.handle(req, userContext);
            Test.stopTest();
            
            Assert.areEqual(GC_MCF_API_Constants.HTTP_400, apiResponse.statusCode, 'Should return 400 for missing params');
        }
    }
     @isTest
    static void testdocumentIdBlank() {
        User usr = [SELECT Id FROM User WHERE Email = 'mexico_customer_test@cat.com.invalid' LIMIT 1];
        Account accountOne = [SELECT Id FROM Account WHERE Name = 'cardAccountMX' LIMIT 1];
        
        
        RestRequest req = new RestRequest();
        req.params.put('documentId', '');
        req.params.put('documentDate','2023-01-01');
        
        String mockResponseBody = '{ "content": "JVBERi0xLjQKJ..."}';
        Test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(mockResponseBody, 200));
        
        
        System.runAs(usr) {
            GC_MCF_API_Utility.UserContext userContext = createUserContext(accountOne.Id, 'MX', usr);
            
            Test.startTest();
            GC_MCF_API_Utility.ApiResponse apiResponse = GC_CA_CCA_DocumentContentHandler.handle(req, userContext);
            Test.stopTest();
            
            Assert.areEqual(GC_MCF_API_Constants.HTTP_400, apiResponse.statusCode, 'Should return 400 for missing params');
        }
    }
    @isTest
    static void testTSYSdocumentDateMissing() {
        User usr = [SELECT Id FROM User WHERE Email = 'mexico_customer_test@cat.com.invalid' LIMIT 1];
        Account accountOne = [SELECT Id FROM Account WHERE Name = 'cardAccountMX' LIMIT 1];
        
        
        RestRequest req = new RestRequest();
        req.params.put('documentId', 'TSYS-12345');
        //req.params.put('documentDate', '2023-01-01');
        
        String mockResponseBody = '{ "content": "JVBERi0xLjQKJ..."}';
        Test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(mockResponseBody, 200));
        
        
        System.runAs(usr) {
            GC_MCF_API_Utility.UserContext userContext = createUserContext(accountOne.Id, 'MX', usr);
            
            Test.startTest();
            GC_MCF_API_Utility.ApiResponse apiResponse = GC_CA_CCA_DocumentContentHandler.handle(req, userContext);
            Test.stopTest();
            
            Assert.areEqual(GC_MCF_API_Constants.HTTP_400, apiResponse.statusCode, 'Should return 400 for missing params');
            
        }
    }
    @isTest
    static void testMissingParameters() {
        User usr = [SELECT Id FROM User WHERE Email = 'mexico_customer_test@cat.com.invalid' LIMIT 1];
        Account accountOne = [SELECT Id FROM Account WHERE Name = 'cardAccountMX' LIMIT 1];
        
        RestRequest req = new RestRequest(); // Empty params
        
        System.runAs(usr) {
            GC_MCF_API_Utility.UserContext userContext = createUserContext(accountOne.Id, 'MX', usr);
            
            Test.startTest();
            GC_MCF_API_Utility.ApiResponse apiResponse = GC_CA_CCA_DocumentContentHandler.handle(req, userContext);
            Test.stopTest();
            Assert.areEqual(GC_MCF_API_Constants.HTTP_400, apiResponse.statusCode, 'Should return 400 for missing params');
        }
    }
    @isTest
    static void testFiservSuccess() {
        
        User usr = [SELECT Id FROM User WHERE Email = 'australia_customer_test@cat.com.invalid' LIMIT 1];
        Account accountAU = [SELECT Id FROM Account WHERE Name = 'cardAccountAU' LIMIT 1];
        
        RestRequest req = new RestRequest();
        req.params.put('documentId', 'FISV-INV-999');
        req.params.put('documentDate', '2023-05-20');
        
        String mockResponseBody = '{' +
            '"isSuccess": true,' +
            '"base64EncodedPdfStatementLetter": "JVBERi0xLjQKJ..."' +
            '}';
        Test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(mockResponseBody, 200));
        
        
        System.runAs(usr) {
            GC_MCF_API_Utility.UserContext userContext = createUserContext(accountAU.Id, 'AU', usr);
            
            Test.startTest();
            GC_MCF_API_Utility.ApiResponse apiResponse = GC_CA_CCA_DocumentContentHandler.handle(req, userContext);
            Test.stopTest();
            
            // 3. Assertions
            Assert.areNotEqual(null, apiResponse, 'Response should be returned');
        }
    }
    
    @isTest
    static void testFiservFailure() {
        // 1. Setup Data
        User usr = [SELECT Id FROM User WHERE Email = 'australia_customer_test@cat.com.invalid' LIMIT 1];
        Account accountAU = [SELECT Id FROM Account WHERE Name = 'cardAccountAU' LIMIT 1];
        
        RestRequest req = new RestRequest();
        req.params.put('documentId', 'FISV-INV-FAIL');
        req.params.put('documentDate', '2023-05-20');
        
        // Mock a failure response from the Fiserv Service
        QueueHttpMock mockResponse = new QueueHttpMock();
        HttpResponse response = new HttpResponse();
        response.setStatusCode(403); 
        // The handler looks for resp.isSuccess = false and returns resp.message
        response.setBody('{"isSuccess":false, "message":"Fiserv Service Unavailable"}');
        mockResponse.addResponse(response);
        Test.setMock(HttpCalloutMock.class, mockResponse);
        
        System.runAs(usr) {
            GC_MCF_API_Utility.UserContext userContext = createUserContext(accountAU.Id, 'AU', usr);
            
            Test.startTest();
            GC_MCF_API_Utility.ApiResponse apiResponse = GC_CA_CCA_DocumentContentHandler.handle(req, userContext);
            Test.stopTest();
            
            // 2. Assertions
            Assert.areEqual(GC_MCF_API_Constants.HTTP_403, apiResponse.statusCode, 'Should return 403 on Fiserv downstream failure');
        }
    }
}