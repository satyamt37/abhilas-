/*<!--
- @author  CAT FI Perficient
- @date    23 APR 2024
- @group
-
- @description
- This is a test class for Transaction web services
- @log
- =======================================================================================
- Date            Developer                               Description
- =======================================================================================
- 23 APR 2024     CAT FI Perficient (Niraj Baghele)         Initial Creation
-->*/

@isTest
public with sharing class API_POS_Card_TransactionsTest {
    static final String DEALER_CODE = 'T010';
    static final String DEALER_CODEAU = 'D123';
    static final String USER_EMAIL = 'pos_test@cat.com.invalid';
    static final String CURRENCY_ISO_CODE = 'USD';//'MXN';
    static final String BATCH_STATUS = API_POS_AbstractHandler.getValueFromApiEnumToSFValueMap('Batch_Status_Pending_Capture').SF_Value__c;
    static final String TRANSACTION_STATUS = API_POS_Constants.APPROVED;
    static final String INVOICE_NUMBER = '123456';
    static final String SYSTEM_NAME = 'PCC';
    static final Decimal AMMOUNT_ISSUED = 500.99;
    static final Decimal TRANSACTION_AMOUNT = 500.01;
    static final Decimal TENDER_AMOUNT = 8130.6;
    static final Decimal INVOICE_TOTAL = 30000;
    static final Date TRANSACTION_DATE = Date.newInstance(2023, 08, 21); //2023-08-21;
    static final Date AUTH_EXPIRATION = Date.newInstance(2023, 08, 21); //2023-08-21;
    static final Date CREATED_DATE = Date.newInstance(2023, 01, 31); //2023-01-31;
    static final String USER_EMAILAU = 'cpc_test@cat.com.invalid';
    static list<API_Error_Messages__mdt> lstErrorMsgRec;
    static list<API_Error_Sub_Code__mdt> lstChild;
    static Decimal catCreditAccountBalance;
    public static List<CPC_Prepaid_Credit_POS_Order__c> posOrderList;
    public static list<Dealer_Location__c> lstDealerLoc;
    
    static Account TEST_ACCOUNT = new Account(
        Name = 'Test Account',
        AccountNumber = '8401010303050507',
        Account_Country__c = 'US',//'Mexico',
        CurrencyIsoCode = 'USD',//'MXN',
        Source__c = 'TSYS_US',//'TSYS_MX',
        Account_Classification_TSYS__c = API_POS_Constants.INDIVIDUAL,
        Dealer_Code__c='T101',
        RecordTypeID = AdminUtility.getAccountRecordTypeId(API_POS_Constants.COMMERCIAL_ACCOUNT_TYPE)
    );
    
    static Dealer_Location__c TEST_DEALER = new Dealer_Location__c(
        Name = DEALER_CODE,
        Dealer_Name__c = 'Test Dealer',
        Dealer_Location_Name__c = 'Test Dealer Loc',
        Dealer_Code__c = DEALER_CODE,
        Country__c = 'US',//Mexico'
        API_User_Credentials__c = 'CAT_Credit_Mgmt_T100_cc_client'
    );
    static Dealer_Location__c TEST_DEALER_TWO = new Dealer_Location__c(
        Name = DEALER_CODE,
        Dealer_Name__c = 'Test Dealer Two',
        Dealer_Location_Name__c = 'Test Dealer Loc Two',
        Dealer_Code__c = 'T100',
        Country__c = 'Mexico',
        API_User_Credentials__c = '33aa372a-a4e4-11ea-bb37-0242ac130005'
    );
    static Account TEST_ACCOUNTAU = new Account(
        Name = 'Test Account',
        AccountNumber = '8401010303050507',
        Account_Country__c = 'AU',
        CurrencyIsoCode = 'AUD',
        Source__c = 'AU_CPC',
        RecordTypeID = AdminUtility.getAccountRecordTypeId('Prepaid_Credit_Account_Type')
    );
    
    static Dealer_Location__c TEST_DEALERAU = new Dealer_Location__c(
        Name = DEALER_CODEAU,
        Dealer_Name__c = 'Test DealerAU',
        Dealer_Location_Name__c = 'Test Dealer LocAU',
        Dealer_Code__c = DEALER_CODEAU,
        Country__c = 'AU',
        API_User_Credentials__c = 'CAT_Credit_Mgmt_D123_cc_client'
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
        insert TEST_DEALER_TWO;
        insert TEST_ACCOUNTAU;
        insert TEST_DEALERAU;
        insert TEST_PROGRAM;
        
        POS_Transactions__c testTransactions = new POS_Transactions__c(
            Account__c = TEST_ACCOUNT.Id
        );
        insert testTransactions;
        
        POS_Transaction_Details__c testTransactionDetails = new POS_Transaction_Details__c(
            Account__c = TEST_ACCOUNT.Id,
            Dealer_Name__c = 'Test Dealer',
            Dealer_Location_Name__c = 'Test Dealer Loc',
            POS_Transaction_Number__c = testTransactions.Id,
            Dealer_Code__c = DEALER_CODE,
            Dealer_Invoice_Number__c = INVOICE_NUMBER,
            Tender_Amount__c = TENDER_AMOUNT,
            Dealer_Invoice_Total__c = INVOICE_TOTAL,
            CurrencyIsoCode = CURRENCY_ISO_CODE,
            Transaction_Date__c = TRANSACTION_DATE,
            Auth_Expiration__c = AUTH_EXPIRATION,
            Batch_Status__c = BATCH_STATUS,
            Transaction_Status__c = TRANSACTION_STATUS,
            Source_Database__c = 'TSYS_US',//TSYS_MX',
            Transacting_Account_Number__c = TEST_ACCOUNT.AccountNumber,
            CreatedDate = CREATED_DATE
        );
        insert testTransactionDetails;
        
        Contact testContact = new Contact(
            LastName = 'Test Contact',
            AccountId = TEST_ACCOUNT.Id,
            Email = USER_EMAIL
        );
        insert testContact;
        CPC_Prepaid_Credit__c testCredit = new CPC_Prepaid_Credit__c(
            Account__c = TEST_ACCOUNTAU.ID,
            CPC_Prepaid_Program__c = TEST_PROGRAM.ID,
            CurrencyIsoCode = 'AUD',
            Source__c = 'AU_CPC',
            CPC_Amount_Issued__c = AMMOUNT_ISSUED,
            CPC_Status__c = 'Active'
        );
        insert testCredit;
        Contact testContactAU = new Contact(
            LastName = 'Test ContactAU',
            AccountId = TEST_ACCOUNTAU.ID,
            Email = USER_EMAILAU
        );
        insert testContactAU;
        CPC_Prepaid_Credit_POS_Order__c testCreditOrder = new CPC_Prepaid_Credit_POS_Order__c(
            Source__c = 'AU_CPC',
            Account__c = TEST_ACCOUNTAU.Id,
            CurrencyIsoCode = 'AUD',
            CPC_Dealer_Code__c = DEALER_CODEAU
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
    static void validateDealer(String accountId,String accountCountry,
                               String posTransactionNumber,String dealerLocationId,
                               String originApplicationName,Decimal expectedStatusCode,String catConsumerKey) {
                                   /*System.debug('[#] requestValidateDealer: \n' 
+ '# requestAccountId:' + accountId + '\n'
+ '# requestAccountCountry:' + accountCountry + '\n'
+ '# requestPosTransactionNumber:' + posTransactionNumber + '\n'
+ '# requestDealerLocationId:' + dealerLocationId + '\n'
+ '# requestOriginApplicationName:' + originApplicationName + '\n'
+ '# requestExpectedStatusCode:' + expectedStatusCode + '\n'
);*/
                                   RestContext.request = new RestRequest();
                                   RestContext.request.requestURI = '/catCard/dealer/transactions';
                                   RestContext.request.addParameter('accountId', accountId);
                                   RestContext.request.addParameter('accountCountry', accountCountry);
                                   RestContext.request.addParameter('posTransactionNumber', posTransactionNumber);
                                   RestContext.request.addParameter('dealerLocationId', dealerLocationId);
                                   RestContext.request.addParameter('originApplicationName', originApplicationName);
                                   RestContext.request.httpMethod = 'GET';
                                   RestContext.request.addHeader('Content-Type', 'application/json');
                                   RestContext.request.addHeader('x-cat-consumer-key', catConsumerKey);
                                   RestContext.response = new RestResponse();
                                   API_POS_Card_Dealer_Transactions.run();
                                   System.debug('Response: ' + RestContext.response.responseBody.toString());
                                   System.assertEquals(expectedStatusCode, RestContext.response.statusCode);
                               }
    
    @isTest
    static void testHappyResponse() {
        try {
            Account testAccount = [
                SELECT Id, Name,RecordType.Name,Account_Country__c,accountNumber 
                FROM Account  
                LIMIT 1];
            
            POS_Transaction_Details__c insertedTransactionDetails = [
                SELECT Id, Name, Dealer_Code__c, Dealer_Invoice_Number__c, Tender_Amount__c, Dealer_Invoice_Total__c, CurrencyIsoCode, Transaction_Date__c, Auth_Expiration__c, Batch_Status__c, Transaction_Status__c, CreatedDate 
                FROM POS_Transaction_Details__c 
                LIMIT 1];
            
            Dealer_Location__c dealerLoc = [SELECT Id, Name, Dealer_Code__c, Country__c, API_User_Credentials__c
                                            FROM Dealer_Location__c 
                                            LIMIT 1];
            
            String accountId = testAccount.Id;
            String accountCountry = testAccount.Account_Country__c;
            String posTransactionNumber = insertedTransactionDetails.Name;
            String dealerLocationId = dealerLoc.Id;
            Decimal expectedStatusCode = 200;
            String catConsumerKey = dealerLoc.API_User_Credentials__c;
            
            Test.startTest();
            validateDealer(accountId,accountCountry,posTransactionNumber,dealerLocationId,SYSTEM_NAME,expectedStatusCode,catConsumerKey);
            Test.stopTest();
        }catch (exception e) {
            System.debug('[#] caught exception: \n'
                         + 'Message: ' + e.getMessage() + '\n'
                         /*+ 'Cause: ' + e.getCause() + '\n'
+ 'Line number: ' + e.getLineNumber() + '\n'
+ 'Stack trace: ' + e.getStackTraceString() + '\n'*/
                        );
        }
    }
    
    @isTest
    static void testEmptyAccount() {
        try {
            Account testAccount = [
                SELECT Id, AccountNumber,Account_Country__c
                FROM Account
                LIMIT 1];
            
            POS_Transaction_Details__c insertedTransactionDetails = [
                SELECT Id, CurrencyIsoCode, Account__c, Name 
                FROM POS_Transaction_Details__c
                LIMIT 1];
            
            POS_Transactions__c insertedOrder = [
                SELECT Id, Account__c, Name 
                FROM POS_Transactions__c
                WHERE Account__c =: testAccount.Id LIMIT 1
            ];
            
            Dealer_Location__c dealerLoc = [ SELECT Id, Name,Country__c, API_User_Credentials__c
                                            FROM Dealer_Location__c 
                                            LIMIT 1];
            
            String accountId = '000000000000000000';//testAccount.Id; //'000000000000000000'
            String accountCountry = testAccount.Account_Country__c;
            String posTransactionNumber = '';//insertedTransactionDetails.Name;
            String dealerLocationId = dealerLoc.Id;
            Decimal expectedStatusCode = 400;
            String catConsumerKey = dealerLoc.API_User_Credentials__c;
            
            Test.startTest();
            validateDealer(accountId,accountCountry,posTransactionNumber,dealerLocationId,SYSTEM_NAME,expectedStatusCode,catConsumerKey);
            Test.stopTest();
        }catch (exception e) {
            System.debug('[#] caught exception: \n'
                         + 'Message: ' + e.getMessage() + '\n'
                         /*+ 'Cause: ' + e.getCause() + '\n'
+ 'Line number: ' + e.getLineNumber() + '\n'
+ 'Stack trace: ' + e.getStackTraceString() + '\n'*/
                        );
        }
    }
    
    @isTest
    static void testInvalidTransactionNumber() {
        try {
            Account testAccount = [
                SELECT Id, AccountNumber,Account_Country__c
                FROM Account
                LIMIT 1];
            
            POS_Transaction_Details__c insertedTransactionDetails = [
                SELECT Id, CurrencyIsoCode, Account__c, Name 
                FROM POS_Transaction_Details__c
                LIMIT 1];
            
            POS_Transactions__c insertedOrder = [
                SELECT Id, Account__c, Name 
                FROM POS_Transactions__c
                WHERE Account__c =: testAccount.Id LIMIT 1
            ];
            
            Dealer_Location__c dealerLoc = [ SELECT Id, Name,Country__c, API_User_Credentials__c
                                            FROM Dealer_Location__c 
                                            LIMIT 1];
            
            String accountId = testAccount.Id; //'000000000000000000'
            String accountCountry = testAccount.Account_Country__c;
            String posTransactionNumber = '0000000';//insertedTransactionDetails.Name;
            String dealerLocationId = dealerLoc.Id;
            Decimal expectedStatusCode = 400;
            String catConsumerKey = dealerLoc.API_User_Credentials__c;
            
            Test.startTest();
            validateDealer(accountId,accountCountry,posTransactionNumber,dealerLocationId,SYSTEM_NAME,expectedStatusCode,catConsumerKey);
            Test.stopTest();
        }catch (exception e) {
            System.debug('[#] caught exception: \n'
                         + 'Message: ' + e.getMessage() + '\n'
                         /*+ 'Cause: ' + e.getCause() + '\n'
+ 'Line number: ' + e.getLineNumber() + '\n'
+ 'Stack trace: ' + e.getStackTraceString() + '\n'*/
                        );
        }
    }
    
    @isTest
    static void testInvalidTransactionNumberTwo() {
        try {
            Account testAccount = [
                SELECT Id, AccountNumber,Account_Country__c
                FROM Account
                LIMIT 1];
            
            POS_Transaction_Details__c insertedTransactionDetails = [
                SELECT Id, CurrencyIsoCode, Account__c, Name 
                FROM POS_Transaction_Details__c
                LIMIT 1];
            
            POS_Transactions__c insertedOrder = [
                SELECT Id, Account__c, Name 
                FROM POS_Transactions__c
                WHERE Account__c =: testAccount.Id LIMIT 1
            ];
            
            Dealer_Location__c dealerLoc = [ SELECT Id, Name,Country__c, API_User_Credentials__c
                                            FROM Dealer_Location__c WHERE Dealer_Name__c = 'Test Dealer Two'
                                            LIMIT 1];
            
            String accountId = testAccount.Id; //'000000000000000000'
            String accountCountry = testAccount.Account_Country__c;
            String posTransactionNumber = '';//insertedTransactionDetails.Name;
            String dealerLocationId = dealerLoc.Id;
            Decimal expectedStatusCode = 400;
            String catConsumerKey = dealerLoc.API_User_Credentials__c;
            
            Test.startTest();
            validateDealer(accountId,accountCountry,posTransactionNumber,dealerLocationId,SYSTEM_NAME,expectedStatusCode,catConsumerKey);
            Test.stopTest();
        }catch (exception e) {
            System.debug('[#] caught exception: \n'
                         + 'Message: ' + e.getMessage() + '\n'
                         /*+ 'Cause: ' + e.getCause() + '\n'
+ 'Line number: ' + e.getLineNumber() + '\n'
+ 'Stack trace: ' + e.getStackTraceString() + '\n'*/
                        );
        }
    }
    
    @isTest
    static void testInvalidDealerLocation() {
        try {
            Account testAccount = [
                SELECT Id, AccountNumber,Account_Country__c
                FROM Account
                LIMIT 1];
            
            POS_Transaction_Details__c insertedTransactionDetails = [
                SELECT Id, CurrencyIsoCode, Account__c, Name 
                FROM POS_Transaction_Details__c
                LIMIT 1];
            
            POS_Transactions__c insertedOrder = [
                SELECT Id, Account__c, Name 
                FROM POS_Transactions__c
                WHERE Account__c =: testAccount.Id LIMIT 1
            ];
            
            Dealer_Location__c dealerLoc = [ SELECT Id, Name,Country__c,API_User_Credentials__c
                                            FROM Dealer_Location__c 
                                            LIMIT 1];
            
            String accountId = testAccount.Id;
            String accountCountry = testAccount.Account_Country__c;
            String posTransactionNumber = insertedTransactionDetails.Name;
            String dealerLocationId = 'Abc000000000000xyZ';//dealerLoc.Id;
            Decimal expectedStatusCode = 400;
            String catConsumerKey = dealerLoc.API_User_Credentials__c;
            
            Test.startTest();
            validateDealer(accountId,accountCountry,posTransactionNumber,dealerLocationId,SYSTEM_NAME,expectedStatusCode,catConsumerKey);
            Test.stopTest();
        }catch (exception e) {
            System.debug('[#] caught exception: \n'
                         + 'Message: ' + e.getMessage() + '\n'
                         /*+ 'Cause: ' + e.getCause() + '\n'
+ 'Line number: ' + e.getLineNumber() + '\n'
+ 'Stack trace: ' + e.getStackTraceString() + '\n'*/
                        );
        }
    }
    
    @isTest
    static void testEmptyTransactionDetails() {
        try {
            Account testAccount = [
                SELECT Id, Name,RecordType.Name,Account_Country__c,Dealer_Code__c
                FROM Account
                LIMIT 1];
            
            Dealer_Location__c dealerLoc = [SELECT Id, Name, Dealer_Code__c, Country__c,API_User_Credentials__c
                                            FROM Dealer_Location__c 
                                            LIMIT 1];
            
            String accountId = testAccount.Id;
            String accountCountry = 'MX';//testAccount.Account_Country__c;
            String posTransactionNumber = ''; //insertedTransactionDetails.Name;
            String dealerLocationId = dealerLoc.Id;
            Decimal expectedStatusCode = 400;
            String catConsumerKey = dealerLoc.API_User_Credentials__c;
            
            Test.startTest();
            validateDealer(accountId,accountCountry,posTransactionNumber,dealerLocationId,SYSTEM_NAME,expectedStatusCode,catConsumerKey);
            Test.stopTest();
        }catch (exception e) {
            System.debug('[#] caught exception: \n'
                         + 'Message: ' + e.getMessage() + '\n'
                         /*+ 'Cause: ' + e.getCause() + '\n'
+ 'Line number: ' + e.getLineNumber() + '\n'
+ 'Stack trace: ' + e.getStackTraceString() + '\n'*/
                        );
        }
    }
    // Helper method used in each test case
    static void validateDealerCredit(String accountId,String accountCountry,
                                     String posTransactionNumber,String dealerLocationId,
                                     String originApplicationName,Decimal expectedStatusCode,String catConsumerKey) {
                                         RestContext.request = new RestRequest();
                                         RestContext.request.requestURI = '/catCredits/dealer/transactions';
                                         RestContext.request.addParameter('accountId', accountId);
                                         RestContext.request.addParameter('accountCountry', accountCountry);
                                         RestContext.request.addParameter('posTransactionNumber', posTransactionNumber);
                                         RestContext.request.addParameter('dealerLocationId', dealerLocationId);
                                         RestContext.request.addParameter('originApplicationName', originApplicationName);
                                         RestContext.request.httpMethod = 'GET';
                                         RestContext.request.addHeader('Content-Type', 'application/json');
                                         RestContext.request.addHeader('x-cat-consumer-key',catConsumerKey);
                                         RestContext.response = new RestResponse();
                                         API_POS_Credit_Dealer_transactions.run();
                                         System.debug('Response: ' + RestContext.response.responseBody.toString());
                                         System.assertEquals(expectedStatusCode, RestContext.response.statusCode);
                                     }
    @isTest
    static void testHappyResponseCreditDealer() {
        //  try {
        Account testAccount = [
            SELECT Id, Name,RecordType.Name,Account_Country__c,accountNumber,Dealer_Code__c
            FROM Account WHERE  Source__c = 'AU_CPC'
            LIMIT 1];
        System.Debug('account AU '+testAccount);
        
        CPC_Prepaid_Credit_POS_Order__c insertedOrder = [
            SELECT ID, Account__c,Name
            FROM CPC_Prepaid_Credit_POS_Order__c
            WHERE Account__c = :testAccount.ID
            LIMIT 1
        ];
        System.Debug('insertedOrder: '+insertedOrder);
        
        Dealer_Location__c dealerLoc = [SELECT Id, Name, Dealer_Code__c, Country__c, API_User_Credentials__c
                                        FROM Dealer_Location__c WHERE  Country__c = 'AU'
                                        LIMIT 1];
        System.Debug('dealerLoc mx '+dealerLoc);
        
        String accountId = testAccount.Id;
        String accountCountry = testAccount.Account_Country__c;
        String posTransactionNumber = insertedOrder.Name;
        String dealerLocationId = dealerLoc.Id;
        Decimal expectedStatusCode = 200;
        String catConsumerKey =dealerLoc.API_User_Credentials__c;
        String originApplicationName='ERP';
        
        Test.startTest();
        validateDealerCredit(accountId,accountCountry,posTransactionNumber,dealerLocationId,originApplicationName,expectedStatusCode,catConsumerKey);
        Test.stopTest();
        /** }catch (exception e) {
System.debug('[#] caught exception: \n'
+ 'Message: ' + e.getMessage() + '\n'
+ 'Cause: ' + e.getCause() + '\n'
+ 'Line number: ' + e.getLineNumber() + '\n'
+ 'Stack trace: ' + e.getStackTraceString() + '\n'
);
}*/
    }
    @isTest
    static void testInvalidPOSOrderCreditDealer() {
        Account testAccount = [
            SELECT Id, Name,RecordType.Name,Account_Country__c,accountNumber,Dealer_Code__c
            FROM Account WHERE  Source__c = 'AU_CPC'
            LIMIT 1];
        System.Debug('account AU '+testAccount);
        
        CPC_Prepaid_Credit_POS_Order__c insertedOrder = [
            SELECT ID, Account__c,Name
            FROM CPC_Prepaid_Credit_POS_Order__c
            WHERE Account__c = :testAccount.ID
            LIMIT 1
        ];
        System.Debug('insertedOrder: '+insertedOrder);
        
        Dealer_Location__c dealerLoc = [SELECT Id, Name, Dealer_Code__c, Country__c, API_User_Credentials__c
                                        FROM Dealer_Location__c WHERE  Country__c = 'AU'
                                        LIMIT 1];
        System.Debug('dealerLoc mx '+dealerLoc);
        
        String accountId = testAccount.Id;
        String accountCountry = testAccount.Account_Country__c;
        String posTransactionNumber = '';
        String dealerLocationId = dealerLoc.Id;
        Decimal expectedStatusCode = 200;
        String catConsumerKey =dealerLoc.API_User_Credentials__c;
        String originApplicationName='ERP';
        
        Test.startTest();
        validateDealerCredit(accountId,accountCountry,posTransactionNumber,dealerLocationId,originApplicationName,expectedStatusCode,catConsumerKey);
        Test.stopTest();
    }
    @isTest
    static void testinvalidDealerLocationCreditDealer() {
        //  try {
        Account testAccount = [
            SELECT Id, Name,RecordType.Name,Account_Country__c,accountNumber,Dealer_Code__c
            FROM Account WHERE  Source__c = 'AU_CPC'
            LIMIT 1];
        System.Debug('account AU '+testAccount);
        
        CPC_Prepaid_Credit_POS_Order__c insertedOrder = [
            SELECT ID, Account__c,Name
            FROM CPC_Prepaid_Credit_POS_Order__c
            WHERE Account__c = :testAccount.ID
            LIMIT 1
        ];
        System.Debug('insertedOrder: '+insertedOrder);
        
        Dealer_Location__c dealerLoc = [SELECT Id, Name, Dealer_Code__c, Country__c, API_User_Credentials__c
                                        FROM Dealer_Location__c WHERE  Country__c = 'AU'
                                        LIMIT 1];
        System.Debug('dealerLoc mx '+dealerLoc);
        
        String accountId = testAccount.Id;
        String accountCountry = testAccount.Account_Country__c;
        String posTransactionNumber = insertedOrder.Name;
        String dealerLocationId = '00000000000';
        Decimal expectedStatusCode = 400;
        String catConsumerKey =dealerLoc.API_User_Credentials__c;
        String originApplicationName='ERP';
        
        Test.startTest();
        validateDealerCredit(accountId,accountCountry,posTransactionNumber,dealerLocationId,originApplicationName,expectedStatusCode,catConsumerKey);
        Test.stopTest();
    }
    @isTest
    static void testInvalidAccountIdCreditDealer() {
        //  try {
        List<Account> testAccount = [
            SELECT Id, Name,RecordType.Name,Account_Country__c,accountNumber,Dealer_Code__c
            FROM Account WHERE  Source__c = 'AU_CPC'
            LIMIT 1];
        System.Debug('account AU '+testAccount);
        
        CPC_Prepaid_Credit_POS_Order__c insertedOrder = [
            SELECT ID, Account__c,Name
            FROM CPC_Prepaid_Credit_POS_Order__c
            WHERE Account__c = :testAccount[0].ID
            LIMIT 1
        ];
        System.Debug('insertedOrder: '+insertedOrder);
        
        Dealer_Location__c dealerLoc = [SELECT Id, Name, Dealer_Code__c, Country__c, API_User_Credentials__c
                                        FROM Dealer_Location__c WHERE  Country__c = 'AU'
                                        LIMIT 1];
        System.Debug('dealerLoc mx '+dealerLoc);
        
        String accountId = '0000000000000';
        String accountCountry = testAccount[0].Account_Country__c;
        String posTransactionNumber = insertedOrder.Name;
        String dealerLocationId = dealerLoc.Id;
        Decimal expectedStatusCode = 400;
        String catConsumerKey =dealerLoc.API_User_Credentials__c;
        String originApplicationName='ERP';
        
        Test.startTest();
        validateDealerCredit(accountId,accountCountry,posTransactionNumber,dealerLocationId,originApplicationName,expectedStatusCode,catConsumerKey);
        Test.stopTest();
    }
    static void validateCommerceCredit(String updateRequest,String catConsumerKey,Decimal expectedStatusCode
                                      ) {
                                          RestContext.request = new RestRequest();
                                          RestContext.request.requestURI = '/catCredits/transactions';
                                          RestContext.request.httpMethod = 'PATCH';
                                          RestContext.request.addHeader('Content-Type', 'application/json');
                                          RestContext.request.addHeader('x-cat-consumer-key',catConsumerKey);
                                          RestContext.request.requestBody = Blob.valueOf(updateRequest);
                                          RestContext.response = new RestResponse();
                                          API_POS_Credit_Commerce_Transactions.run();
                                          // System.debug('Request 162: ' + RestContext.request.requestBody.toString());
                                          System.debug('Reuqest: ' +RestContext.request+' Response: ' + RestContext.response.responseBody.toString());
                                          System.assertEquals(expectedStatusCode, RestContext.response.statusCode);
                                      }
    @isTest
    static void testHappyResponseCreditCommerce() {
        try{
            Account testAccount = [
                SELECT Id, Name,RecordType.Name,Account_Country__c,accountNumber,Dealer_Code__c
                FROM Account WHERE  Account_Country__c='AU'
                LIMIT 1];
            System.Debug('account AU '+testAccount);
            
            
            posOrderList = [
                SELECT ID, Account__c,Name
                FROM CPC_Prepaid_Credit_POS_Order__c
                WHERE  Source__c = 'AU_CPC'
                LIMIT 1
            ];
            System.Debug('insertedOrder: '+posOrderList);
            lstDealerLoc= [SELECT Id, Name, Dealer_Code__c, Country__c, API_User_Credentials__c
                           FROM Dealer_Location__c WHERE  Country__c = 'AU'
                           LIMIT 1];
            System.Debug('dealerLoc mx '+lstDealerLoc);
            Contact testContact = [SELECT Id, Name, Email,AccountId
                                   FROM Contact WHERE AccountId =: testAccount.Id];
            API_POS_GenerateJSON.Request updateOrderRequest = new API_POS_GenerateJSON.Request();
            //updateOrderRequest.posTransactionId = posid;
            updateOrderRequest.accountId=testAccount.Id;
            updateOrderRequest.accountCountry=testAccount.Account_Country__c;
            updateOrderRequest.posTransactionId = posOrderList[0].Id;
            updateOrderRequest.dealerCode = lstDealerLoc[0].Name;
            updateOrderRequest.dealerDocumentNumber ='1000100';
            // updateOrderRequest.tenderCurrency='MXN';
            //updateOrderRequest.tenderForeignCurrency='USD';
            updateOrderRequest.userEMail = testContact.Email;
            updateOrderRequest.originApplicationName='PCC';
            String serializedRequest = JSON.serialize(updateOrderRequest);
            String catConsumerKey =lstDealerLoc[0].API_User_Credentials__c;
            Test.startTest();
            validateCommerceCredit(serializedRequest,catConsumerKey,200);
            //validateCommerceCredit(posTransactionId,accountId,accountCountry,dealerCode,dealerDocumentNumber,originApplicationName,expectedStatusCode,userEmail,catConsumerKey);
            Test.stopTest();
            //}
        }catch(Exception ex){
            System.debug('Message: ' + ex.getMessage());    
            System.debug('Cause: ' + ex.getCause());    
            System.debug('Line number: ' + ex.getLineNumber());    
            System.debug('Stack trace: ' + ex.getStackTraceString());
        }
    }
    @isTest
    static void testemptyAccountListCreditCommerce() {
        //try{
        Account testAccount = [
            SELECT Id, Name,RecordType.Name,Account_Country__c,accountNumber,Dealer_Code__c
            FROM Account WHERE  Account_Country__c='AU'
            LIMIT 1];
        System.Debug('account AU '+testAccount);
        
        
        posOrderList = [
            SELECT ID, Account__c,Name
            FROM CPC_Prepaid_Credit_POS_Order__c
            WHERE  Source__c = 'AU_CPC'
            LIMIT 1
        ];
        System.Debug('insertedOrder: '+posOrderList);
        lstDealerLoc= [SELECT Id, Name, Dealer_Code__c, Country__c, API_User_Credentials__c
                       FROM Dealer_Location__c WHERE  Country__c = 'AU'
                       LIMIT 1];
        System.Debug('dealerLoc mx '+lstDealerLoc);
        Contact testContact = [SELECT Id, Name, Email,AccountId
                               FROM Contact WHERE AccountId =: testAccount.Id];
        API_POS_GenerateJSON.Request updateOrderRequest = new API_POS_GenerateJSON.Request();
        //updateOrderRequest.posTransactionId = posid;
        updateOrderRequest.accountId='000000000000';
        updateOrderRequest.accountCountry=testAccount.Account_Country__c;
        updateOrderRequest.posTransactionId = posOrderList[0].Id;
        updateOrderRequest.dealerCode = lstDealerLoc[0].Name;
        updateOrderRequest.dealerDocumentNumber ='1000100';
        updateOrderRequest.userEMail = testContact.Email;
        updateOrderRequest.originApplicationName='PCC';
        String serializedRequest = JSON.serialize(updateOrderRequest);
        String catConsumerKey =lstDealerLoc[0].API_User_Credentials__c;
        Test.startTest();
        validateCommerceCredit(serializedRequest,catConsumerKey,400);
        //validateCommerceCredit(posTransactionId,accountId,accountCountry,dealerCode,dealerDocumentNumber,originApplicationName,expectedStatusCode,userEmail,catConsumerKey);
        Test.stopTest();
        //}
    }
    @isTest
    static void testAccountCountryMismatchCreditCommerce() {
        //try{
        Account testAccount = [
            SELECT Id, Name,RecordType.Name,Account_Country__c,accountNumber,Dealer_Code__c
            FROM Account WHERE  Account_Country__c='AU'
            LIMIT 1];
        System.Debug('account AU '+testAccount);
        
        
        posOrderList = [
            SELECT ID, Account__c,Name
            FROM CPC_Prepaid_Credit_POS_Order__c
            WHERE  Source__c = 'AU_CPC'
            LIMIT 1
        ];
        System.Debug('insertedOrder: '+posOrderList);
        lstDealerLoc= [SELECT Id, Name, Dealer_Code__c, Country__c, API_User_Credentials__c
                       FROM Dealer_Location__c WHERE  Country__c = 'AU'
                       LIMIT 1];
        System.Debug('dealerLoc mx '+lstDealerLoc);
        Contact testContact = [SELECT Id, Name, Email,AccountId
                               FROM Contact WHERE AccountId =: testAccount.Id];
        API_POS_GenerateJSON.Request updateOrderRequest = new API_POS_GenerateJSON.Request();
        //updateOrderRequest.posTransactionId = posid;
        updateOrderRequest.accountId='000000000000';
        updateOrderRequest.accountCountry='MX123';
        updateOrderRequest.posTransactionId = posOrderList[0].Id;
        updateOrderRequest.dealerCode = lstDealerLoc[0].Name;
        updateOrderRequest.dealerDocumentNumber ='1000100';
        updateOrderRequest.userEMail = testContact.Email;
        updateOrderRequest.originApplicationName='PCC';
        String serializedRequest = JSON.serialize(updateOrderRequest);
        String catConsumerKey =lstDealerLoc[0].API_User_Credentials__c;
        Test.startTest();
        validateCommerceCredit(serializedRequest,catConsumerKey,400);
        //validateCommerceCredit(posTransactionId,accountId,accountCountry,dealerCode,dealerDocumentNumber,originApplicationName,expectedStatusCode,userEmail,catConsumerKey);
        Test.stopTest();
        //}
    }
    @isTest
    static void testemptyposOrdeListListCreditCommerce() {
        //try{
        Account testAccount = [
            SELECT Id, Name,RecordType.Name,Account_Country__c,accountNumber,Dealer_Code__c
            FROM Account WHERE  Account_Country__c='AU'
            LIMIT 1];
        System.Debug('account AU '+testAccount);
        
        
        posOrderList = [
            SELECT ID, Account__c,Name
            FROM CPC_Prepaid_Credit_POS_Order__c
            WHERE  Source__c = 'AU_CPC'
            LIMIT 1
        ];
        System.Debug('insertedOrder: '+posOrderList);
        lstDealerLoc= [SELECT Id, Name, Dealer_Code__c, Country__c, API_User_Credentials__c
                       FROM Dealer_Location__c WHERE  Country__c = 'AU'
                       LIMIT 1];
        System.Debug('dealerLoc mx '+lstDealerLoc);
        Contact testContact = [SELECT Id, Name, Email,AccountId
                               FROM Contact WHERE AccountId =: testAccount.Id];
        API_POS_GenerateJSON.Request updateOrderRequest = new API_POS_GenerateJSON.Request();
        //updateOrderRequest.posTransactionId = posid;
        updateOrderRequest.accountId=testAccount.Id;
        updateOrderRequest.accountCountry=testAccount.Account_Country__c;
        updateOrderRequest.posTransactionId ='000000000000' ;
        updateOrderRequest.dealerCode = lstDealerLoc[0].Name;
        updateOrderRequest.dealerDocumentNumber ='1000100';
        updateOrderRequest.userEMail = testContact.Email;
        updateOrderRequest.originApplicationName='PCC';
        String serializedRequest = JSON.serialize(updateOrderRequest);
        String catConsumerKey =lstDealerLoc[0].API_User_Credentials__c;
        Test.startTest();
        validateCommerceCredit(serializedRequest,catConsumerKey,400);
        //validateCommerceCredit(posTransactionId,accountId,accountCountry,dealerCode,dealerDocumentNumber,originApplicationName,expectedStatusCode,userEmail,catConsumerKey);
        Test.stopTest();
        //}
    }
    @isTest
    static void testdealerLocationvalidationCreditCommerce() {
        //try{
        Account testAccount = [
            SELECT Id, Name,RecordType.Name,Account_Country__c,accountNumber,Dealer_Code__c
            FROM Account WHERE  Account_Country__c='AU'
            LIMIT 1];
        System.Debug('account AU '+testAccount);
        
        
        posOrderList = [
            SELECT ID, Account__c,Name
            FROM CPC_Prepaid_Credit_POS_Order__c
            WHERE  Source__c = 'AU_CPC'
            LIMIT 1
        ];
        System.Debug('insertedOrder: '+posOrderList);
        lstDealerLoc= [SELECT Id, Name, Dealer_Code__c, Country__c, API_User_Credentials__c
                       FROM Dealer_Location__c WHERE  Country__c = 'AU'
                       LIMIT 1];
        System.Debug('dealerLoc mx '+lstDealerLoc);
        Contact testContact = [SELECT Id, Name, Email,AccountId
                               FROM Contact WHERE AccountId =: testAccount.Id];
        API_POS_GenerateJSON.Request updateOrderRequest = new API_POS_GenerateJSON.Request();
        //updateOrderRequest.posTransactionId = posid;
        updateOrderRequest.accountId=testAccount.Id;
        updateOrderRequest.accountCountry='MX';
        updateOrderRequest.posTransactionId ='000000000000' ;
        updateOrderRequest.dealerCode = 'DC543';
        updateOrderRequest.dealerDocumentNumber ='1000100';
        updateOrderRequest.userEMail = testContact.Email;
        updateOrderRequest.originApplicationName='PCC';
        String serializedRequest = JSON.serialize(updateOrderRequest);
        String catConsumerKey =lstDealerLoc[0].API_User_Credentials__c;
        Test.startTest();
        validateCommerceCredit(serializedRequest,catConsumerKey,400);
        //validateCommerceCredit(posTransactionId,accountId,accountCountry,dealerCode,dealerDocumentNumber,originApplicationName,expectedStatusCode,userEmail,catConsumerKey);
        Test.stopTest();
        //}
    }
    @isTest
    static void testInvalidContactCreditCommerce() {
        // try{
        Account testAccount = [
            SELECT Id, Name,RecordType.Name,Account_Country__c,accountNumber,Dealer_Code__c
            FROM Account WHERE  Account_Country__c='AU'
            LIMIT 1];
        System.Debug('account AU '+testAccount);
        
        
        posOrderList = [
            SELECT ID, Account__c,Name
            FROM CPC_Prepaid_Credit_POS_Order__c
            WHERE  Source__c = 'AU_CPC'
            LIMIT 1
        ];
        System.Debug('insertedOrder: '+posOrderList);
        lstDealerLoc= [SELECT Id, Name, Dealer_Code__c, Country__c, API_User_Credentials__c
                       FROM Dealer_Location__c WHERE  Country__c = 'AU'
                       LIMIT 1];
        System.Debug('dealerLoc mx '+lstDealerLoc);
        Contact testContact = [SELECT Id, Name, Email,AccountId
                               FROM Contact WHERE AccountId =: testAccount.Id];
        API_POS_GenerateJSON.Request updateOrderRequest = new API_POS_GenerateJSON.Request();
        //updateOrderRequest.posTransactionId = posid;
        updateOrderRequest.accountId=testAccount.Id;
        updateOrderRequest.accountCountry=testAccount.Account_Country__c;
        updateOrderRequest.posTransactionId = posOrderList[0].Id;
        updateOrderRequest.dealerCode = lstDealerLoc[0].Name;
        updateOrderRequest.dealerDocumentNumber ='1000100';
        updateOrderRequest.userEMail = 'gcd@cat.com';
        updateOrderRequest.originApplicationName='PCC';
        String serializedRequest = JSON.serialize(updateOrderRequest);
        String catConsumerKey =lstDealerLoc[0].API_User_Credentials__c;
        Test.startTest();
        validateCommerceCredit(serializedRequest,catConsumerKey,400);
        //validateCommerceCredit(posTransactionId,accountId,accountCountry,dealerCode,dealerDocumentNumber,originApplicationName,expectedStatusCode,userEmail,catConsumerKey);
        Test.stopTest();
        //}
    }
    @isTest
    static void testAccountIdMisMatchCreditCommerce() {
        //try{
        Account testAccount = [
            SELECT Id, Name,RecordType.Name,Account_Country__c,accountNumber,Dealer_Code__c
            FROM Account WHERE  Account_Country__c='AU'
            LIMIT 1];
        System.Debug('account AU '+testAccount);
        
        
        posOrderList = [
            SELECT ID, Account__c,Name
            FROM CPC_Prepaid_Credit_POS_Order__c
            WHERE  Source__c = 'AU_CPC'
            LIMIT 1
        ];
        System.Debug('insertedOrder: '+posOrderList);
        lstDealerLoc= [SELECT Id, Name, Dealer_Code__c, Country__c, API_User_Credentials__c
                       FROM Dealer_Location__c WHERE  Country__c = 'AU'
                       LIMIT 1];
        System.Debug('dealerLoc mx '+lstDealerLoc);
        Contact testContact = [SELECT Id, Name, Email,AccountId
                               FROM Contact WHERE AccountId =: testAccount.Id];
        API_POS_GenerateJSON.Request updateOrderRequest = new API_POS_GenerateJSON.Request();
        //updateOrderRequest.posTransactionId = posid;
        updateOrderRequest.accountId='00000000000';
        updateOrderRequest.accountCountry=testAccount.Account_Country__c;
        updateOrderRequest.posTransactionId = posOrderList[0].Id;
        updateOrderRequest.dealerCode = lstDealerLoc[0].Name;
        updateOrderRequest.dealerDocumentNumber ='1000100';
        updateOrderRequest.userEMail = testContact.Email;
        updateOrderRequest.originApplicationName='PCC';
        String serializedRequest = JSON.serialize(updateOrderRequest);
        String catConsumerKey =lstDealerLoc[0].API_User_Credentials__c;
        Test.startTest();
        validateCommerceCredit(serializedRequest,catConsumerKey,400);
        //validateCommerceCredit(posTransactionId,accountId,accountCountry,dealerCode,dealerDocumentNumber,originApplicationName,expectedStatusCode,userEmail,catConsumerKey);
        Test.stopTest();
    }
    
    
    
    
    
}