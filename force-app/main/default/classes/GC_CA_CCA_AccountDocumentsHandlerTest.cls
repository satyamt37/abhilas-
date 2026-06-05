/**
 *  Created By      :   Clay Phillips
 *  Created Date    :   02-24-2026
 *  @description    :   This is the test class for GC_CA_CCA_AccountDocumentsHandler
 ******************************************************************************
 * Date             Developer                               Description       
 ******************************************************************************
 * FEB 24 2026      CAT FI Perficient (Clay Phillips)       Initial Creation
**/

@IsTest
public with sharing class GC_CA_CCA_AccountDocumentsHandlerTest {
    @TestSetup static void setup() {
        //For TSYS
        Account mexicoUserAccount = GC_TestUtil.createUserAccount('mxnUserAccount', '54545');
        Contact mxCustomerContact = GC_TestUtil.createUserContact('Customer', 'Mexico', mexicoUserAccount.Id, 'mexico_customer_test@cat.com.invalid');
        User mexicoCustomerUser = GC_TestUtil.createCustomerUser(mxCustomerContact, 'es_MX', 'MX');
        Account mxCardAccount = GC_TestUtil.createCardAccount('cardAccountMX', '12345', 'Commercial_Account_Type', 'MX', '12345', mexicoCustomerUser.Id);
        mxCardAccount.SIC_Code__c = 'IBU';
        mxCardAccount.Account_Classification_TSYS__c = API_POS_Constants.CORPORATE;
        update mxCardAccount;
        TA_Country__c countryMX = GC_TestUtil.createTestCountry('Mexico', 'MX', 'MXN');

        //For Fiserv
        Account auUserAccount = GC_TestUtil.createUserAccount('auUserAccount', '22222');
        Contact auCustomerContact = GC_TestUtil.createUserContact('Customer', 'Australia', auUserAccount.Id, 'australia_customer_test@cat.com.invalid');
        User auCustomerUser = GC_TestUtil.createCustomerUser(auCustomerContact, 'en_AU', 'AU');
        Account auCardAccount = GC_TestUtil.createCardAccount('cardAccountAU', '22222', 'Commercial_Account_Type', 'AU', '12345', auCustomerUser.Id);
        auCardAccount.SIC_Code__c = 'IBU';
        auCardAccount.Account_Classification_TSYS__c = API_POS_Constants.CORPORATE;
        update auCardAccount;
        TA_Country__c countryAU = GC_TestUtil.createTestCountry('Australia', 'AU', 'AUD');

        List<GP_Properties__c> gpProperties = new List<GP_Properties__c>();
        gpProperties.add(new GP_Properties__c(Name = 'GC_CA_Statements_DWH_Fiserv_Non_Prod', value__c = 'test'));
        gpProperties.add(new GP_Properties__c(Name = 'GC_CA_Statements_DWH_Fiserv_Prod', value__c = 'test'));
        gpProperties.add(new GP_Properties__c(Name = 'GC_CA_Web_DPENV', value__c = 'test'));
        gpProperties.add(new GP_Properties__c(Name = 'GC_CA_Web_GetStmtByCardURL', value__c = 'test'));
        insert gpProperties;
    }

    @isTest
    static void testFISERVSuccess() {
        String responseBody = '{"transactionId":"123","accountNumber":"ACC123456","StatementDates":["2025-01-01"],"status":{"statusCode":"200","message":"Success"}}';
        QueueHttpMock mockResponse = new QueueHttpMock();
        HttpResponse response = new HttpResponse();
        response.setStatus('200');
        response.setStatusCode(200);
        response.setBody(responseBody);

        mockResponse.addResponse(response);
        Test.setMock(HttpCalloutMock.class, mockResponse);

        User usr = [SELECT Id FROM User WHERE Email = 'australia_customer_test@cat.com.invalid' LIMIT 1];
        
        System.runAs(usr) {
            Account accountOne = [SELECT Id FROM Account WHERE Name = 'cardAccountAU' LIMIT 1];
            GC_MCF_API_Utility.UserContext userContext = createUserContext(accountOne.Id, 'AU');
            
            Test.startTest();
                GC_MCF_API_Utility.ApiResponse apiResponse = GC_CA_CCA_AccountDocumentsHandler.handle(new RestRequest(), userContext);
                Assert.isTrue(apiResponse.body.contains('2025-01-01'), 'Missing statement date');
            Test.stopTest();
        }
    }

    @IsTest
    static void testFISERVError(){
        String responseBody = '{"status":{"statusCode":"400","message":"Internal Server Error"}}';
        
        QueueHttpMock mockResponse = new QueueHttpMock();
        HttpResponse response = new HttpResponse();
        response.setStatus('400');
        response.setStatusCode(400);
        response.setBody(responseBody);

        mockResponse.addResponse(response);
        Test.setMock(HttpCalloutMock.class, mockResponse);

        User usr = [SELECT Id FROM User WHERE Email = 'australia_customer_test@cat.com.invalid' LIMIT 1];
        
        System.runAs(usr){
            Account accountOne = [SELECT Id FROM Account WHERE Name = 'cardAccountAU' LIMIT 1];
            GC_MCF_API_Utility.UserContext userContext = createUserContext(accountOne.Id, 'AU');

            Test.startTest();
                GC_MCF_API_Utility.ApiResponse apiResponse = GC_CA_CCA_AccountDocumentsHandler.handle(new RestRequest(), userContext);
                Assert.isTrue(apiResponse.body.contains('400'), 'Missing error code from response');
            Test.stopTest();
        }
    }

    @isTest
    static void testTSYSSuccess() {
        //String responseBody = '{"statementsResp":{"isSuccess":true,"resp":{"nextEndDate":"2020-12-31","statements":{"monthlyStatements":[{"cardLast4":"2523","statementDate":"2021-02-15","statementId":"LTMyMDg5NzE3MXxZVnd4YjFzVUxSTGZfbXQ3YjVSV3hlcFlvbWdWRHdjMVlpSmpDTHR4UURSSWlLdnd1QnF5QjZmeFQyeDhDWEVmMEI0dm5vS1pDNGNUbzVsS2kxa2kwTnBYNl83MEI2dHNOMm53OVFIaldiWUh2cGpRWHR3cndaN0NPUGZ2XzRpcENoX0I2X2pTQm5EUHBacmo1WHAwMEEuLg==","statementType":"MONTHLY"}]}},"statusCode":200}}';
        String responseBody = '{"nextEndDate": "2020-12-31", "statements": {"monthlyStatements": [{"cardLast4": "2523", "statementDate": "2021-02-15", "statementId": "someStatementId", "statementType": "MONTHLY"}]}}';
    
        QueueHttpMock mockResponse = new QueueHttpMock();
        HttpResponse response = new HttpResponse();
        response.setStatus('200');
        response.setStatusCode(200);
        response.setBody(responseBody);

        mockResponse.addResponse(response);
        Test.setMock(HttpCalloutMock.class, mockResponse);

        User usr = [SELECT Id FROM User WHERE Email = 'mexico_customer_test@cat.com.invalid' LIMIT 1];
        
        System.runAs(usr) {
            Account accountOne = [SELECT Id FROM Account WHERE Name = 'cardAccountMX' LIMIT 1];
            GC_MCF_API_Utility.UserContext userContext = createUserContext(accountOne.Id, 'MX');
            
            Test.startTest();
                GC_MCF_API_Utility.ApiResponse apiResponse = GC_CA_CCA_AccountDocumentsHandler.handle(new RestRequest(), userContext);
                Assert.isTrue(apiResponse.body.contains('2021-02-15'), 'Missing statement date');
            Test.stopTest();
        }
    }

    @IsTest
    static void testTSYSErrorOne(){
        GC_CA_Web_GetStmtDocIds.GetStmtDocIdsErr getStmtDocIdsErr = new GC_CA_Web_GetStmtDocIds.GetStmtDocIdsErr();
        getStmtDocIdsErr.title = 'error';
        getStmtDocIdsErr.status = 400;
        getStmtDocIdsErr.detail = 'detail';
        getStmtDocIdsErr.typev = 'errortype';

        List<GC_CA_Web_GetStmtDocIds.ErrItem> errors = new List<GC_CA_Web_GetStmtDocIds.ErrItem>();
        GC_CA_Web_GetStmtDocIds.ErrItem error = new GC_CA_Web_GetStmtDocIds.ErrItem();
        error.field = 'field';
        error.rejected = 'rejected';
        error.message = 'message';
        errors.add(error);
        getStmtDocIdsErr.errors = errors;
        String responseBody = JSON.serialize(getStmtDocIdsErr);

        //Need to change the variable names to match the TYSYS response
        responseBody = responseBody.replace('"typev":', '"type":');

        QueueHttpMock mockResponse = new QueueHttpMock();
        HttpResponse response = new HttpResponse();
        response.setStatus('200');
        response.setStatusCode(200);
        response.setBody(responseBody);

        mockResponse.addResponse(response);
        Test.setMock(HttpCalloutMock.class, mockResponse);

        User usr = [SELECT Id FROM User WHERE Email = 'mexico_customer_test@cat.com.invalid' LIMIT 1];
        
        System.runAs(usr){
            Account accountOne = [SELECT Id FROM Account WHERE Name = 'cardAccountMX' LIMIT 1];
            GC_MCF_API_Utility.UserContext userContext = createUserContext(accountOne.Id, 'MX');
            Test.startTest();
                GC_MCF_API_Utility.ApiResponse apiResponse = GC_CA_CCA_AccountDocumentsHandler.handle(new RestRequest(), userContext);
                Assert.isTrue(apiResponse.body.contains('message'), 'Missing error message from response');
            Test.stopTest();
        } 
    }

    @IsTest
    static void testTSYSErrorTwo(){
        GC_CA_Web_GetStmtDocIds.GetStmtDocIdsErr getStmtDocIdsErr = new GC_CA_Web_GetStmtDocIds.GetStmtDocIdsErr();
        getStmtDocIdsErr.title = 'error';
        getStmtDocIdsErr.status = 400;
        getStmtDocIdsErr.detail = 'detail';
        getStmtDocIdsErr.typev = 'errortype';
        String responseBody = JSON.serialize(getStmtDocIdsErr);

        //Need to change the variable names to match the TYSYS response
        responseBody = responseBody.replace('"typev":', '"type":');

        QueueHttpMock mockResponse = new QueueHttpMock();
        HttpResponse response = new HttpResponse();
        response.setStatus('200');
        response.setStatusCode(200);
        response.setBody(responseBody);

        mockResponse.addResponse(response);
        Test.setMock(HttpCalloutMock.class, mockResponse);

        User usr = [SELECT Id FROM User WHERE Email = 'mexico_customer_test@cat.com.invalid' LIMIT 1];
        
        System.runAs(usr){
            Account accountOne = [SELECT Id FROM Account WHERE Name = 'cardAccountMX' LIMIT 1];
            GC_MCF_API_Utility.UserContext userContext = createUserContext(accountOne.Id, 'MX');
            Test.startTest();
                GC_MCF_API_Utility.ApiResponse apiResponse = GC_CA_CCA_AccountDocumentsHandler.handle(new RestRequest(), userContext);
                Assert.isTrue(apiResponse.body.contains('detail'), 'Missing error detail from response');
            Test.stopTest();
        } 
    }

    private static GC_MCF_API_Utility.UserContext createUserContext(Id accountId, String countryCode) {
        TA_Country__c countryConfig = [SELECT Id, Name, Country_Code__c, GP_Currency_Code__c FROM TA_Country__c WHERE Country_Code__c = :countryCode LIMIT 1];
        GC_MCF_API_Utility.UserContext userContext = new GC_MCF_API_Utility.UserContext();
        userContext.accountId = accountId;
        userContext.countryConfig = countryConfig;
        return userContext;
    }
}