/*<!--
- @author  CAT FI Perficient
- @date    27 FEB 2024
- @group
-
- @description
- This is a test class for Spend web services
- @log
- =======================================================================================
- Date            Developer                               Description
- =======================================================================================
- 27 FEB 2024     CAT FI Perficient (Niraj Baghele)         Initial Creation
-->*/

@isTest
public with sharing class API_POS_SpendCreditTest {

    static final Decimal AMMOUNT_ISSUED = 500.99;
    static final Decimal TRANSACTION_AMOUNT = 500.01;
    static final String DEALER_CODE = 'D123';
    static final String USER_EMAIL = 'cpc_test@cat.com.invalid';
    static list<API_Error_Messages__mdt> lstErrorMsgRec;
    static list<API_Error_Sub_Code__mdt> lstChild;
    static Decimal catCreditAccountBalance;
    
    static Account TEST_ACCOUNT = new Account(
        Name = 'Test Account',
        AccountNumber = '8401010303050507',
        Account_Country__c = 'AU',
        CurrencyIsoCode = 'AUD',
        Source__c = 'AU_CPC',
        RecordTypeID = AdminUtility.getAccountRecordTypeId('Prepaid_Credit_Account_Type')
    );

    static Dealer_Location__c TEST_DEALER = new Dealer_Location__c(
        Name = DEALER_CODE,
        Dealer_Name__c = 'Test Dealer',
        Dealer_Location_Name__c = 'Test Dealer Loc',
        Dealer_Code__c = DEALER_CODE,
        Country__c = 'AU',
        API_User_Credentials__c = '33aa372a-a4e4-11ea-bb37-0242ac130002'
    );

    static CPC_Prepaid_Program__c TEST_PROGRAM = new CPC_Prepaid_Program__c(
        Name = 'Test Program',
        Source__c = 'AU_CPC',
        Country__c = 'Australia'
    );

    @testSetup
    static void setup() {
        insert TEST_ACCOUNT;
        insert TEST_DEALER;
        insert TEST_PROGRAM;
        CPC_Prepaid_Credit__c testCredit = new CPC_Prepaid_Credit__c(
            Account__c = TEST_ACCOUNT.ID,
            CPC_Prepaid_Program__c = TEST_PROGRAM.ID,
            CurrencyIsoCode = 'AUD',
            Source__c = 'AU_CPC',
            CPC_Amount_Issued__c = AMMOUNT_ISSUED,
            CPC_Status__c = 'Active'
        );
        insert testCredit;
        Contact testContact = new Contact(
            LastName = 'Test Contact',
            AccountId = TEST_ACCOUNT.ID,
            Email = USER_EMAIL
        );
        insert testContact;
        CPC_Prepaid_Credit_POS_Order__c testCreditOrder = new CPC_Prepaid_Credit_POS_Order__c(
            Source__c = 'AU_CPC',
            Account__c = TEST_ACCOUNT.Id,
            CurrencyIsoCode = 'AUD'
        );
        insert testCreditOrder;
        CPC_Prepaid_Credit_Transaction__c testCreditTrx = new CPC_Prepaid_Credit_Transaction__c(
            Source__c = 'AU_CPC',
            CPC_Prepaid_Credit_POS_Order__c = testCreditOrder.Id, //CPC_Prepaid_Credit_POS_Order__c
            CPC_Prepaid_Credit__c = testCredit.Id,
            CPC_Transaction_Amount__c = TRANSACTION_AMOUNT,
            CurrencyIsoCode = 'AUD'
        );
        insert testCreditTrx;
    }

    // Helper method used in each test case
    static void validate(String serializedRequest, Decimal expectedStatusCode) {
        RestContext.request = new RestRequest();
        RestContext.request.requestURI = '/catCredits/dealer/spend';
        string uri = '/catCredits/dealer/spend';
        RestContext.request.httpMethod = 'POST';
        RestContext.request.addHeader('Content-Type', 'application/json');
        RestContext.request.addHeader('x-cat-consumer-key', TEST_DEALER.API_User_Credentials__c);
        system.debug('**serializedRequest**'+serializedRequest);
        RestContext.request.requestBody = Blob.valueOf(serializedRequest);
        RestContext.response = new RestResponse();
        lstErrorMsgRec = [select ErrorCode__c,Error_Message__c,Generic_Error_Message__c,Integration_Name__c,sub_Type__c,URI__c,(select Id,Error_Code__c,Error_Message__c,nodeName__c,Required__c,confidential__c,API_Error_Message__r.Generic_Error_Message__c from API_Error_Childs__r) from API_Error_Messages__mdt where URI__c =:uri];
        lstChild = [select Id,Error_Code__c,Error_Message__c,nodeName__c,Required__c,confidential__c,API_Error_Message__r.Generic_Error_Message__c from API_Error_Sub_Code__mdt where API_Error_Message__r.URI__c =:uri ];
        system.debug('**lstErrorMsgRec**'+lstErrorMsgRec);
        system.debug('**lstChild**'+lstChild);
        API_POS_Credit_Dealer_Spend.run();
        System.debug('Response: ' + RestContext.response.responseBody.toString());
        System.assertEquals(expectedStatusCode, RestContext.response.statusCode);
    }

    static void validateComm(String serializedRequest, Decimal expectedStatusCode) {
        RestContext.request = new RestRequest();
        RestContext.request.requestURI = '/catCredits/spend';
        string uri = '/catCredits/spend';
        RestContext.request.httpMethod = 'POST';
        RestContext.request.addHeader('Content-Type', 'application/json');
        system.debug('**serializedRequest**'+serializedRequest);
        RestContext.request.requestBody = Blob.valueOf(serializedRequest);
        RestContext.response = new RestResponse();
        lstErrorMsgRec = [select ErrorCode__c,Error_Message__c,Generic_Error_Message__c,Integration_Name__c,sub_Type__c,URI__c,(select Id,Error_Code__c,Error_Message__c,nodeName__c,Required__c,confidential__c,API_Error_Message__r.Generic_Error_Message__c from API_Error_Childs__r) from API_Error_Messages__mdt where URI__c =:uri];
        lstChild = [select Id,Error_Code__c,Error_Message__c,nodeName__c,Required__c,confidential__c,API_Error_Message__r.Generic_Error_Message__c from API_Error_Sub_Code__mdt where API_Error_Message__r.URI__c =:uri ];
        system.debug('**lstErrorMsgRec**'+lstErrorMsgRec);
        system.debug('**lstChild**'+lstChild);
        API_POS_Credit_Commerce_Spend.run();
        System.debug('Response: ' + RestContext.response.responseBody.toString());
        System.assertEquals(expectedStatusCode, RestContext.response.statusCode);
    }
    @isTest
    static void testHappyResponse() {
        Account testAccount = [
            SELECT ID, AccountNumber
            FROM Account
            WHERE AccountNumber = :TEST_ACCOUNT.AccountNumber
            LIMIT 1
        ];
        
         Dealer_Location__c testDealer = [
            SELECT ID, API_User_Credentials__c
            FROM Dealer_Location__c
            WHERE Name = :DEALER_CODE
            LIMIT 1
        ];
        
        system.debug('**TEST_DEALER.Id**'+TEST_DEALER.Id);
        system.debug('**TEST_DEALER.Id**'+TEST_DEALER.Id);
        API_POS_GenerateJSON.Request TEST_DEALER_REQUEST = new  API_POS_GenerateJSON.Request();
        TEST_DEALER_REQUEST.accountId = testAccount.Id;
        TEST_DEALER_REQUEST.accountCountry = 'AU';
        TEST_DEALER_REQUEST.tenderAmount = '2';
        TEST_DEALER_REQUEST.tenderCurrency = 'AUD';
        TEST_DEALER_REQUEST.invoiceType = 'Service';
        TEST_DEALER_REQUEST.dealerDocumentNumber = '123456';
        TEST_DEALER_REQUEST.dealerCustomerNumber = '123456';
        TEST_DEALER_REQUEST.dealerLocationId = testDealer.Id;
        TEST_DEALER_REQUEST.originApplicationName = 'ERP';
        TEST_DEALER_REQUEST.tenderAmountForeignCurrency = '135.51';
        TEST_DEALER_REQUEST.orderTotalAmount = '10';
        TEST_DEALER_REQUEST.orderTotalAmountForeignCurrency = '100';
        TEST_DEALER_REQUEST.tenderForeignCurrency = 'USD';
        system.debug('**TEST_DEALER_REQUEST**'+TEST_DEALER_REQUEST);
        
        String serializedRequest = JSON.serialize(TEST_DEALER_REQUEST);
        System.debug('Request: ' + serializedRequest);
        Test.startTest();
        // Successful: 200
        validate(serializedRequest, 200);
        Test.stopTest();
    }
 
    @isTest
    static void testFailedResponse() {
        Account testAccount = [
            SELECT ID, AccountNumber
            FROM Account
            WHERE AccountNumber = :TEST_ACCOUNT.AccountNumber
            LIMIT 1
        ];
        Dealer_Location__c testDealer = [
            SELECT ID
            FROM Dealer_Location__c
            WHERE Name = :DEALER_CODE
            LIMIT 1
        ];
        API_POS_GenerateJSON.Request TEST_DEALER_REQUEST = new  API_POS_GenerateJSON.Request();
        TEST_DEALER_REQUEST.accountId = testAccount.Id;
        TEST_DEALER_REQUEST.accountCountry = 'MX';
        TEST_DEALER_REQUEST.tenderAmount = '15';
        TEST_DEALER_REQUEST.tenderCurrency = 'AUD';
        TEST_DEALER_REQUEST.invoiceType = 'Service';
        TEST_DEALER_REQUEST.dealerDocumentNumber = '123456';
        TEST_DEALER_REQUEST.dealerCustomerNumber = '123456';
        TEST_DEALER_REQUEST.dealerLocationId = testDealer.Id;
        TEST_DEALER_REQUEST.originApplicationName = 'ERP';
        TEST_DEALER_REQUEST.tenderAmountForeignCurrency = '135.51';
        TEST_DEALER_REQUEST.orderTotalAmount = '10';
        TEST_DEALER_REQUEST.orderTotalAmountForeignCurrency = '100';
        TEST_DEALER_REQUEST.tenderForeignCurrency = 'USD';
        
        String serializedRequest = JSON.serialize(TEST_DEALER_REQUEST);
        System.debug('Request: ' + serializedRequest);
        Test.startTest();
        // Successful: 200
        validate(serializedRequest, 400);
        Test.stopTest();
    }
    
    @isTest
    static void testEmptyRequest() {
        Account testAccount = [
            SELECT ID, AccountNumber
            FROM Account
            WHERE AccountNumber = :TEST_ACCOUNT.AccountNumber
            LIMIT 1
        ];
        Dealer_Location__c testDealer = [
            SELECT ID
            FROM Dealer_Location__c
            WHERE Name = :DEALER_CODE
            LIMIT 1
        ];
        
        API_POS_GenerateJSON.Request TEST_DEALER_REQUEST = new  API_POS_GenerateJSON.Request();
        TEST_DEALER_REQUEST.accountId = '';
        TEST_DEALER_REQUEST.accountCountry = '';
        TEST_DEALER_REQUEST.tenderAmount = '';
        TEST_DEALER_REQUEST.tenderCurrency = '';
        TEST_DEALER_REQUEST.invoiceType = '';
        TEST_DEALER_REQUEST.dealerDocumentNumber = '';
        TEST_DEALER_REQUEST.dealerCustomerNumber = '';
        TEST_DEALER_REQUEST.dealerLocationId = '';
        TEST_DEALER_REQUEST.originApplicationName = '';
        TEST_DEALER_REQUEST.tenderAmountForeignCurrency = '135.51';
        TEST_DEALER_REQUEST.orderTotalAmount = '10';
        TEST_DEALER_REQUEST.orderTotalAmountForeignCurrency = '100';
        TEST_DEALER_REQUEST.tenderForeignCurrency = 'USD';
        
        String serializedRequest = JSON.serialize(TEST_DEALER_REQUEST);
        System.debug('Request: ' + serializedRequest);
        Test.startTest();
        // Response: 400
        validate(serializedRequest, 400);
        Test.stopTest();
    }

    @isTest
    static void testGarbageAccountId() {
		Account testAccount = [
            SELECT ID, AccountNumber
            FROM Account
            WHERE AccountNumber = :TEST_ACCOUNT.AccountNumber
            LIMIT 1
        ];
        Dealer_Location__c testDealer = [
            SELECT ID
            FROM Dealer_Location__c
            WHERE Name = :DEALER_CODE
            LIMIT 1
        ];
        
        API_POS_GenerateJSON.Request TEST_DEALER_REQUEST = new  API_POS_GenerateJSON.Request();
        TEST_DEALER_REQUEST.accountId = 'garbage';
        TEST_DEALER_REQUEST.accountCountry = 'AU';
        TEST_DEALER_REQUEST.tenderAmount = '2';
        TEST_DEALER_REQUEST.tenderCurrency = 'AUD';
        TEST_DEALER_REQUEST.invoiceType = 'Service';
        TEST_DEALER_REQUEST.dealerDocumentNumber = '123456';
        TEST_DEALER_REQUEST.dealerCustomerNumber = '123456';
        TEST_DEALER_REQUEST.dealerLocationId = testDealer.Id;
        TEST_DEALER_REQUEST.originApplicationName = 'ERP';
        TEST_DEALER_REQUEST.tenderAmountForeignCurrency = '135.51';
        TEST_DEALER_REQUEST.orderTotalAmount = '10';
        TEST_DEALER_REQUEST.orderTotalAmountForeignCurrency = '100';
        TEST_DEALER_REQUEST.tenderForeignCurrency = 'USD';
        
        String serializedRequest = JSON.serialize(TEST_DEALER_REQUEST);
        Test.startTest();
        // Response: 400
        validate(serializedRequest, 400);
        Test.stopTest();
    }
        
    @isTest
    static void testInvalidAccountId() {
        Account testAccount = [
            SELECT ID, AccountNumber
            FROM Account
            WHERE AccountNumber = :TEST_ACCOUNT.AccountNumber
            LIMIT 1
        ];
        Dealer_Location__c testDealer = [
            SELECT ID
            FROM Dealer_Location__c
            WHERE Name = :DEALER_CODE
            LIMIT 1
        ];
        
        API_POS_GenerateJSON.Request TEST_DEALER_REQUEST = new  API_POS_GenerateJSON.Request();
        TEST_DEALER_REQUEST.accountId = '000000000000000000';
        TEST_DEALER_REQUEST.accountCountry = 'AU';
        TEST_DEALER_REQUEST.tenderAmount = '2';
        TEST_DEALER_REQUEST.tenderCurrency = 'AUD';
        TEST_DEALER_REQUEST.invoiceType = 'Service';
        TEST_DEALER_REQUEST.dealerDocumentNumber = '123456';
        TEST_DEALER_REQUEST.dealerCustomerNumber = '123456';
        TEST_DEALER_REQUEST.dealerLocationId = testDealer.Id;
        TEST_DEALER_REQUEST.originApplicationName = 'ERP';
        TEST_DEALER_REQUEST.tenderAmountForeignCurrency = '135.51';
        TEST_DEALER_REQUEST.orderTotalAmount = '10';
        TEST_DEALER_REQUEST.orderTotalAmountForeignCurrency = '100';
        TEST_DEALER_REQUEST.tenderForeignCurrency = 'USD';
        
        String serializedRequest = JSON.serialize(TEST_DEALER_REQUEST);
        Test.startTest();
        // Response: 400
        validate(serializedRequest, 400);
        Test.stopTest();
        
    }

    @isTest
    static void testInsufficientBalance() {
        Account testAccount = [
            SELECT ID, AccountNumber, CPC_Prepaid_Credit_Account_Balance__c
            FROM Account
            WHERE AccountNumber = :TEST_ACCOUNT.AccountNumber
            LIMIT 1
        ];
        Dealer_Location__c testDealer = [
            SELECT ID
            FROM Dealer_Location__c
            WHERE Name = :DEALER_CODE
            LIMIT 1
        ];
        
        API_POS_GenerateJSON.Request TEST_DEALER_REQUEST = new  API_POS_GenerateJSON.Request();
        TEST_DEALER_REQUEST.accountId = testAccount.Id;
        TEST_DEALER_REQUEST.accountCountry = 'AU';
        TEST_DEALER_REQUEST.tenderAmount = String.valueOf(AMMOUNT_ISSUED * 2);
        TEST_DEALER_REQUEST.tenderCurrency = 'AUD';
        TEST_DEALER_REQUEST.invoiceType = 'Service';
        TEST_DEALER_REQUEST.dealerDocumentNumber = '123456';
        TEST_DEALER_REQUEST.dealerCustomerNumber = '123456';
        TEST_DEALER_REQUEST.dealerLocationId = testDealer.Id;
        TEST_DEALER_REQUEST.originApplicationName = 'ERP';
        TEST_DEALER_REQUEST.tenderAmountForeignCurrency = '135.51';
        TEST_DEALER_REQUEST.orderTotalAmount = String.valueOf(AMMOUNT_ISSUED * 2);
        TEST_DEALER_REQUEST.orderTotalAmountForeignCurrency = '100';
        TEST_DEALER_REQUEST.tenderForeignCurrency = 'USD';
        
        String serializedRequest = JSON.serialize(TEST_DEALER_REQUEST);
        Test.startTest();
        // Response: 400
        validate(serializedRequest, 400);
        Test.stopTest();
    }
    
    @isTest
    static void testTotalAmtLessTenderAmt() {
        Account testAccount = [
            SELECT ID, AccountNumber
            FROM Account
            WHERE AccountNumber = :TEST_ACCOUNT.AccountNumber
            LIMIT 1
        ];
        Dealer_Location__c testDealer = [
            SELECT ID
            FROM Dealer_Location__c
            WHERE Name = :DEALER_CODE
            LIMIT 1
        ];
        
        API_POS_GenerateJSON.Request TEST_DEALER_REQUEST = new  API_POS_GenerateJSON.Request();
        TEST_DEALER_REQUEST.accountId = testAccount.Id;
        TEST_DEALER_REQUEST.accountCountry = 'AU';
        TEST_DEALER_REQUEST.tenderAmount = '10';
        TEST_DEALER_REQUEST.tenderCurrency = 'AUD';
        TEST_DEALER_REQUEST.invoiceType = 'Service';
        TEST_DEALER_REQUEST.dealerDocumentNumber = '123456';
        TEST_DEALER_REQUEST.dealerCustomerNumber = '123456';
        TEST_DEALER_REQUEST.dealerLocationId = testDealer.Id;
        TEST_DEALER_REQUEST.originApplicationName = 'ERP';
        TEST_DEALER_REQUEST.tenderAmountForeignCurrency = '135.51';
        TEST_DEALER_REQUEST.orderTotalAmount = '5';
        TEST_DEALER_REQUEST.orderTotalAmountForeignCurrency = '100';
        TEST_DEALER_REQUEST.tenderForeignCurrency = 'USD';
        
        String serializedRequest = JSON.serialize(TEST_DEALER_REQUEST);
        Test.startTest();
        // Response: 400
        validate(serializedRequest, 400);
        Test.stopTest();
    }
    
    @isTest
    static void testTenderCurrency() {
        Account testAccount = [
            SELECT ID, AccountNumber, CurrencyIsoCode
            FROM Account
            WHERE AccountNumber = :TEST_ACCOUNT.AccountNumber
            LIMIT 1
        ];
        Dealer_Location__c testDealer = [
            SELECT ID
            FROM Dealer_Location__c
            WHERE Name = :DEALER_CODE
            LIMIT 1
        ];
        
        API_POS_GenerateJSON.Request TEST_DEALER_REQUEST = new  API_POS_GenerateJSON.Request();
        TEST_DEALER_REQUEST.accountId = testAccount.Id;
        TEST_DEALER_REQUEST.accountCountry = 'AU';
        TEST_DEALER_REQUEST.tenderAmount = '5';
        TEST_DEALER_REQUEST.tenderCurrency = 'MXN';
        TEST_DEALER_REQUEST.invoiceType = 'Service';
        TEST_DEALER_REQUEST.dealerDocumentNumber = '123456';
        TEST_DEALER_REQUEST.dealerCustomerNumber = '123456';
        TEST_DEALER_REQUEST.dealerLocationId = testDealer.Id;
        TEST_DEALER_REQUEST.originApplicationName = 'ERP';
        TEST_DEALER_REQUEST.tenderAmountForeignCurrency = '135.51';
        TEST_DEALER_REQUEST.orderTotalAmount = '10';
        TEST_DEALER_REQUEST.orderTotalAmountForeignCurrency = '100';
        TEST_DEALER_REQUEST.tenderForeignCurrency = 'USD';
        
        String serializedRequest = JSON.serialize(TEST_DEALER_REQUEST);
        Test.startTest();
        // Response: 400
        validate(serializedRequest, 400);
        Test.stopTest();
    }
        
    @isTest
    static void testDealerLocationList() {
        Account testAccount = [
            SELECT ID, AccountNumber, CurrencyIsoCode
            FROM Account
            WHERE AccountNumber = :TEST_ACCOUNT.AccountNumber
            LIMIT 1
        ];
        Dealer_Location__c testDealer = [
            SELECT ID
            FROM Dealer_Location__c
            WHERE Name = :DEALER_CODE
            LIMIT 1
        ];
        
        API_POS_GenerateJSON.Request TEST_DEALER_REQUEST = new  API_POS_GenerateJSON.Request();
        TEST_DEALER_REQUEST.accountId = testAccount.Id;
        TEST_DEALER_REQUEST.accountCountry = 'AU';
        TEST_DEALER_REQUEST.tenderAmount = '5';
        TEST_DEALER_REQUEST.tenderCurrency = 'AUD';
        TEST_DEALER_REQUEST.invoiceType = 'Service';
        TEST_DEALER_REQUEST.dealerDocumentNumber = '123456';
        TEST_DEALER_REQUEST.dealerCustomerNumber = '123456';
        TEST_DEALER_REQUEST.dealerLocationId = 'abcDEFghi';
        TEST_DEALER_REQUEST.originApplicationName = 'ERP';
        TEST_DEALER_REQUEST.tenderAmountForeignCurrency = '135.51';
        TEST_DEALER_REQUEST.orderTotalAmount = '10';
        TEST_DEALER_REQUEST.orderTotalAmountForeignCurrency = '100';
        TEST_DEALER_REQUEST.tenderForeignCurrency = 'USD';
        
        String serializedRequest = JSON.serialize(TEST_DEALER_REQUEST);
        Test.startTest();
        // Response: 400
        validate(serializedRequest, 400);
        Test.stopTest();
    }

    @isTest
    static void testInvalidUserEmail() {
        Account testAccount = [
            SELECT ID, AccountNumber, CurrencyIsoCode
            FROM Account
            WHERE AccountNumber = :TEST_ACCOUNT.AccountNumber
            LIMIT 1
        ];
        Dealer_Location__c testDealer = [
            SELECT ID
            FROM Dealer_Location__c
            WHERE Name = :DEALER_CODE
            LIMIT 1
        ];
        API_POS_GenerateJSON.Request TEST_COMMERCE_REQUEST = new  API_POS_GenerateJSON.Request();
		TEST_COMMERCE_REQUEST.accountId =  testAccount.Id;
        TEST_COMMERCE_REQUEST.accountCountry = 'AU';
        TEST_COMMERCE_REQUEST.onlineOrderId = '10000100';
        TEST_COMMERCE_REQUEST.tenderAmount = '10.00';
        TEST_COMMERCE_REQUEST.tenderCurrency = 'AUD';
        TEST_COMMERCE_REQUEST.invoiceType = 'Service';
        TEST_COMMERCE_REQUEST.dealerCustomerNumber = '123456';
        TEST_COMMERCE_REQUEST.dealerCode = DEALER_CODE;
        TEST_COMMERCE_REQUEST.originApplicationName = 'PCC';
        TEST_COMMERCE_REQUEST.userEmail = 'au_cpc_test@cat.com.invalid';
        TEST_COMMERCE_REQUEST.tenderForeignCurrency = 'USD';
        TEST_COMMERCE_REQUEST.tenderAmountForeignCurrency = '135.51';
        TEST_COMMERCE_REQUEST.orderTotalAmount = '10.00';
        TEST_COMMERCE_REQUEST.orderTotalAmountForeignCurrency = '500.00';

        String serializedRequest = JSON.serialize(TEST_COMMERCE_REQUEST);
        Test.startTest();
        // Response: 400
        validateComm(serializedRequest, 400);
        Test.stopTest();
    }
    
    @isTest
    static void testDealerListComm() {
        Account testAccount = [
            SELECT ID, AccountNumber, CurrencyIsoCode
            FROM Account
            WHERE AccountNumber = :TEST_ACCOUNT.AccountNumber
            LIMIT 1
        ];
        Dealer_Location__c testDealer = [
            SELECT ID
            FROM Dealer_Location__c
            WHERE Name = :DEALER_CODE
            LIMIT 1
        ];
        API_POS_GenerateJSON.Request TEST_COMMERCE_REQUEST = new  API_POS_GenerateJSON.Request();
		TEST_COMMERCE_REQUEST.accountId =  testAccount.Id;
        TEST_COMMERCE_REQUEST.accountCountry = 'AU';
        TEST_COMMERCE_REQUEST.onlineOrderId = '10000100';
        TEST_COMMERCE_REQUEST.tenderAmount = '10.00';
        TEST_COMMERCE_REQUEST.tenderCurrency = 'AUD';
        TEST_COMMERCE_REQUEST.invoiceType = 'Service';
        TEST_COMMERCE_REQUEST.dealerCustomerNumber = '123456';
        TEST_COMMERCE_REQUEST.dealerCode = 'T010';
        TEST_COMMERCE_REQUEST.originApplicationName = 'PCC';
        TEST_COMMERCE_REQUEST.userEmail = USER_EMAIL;
        TEST_COMMERCE_REQUEST.tenderForeignCurrency = 'USD';
        TEST_COMMERCE_REQUEST.tenderAmountForeignCurrency = '135.51';
        TEST_COMMERCE_REQUEST.orderTotalAmount = '10.00';
        TEST_COMMERCE_REQUEST.orderTotalAmountForeignCurrency = '500.00';

        String serializedRequest = JSON.serialize(TEST_COMMERCE_REQUEST);
        Test.startTest();
        // Response: 400
        validateComm(serializedRequest, 400);
        Test.stopTest();
    }
    
/*
    @isTest
    static void testInactiveContact() {
        Account testAccount = [
            SELECT ID, AccountNumber
            FROM Account
            WHERE AccountNumber = :TEST_ACCOUNT.AccountNumber
            LIMIT 1
        ];
        Contact inactiveContact = [
            SELECT ID, AccountId, Inactive__c
            FROM Contact
            WHERE AccountId = :testAccount.ID
            LIMIT 1
        ];
        inactiveContact.Inactive__c = true;
        update inactiveContact;
        API_CPC_POST_SpendCredit_Handler.Request spendCreditRequest = TEST_REQUEST;
        spendCreditRequest.accountRowId = testAccount.ID;
        String serializedRequest = JSON.serialize(spendCreditRequest);
        System.debug('Request: ' + serializedRequest);
        Test.startTest();
        // Inactive contact: 400
        validate(serializedRequest, 400);
        Test.stopTest();
    }

    @isTest
    static void testUnauthorizedContact() {
        Account testAccount = [
            SELECT ID, AccountNumber
            FROM Account
            WHERE AccountNumber = :TEST_ACCOUNT.AccountNumber
            LIMIT 1
        ];
        API_CPC_POST_SpendCredit_Handler.Request spendCreditRequest = TEST_REQUEST;
        spendCreditRequest.accountRowId = testAccount.ID;
        spendCreditRequest.userEmail = 'unauthorized@email.com';
        String serializedRequest = JSON.serialize(spendCreditRequest);
        System.debug('Request: ' + serializedRequest);
        Test.startTest();
        // Unauthorized contact: 400
        validate(serializedRequest, 400);
        Test.stopTest();
    }*/
}