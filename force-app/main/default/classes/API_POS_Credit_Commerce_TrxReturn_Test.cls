/*
* Author : Rajesh Meda
* Description : This is a test class for Cancel Cat Credit Order web service
* 
*/
@isTest
public with sharing class API_POS_Credit_Commerce_TrxReturn_Test {
    static final Decimal AMMOUNT_ISSUED = 500.99;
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
    static Account TEST_ACCOUNT2 = new Account(
        Name = 'Test Account2',
        AccountNumber = '840101030305123',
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
        insert TEST_ACCOUNT2;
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
        Dealer_Location__c testDealerLocation = new Dealer_Location__c(Dealer_Name__c = 'DN123', Dealer_Code__c = DEALER_CODE, Country__c = 'AU', Name = 'DLC123',
                                                                       Dealer_location_Name__c = 'DLN123',API_User_Credentials__c = 'CAT_Credit_Mgmt_D123_cc_client');
        insert testDealerLocation;
    }
    
    // Helper method used in each test case
    static void validate(String serializedRequest, Decimal expectedStatusCode) {
        RestContext.request = new RestRequest();
        RestContext.request.requestURI = '/catCredits/transactions/return';
        RestContext.request.httpMethod = 'POST';
        RestContext.request.addHeader('Content-Type', 'application/json');
        RestContext.request.requestBody = Blob.valueOf(serializedRequest);
        RestContext.response = new RestResponse();
        API_POS_Credit_Commerce_TrxReturn.run();
        System.debug('Response: ' + RestContext.response.responseBody.toString());
        System.assertEquals(expectedStatusCode, RestContext.response.statusCode, 'Status Code error');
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
        API_POS_GenerateJSON.Request TEST_DEALER_REQUEST = new  API_POS_GenerateJSON.Request();
        TEST_DEALER_REQUEST.posTransactionId =  insertedOrder.ID;
        TEST_DEALER_REQUEST.accountId =testAccount.Id;
        TEST_DEALER_REQUEST.accountCountry = ACCOUNT_COUNTRY;
        TEST_DEALER_REQUEST.originApplicationName = SYSTEM_NAME;
        TEST_DEALER_REQUEST.userEmail = USER_EMAIL;
        
        String serializedRequest = JSON.serialize(TEST_DEALER_REQUEST);
        System.debug('Request: ' + serializedRequest);
        Test.startTest();
        // Successful: 200
        validate(serializedRequest, 200);
        List<CPC_Prepaid_Credit_POS_Order__c> expectedPOSOrderList = [
            SELECT ID, Account__c, Name, CPC_POS_Order_Spent_Amount__c, POS_Order_Spent_Amount_Converted__c
            FROM CPC_Prepaid_Credit_POS_Order__c
            WHERE ID = :insertedOrder.ID WITH USER_MODE 
        ];
        System.assertEquals(null, expectedPOSOrderList[0].POS_Order_Spent_Amount_Converted__c, 'Order Spent Amount Converted should be cleared');
        Test.stopTest();
    }
    
    @isTest
    static void testAccountCountryInvalidResponse() {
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
        API_POS_GenerateJSON.Request TEST_DEALER_REQUEST = new  API_POS_GenerateJSON.Request();
        TEST_DEALER_REQUEST.posTransactionId =  insertedOrder.ID;
        TEST_DEALER_REQUEST.accountId =testAccount.Id;
        TEST_DEALER_REQUEST.accountCountry = 'AUX';
        TEST_DEALER_REQUEST.originApplicationName = SYSTEM_NAME;
        TEST_DEALER_REQUEST.userEmail = USER_EMAIL;
        
        String serializedRequest = JSON.serialize(TEST_DEALER_REQUEST);
        System.debug('Request: ' + serializedRequest);
        Test.startTest();
        // Account Country is invalid: 400
        validate(serializedRequest, 400);
        Test.stopTest();
    }
    
    @isTest
    static void testEmptyRequest() {
        API_POS_GenerateJSON.Request TEST_DEALER_REQUEST = new  API_POS_GenerateJSON.Request();
        TEST_DEALER_REQUEST.posTransactionId =  '';
        TEST_DEALER_REQUEST.accountId ='';
        TEST_DEALER_REQUEST.accountCountry = '';
        TEST_DEALER_REQUEST.originApplicationName = '';
        TEST_DEALER_REQUEST.userEmail = '';
        
        String serializedRequest = JSON.serialize(TEST_DEALER_REQUEST);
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
        API_POS_GenerateJSON.Request TEST_DEALER_REQUEST = new  API_POS_GenerateJSON.Request();
        TEST_DEALER_REQUEST.posTransactionId =  insertedOrder.ID;
        TEST_DEALER_REQUEST.accountId =testAccount.Id;
        TEST_DEALER_REQUEST.accountCountry = ACCOUNT_COUNTRY;
        TEST_DEALER_REQUEST.originApplicationName = SYSTEM_NAME;
        TEST_DEALER_REQUEST.userEmail = USER_EMAIL;
        
        String serializedRequest = JSON.serialize(TEST_DEALER_REQUEST);
        System.debug('Request: ' + serializedRequest);
        Test.startTest();
        // Successful: 200
        validate(serializedRequest, 200);
        List<CPC_Prepaid_Credit_POS_Order__c> expectedPOSOrderList = [
            SELECT ID, Account__c, Name, CPC_POS_Order_Spent_Amount__c, POS_Order_Spent_Amount_Converted__c
            FROM CPC_Prepaid_Credit_POS_Order__c
            WHERE ID = :insertedOrder.ID WITH USER_MODE 
        ];
        System.assertEquals(null, expectedPOSOrderList[0].POS_Order_Spent_Amount_Converted__c, 'Order Spent Amount Converted should be cleared');
        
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
        API_POS_GenerateJSON.Request TEST_DEALER_REQUEST = new  API_POS_GenerateJSON.Request();
        TEST_DEALER_REQUEST.posTransactionId =  '191817171';
        TEST_DEALER_REQUEST.accountId =testAccount.Id;
        TEST_DEALER_REQUEST.accountCountry = ACCOUNT_COUNTRY;
        TEST_DEALER_REQUEST.originApplicationName = SYSTEM_NAME;
        TEST_DEALER_REQUEST.userEmail = USER_EMAIL;
        
        String serializedRequest = JSON.serialize(TEST_DEALER_REQUEST);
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
        API_POS_GenerateJSON.Request TEST_DEALER_REQUEST = new  API_POS_GenerateJSON.Request();
        TEST_DEALER_REQUEST.posTransactionId = '98989898';
        TEST_DEALER_REQUEST.accountId =testAccount.Id;
        TEST_DEALER_REQUEST.accountCountry = ACCOUNT_COUNTRY;
        TEST_DEALER_REQUEST.originApplicationName = SYSTEM_NAME;
        TEST_DEALER_REQUEST.userEmail = USER_EMAIL;
        
        String serializedRequest = JSON.serialize(TEST_DEALER_REQUEST);
        System.debug('Request: ' + serializedRequest);
        Test.startTest();
        // Account not found: 400
        validate(serializedRequest, 400);
        Test.stopTest();
    }
    @isTest
    static void testInvalidCatCreditPOSId() {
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
        API_POS_GenerateJSON.Request TEST_DEALER_REQUEST = new  API_POS_GenerateJSON.Request();
        TEST_DEALER_REQUEST.posTransactionId = '00000000000';
        TEST_DEALER_REQUEST.accountId =testAccount.Id;
        TEST_DEALER_REQUEST.accountCountry = ACCOUNT_COUNTRY;
        TEST_DEALER_REQUEST.originApplicationName = SYSTEM_NAME;
        TEST_DEALER_REQUEST.userEmail = USER_EMAIL;
        
        String serializedRequest = JSON.serialize(TEST_DEALER_REQUEST);
        System.debug('Request: ' + serializedRequest);
        Test.startTest();
        // Account not found: 400
        validate(serializedRequest, 400);
        Test.stopTest();
    }
    
    
    @isTest
    static void testInvalidOrder() {
        API_POS_GenerateJSON.Request TEST_DEALER_REQUEST = new  API_POS_GenerateJSON.Request();
        TEST_DEALER_REQUEST.posTransactionId =  '12345678';
        TEST_DEALER_REQUEST.accountId ='1234567';
        TEST_DEALER_REQUEST.accountCountry = ACCOUNT_COUNTRY;
        TEST_DEALER_REQUEST.originApplicationName = SYSTEM_NAME;
        TEST_DEALER_REQUEST.userEmail = USER_EMAIL;
        
        String serializedRequest = JSON.serialize(TEST_DEALER_REQUEST);
        System.debug('Request: ' + serializedRequest);
        Test.startTest();
        // POS Order not found: 400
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
        CPC_Prepaid_Credit_POS_Order__c insertedOrder = [
            SELECT ID, Account__c
            FROM CPC_Prepaid_Credit_POS_Order__c
            WHERE Account__c = :testAccount.ID
            LIMIT 1
        ];
        API_POS_GenerateJSON.Request TEST_DEALER_REQUEST = new  API_POS_GenerateJSON.Request();
        TEST_DEALER_REQUEST.posTransactionId =  insertedOrder.ID;
        TEST_DEALER_REQUEST.accountId =testAccount.Id;
        TEST_DEALER_REQUEST.accountCountry = ACCOUNT_COUNTRY;
        TEST_DEALER_REQUEST.originApplicationName = SYSTEM_NAME;
        TEST_DEALER_REQUEST.userEmail = 'test@test.com';
        
        String serializedRequest = JSON.serialize(TEST_DEALER_REQUEST);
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
        API_POS_GenerateJSON.Request TEST_DEALER_REQUEST = new  API_POS_GenerateJSON.Request();
        TEST_DEALER_REQUEST.posTransactionId =  insertedOrder.ID;
        TEST_DEALER_REQUEST.accountId =testAccount.Id;
        TEST_DEALER_REQUEST.accountCountry = ACCOUNT_COUNTRY;
        TEST_DEALER_REQUEST.originApplicationName = SYSTEM_NAME;
        TEST_DEALER_REQUEST.userEmail = USER_EMAIL;
        
        String serializedRequest = JSON.serialize(TEST_DEALER_REQUEST);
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
        API_POS_GenerateJSON.Request TEST_DEALER_REQUEST = new  API_POS_GenerateJSON.Request();
        TEST_DEALER_REQUEST.posTransactionId =  insertedOrder.ID;
        TEST_DEALER_REQUEST.accountId =testAccount.Id;
        TEST_DEALER_REQUEST.accountCountry = ACCOUNT_COUNTRY;
        TEST_DEALER_REQUEST.originApplicationName = SYSTEM_NAME;
        TEST_DEALER_REQUEST.userEmail = 'test@test.com';
        
        String serializedRequest = JSON.serialize(TEST_DEALER_REQUEST);
        System.debug('Request: ' + serializedRequest);
        Test.startTest();
        // Unauthorized contact: 400
        validate(serializedRequest, 400);
        Test.stopTest();
    }
    // Helper method used in each test case
    static void validateDealerCredit(String serializedRequest,String catConsumerKey, Decimal expectedStatusCode) {
        RestContext.request = new RestRequest();
        RestContext.request.requestURI = '/catCredits/dealer/transactions/return';
        RestContext.request.httpMethod = 'POST';
        RestContext.request.addHeader('Content-Type', 'application/json');
        RestContext.request.addHeader('x-cat-consumer-key', catConsumerKey);
        RestContext.request.requestBody = Blob.valueOf(serializedRequest);
        RestContext.response = new RestResponse();
        API_POS_Credit_Dealer_ReturnTransaction.run();
        System.debug('Response dealer credit: ' + RestContext.response.responseBody.toString());
        System.assertEquals(expectedStatusCode, RestContext.response.statusCode);
    }
    
    @isTest
    static void testHappyResponseDealerCredit() {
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
        Dealer_Location__c testDealerLocation = [SELECT Id,Name,API_User_Credentials__c FROM Dealer_Location__c WHERE Dealer_Location_Name__c = 'DLN123' LIMIT 1];
        API_POS_GenerateJSON.Request TEST_DEALER_REQUEST = new  API_POS_GenerateJSON.Request();
        TEST_DEALER_REQUEST.posTransactionId =  insertedOrder.ID;
        TEST_DEALER_REQUEST.accountId =testAccount.Id;
        TEST_DEALER_REQUEST.returnAmount ='5.12';
        TEST_DEALER_REQUEST.tenderCurrency = 'USD';
        TEST_DEALER_REQUEST.dealerCreditInvoiceNumber = 'CIN123';
        TEST_DEALER_REQUEST.dealerLocationId = testDealerLocation.Id;
        TEST_DEALER_REQUEST.originApplicationName =  API_POS_Constants.ERP;
        String catConsumerKey = testDealerLocation.API_User_Credentials__c;
        
        String serializedRequest = JSON.serialize(TEST_DEALER_REQUEST);
        System.debug('Request dealer crdit: ' + serializedRequest);
        Test.startTest();
        // Successful: 200
        validateDealerCredit(serializedRequest,catConsumerKey, 200);
        List<CPC_Prepaid_Credit_POS_Order__c> expectedPOSOrderList = [
            SELECT ID, Account__c, Name, CPC_POS_Order_Spent_Amount__c, POS_Order_Spent_Amount_Converted__c
            FROM CPC_Prepaid_Credit_POS_Order__c
            WHERE ID = :insertedOrder.ID WITH USER_MODE 
        ];
        Test.stopTest();
    }
    @isTest
    static void testInvalidtenderCurrencyDealerCredit() {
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
        Dealer_Location__c testDealerLocation = [SELECT Id,Name,API_User_Credentials__c FROM Dealer_Location__c WHERE Dealer_Location_Name__c = 'DLN123' LIMIT 1];
        API_POS_GenerateJSON.Request TEST_DEALER_REQUEST = new  API_POS_GenerateJSON.Request();
        TEST_DEALER_REQUEST.posTransactionId =  insertedOrder.ID;
        TEST_DEALER_REQUEST.accountId =testAccount.Id;
        TEST_DEALER_REQUEST.returnAmount ='5.12';
        TEST_DEALER_REQUEST.tenderCurrency = 'MXN';
        TEST_DEALER_REQUEST.dealerCreditInvoiceNumber = 'CIN123';
        TEST_DEALER_REQUEST.dealerLocationId = testDealerLocation.Id;
        TEST_DEALER_REQUEST.originApplicationName =  API_POS_Constants.ERP;
        String catConsumerKey = testDealerLocation.API_User_Credentials__c;
        
        String serializedRequest = JSON.serialize(TEST_DEALER_REQUEST);
        System.debug('Request dealer crdit: ' + serializedRequest);
        Test.startTest();
        // Successful: 200
        validateDealerCredit(serializedRequest,catConsumerKey, 400);
        Test.stopTest();
    }
    @isTest
    static void testInvaliddealerCodeDealerCredit() {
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
        Dealer_Location__c testDealerLocation = [SELECT Id,Name,API_User_Credentials__c FROM Dealer_Location__c WHERE Dealer_Location_Name__c = 'DLN123' LIMIT 1];
        testDealerLocation.Dealer_Code__c='C123';
        update testDealerLocation;
        API_POS_GenerateJSON.Request TEST_DEALER_REQUEST = new  API_POS_GenerateJSON.Request();
        TEST_DEALER_REQUEST.posTransactionId =  insertedOrder.ID;
        TEST_DEALER_REQUEST.accountId =testAccount.Id;
        TEST_DEALER_REQUEST.returnAmount ='5.12';
        TEST_DEALER_REQUEST.tenderCurrency = 'MXN';
        TEST_DEALER_REQUEST.dealerCreditInvoiceNumber = 'CIN123';
        TEST_DEALER_REQUEST.dealerLocationId = testDealerLocation.Id;
        TEST_DEALER_REQUEST.originApplicationName =  API_POS_Constants.ERP;
        String catConsumerKey = testDealerLocation.API_User_Credentials__c;
        
        String serializedRequest = JSON.serialize(TEST_DEALER_REQUEST);
        System.debug('Request dealer crdit: ' + serializedRequest);
        Test.startTest();
        // Successful: 200
        validateDealerCredit(serializedRequest,catConsumerKey, 400);
        Test.stopTest();
    }
    @isTest
    static void testInvalidtenderCurrencyDealerCredit1() {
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
        Dealer_Location__c testDealerLocation = [SELECT Id,Name,API_User_Credentials__c FROM Dealer_Location__c WHERE Dealer_Location_Name__c = 'DLN123' LIMIT 1];
        API_POS_GenerateJSON.Request TEST_DEALER_REQUEST = new  API_POS_GenerateJSON.Request();
        TEST_DEALER_REQUEST.posTransactionId =  insertedOrder.ID;
        TEST_DEALER_REQUEST.accountId =testAccount.Id;
        TEST_DEALER_REQUEST.returnAmount ='5.12';
        TEST_DEALER_REQUEST.tenderCurrency = 'MXN';
        TEST_DEALER_REQUEST.dealerCreditInvoiceNumber = 'CIN123';
        TEST_DEALER_REQUEST.dealerLocationId = testDealerLocation.Id;
        TEST_DEALER_REQUEST.originApplicationName =  API_POS_Constants.ERP;
        String catConsumerKey = testDealerLocation.API_User_Credentials__c;
        
        String serializedRequest = JSON.serialize(TEST_DEALER_REQUEST);
        System.debug('Request dealer crdit: ' + serializedRequest);
        Test.startTest();
        // Successful: 200
        validateDealerCredit(serializedRequest,catConsumerKey, 400);
        Test.stopTest();
    }
    @isTest
    static void testInvalidReturnAmountDealerCredit() {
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
        Dealer_Location__c testDealerLocation = [SELECT Id,Name,API_User_Credentials__c FROM Dealer_Location__c WHERE Dealer_Location_Name__c = 'DLN123' LIMIT 1];
        testDealerLocation.Dealer_Code__c='C123';
        update testDealerLocation;
        API_POS_GenerateJSON.Request TEST_DEALER_REQUEST = new  API_POS_GenerateJSON.Request();
        TEST_DEALER_REQUEST.posTransactionId =  insertedOrder.ID;
        TEST_DEALER_REQUEST.accountId =testAccount.Id;
        TEST_DEALER_REQUEST.returnAmount ='';
        TEST_DEALER_REQUEST.tenderCurrency = 'MXN';
        TEST_DEALER_REQUEST.dealerCreditInvoiceNumber = 'CIN123';
        TEST_DEALER_REQUEST.dealerLocationId = testDealerLocation.Id;
        TEST_DEALER_REQUEST.originApplicationName =  API_POS_Constants.ERP;
        String catConsumerKey = testDealerLocation.API_User_Credentials__c;
        
        String serializedRequest = JSON.serialize(TEST_DEALER_REQUEST);
        System.debug('Request dealer crdit: ' + serializedRequest);
        Test.startTest();
        // Successful: 200
        validateDealerCredit(serializedRequest,catConsumerKey, 400);
        Test.stopTest();
    }
    
    
}