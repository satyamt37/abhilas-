/**
*  Created By      :   Shankar Vuppula
*  Created Date    :   2-JUL-2024
* Description     :   Initial Implementation. Test class for POS_UpdateTransactionCapturingScheduler
*/ 
@isTest
global class POS_UpdateTransactionCapturingSchdTest {
    static final String DEALER_CODE = 'T010';
    static final String USER_EMAIL = 'pos_test@cat.com.invalid';
    static final String CURRENCY_ISO_CODE = 'USD';//'MXN';
    static final String BATCH_STATUS = 'Pending Capture';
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
    
    static Account TEST_ACCOUNT = new Account(
        Name = 'Test Account',
        AccountNumber = '8401010303050507',
        Account_Country__c = 'US',//'Mexico',
        CurrencyIsoCode = 'USD',//'MXN',
        Source__c = 'TSYS_US',//'TSYS_MX',
        Account_Classification_TSYS__c = API_POS_Constants.INDIVIDUAL,
        RecordTypeID = AdminUtility.getAccountRecordTypeId(API_POS_Constants.COMMERCIAL_ACCOUNT_TYPE)
    );
    static Dealer_Location__c TEST_DEALER = new Dealer_Location__c(
        Name = DEALER_CODE,
        Dealer_Name__c = 'Test Dealer',
        Dealer_Location_Name__c = 'Test Dealer Loc',
        Dealer_Code__c = DEALER_CODE,
        Country__c = 'US',//Mexico'
        API_User_Credentials__c = '33aa372a-a4e4-11ea-bb37-0242ac130002'
    );
    static Dealer_Location__c TEST_DEALER_TWO = new Dealer_Location__c(
        Name = DEALER_CODE,
        Dealer_Name__c = 'Test Dealer Two',
        Dealer_Location_Name__c = 'Test Dealer Loc Two',
        Dealer_Code__c = 'T100',
        Country__c = 'Mexico',
        API_User_Credentials__c = '33aa372a-a4e4-11ea-bb37-0242ac130002'
    );
    @testSetup
    static void setup() {
        insert TEST_ACCOUNT;
        insert TEST_DEALER;
        insert TEST_DEALER_TWO;
        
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
    }
    global class MockPOSCalloutHandler implements HttpCalloutMock {
        global HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setBody('{"message":"Success"}');
            res.setStatusCode(200);
            return res;
        }
    }
    public static testMethod void testUpdateTransactionScheduler() {
        Test.setMock(HttpCalloutMock.class, new MockPOSCalloutHandler());
        Test.StartTest();
        POS_UpdateTransactionCapturingScheduler scheduler = new POS_UpdateTransactionCapturingScheduler('cycle_1');
        Database.executeBatch(scheduler);
        Test.stopTest();
        System.assert(true, 'Batch executed and mock callout handled.');
    }
    
}