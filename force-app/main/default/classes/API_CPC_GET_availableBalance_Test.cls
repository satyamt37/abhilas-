/*<!--
- @author  CAT FI 

- @description
- This is a test class for API_CPC_GET_availableBalance
-->*/

@isTest
public with sharing class API_CPC_GET_availableBalance_Test {
    
/*    static final Decimal AMMOUNT_ISSUED = 500.99;
    static final String DEALER_CODE = 'D123';
    static final String USER_EMAIL = 'cpc_test@cat.com.invalid';
    static final String ORIGIN_SYSTEM_NAME = 'PCC';
    static final String ORIGIN_SYSTEM_USERNAME = 'pcc_test@pcc.cat.com.invalid';
    
    static Account TEST_ACCOUNT = new Account(
        Name = 'Test Account',
        AccountNumber = '8401010303050506',
        CurrencyIsoCode = 'USD',
        Source__c = 'AU_CPC',
        RecordTypeID = AdminUtility.getAccountRecordTypeId('Prepaid_Credit_Account_Type')
    );
    
    static Account TEST_DEALER = new Account(
        Name = 'Test Dealer',
        AccountNumber = '940101030305059',
        Dealer_Code_del__c = DEALER_CODE,
        RecordTypeID = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Unison Dealer Account Type').getRecordTypeId()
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
    static void validate(
        String accountNumber,
        String userEmail,
        String originApplicationName,
        String originApplicationUsername,
        Decimal expectedStatusCode
    ) {
        RestContext.request = new RestRequest();
        RestContext.request.requestURI = '/services/apexrest/availableBalance/' + accountNumber;
        RestContext.request.addParameter('userEmail', userEmail);
        RestContext.request.addParameter('originApplicationName', originApplicationName);
        RestContext.request.addParameter('originApplicationUsername', originApplicationUsername);
        RestContext.request.httpMethod = 'GET';
        RestContext.request.addHeader('Content-Type', 'application/json');
        RestContext.response = new RestResponse();
        API_CPC_GET_availableBalance.getAvailableBalance();
        System.debug('Response: ' + RestContext.response.responseBody.toString());
        System.assertEquals(expectedStatusCode, RestContext.response.statusCode);
    }
    
    @isTest
    static void successResponse() {
        Account testAccount = [SELECT ID, AccountNumber FROM Account WHERE AccountNumber = :TEST_ACCOUNT.AccountNumber LIMIT 1];
        contact con = [select Id,email from contact where accountId =: testAccount.Id];         
        Test.startTest();
        // Successful: 200
        validate(testAccount.AccountNumber, con.email, ORIGIN_SYSTEM_NAME, ORIGIN_SYSTEM_USERNAME, 200);
        Test.stopTest();
    }
    
    @isTest
    static void testEmptyRequest() {
         Test.startTest();
        // Successful: 200
        validate('', '', '', '', 400);
        Test.stopTest();
    }
    @isTest
    static void InvalidAccountNumber() {
        contact con = [select Id,email from contact limit 1];         
        Test.startTest();
        // Successful: 200
        validate('123456', con.email, ORIGIN_SYSTEM_NAME, ORIGIN_SYSTEM_USERNAME, 400);
        Test.stopTest();
    }
    @isTest
    static void emptyEmail() {
        Account testAccount = [SELECT ID, AccountNumber FROM Account WHERE AccountNumber = :TEST_ACCOUNT.AccountNumber LIMIT 1];
        Test.startTest();
        // Successful: 200
        validate(testAccount.AccountNumber, '', ORIGIN_SYSTEM_NAME, ORIGIN_SYSTEM_USERNAME, 400);
        Test.stopTest();
    }
    @isTest
    static void emptyOriginSystemName() {
        Account testAccount = [SELECT ID, AccountNumber FROM Account WHERE AccountNumber = :TEST_ACCOUNT.AccountNumber LIMIT 1];
        Test.startTest();
        // Missing fields: 400
        validate(testAccount.AccountNumber, USER_EMAIL, '', ORIGIN_SYSTEM_USERNAME, 400);
        Test.stopTest();
    }
    @isTest
    static void emptyOriginSystemUsername() {
        Account testAccount = [SELECT ID, AccountNumber FROM Account WHERE AccountNumber = :TEST_ACCOUNT.AccountNumber LIMIT 1];
        Test.startTest();
        // Missing fields: 400
        validate(testAccount.AccountNumber, USER_EMAIL, ORIGIN_SYSTEM_NAME, '', 400);
        Test.stopTest();
    }
    @isTest
    static void invalidAccountNotinSF() {
        contact con = [select Id,email from contact limit 1]; 
        Test.startTest();
        // Successful: 200
        validate('1234567812345678', con.Email, ORIGIN_SYSTEM_NAME, ORIGIN_SYSTEM_USERNAME, 404);
        Test.stopTest();
    }*/
}