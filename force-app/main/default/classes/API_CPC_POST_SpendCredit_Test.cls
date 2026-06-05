/*<!--
- @author  CAT FI Perficient
- @date    07 JULY 2023
- @group
-
- @description
- This is a test class for Spend Cat Credits web service
- @log
- =======================================================================================
- Date            Developer                               Description
- =======================================================================================
- 07 JULY 2023    CAT FI Perficient (Sean Begna)          Initial Creation
- 12 JULY 2023    CAT FI Perficient (Sean Begna)          Updated field names per final API documentation
- 10 AUG 2023     CAT FI Perficient (Sean Begna)          Added Dealer_Location__c instead of Account
-->*/

@isTest
public with sharing class API_CPC_POST_SpendCredit_Test {
/*
    static final Decimal AMMOUNT_ISSUED = 500.99;
    static final String DEALER_CODE = 'D123';
    static final String USER_EMAIL = 'cpc_test@cat.com.invalid';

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
        Dealer_Code__c = DEALER_CODE
    );

    static CPC_Prepaid_Program__c TEST_PROGRAM = new CPC_Prepaid_Program__c(
        Name = 'Test Program',
        Source__c = 'AU_CPC',
        Country__c = 'Australia'
    );
*/
    //static API_CPC_POST_SpendCredit_Handler.Request TEST_REQUEST = new API_CPC_POST_SpendCredit_Handler.Request(
    //    /*accountRowId = */ '', // TODO: Fill this inside each test case
    //    /*accountCountry = */ 'AU',
    //    /*invoiceNumber = */ '10000004',
    //    /*spendAmount = */ '55.75',
    //    /*invoiceType = */ 'Parts',
    //    /*dealerCustomerNumber = */ '12345678',
    //    /*dealerCode = */ DEALER_CODE,
    //    /*originApplicationName = */ 'PCC',
    //    /*userEmail = */ USER_EMAIL,
    //    /*dealerInvoiceNumber = */ '10000005',
    //    /*originApplicationUsername = */ 'pcc_test@pcc.cat.com.invalid',
    //    '',
    //    '',
    //    '',
    //    /*invoiceCurrency = */ 'AUD',
    //    ''
    //);
/*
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
    }

    // Helper method used in each test case
    static void validate(String serializedRequest, Decimal expectedStatusCode) {
        RestContext.request = new RestRequest();
        RestContext.request.requestURI = '/services/apexrest/spendCredit';
        RestContext.request.httpMethod = 'POST';
        RestContext.request.addHeader('Content-Type', 'application/json');
        RestContext.request.requestBody = Blob.valueOf(serializedRequest);
        RestContext.response = new RestResponse();
        API_CPC_POST_SpendCredit.run();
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
        API_CPC_POST_SpendCredit_Handler.Request spendCreditRequest = TEST_REQUEST;
        spendCreditRequest.accountRowId = testAccount.ID;
        String serializedRequest = JSON.serialize(spendCreditRequest);
        System.debug('Request: ' + serializedRequest);
        Test.startTest();
        // Successful: 200
        validate(serializedRequest, 200);
        Test.stopTest();
    }

    @isTest
    static void testEmptyRequest() {
        API_CPC_POST_SpendCredit_Handler.Request spendCreditRequest = new API_CPC_POST_SpendCredit_Handler.Request();
        String serializedRequest = JSON.serialize(spendCreditRequest);
        System.debug('Request: ' + serializedRequest);
        Test.startTest();
        // Missing fields: 400
        validate(serializedRequest, 400);
        Test.stopTest();
    }

    @isTest
    static void testGarbageAccountId() {
        API_CPC_POST_SpendCredit_Handler.Request spendCreditRequest = TEST_REQUEST;
        spendCreditRequest.accountRowId = 'garbage';
        String serializedRequest = JSON.serialize(spendCreditRequest);
        System.debug('Request: ' + serializedRequest);
        Test.startTest();
        // Invalid casting: 400
        validate(serializedRequest, 400);
        Test.stopTest();
    }

    @isTest
    static void testInvalidAccountId() {
        API_CPC_POST_SpendCredit_Handler.Request spendCreditRequest = TEST_REQUEST;
        spendCreditRequest.accountRowId = '000000000000000000';
        String serializedRequest = JSON.serialize(spendCreditRequest);
        System.debug('Request: ' + serializedRequest);
        Test.startTest();
        // Account not found: 400
        validate(serializedRequest, 400);
        Test.stopTest();
    }

    @isTest
    static void testInsufficientBalance() {
        Account testAccount = [
            SELECT ID, AccountNumber
            FROM Account
            WHERE AccountNumber = :TEST_ACCOUNT.AccountNumber
            LIMIT 1
        ];
        API_CPC_POST_SpendCredit_Handler.Request spendCreditRequest = TEST_REQUEST;
        spendCreditRequest.accountRowId = testAccount.ID;
        spendCreditRequest.spendAmount = String.valueOf(AMMOUNT_ISSUED * 2);
        String serializedRequest = JSON.serialize(spendCreditRequest);
        System.debug('Request: ' + serializedRequest);
        Test.startTest();
        // Insufficient Balance: 400
        validate(serializedRequest, 400);
        Test.stopTest();
    }

    @isTest
    static void testInvalidUserEmail() {
        Account testAccount = [
            SELECT ID, AccountNumber
            FROM Account
            WHERE AccountNumber = :TEST_ACCOUNT.AccountNumber
            LIMIT 1
        ];
        API_CPC_POST_SpendCredit_Handler.Request spendCreditRequest = TEST_REQUEST;
        spendCreditRequest.accountRowId = testAccount.ID;
        spendCreditRequest.userEmail = 'unformatted_email';
        String serializedRequest = JSON.serialize(spendCreditRequest);
        System.debug('Request: ' + serializedRequest);
        Test.startTest();
        // Email not formatted: 400
        validate(serializedRequest, 400);
        Test.stopTest();
    }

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