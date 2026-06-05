@isTest
public class GC_CA_Web_GetInIBTest {

    @TestSetup
    static void setupTestData() {
        //List<Account> accList=new List<Account>();
        Account acct1 = new Account(
            AccountNumber = '5614550028969260',
            CCAN__c = '5614550028969260',
            Minimum_Payment_Date__c = Date.today(),
            Past_Due_Total__c = 0,
            Available_Credit__c = 0,
            Minimum_Payment_Due__c = 0,
            Previous_Balance__c = 100,
            Outstanding_Balance__c = 100,
            Credit_Limit__c = 10000,
            CurrencyIsoCode = 'USD',
            ACCOUNT_EXT_ID__c = 'PORTAL_CA_13249',
            Cust_Type_of_Business__c='F',
            Source__c='US',
            Name='Johan World',
            Legal__c=false,
            SIC_Code__c = 'IBU'
        );
        insert acct1;
        
       Invoice_Bill_Charges_Detail__c invoiceObj = new Invoice_Bill_Charges_Detail__c(
       Open_Amount_TSYS__c=3,
       Account__c=acct1.Id
           );
       insert invoiceObj;

       User testUser = new User(
        Username = 'testuserMP1@example1.com',
        Email = 'testuserMP@example1.com',
        Alias = 'tuser11',
        ProfileId = [SELECT Id FROM Profile WHERE Name = 'OEBS Standard Users' LIMIT 1].Id,
        LastName ='User11',
        TimeZoneSidKey = 'America/New_York',
        LanguageLocaleKey = 'en_US',
        EmailEncodingKey = 'UTF-8',
        LocaleSidKey = 'en_US'
        );
        insert testUser;

    }
    
    @isTest
    static void testNoInvoices() {
        Map<String, Object> paramMap = new Map<String, Object>{
            'cardNumber' => '9999999999' // Non-existing CCAN__c
        };
        
        GC_CA_Web_GetInvoicesIB.WebResponse resp = GC_CA_Web_GetInvoicesIB.getInvoicesDWH(paramMap);
        
        System.assertEquals(false, resp.isSuccess);
        System.assertEquals(400, resp.statusCode);
    }
    
    @isTest
    static void testMissingCardNumber() {
        Map<String, Object> paramMap = new Map<String, Object>(); // No cardNumber
        
        GC_CA_Web_GetInvoicesIB.WebResponse resp = GC_CA_Web_GetInvoicesIB.getInvoicesDWH(paramMap);
        
        System.assertEquals(false, resp.isSuccess);
        System.assertEquals(404, resp.statusCode);
    }
    
    @isTest
    static void testExceptionScenario() {
        // This will simulate exception by passing null paramMap
        GC_CA_Web_GetInvoicesIB.WebResponse resp = GC_CA_Web_GetInvoicesIB.getInvoicesDWH(null);
        
        System.assertEquals(false, resp.isSuccess);
        System.assertEquals(500, resp.statusCode);
    }
    
    @isTest
    static void testGetInvoicePaymentDataTestCaseOne() {
 
        List<Account> accList=[Select Name,AccountNumber,Available_Credit__c,CCAN__c,Legal__c,Credit_Limit__c, ACCOUNT_EXT_ID__c,Cust_Type_of_Business__c,SIC_Code__c FROM Account WHERE AccountNumber='5614550028969260' LIMIT 1];
        String paymentData = '{"cardNumber":"5614550028969260","date":"2021-03-19","currency":"USD","value":"2"}';
      
        Test.startTest();
        try{
		GC_CA_Web_GetInvoicesIB.WebResponse response = GC_CA_MakePayment.getInvoicePaymentData(paymentData);
		
        } catch (AuraHandledException e) {
        System.debug(e);
    }    
        Test.stopTest();   
    }
}