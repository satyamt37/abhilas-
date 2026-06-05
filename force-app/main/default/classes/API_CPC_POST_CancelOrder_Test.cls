/*<!--
- @author  CAT FI Perficient
- @date    09 JULY 2023
- @group
-
- @description
- This is a test class for Cancel Cat Credit Order web service
- @log
- =======================================================================================
- Date            Developer                               Description
- =======================================================================================
- 09 JULY 2023    CAT FI Perficient (Sean Begna)          Initial Creation
- 12 JULY 2023    CAT FI Perficient (Sean Begna)          Updated field names per final API documentation
-->*/

@isTest
public with sharing class API_CPC_POST_CancelOrder_Test {

   /* static final Decimal AMMOUNT_ISSUED = 500.99;
    static final String DEALER_CODE = 'D123';
    static final String SYSTEM_NAME = 'PCC';
    static final String INVOICE_NUMBER = '10000005';
    static final String USER_EMAIL = 'cpc_test@cat.com.invalid';
    static final String ACCOUNT_COUNTRY = 'AU';

    static Account TEST_ACCOUNT = new Account(
        Name = 'Test Account',
        AccountNumber = '840101030305050',
        CurrencyIsoCode = 'USD',
        Source__c = 'AU_CPC',
        Account_Country__c = 'AU',
        RecordTypeID = AdminUtility.getAccountRecordTypeId('Prepaid_Credit_Account_Type')
    );

    static CPC_Prepaid_Program__c TEST_PROGRAM = new CPC_Prepaid_Program__c(
        Name = 'Test Program',
        Source__c = 'AU_CPC',
        Country__c = 'Australia'
    );

    @testSetup
    static void setup() {
        insert TEST_ACCOUNT;
        insert TEST_PROGRAM;
        CPC_Prepaid_Credit__c testCredit = new CPC_Prepaid_Credit__c(
            Account__c = TEST_ACCOUNT.ID,
            CurrencyIsoCode = TEST_ACCOUNT.CurrencyIsoCode,
            CPC_Prepaid_Program__c = TEST_PROGRAM.ID,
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
        CPC_Prepaid_Credit_POS_Order__c testOrder = new CPC_Prepaid_Credit_POS_Order__c(
            Account__c = TEST_ACCOUNT.ID,
            CPC_Transacting_Account_Name__c = TEST_ACCOUNT.Name,
            CPC_Transacting_Account_Number__c = TEST_ACCOUNT.AccountNumber,
            CurrencyIsoCode = TEST_ACCOUNT.CurrencyIsoCode,
            Source__c = TEST_ACCOUNT.Source__c,
            CPC_Dealer_Code__c = DEALER_CODE,
            CPC_Dealer_Customer_Number__c = '12345678',
            CPC_Dealer_Invoice_Type__c = 'Parts',
            CPC_Dealer_Invoice_Amount__c = 55.75,
            CPC_Dealer_Invoice_Number__c = INVOICE_NUMBER,
            CPC_Origination_Invoice_Number__c = '10000004',
            CPC_Origination_System__c = SYSTEM_NAME,
            CPC_Transacting_Contact_Name__c = testContact.LastName
        );
        insert testOrder;
        CPC_Prepaid_Credit_Transaction__c testXaction = new CPC_Prepaid_Credit_Transaction__c(
            CurrencyIsoCode = testCredit.CurrencyIsoCode,
            Source__c = testCredit.Source__c,
            CPC_Prepaid_Credit__c = testCredit.ID,
            CPC_Prepaid_Credit_POS_Order__c = testOrder.ID,
            CPC_Transacting_Account_Name__c = TEST_ACCOUNT.Name,
            CPC_Transacting_Account_Number__c = TEST_ACCOUNT.AccountNumber,
            CPC_Transaction_Amount__c = -10.99,  // Insert as negative
            CPC_Prepaid_Credit_Balance_Remaining__c = 89.01,
            CPC_Transaction_Date__c = Date.today(),
            CPC_Transaction_Type__c = 'PURCHASE'
            // TODO: Populate other fields later if needed
        );
        insert testXaction;
    }

    // Helper method used in each test case
    static void validate(String serializedRequest, Decimal expectedStatusCode) {
        RestContext.request = new RestRequest();
        RestContext.request.requestURI = '/services/apexrest/cancelOrder';
        RestContext.request.httpMethod = 'POST';
        RestContext.request.addHeader('Content-Type', 'application/json');
        RestContext.request.requestBody = Blob.valueOf(serializedRequest);
        RestContext.response = new RestResponse();
        API_CPC_POST_CancelOrder.run();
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
        CPC_Prepaid_Credit_POS_Order__c insertedOrder = [
            SELECT ID, Account__c
            FROM CPC_Prepaid_Credit_POS_Order__c
            WHERE Account__c = :testAccount.ID
            LIMIT 1
        ];
        API_CPC_POST_CancelOrder_Handler.Request cancelOrderRequest = new API_CPC_POST_CancelOrder_Handler.Request(
            insertedOrder.ID,
            SYSTEM_NAME,
            USER_EMAIL,
            '', // optional: accountRowId
            ACCOUNT_COUNTRY, //accountCountry
            ''  // optional: originSystemUsername
        );
        String serializedRequest = JSON.serialize(cancelOrderRequest);
        System.debug('Request: ' + serializedRequest);
        Test.startTest();
        // Successful: 200
        validate(serializedRequest, 200);
        List<CPC_Prepaid_Credit_POS_Order__c> expectedPOSOrderList = [
            SELECT ID, Account__c, Name, CPC_POS_Order_Spent_Amount__c, POS_Order_Spent_Amount_Converted__c
            FROM CPC_Prepaid_Credit_POS_Order__c
            WHERE ID = :insertedOrder.ID WITH USER_MODE 
        ];
        System.assertEquals(null, expectedPOSOrderList[0].POS_Order_Spent_Amount_Converted__c);
        Test.stopTest();
    }

    @isTest
    static void testEmptyRequest() {
        API_CPC_POST_CancelOrder_Handler.Request cancelOrderRequest = new API_CPC_POST_CancelOrder_Handler.Request();
        String serializedRequest = JSON.serialize(cancelOrderRequest);
        System.debug('Request: ' + serializedRequest);
        Test.startTest();
        // Missing fields: 400
        validate(serializedRequest, 400);
        Test.stopTest();
    }

    @isTest
    static void testReturnSameOrderAgainRequest() {
        Account testAccount = [
            SELECT ID, AccountNumber
            FROM Account
            WHERE AccountNumber = :TEST_ACCOUNT.AccountNumber
            LIMIT 1
        ];
        CPC_Prepaid_Credit_POS_Order__c insertedOrder = [
            SELECT ID, Account__c
            FROM CPC_Prepaid_Credit_POS_Order__c
            WHERE Account__c = :testAccount.ID
            LIMIT 1
        ];
        API_CPC_POST_CancelOrder_Handler.Request cancelOrderRequest = new API_CPC_POST_CancelOrder_Handler.Request(
            insertedOrder.ID,
            SYSTEM_NAME,
            USER_EMAIL,
            '', // optional: accountRowId
            ACCOUNT_COUNTRY, //accountCountry
            ''  // optional: originSystemUsername
        );
        String serializedRequest = JSON.serialize(cancelOrderRequest);
        System.debug('Request: ' + serializedRequest);
        Test.startTest();
        // Successful: 200
        validate(serializedRequest, 200);
        List<CPC_Prepaid_Credit_POS_Order__c> expectedPOSOrderList = [
            SELECT ID, Account__c, Name, CPC_POS_Order_Spent_Amount__c, POS_Order_Spent_Amount_Converted__c
            FROM CPC_Prepaid_Credit_POS_Order__c
            WHERE ID = :insertedOrder.ID WITH USER_MODE 
        ];
        System.assertEquals(null, expectedPOSOrderList[0].POS_Order_Spent_Amount_Converted__c);

        //Return Again same Order - should return 400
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
        CPC_Prepaid_Credit_POS_Order__c insertedOrder = [
            SELECT ID, Account__c
            FROM CPC_Prepaid_Credit_POS_Order__c
            WHERE Account__c = :testAccount.ID
            LIMIT 1
        ];
        API_CPC_POST_CancelOrder_Handler.Request cancelOrderRequest = new API_CPC_POST_CancelOrder_Handler.Request(
            insertedOrder.ID,
            SYSTEM_NAME,
            USER_EMAIL,
            'garbage', // optional: accountRowId
            ACCOUNT_COUNTRY, //accountCountry
            ''  // optional: originSystemUsername
        );
        String serializedRequest = JSON.serialize(cancelOrderRequest);
        System.debug('Request: ' + serializedRequest);
        Test.startTest();
        // Invalid casting: 400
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
        CPC_Prepaid_Credit_POS_Order__c insertedOrder = [
            SELECT ID, Account__c
            FROM CPC_Prepaid_Credit_POS_Order__c
            WHERE Account__c = :testAccount.ID
            LIMIT 1
        ];
        API_CPC_POST_CancelOrder_Handler.Request cancelOrderRequest = new API_CPC_POST_CancelOrder_Handler.Request(
            insertedOrder.ID,
            SYSTEM_NAME,
            USER_EMAIL,
            '000000000000000000', // optional: accountRowId
            ACCOUNT_COUNTRY, //accountCountry
            ''  // optional: originSystemUsername
        );
        String serializedRequest = JSON.serialize(cancelOrderRequest);
        System.debug('Request: ' + serializedRequest);
        Test.startTest();
        // Account not found: 400
        validate(serializedRequest, 400);
        Test.stopTest();
    }

    @isTest
    static void testInvalidOrder() {
        API_CPC_POST_CancelOrder_Handler.Request cancelOrderRequest = new API_CPC_POST_CancelOrder_Handler.Request(
            '000000000000000000',
            SYSTEM_NAME,
            USER_EMAIL,
            '', // optional: accountRowId
            ACCOUNT_COUNTRY, //accountCountry
            ''  // optional: originSystemUsername
        );
        String serializedRequest = JSON.serialize(cancelOrderRequest);
        System.debug('Request: ' + serializedRequest);
        Test.startTest();
        // POS Order not found: 400
        validate(serializedRequest, 400);
        Test.stopTest();
    }

    @isTest
    static void testInvalidUserEmail() {
        API_CPC_POST_CancelOrder_Handler.Request cancelOrderRequest = new API_CPC_POST_CancelOrder_Handler.Request(
            'garbage',
            SYSTEM_NAME,
            'unformatted_email',
            '', // optional: accountRowId
            ACCOUNT_COUNTRY, //accountCountry
            ''  // optional: originSystemUsername
        );
        String serializedRequest = JSON.serialize(cancelOrderRequest);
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
        CPC_Prepaid_Credit_POS_Order__c insertedOrder = [
            SELECT ID, Account__c
            FROM CPC_Prepaid_Credit_POS_Order__c
            WHERE Account__c = :testAccount.ID
            LIMIT 1
        ];
        API_CPC_POST_CancelOrder_Handler.Request cancelOrderRequest = new API_CPC_POST_CancelOrder_Handler.Request(
            insertedOrder.ID,
            SYSTEM_NAME,
            USER_EMAIL,
            '', // optional: accountRowId
            ACCOUNT_COUNTRY, //accountCountry
            ''  // optional: originSystemUsername
        );
        String serializedRequest = JSON.serialize(cancelOrderRequest);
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
        CPC_Prepaid_Credit_POS_Order__c insertedOrder = [
            SELECT ID, Account__c
            FROM CPC_Prepaid_Credit_POS_Order__c
            WHERE Account__c = :testAccount.ID
            LIMIT 1
        ];
        API_CPC_POST_CancelOrder_Handler.Request cancelOrderRequest = new API_CPC_POST_CancelOrder_Handler.Request(
            insertedOrder.ID,
            SYSTEM_NAME,
            'unauthorized@email.com',
            '', // optional: accountRowId
            ACCOUNT_COUNTRY, //accountCountry
            ''  // optional: originSystemUsername
        );
        String serializedRequest = JSON.serialize(cancelOrderRequest);
        System.debug('Request: ' + serializedRequest);
        Test.startTest();
        // Unauthorized contact: 400
        validate(serializedRequest, 400);
        Test.stopTest();
    }*/
}