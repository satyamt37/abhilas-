@isTest
public class API_POS_Credit_Commerce_AccountSearchTst {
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
        Country__c = 'AU'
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
        RestContext.request.requestURI = '/catCredits/accounts/search';
        RestContext.request.httpMethod = 'POST';
        RestContext.request.addHeader('Content-Type', 'application/json');
        system.debug('**serializedRequest**'+serializedRequest);
        RestContext.request.requestBody = Blob.valueOf(serializedRequest);
        RestContext.response = new RestResponse();
        API_POS_Credit_Commerce_AccountSearch.run();
        System.debug('Response: ' + RestContext.response.responseBody.toString());
        System.assertEquals(expectedStatusCode, RestContext.response.statusCode);
    }
    
    static void validateDealer(String serializedRequest, Decimal expectedStatusCode) {
        RestContext.request = new RestRequest();
        RestContext.request.requestURI = '/catCredits/dealer/accounts/search';
        RestContext.request.httpMethod = 'POST';
        RestContext.request.addHeader('Content-Type', 'application/json');
        system.debug('**serializedRequest**'+serializedRequest);
        RestContext.request.requestBody = Blob.valueOf(serializedRequest);
        RestContext.response = new RestResponse();
        API_POS_Credit_Dealer_AccountSearch.run();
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
            SELECT ID
            FROM Dealer_Location__c
            WHERE Name = :DEALER_CODE
            LIMIT 1
        ];
        
        
        API_POS_GenerateJSON.Request TEST_DEALER_REQUEST = new  API_POS_GenerateJSON.Request();
        TEST_DEALER_REQUEST.accountNumber = testAccount.AccountNumber;
        TEST_DEALER_REQUEST.accountCountry = 'AU';
        TEST_DEALER_REQUEST.postalZipCode = '89543';
        TEST_DEALER_REQUEST.originApplicationName = 'PCC';
        TEST_DEALER_REQUEST.userEmail = USER_EMAIL;
        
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
        TEST_DEALER_REQUEST.accountNumber = '1233445';
        TEST_DEALER_REQUEST.accountCountry = 'AU';
        TEST_DEALER_REQUEST.postalZipCode = '89543';
        TEST_DEALER_REQUEST.originApplicationName = 'PCC';
        TEST_DEALER_REQUEST.userEmail = USER_EMAIL;
        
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
        TEST_DEALER_REQUEST.accountNumber = testAccount.AccountNumber;
        TEST_DEALER_REQUEST.accountCountry = 'AUX';
        TEST_DEALER_REQUEST.postalZipCode = '89543';
        TEST_DEALER_REQUEST.originApplicationName = 'PCC';
        TEST_DEALER_REQUEST.userEmail = USER_EMAIL;
        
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
        TEST_DEALER_REQUEST.accountNumber = testAccount.AccountNumber;
        TEST_DEALER_REQUEST.accountCountry = 'AU';
        TEST_DEALER_REQUEST.postalZipCode = '89543';
        TEST_DEALER_REQUEST.originApplicationName = 'PCC';
        TEST_DEALER_REQUEST.userEmail = 'test@test.com';
        
        String serializedRequest = JSON.serialize(TEST_DEALER_REQUEST);
        Test.startTest();
        // Response: 400
        validate(serializedRequest, 400);
        Test.stopTest();
    }
    
    @isTest
    static void testDealerAccountId() {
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
        
        TEST_DEALER_REQUEST.accountNumber = testAccount.AccountNumber;
        TEST_DEALER_REQUEST.accountCountry = 'AU';
        TEST_DEALER_REQUEST.accountLast4 = '0507';
        TEST_DEALER_REQUEST.accountName = 'test';
        TEST_DEALER_REQUEST.firstName = 'test';
        TEST_DEALER_REQUEST.lastName = 'contact';
        TEST_DEALER_REQUEST.dealerLocationId = testDealer.Id;
        TEST_DEALER_REQUEST.originApplicationName = 'PCC';
        TEST_DEALER_REQUEST.userEmail = USER_EMAIL;
        
        String serializedRequest = JSON.serialize(TEST_DEALER_REQUEST);
        Test.startTest();
        // Response: 400
        validateDealer(serializedRequest, 400);
        Test.stopTest();
    }
    
}