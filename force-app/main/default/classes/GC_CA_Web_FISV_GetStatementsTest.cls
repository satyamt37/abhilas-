/**
 * @description Test class for GC_CA_Web_FISV_GetStatements
 * 
 */
@isTest
public class GC_CA_Web_FISV_GetStatementsTest {
    
    @TestSetup
    static void setupTestData() {
        User testUser = createTestUser();
        
        System.runAs(testUser) {
            Account testAccount = new Account(
                Name = 'Test Account',
                AccountNumber = 'ACC123456',
                SIC_Code__c = 'IBU',
                Account_Classification_TSYS__c = API_POS_Constants.CORPORATE,
                Company_Number_TSYS__c = '1234567890'
            );
            insert testAccount;
            
            list<GP_Properties__c> propLst = new list<GP_Properties__c>();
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
    }
    
    private static User createTestUser() {
        Integer randomNumber = Integer.valueof((Math.random() * 100));
        // Create a test user with Portal_Country__c as AU
        Profile p = [SELECT Id FROM Profile WHERE Name = 'System Administrator' LIMIT 1];
        User testUser = new User(
            FirstName = 'Test',
            LastName = 'User',
            Email = 'testuser@example.com',
            Username = 'testuser' + System.currentTimeMillis() + '@example.com',
            Alias = 'tuser',
            TimeZoneSidKey = 'America/Los_Angeles',
            LocaleSidKey = 'en_AU',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_AU',
            ProfileId = p.Id,
            Portal_Country__c = 'AU',
            FederationIdentifier = 'PSP-7896' + String.valueOf(randomNumber)
        );
        insert testUser;
        return testUser;
    }
    
    @isTest
    static void testGetDWHFisvAccountStatementsList_Success() {
        User testUser = [SELECT Id, Portal_Country__c FROM User WHERE Portal_Country__c = 'AU' AND LastName = 'User' AND FirstName = 'Test'AND Email = 'testuser@example.com' LIMIT 1];
        
        System.runAs(testUser) {
            Account testAccount = [SELECT Id, Name FROM Account LIMIT 1];
            String filterDates = '{"fromDate":"2025-01-01","toDate":"2025-12-31"}';
            
            Test.setMock(HttpCalloutMock.class, new MockHttpResponseSuccess());
            
            Test.startTest();
            GC_CA_Web_FISV_GetStatements.WebResponse result = 
                GC_CA_Web_FISV_GetStatements.getDWHFisvAccountStatementsList(testAccount.Id, filterDates);
            Test.stopTest();
            
            Assert.isNotNull(result, 'response should not be null');
            Assert.isTrue(result.isSuccess, 'response isSuccess should be true');
            Assert.isNotNull(result.statementDates, 'response statementDates should not be null');
            Assert.areEqual('2025-01-01', String.valueOf(result.statementDates[0]), 'response statementDates should be 2025-01-01');
            Assert.isTrue(result.isInvoice, 'response isInvoice should be true');
            Assert.areEqual(testAccount.Name, result.accList[0].Name, 'response accList should be correct');
        }
    }

    @isTest
    static void testGetDWHFisvAccountStatementsList_InvalidAccountNumber() {
        User testUser = [SELECT Id, Portal_Country__c FROM User WHERE Portal_Country__c = 'AU' AND LastName = 'User' AND FirstName = 'Test'AND Email = 'testuser@example.com' LIMIT 1];
        
        System.runAs(testUser) {
            Account testAccount = [SELECT Id, Name, AccountNumber, Account_Classification_TSYS__c FROM Account LIMIT 1];
            testAccount.AccountNumber = '';
            update testAccount;
            String filterDates = '{"fromDate":"2025-01-01","toDate":"2025-12-31"}';
            
            Test.setMock(HttpCalloutMock.class, new MockHttpResponseSuccess());
            
            Test.startTest();
            GC_CA_Web_FISV_GetStatements.WebResponse result = 
                GC_CA_Web_FISV_GetStatements.getDWHFisvAccountStatementsList(testAccount.Id, filterDates);
            Test.stopTest();
            
            Assert.isNull(result, 'response should be null');
        }
    }

    @isTest
    static void testGetDWHFisvAccountStatementsList_InvalidAccountClassification() {
        User testUser = [SELECT Id, Portal_Country__c FROM User WHERE Portal_Country__c = 'AU' AND LastName = 'User' AND FirstName = 'Test'AND Email = 'testuser@example.com' LIMIT 1];
        
        System.runAs(testUser) {
            Account testAccount = [SELECT Id, Name, AccountNumber, Account_Classification_TSYS__c FROM Account LIMIT 1];
            testAccount.Account_Classification_TSYS__c = '';
            update testAccount;
            String filterDates = '{"fromDate":"2025-01-01","toDate":"2025-12-31"}';
            
            Test.setMock(HttpCalloutMock.class, new MockHttpResponseSuccess());
            
            Test.startTest();
            GC_CA_Web_FISV_GetStatements.WebResponse result = 
                GC_CA_Web_FISV_GetStatements.getDWHFisvAccountStatementsList(testAccount.Id, filterDates);
            Test.stopTest();
            
            Assert.isNull(result, 'response should be null');
        }
    }
    
    @isTest
    static void testGetDWHFisvAccountStatementsList_BlankInputs() {
        User testUser = [SELECT Id, Portal_Country__c FROM User WHERE Portal_Country__c = 'AU' AND LastName = 'User' AND FirstName = 'Test'AND Email = 'testuser@example.com' LIMIT 1];
        
        System.runAs(testUser) {
            Test.startTest();
            GC_CA_Web_FISV_GetStatements.WebResponse result1 = 
                GC_CA_Web_FISV_GetStatements.getDWHFisvAccountStatementsList('', '{}');
            GC_CA_Web_FISV_GetStatements.WebResponse result2 = 
                GC_CA_Web_FISV_GetStatements.getDWHFisvAccountStatementsList(null, null);
            Test.stopTest();
            
            Assert.isNull(result1, 'response should be null');
            Assert.isNull(result2, 'response should be null');
        }
    }

    @isTest
    static void testGetDWHFisvAccountStatementsList_InvalidDateParamInputs() {
        User testUser = [SELECT Id, Portal_Country__c FROM User WHERE Portal_Country__c = 'AU' AND LastName = 'User' AND FirstName = 'Test'AND Email = 'testuser@example.com' LIMIT 1];
        
        System.runAs(testUser) {
            String filterDates = '{"startDate":"2025-01-01","endDate":"2025-12-31"}';
            Test.startTest();
            GC_CA_Web_FISV_GetStatements.WebResponse result1 = 
                GC_CA_Web_FISV_GetStatements.getDWHFisvAccountStatementsList('', filterDates);
            Test.stopTest();
            
            Assert.isNull(result1, 'response should be null');
        }
    }
    
    @isTest
    static void testGetDWHFisvAccountStatementsList_HttpError() {
        User testUser = [SELECT Id, Portal_Country__c FROM User WHERE Portal_Country__c = 'AU' AND LastName = 'User' AND FirstName = 'Test'AND Email = 'testuser@example.com' LIMIT 1];
        
        System.runAs(testUser) {
            Account testAccount = [SELECT Id, Name FROM Account LIMIT 1];
            String filterDates = '{"fromDate":"2025-01-01","toDate":"2025-12-31"}';
            
            Test.setMock(HttpCalloutMock.class, new MockHttpResponseError());
            
            Test.startTest();
            GC_CA_Web_FISV_GetStatements.WebResponse result = 
                GC_CA_Web_FISV_GetStatements.getDWHFisvAccountStatementsList(testAccount.Id, filterDates);
            Test.stopTest();
            
            Assert.isNotNull(result, 'response should not be null');
            Assert.isFalse(result.isSuccess, 'response isSuccess should be false');
            Assert.areEqual(Label.Error_occured_processing_request, result.message, 'response error message should be correct');

            Assert.isTrue(result.isInvoice, 'response isInvoice should be true');
            Assert.areEqual(testAccount.Name, result.accList[0].Name, 'response accList should be correct');
        }
    }
    
    @isTest
    static void testIsFisvService() {
        User testUser = [SELECT Id, Portal_Country__c FROM User WHERE Portal_Country__c = 'AU' AND LastName = 'User' AND FirstName = 'Test'AND Email = 'testuser@example.com' LIMIT 1];
        
        System.runAs(testUser) {
            Test.startTest();
            Boolean result = GC_CA_Web_FISV_GetStatements.isFisvService();
            Test.stopTest();
            
            Assert.isTrue(result, 'response should be true');
        }
    }

    @isTest
    static void testGetDWHFisvAccountStatementPDFLetter_Success() {
        User testUser = [SELECT Id, Portal_Country__c FROM User WHERE Portal_Country__c = 'AU' AND LastName = 'User' AND FirstName = 'Test'AND Email = 'testuser@example.com' LIMIT 1];
        
        System.runAs(testUser) {
            Account testAccount = [SELECT Id, Name FROM Account LIMIT 1];
            String statementDate = '2025-01-01';
            
            Test.setMock(HttpCalloutMock.class, new MockHttpResponsePDFSuccess());
            
            Test.startTest();
            GC_CA_Web_FISV_GetStatements.WebResponse result = 
                GC_CA_Web_FISV_GetStatements.getDWHFisvAccountStatementPDFLetter(testAccount.Id, statementDate);
            Test.stopTest();
            
            Assert.isNotNull(result, 'response should not be null');
            Assert.isTrue(result.isSuccess, 'response isSuccess should be true');
            Assert.areEqual('aGk=', result.base64EncodedPdfStatementLetter, 'response base64EncodedPdfStatementLetter should be correct');
        }
    }
    
    @isTest
    static void testGetDWHFisvAccountStatementPDFLetter_InvalidAccountNumber() {
        User testUser = [SELECT Id, Portal_Country__c FROM User WHERE Portal_Country__c = 'AU' AND LastName = 'User' AND FirstName = 'Test'AND Email = 'testuser@example.com' LIMIT 1];
        
        System.runAs(testUser) {
            Account testAccount = [SELECT Id, Name, AccountNumber FROM Account LIMIT 1];
            testAccount.AccountNumber = '';
            update testAccount;
            String statementDate = '2025-01-01';
            
            Test.setMock(HttpCalloutMock.class, new MockHttpResponsePDFSuccess());
            
            Test.startTest();
            GC_CA_Web_FISV_GetStatements.WebResponse result = 
                GC_CA_Web_FISV_GetStatements.getDWHFisvAccountStatementPDFLetter(testAccount.Id, statementDate);
            Test.stopTest();
            
            Assert.isNull(result, 'response should be null');
        }
    }
    
    @isTest
    static void testGetDWHFisvAccountStatementPDFLetter_InvalidCompanyNumber() {
        User testUser = [SELECT Id, Portal_Country__c FROM User WHERE Portal_Country__c = 'AU' AND LastName = 'User' AND FirstName = 'Test'AND Email = 'testuser@example.com' LIMIT 1];
        
        System.runAs(testUser) {
            Account testAccount = [SELECT Id, Name, Company_Number_TSYS__c FROM Account LIMIT 1];
            testAccount.Company_Number_TSYS__c = '';
            update testAccount;
            String statementDate = '2025-01-01';
            
            Test.setMock(HttpCalloutMock.class, new MockHttpResponsePDFSuccess());
            
            Test.startTest();
            GC_CA_Web_FISV_GetStatements.WebResponse result = 
                GC_CA_Web_FISV_GetStatements.getDWHFisvAccountStatementPDFLetter(testAccount.Id, statementDate);
            Test.stopTest();
            
            Assert.isNull(result, 'response should be null');
        }
    }
    
    @isTest
    static void testGetDWHFisvAccountStatementPDFLetter_BlankInputs() {
        User testUser = [SELECT Id, Portal_Country__c FROM User WHERE Portal_Country__c = 'AU' AND LastName = 'User' AND FirstName = 'Test'AND Email = 'testuser@example.com' LIMIT 1];
        
        System.runAs(testUser) {
            Test.startTest();
            GC_CA_Web_FISV_GetStatements.WebResponse result1 = 
                GC_CA_Web_FISV_GetStatements.getDWHFisvAccountStatementPDFLetter('', '');
            GC_CA_Web_FISV_GetStatements.WebResponse result2 = 
                GC_CA_Web_FISV_GetStatements.getDWHFisvAccountStatementPDFLetter(null, null);
            Test.stopTest();
            
            Assert.isNull(result1, 'response should be null');
            Assert.isNull(result2, 'response should be null');
        }
    }
    
    @isTest
    static void testGetDWHFisvAccountStatementPDFLetter_HttpError() {
        User testUser = [SELECT Id, Portal_Country__c FROM User WHERE Portal_Country__c = 'AU' AND LastName = 'User' AND FirstName = 'Test'AND Email = 'testuser@example.com' LIMIT 1];
        
        System.runAs(testUser) {
            Account testAccount = [SELECT Id, Name FROM Account LIMIT 1];
            String statementDate = '2025-01-01';
                      
            Test.setMock(HttpCalloutMock.class, new MockHttpResponsePDFError());
            
            Test.startTest();
            GC_CA_Web_FISV_GetStatements.WebResponse result = 
                GC_CA_Web_FISV_GetStatements.getDWHFisvAccountStatementPDFLetter(testAccount.Id, statementDate);
            Test.stopTest();
            
            Assert.isNotNull(result, 'response should not be null');
            Assert.isFalse(result.isSuccess, 'response isSuccess should be false');
            Assert.areEqual(Label.Error_occured_processing_request, result.message, 'response error message should be correct');
        }
    }

    static void validateRequest(HttpRequest req){
        String reqBody = req.getBody();
        Account testAccount = [SELECT Id, Name, AccountNumber, Account_Classification_TSYS__c FROM Account LIMIT 1];
        string fisvAccPrefix = GC_CA_Web_Fiserv_Utilty.getFiservAccountNumberPrefix(testAccount);
        String dwhInstance = GC_Utility.isSandbox ? GP_Properties__c.getInstance('GC_CA_Statements_DWH_Fiserv_Non_Prod').Value__c : GP_Properties__c.getInstance('GC_CA_Statements_DWH_Fiserv_Prod').Value__c;

        GC_CA_Web_FISV_GetStatements.GetDWHFisvAccountStatementsListRequest stmtListReq = (GC_CA_Web_FISV_GetStatements.GetDWHFisvAccountStatementsListRequest) JSON.deserialize(reqBody, GC_CA_Web_FISV_GetStatements.GetDWHFisvAccountStatementsListRequest.class);
        Assert.isTrue(stmtListReq.transactionId.containsIgnoreCase(testAccount.AccountNumber), 'request transaction id should have accountnumber');
        Assert.areEqual(fisvAccPrefix + testAccount.AccountNumber, stmtListReq.accountNumber, 'request accountNumber should be correct');
        Assert.areEqual('2025-01-01', stmtListReq.fromDate, 'request fromDate should be correct');
        Assert.areEqual('2025-12-31', stmtListReq.toDate, 'request toDate should be correct');
        Assert.areEqual(dwhInstance, stmtListReq.routing.dwhInstance, 'request dwhInstance should be correct');
    }
    
    static void validatePDFRequest(HttpRequest req){
        String reqBody = req.getBody();
        Account testAccount = [SELECT Id, Name, AccountNumber, Account_Classification_TSYS__c, Company_Number_TSYS__c FROM Account LIMIT 1];
        string fisvAccPrefix = GC_CA_Web_Fiserv_Utilty.getFiservAccountNumberPrefix(testAccount);
        String dwhInstance = GC_Utility.isSandbox ? GP_Properties__c.getInstance('GC_CA_Statements_DWH_Fiserv_Non_Prod').Value__c : GP_Properties__c.getInstance('GC_CA_Statements_DWH_Fiserv_Prod').Value__c;
        Letter_Reference_Table__mdt letterConfig = [SELECT Id, Company_Code__c, Country_Code__c, Letter_Code__c FROM Letter_Reference_Table__mdt WHERE DeveloperName = 'AU_Cat_Card_Statement_Letter' LIMIT 1];

        GC_CA_Web_FISV_GetStatements.GetDWHFisvAccountStatementPDFLetterRequest pdfReq = 
            (GC_CA_Web_FISV_GetStatements.GetDWHFisvAccountStatementPDFLetterRequest) JSON.deserialize(reqBody, GC_CA_Web_FISV_GetStatements.GetDWHFisvAccountStatementPDFLetterRequest.class);
        
        Assert.isTrue(pdfReq.transactionId.containsIgnoreCase(testAccount.AccountNumber), 'request transaction id should have accountnumber');
        Assert.areEqual(fisvAccPrefix + testAccount.AccountNumber, pdfReq.accountNumber, 'request accountNumber should be correct');
        Assert.areEqual(testAccount.Company_Number_TSYS__c, pdfReq.relationshipNumber, 'request relationshipNumber should be correct');
        Assert.areEqual('2025-01-01', pdfReq.statementDate, 'request statementDate should be correct');
        Assert.areEqual(dwhInstance, pdfReq.routing.dwhInstance, 'request dwhInstance should be correct');
        Assert.areEqual(letterConfig.Letter_Code__c, pdfReq.letter.letterCode, 'request letter code should be correct');
        Assert.areEqual(letterConfig.Country_Code__c, pdfReq.letter.countryCode, 'request country code should be correct');
        Assert.areEqual(letterConfig.Company_Code__c, pdfReq.letter.companyCode, 'request company code should be correct');
    }
    
    public class MockHttpResponseSuccess implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest req) {
            validateRequest(req);
            HttpResponse res = new HttpResponse();
            res.setStatusCode(200);
            res.setBody('{"transactionId":"123","accountNumber":"ACC123456","StatementDates":["2025-01-01"],"status":{"statusCode":"200","message":"Success"}}');
            return res;
        }
    }
    
    public class MockHttpResponseError implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest req) {
            validateRequest(req);
            HttpResponse res = new HttpResponse();
            res.setStatusCode(400);
            res.setBody('{"status":{"statusCode":"400","message":"Internal Server Error"}}');
            return res;
        }
    }
    
    public class MockHttpResponsePDFSuccess implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest req) {
            validatePDFRequest(req);
            HttpResponse res = new HttpResponse();
            res.setStatusCode(200);
            res.setBody('{"transactionId":"99928100194320273311752674733851","docName":"AUOCACUSTSTMT","pdfRequest":"aGk=","status":{"statusCode":"","message":"","severity":"SUCCESS"}}');
            return res;
        }
    }
    
    public class MockHttpResponsePDFError implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest req) {
            validatePDFRequest(req);
            HttpResponse res = new HttpResponse();
            res.setStatusCode(400);
            res.setBody('{"status":{"statusCode":"400","message":"Internal Server Error"}}');
            return res;
        }
    }
}