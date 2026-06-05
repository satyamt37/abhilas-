/**
 *  Created By      :   Clay Phillips
 *  Created Date    :   02-12-2026
 *  @description    :   This is the test class for GC_CA_CCA_PendingTransactionsHandler
 ******************************************************************************
 * Date             Developer                               Description       
 ******************************************************************************
 * FEB 12 2026      CAT FI Perficient (Clay Phillips)       Initial Creation
**/

@IsTest
public with sharing class GC_CA_CCA_PendingTransactionsHandlerTest {
    @TestSetup static void setup() {
        //For TSYS
        Account mexicoUserAccount = GC_TestUtil.createUserAccount('mxnUserAccount', '54545');
        Contact mxCustomerContact = GC_TestUtil.createUserContact('Customer', 'Mexico', mexicoUserAccount.Id, 'mexico_customer_test@cat.com.invalid');
        User mexicoCustomerUser = GC_TestUtil.createCustomerUser(mxCustomerContact, 'es_MX', 'MX');
        Account mxCardAccount = GC_TestUtil.createCardAccount('customerAccountMX', '12345', 'Commercial_Account_Type', 'MX', '12345', mexicoCustomerUser.Id);
        TA_Country__c countryMX = GC_TestUtil.createTestCountry('Mexico', 'MX', 'MXN');

        //For Fiserv
        Account auUserAccount = GC_TestUtil.createUserAccount('auUserAccount', '22222');
        Contact auCustomerContact = GC_TestUtil.createUserContact('Customer', 'Australia', auUserAccount.Id, 'australia_customer_test@cat.com.invalid');
        User auCustomerUser = GC_TestUtil.createCustomerUser(auCustomerContact, 'en_AU', 'AU');
        Account auCardAccount = GC_TestUtil.createCardAccount('customerAccountAU', '22222', 'Commercial_Account_Type', 'AU', '12345', auCustomerUser.Id);
        TA_Country__c countryAU = GC_TestUtil.createTestCountry('Australia', 'AU', 'AUD');

        List<GP_Properties__c> gpProperties = new List<GP_Properties__c>();
        gpProperties.add(new GP_Properties__c(Name = 'GC_CA_Web_DPENV', value__c = 'test'));
        gpProperties.add(new GP_Properties__c(Name = 'GC_CA_Web_GetAuthsByCardURL', value__c = 'test'));
        insert gpProperties;
    }

    @IsTest
    static void testTSYSSuccess(){
        GC_CA_Web_GetAuthorizations.GetAuthorizationsResp getAuthorizationsResp = new GC_CA_Web_GetAuthorizations.GetAuthorizationsResp();
        List<GC_CA_Web_GetAuthorizations.AuthItem> authItems = new List<GC_CA_Web_GetAuthorizations.AuthItem>();
        GC_CA_Web_GetAuthorizations.AuthItem authItem = new GC_CA_Web_GetAuthorizations.AuthItem();

        authItem.dateTimev = '2021-02-24T21:42:53.08-05:00';
        authItem.diversionIndicator = 'false';
        authItem.sequenceNumber = '123';

        GC_CA_Web_GetAuthorizations.Amount amount = new GC_CA_Web_GetAuthorizations.Amount();
        amount.currencyv = 'USD';
        amount.value = '94.56';
        authItem.amount = amount;
        authItem.response = 'APPROVED';

        GC_CA_Web_GetAuthorizations.AuthMetaItem authMetaItem = new GC_CA_Web_GetAuthorizations.AuthMetaItem();
        authMetaItem.originalCardNumber = '0846';
        authMetaItem.responseReason = 'APPROVED';
        authItem.meta = authMetaItem;

        authItem.authorizationId = '123';
        authItem.authorizationMessageType = 'INITIAL_AUTHORIZATION_REQUEST';
        authItem.accountCurrencyCode = 'USD';
        authItem.processingInformation = 'NORMAL_PROCESSING';

        GC_CA_Web_GetAuthorizations.MerchantItem merchantItem = new GC_CA_Web_GetAuthorizations.MerchantItem();
        merchantItem.categoryCode = '5046';
        merchantItem.id = '123';
        authItem.merchant = merchantItem;

        GC_CA_Web_GetAuthorizations.MsgSrcItem msgSrcItem = new GC_CA_Web_GetAuthorizations.MsgSrcItem();
        msgSrcItem.sourceCode = '123';
        msgSrcItem.sourceDescription = '123';
        authItem.messageSource = msgSrcItem;
        
        authItem.reason = '123';
        authItem.typev = 'PURCHASE';
        authItem.responseCode = '200';
        authItem.status = 'AMOUNT_INCLUDED';

        authItems.add(authItem);

        GC_CA_Web_GetAuthorizations.Identifiers identifiers = new GC_CA_Web_GetAuthorizations.Identifiers();
        identifiers.customerId = '12345';
        identifiers.accountId = '222';
        identifiers.cardLast4 = '9260';

        getAuthorizationsResp.identifiers = identifiers;
        getAuthorizationsResp.authorizations = authItems;
        String authReponseBody = JSON.serialize(getAuthorizationsResp);

        //Need to change the variable names to match the TYSYS response
        authReponseBody = authReponseBody.replace('"typev":', '"type":');
        authReponseBody = authReponseBody.replace('"dateTimev":', '"dateTime":');
        authReponseBody = authReponseBody.replace('"currencyv":', '"currency":');

        QueueHttpMock mockResponse = new QueueHttpMock();
        HttpResponse response = new HttpResponse();
        response.setStatus('200');
        response.setStatusCode(200);
        response.setBody(authReponseBody);

        mockResponse.addResponse(response);
        Test.setMock(HttpCalloutMock.class, mockResponse);

        User usr = [SELECT Id FROM User WHERE Email = 'mexico_customer_test@cat.com.invalid' LIMIT 1];
        
        Test.startTest();
            System.runAs(usr){
                Account accountOne = [SELECT Id FROM Account WHERE Name = 'customerAccountMX' LIMIT 1];
                GC_MCF_API_Utility.UserContext userContext = createUserContext(accountOne.Id, 'MX');
                GC_MCF_API_Utility.ApiResponse apiResponse = GC_CA_CCA_PendingTransactionsHandler.handle(new RestRequest(), userContext);
                Assert.isTrue(apiResponse.body.contains('MXN'), 'Missing currency code from response');
            }
        Test.stopTest();
    }

    @IsTest
    static void testTSYSError(){
        GC_CA_Web_GetAuthorizations.GetAuthorizationsErr getAuthorizationsErr = new GC_CA_Web_GetAuthorizations.GetAuthorizationsErr();
        getAuthorizationsErr.title = 'error';
        getAuthorizationsErr.status = 400;
        getAuthorizationsErr.detail = 'detail';
        getAuthorizationsErr.typev = 'errortype';

        List<GC_CA_Web_GetAuthorizations.ErrItem> getAuthorizationsErrors = new List<GC_CA_Web_GetAuthorizations.ErrItem>();
        GC_CA_Web_GetAuthorizations.ErrItem errItem = new GC_CA_Web_GetAuthorizations.ErrItem();
        errItem.field = 'field';
        errItem.rejected = 'rejected';
        errItem.message = 'message';
        getAuthorizationsErrors.add(errItem);
        getAuthorizationsErr.errors = getAuthorizationsErrors;
        String authReponseBody = JSON.serialize(getAuthorizationsErr);

        //Need to change the variable names to match the TYSYS response
        authReponseBody = authReponseBody.replace('"typev":', '"type":');

        QueueHttpMock mockResponse = new QueueHttpMock();
        HttpResponse response = new HttpResponse();
        response.setStatus('200');
        response.setStatusCode(200);
        response.setBody(authReponseBody);

        mockResponse.addResponse(response);
        Test.setMock(HttpCalloutMock.class, mockResponse);

        User usr = [SELECT Id FROM User WHERE Email = 'mexico_customer_test@cat.com.invalid' LIMIT 1];
        
        Test.startTest();
            System.runAs(usr){
                Account accountOne = [SELECT Id FROM Account WHERE Name = 'customerAccountMX' LIMIT 1];
                GC_MCF_API_Utility.UserContext userContext = createUserContext(accountOne.Id, 'MX');
                GC_MCF_API_Utility.ApiResponse apiResponse = GC_CA_CCA_PendingTransactionsHandler.handle(new RestRequest(), userContext);
                Assert.isTrue(apiResponse.body.contains('details'), 'Missing error details from response');
            }
        Test.stopTest();
    }

    @IsTest
    static void testTSYSErrorTwo(){
        GC_CA_Web_GetAuthorizations.GetAuthorizationsErr getAuthorizationsErr = new GC_CA_Web_GetAuthorizations.GetAuthorizationsErr();
        getAuthorizationsErr.title = 'error223';
        getAuthorizationsErr.status = 400;
        getAuthorizationsErr.detail = 'detail';
        getAuthorizationsErr.typev = 'errortype';

        String authReponseBody = JSON.serialize(getAuthorizationsErr);

        //Need to change the variable names to match the TYSYS response
        authReponseBody = authReponseBody.replace('"typev":', '"type":');

        QueueHttpMock mockResponse = new QueueHttpMock();
        HttpResponse response = new HttpResponse();
        response.setStatus('200');
        response.setStatusCode(200);
        response.setBody(authReponseBody);

        mockResponse.addResponse(response);
        Test.setMock(HttpCalloutMock.class, mockResponse);

        User usr = [SELECT Id FROM User WHERE Email = 'mexico_customer_test@cat.com.invalid' LIMIT 1];
        
        Test.startTest();
            System.runAs(usr){
                Account accountOne = [SELECT Id FROM Account WHERE Name = 'customerAccountMX' LIMIT 1];
                GC_MCF_API_Utility.UserContext userContext = createUserContext(accountOne.Id, 'MX');
                GC_MCF_API_Utility.ApiResponse apiResponse = GC_CA_CCA_PendingTransactionsHandler.handle(new RestRequest(), userContext);
                Assert.isTrue(apiResponse.body.contains('400'), 'Missing correct status code');
            }
        Test.stopTest();
    }

    @IsTest
    static void testFiservSuccess(){
        String authReponseBody = '{ "currencyCode": "36", "currencyNod": "2", "nbrAuths": "11", "authGrp": [ {'
                + ' "cardNbr": "0002810015335297796", "cardSeq": "1", "effDate": "20250519", "time": "143603", "authAmt": "100000",'
                + ' "merchCat": "0", "authCd": "001042", "crPlan": "10002", "actnRsn": "23", "actnRsnDesc": "OPENTOBUY", "finalActn": "D",'
                + ' "memoActn": "D", "txnCurrCode": "0", "origCurrAmt": "0", "inputSource": "U", "txnEnrichDate": "00000000",'
                + ' "txnEnrichTime": "0", "digitalCardIndicator": "0", "rba": "0" }, {"cardNbr": "0002810015335297796", "cardSeq": "1",'
                + ' "effDate": "20250520", "time": "151316", "authAmt": "900", "merchCat": "0", "authCd": "001935", "crPlan": "10002",'
                + ' "actnRsn": "23", "actnRsnDesc": "OPENTOBUY", "finalActn": "D", "memoActn": "D", "txnCurrCode": "0", "origCurrAmt": "0",'
                + ' "inputSource": "U", "txnEnrichDate": "00000000", "txnEnrichTime": "0", "digitalCardIndicator": "0", "rba": "0" }, {'
                + ' "cardNbr": "0002810015335297796", "cardSeq": "1", "effDate": "20250604", "time": "232622", "authAmt": "178900",'
                + ' "merchCat": "0", "authCd": "000479", "crPlan": "10002", "actnRsn": "0", "actnRsnDesc": "APPROVED", "finalActn": "A",'
                + ' "mercNameLoc": "T010WILLIAM ADAMS PTY LTDMELBOURNE VIC", "memoActn": "A", "txnCurrCode": "0", "origCurrAmt": "0",'
                + ' "transType": "0", "inputSource": "A", "txnEnrichDate": "00000000", "txnEnrichTime": "0", "digitalCardIndicator": "0", "rba": "0" }, {'
                + ' "cardNbr": "0002810015335297796", "cardSeq": "1", "effDate": "20250605", "time": "172758", "authAmt": "1850",'
                + ' "merchCat": "0", "authCd": "001396", "crPlan": "10002", "actnRsn": "0", "actnRsnDesc": "APPROVED", "finalActn": "A",'
                + ' "mercNameLoc": "T010WILLIAM ADAMS PTY LTDMELBOURNE VIC", "memoActn": "A", "txnCurrCode": "0", "origCurrAmt": "0",'
                + ' "transType": "0", "inputSource": "A", "txnEnrichDate": "00000000", "txnEnrichTime": "0", "digitalCardIndicator": "0", "rba": "0" }'
                + ' ], "openToBuy": "12687" }';
        
        QueueHttpMock mockResponse = new QueueHttpMock();
        HttpResponse response = new HttpResponse();
        response.setStatus('200');
        response.setStatusCode(200);
        response.setBody(authReponseBody);

        mockResponse.addResponse(response);
        Test.setMock(HttpCalloutMock.class, mockResponse);

        User usr = [SELECT Id FROM User WHERE Email = 'australia_customer_test@cat.com.invalid' LIMIT 1];
        
        Test.startTest();
            System.runAs(usr){
                Account accountOne = [SELECT Id FROM Account WHERE Name = 'customerAccountAU' LIMIT 1];
                GC_MCF_API_Utility.UserContext userContext = createUserContext(accountOne.Id, 'AU');
                GC_MCF_API_Utility.ApiResponse apiResponse = GC_CA_CCA_PendingTransactionsHandler.handle(new RestRequest(), userContext);
                Assert.isTrue(apiResponse.body.contains('AUD'), 'Missing currency code from response');
            }
        Test.stopTest();
    }

    @IsTest
    static void testFiservError(){
        String authReponseBody = '{ "errorCode": "123", "message": "system_error"}';
        
        QueueHttpMock mockResponse = new QueueHttpMock();
        HttpResponse response = new HttpResponse();
        response.setStatus('400');
        response.setStatusCode(400);
        response.setBody(authReponseBody);

        mockResponse.addResponse(response);
        Test.setMock(HttpCalloutMock.class, mockResponse);

        User usr = [SELECT Id FROM User WHERE Email = 'australia_customer_test@cat.com.invalid' LIMIT 1];
        
        Test.startTest();
            System.runAs(usr){
                Account accountOne = [SELECT Id FROM Account WHERE Name = 'customerAccountAU' LIMIT 1];
                GC_MCF_API_Utility.UserContext userContext = createUserContext(accountOne.Id, 'AU');
                GC_MCF_API_Utility.ApiResponse apiResponse = GC_CA_CCA_PendingTransactionsHandler.handle(new RestRequest(), userContext);
                Assert.isTrue(apiResponse.body.contains('system_error'), 'Missing error message from response');
            }
        Test.stopTest();
    }

    private static GC_MCF_API_Utility.UserContext createUserContext(Id accountId, String countryCode) {
        TA_Country__c countryConfig = [SELECT Id, Name, Country_Code__c, GP_Currency_Code__c FROM TA_Country__c WHERE Country_Code__c = :countryCode LIMIT 1];
        GC_MCF_API_Utility.UserContext userContext = new GC_MCF_API_Utility.UserContext();
        userContext.accountId = accountId;
        userContext.countryConfig = countryConfig;
        return userContext;
    }
}