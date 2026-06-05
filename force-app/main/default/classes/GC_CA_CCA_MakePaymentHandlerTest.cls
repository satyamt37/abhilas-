/**
*  Created By      :   Dimpy Rangari
*  Created Date    :   Feb 2026
*  @description    :   This is the test class for GC_CA_CCA_MakePaymentHandler
******************************************************************************
* Date             Developer                               Description       
******************************************************************************
* FEB 2026      CAT FI Perficient (Dimpy Rangari)       Initial Creation
**/

@isTest
public class GC_CA_CCA_MakePaymentHandlerTest {
     @TestSetup
    static void setupTestData() {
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
            Cust_Type_of_Business__c='C',
            Source__c='TSYS_US',
            Name='Johan World',
            Legal__c=false,
            SIC_Code__c = 'IBM',
            recordTypeId = AdminUtility.getAccountRecordTypeId('Commercial_Account_Type')
        );
        insert acct1;
        
         Account acct2 = new Account(
            AccountNumber = '5614550028969200',
            CCAN__c = '5614550028969200',
            Minimum_Payment_Date__c = Date.today(),
            Past_Due_Total__c = 0,
            Available_Credit__c = 0,
            Minimum_Payment_Due__c = 0,
            Previous_Balance__c = 100,
            Outstanding_Balance__c = 100,
            Credit_Limit__c = 10000,
            CurrencyIsoCode = 'USD',
            Cust_Type_of_Business__c='F',
            Source__c='TSYS_US',
            Name='Johan Worlds',
            Legal__c=false,
            SIC_Code__c = 'IBM'
        );
        insert acct2;
        
                
        Account acct3 = new Account(
            AccountNumber = '5614550028969000',
            CCAN__c = '5614550028969000',
            Minimum_Payment_Date__c = Date.today(),
            Past_Due_Total__c = 0,
            Available_Credit__c = 0,
            Minimum_Payment_Due__c = 0,
            Previous_Balance__c = 100,
            Outstanding_Balance__c = 100,
            Credit_Limit__c = 10000,
            CurrencyIsoCode = 'USD',
            Cust_Type_of_Business__c='F',
            Source__c='TSYS_US',
            Name='Joha World',
            Legal__c=false,
            SIC_Code__c = 'IBU'
        );
        insert acct3;
        
        Account acct4 = new Account(
            AccountNumber = '5614550028960000',
            CCAN__c = '5614550028960000',
            Minimum_Payment_Date__c = Date.today(),
            Past_Due_Total__c = 0,
            Available_Credit__c = 0,
            Minimum_Payment_Due__c = 0,
            Previous_Balance__c = 100,
            Outstanding_Balance__c = 100,
            Credit_Limit__c = 10000,
            CurrencyIsoCode = 'USD',
            Cust_Type_of_Business__c='F',
            Source__c='TSYS_US',
            Name='Joha',
            Legal__c=false,
            SIC_Code__c = 'IBU'
        );
        insert acct4;

        
      Invoice_Bill_Charges_Detail__c invoiceObj = new Invoice_Bill_Charges_Detail__c(
       Open_Amount_TSYS__c=3,
       Account__c=acct3.Id
           );
       insert invoiceObj;

        
        Account usUserAccount = GC_TestUtil.createUserAccount('usUserAccount', '54545');
        Contact usCustomerContact = GC_TestUtil.createUserContact('Customer', 'US', acct2.Id, 'us_customer_test@cat.com.invalid');
        User musCustomerUser = GC_TestUtil.createCustomerUser(usCustomerContact, 'en_US', 'US');
        
         Contact usCustomerContact2 = GC_TestUtil.createUserContact('Customer1', 'US', acct4.Id, 'us_customer_test@cat.com.invalid2');
        User musCustomerUser2 = GC_TestUtil.createCustomerUser(usCustomerContact2, 'en_US', 'US');
    }

      private static GC_MCF_API_Utility.UserContext buildUserContext(Id accountId) {
        User runningUser = [
            SELECT Id, ProfileId, Portal_Country__c
            FROM User
            WHERE Id = :UserInfo.getUserId()
            LIMIT 1
        ];
        
        return new GC_MCF_API_Utility.UserContext(runningUser, null, (String)accountId, null);
    }
    
     // Example JSON body for a valid request
    private static final String validJsonBody = 
        '{' +
        '    "paymentAccountInfo": {' +
        '      "accountNumber": "123456789",' +
        '      "bankName": "Sample Bank",' +
        '      "routingNumber": "987654321",' +
        '      "accountHolderName": "John Doe",' +
        '      "accountType": "Savings",' +
        '      "isBusinessAccount": false,' +
        '      "accountTitle": "Primary Account",' +
        '      "address": {' +
        '        "line1": "123 Main Street",' +
        '        "city": "Mumbai",' +
        '        "state": "MH",' +
        '        "zipCode": "400001"' +
        '      }' +
        '    },' +
        '    "paymentDate": "2026-03-02",' +
        '    "paymentAmount": 2500,' +
        '    "openItems": [' +
        '      {' +
        '        "sequence": "1",' +
        '        "invoiceNumber": "INV001",' +
        '        "amount": 1500' +
        '      }' +
        '    ]' +
        '}';

     private static final String validJsonBodySB = 
        '{' +
        '    "paymentAccountInfo": {' +
        '      "accountNumber": "123456789",' +
        '      "bankName": "Sample Bank",' +
        '      "routingNumber": "987654321",' +
        '      "accountHolderName": "John Doe",' +
        '      "accountType": "Savings",' +
        '      "isBusinessAccount": false,' +
        '      "accountTitle": "Primary Account",' +
        '      "address": {' +
        '        "line1": "123 Main Street",' +
        '        "city": "Mumbai",' +
        '        "state": "MH",' +
        '        "zipCode": "400001"' +
        '      }' +
        '    },' +
        '    "paymentDate": "2026-03-02",' +
        '    "paymentAmount": 2500' +
        '}';

    @isTest
    static void testSBSuccess() {
        User usr = [SELECT Id FROM User WHERE Email = 'us_customer_test@cat.com.invalid' LIMIT 1];
        List <GP_Properties__c> propLst = new List<GP_Properties__c>{
        new GP_Properties__c(Name = 'GC_CA_Web_DPENV', Long_Value__c='/TST'),
        new GP_Properties__c(Name = 'GC_CA_Web_MakePaymentURL', Long_Value__c='/makepaymentbycard')
        };
        insert propLst;
        List<GC_CA_GlobalSettings__mdt> valList = [SELECT GC_CA_QuickRemitAppName__c, Account_Source_DB__c
                                                           FROM GC_CA_GlobalSettings__mdt WHERE Account_Source_DB__c ='TSYS_US'
                                                           LIMIT 1]; 
        Account acc = [SELECT Id, name, AccountNumber,CCAN__c FROM Account WHERE name = 'Johan Worlds' LIMIT 1];
        RestRequest req = new RestRequest();
        req.requestURI = 'cca/accounts/[acc.Id]/payments';
        req.requestBody = Blob.valueOf(validJsonBodySB);
        System.debug('Request Body:' + validJsonBodySB);
        req.httpMethod = 'POST';
        req.addHeader('X-Cat-Authorization','xxxxx-yyyy-DLC123'); 
        
        Account accountOne = [SELECT Id, AccountNumber,CCAN__c FROM Account WHERE CCAN__c = '5614550028969260' LIMIT 1];
        String payor = '{"accountNumber":"80000000131","accountType":"SAVINGS","address":{"city":"SANDUSKY","line1":"1060 W ADDISON ST","line2":"","postalCode":"448700000","stateProvince":"OH"},"bankName":"TD Bank, N.A.","isBusinessAccount":true,"lastModifiedPaymentSource":"0052I000002FMCWAA4","name":"CALLAHAN AUTO PARTS DIGIT","routingNumber":"031201360"}';
        String paymentData = '{"cardNumber":"5614550028969260","date":"2021-03-19","currency":"USD","value":"2"}';
        String stmtResp='{"isSuccess":true,"message":"Payment made successfully. Confirmation number 263-31-21","resp":{"ConfirmationNumber":"263-31-21"},"statusCode":200}';
        
        test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(stmtResp,200));
        Test.startTest();       
         System.runAs(usr){
             try{
                GC_MCF_API_Utility.ApiResponse response = GC_CA_CCA_MakePaymentHandler.handle(req, buildUserContext(acc.Id));
                GC_CA_Web_MakePayment.WebResponse webRes =  GC_CA_MakePayment.makePayment(paymentData,'TSYS_US',payor);
                System.assertNotEquals(null, response, 'Response should not be null');
             }catch(Exception e){
                 System.debug('Exception Message: '+ e.getMessage() + ' Cause: ' + e.getCause() + ' At Line #: ' + e.getLineNumber() + ' Stack Trace: ' + e.getStackTraceString());            
      
             }
         }
		Test.stopTest();       
    }
    
     @isTest
    static void testIBSuccess() {
        User usr = [SELECT Id FROM User WHERE Email = 'us_customer_test@cat.com.invalid2' LIMIT 1];
        List <GP_Properties__c> propLst = new List<GP_Properties__c>{
        new GP_Properties__c(Name = 'GC_CA_Web_DPENV', Long_Value__c='/TST'),
        new GP_Properties__c(Name = 'GC_CA_Web_MakePaymentURL', Long_Value__c='/makepaymentbycard'),
            new GP_Properties__c(Name = 'GC_CA_Web_MakePaymentIBURL', Long_Value__c='/makeinvoicebillingpayment')
        };
       insert propLst;
        String namedCred  = 'callout:GISDataPower_FPDMiddleware_TSYS_Generic';
        List<GC_CA_GlobalSettings__mdt> valList = [SELECT GC_CA_QuickRemitAppName__c, Account_Source_DB__c
                                                           FROM GC_CA_GlobalSettings__mdt WHERE Account_Source_DB__c ='TSYS_US'
                                                           LIMIT 1]; 
        System.debug('valList >>' + valList);
        Account acc = [SELECT Id, name, AccountNumber,CCAN__c FROM Account WHERE CCAN__c = '5614550028960000' LIMIT 1];
        RestRequest req = new RestRequest();
        req.requestURI = 'cca/accounts/[acc.Id]/payments';
        req.requestBody = Blob.valueOf(validJsonBody);
        System.debug('Request Body:' + validJsonBody);
        req.httpMethod = 'POST';
        req.addHeader('X-Cat-Authorization','xxxxx-yyyy-DLC123'); 
        
        //  Account acc = [SELECT Id, name, AccountNumber,CCAN__c FROM Account WHERE name = 'usUserAccount' LIMIT 1];
        Account accountOne = [SELECT Id, AccountNumber,CCAN__c,SOURCE__c FROM Account WHERE CCAN__c = '5614550028969000' LIMIT 1];
        String payorData = '{"accountNumber":"56145500289","accountType":"SAVINGS","accountTitle" : "Title", "address":{"city":"SANDUSKY","line1":"1060 W ADDISON ST","line2":"","postalCode":"448700000","stateProvince":"OH"},"bankName":"TD Bank, N.A.","isBusinessAccount":true,"lastModifiedPaymentSource":"FPDMCFADMIN","name":"CALLAHAN AUTO PARTS DIGIT","routingNumber":"031201360"}';
        String invoiceData = '[{"SequenceNum":0,"InvoiceNumber":"12345677","Amount":25.25},{"SequenceNum":1,"InvoiceNumber":"12345677","Amount":10}]';
        String paymentDetails = '{"cardNumber":"5614550028969000","paymentDate":"2021-04-08","totalPaidAmount":10}';
        String stmtResp='{"isSuccess":true,"message":"Payment made successfully. Confirmation number 263-31-21","resp":{"ConfirmationNumber":"263-31-21"}}';
        
        test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(stmtResp,200));
        Test.startTest();       
         System.runAs(usr){
             try{
                GC_MCF_API_Utility.ApiResponse response = GC_CA_CCA_MakePaymentHandler.handle(req, buildUserContext(acc.Id));
                GC_CA_Web_MakePaymentIB.WebResponse webRes =  GC_CA_MakePayment.makePaymentIB(payorData,invoiceData,paymentDetails,'TSYS_US');
                System.assertNotEquals(null, response, 'Response should not be null');
             }catch(Exception e){
                 System.debug('Exception Message: '+ e.getMessage() + ' Cause: ' + e.getCause() + ' At Line #: ' + e.getLineNumber() + ' Stack Trace: ' + e.getStackTraceString());            
      
             }
		}
		Test.stopTest();  
    }
    
    @isTest
    static void testIBExc() {
        User usr = [SELECT Id FROM User WHERE Email = 'us_customer_test@cat.com.invalid2' LIMIT 1];
        Account acc = [SELECT Id, name, AccountNumber,CCAN__c FROM Account WHERE CCAN__c = '5614550028960000' LIMIT 1];
        RestRequest req = new RestRequest();
        req.requestURI = 'cca/accounts/[acc.Id]/payments';
        req.requestBody = Blob.valueOf(validJsonBody);
        System.debug('Request Body:' + validJsonBody);
        req.httpMethod = 'POST';
        req.addHeader('X-Cat-Authorization','xxxxx-yyyy-DLC123'); 
        
        Account accountOne = [SELECT Id, AccountNumber,CCAN__c,SOURCE__c FROM Account WHERE CCAN__c = '5614550028969000' LIMIT 1];
        String payorData = '{"accountNumber":"56145500289","accountType":"SAVINGS","accountTitle" : "Title", "address":{"city":"SANDUSKY","line1":"1060 W ADDISON ST","line2":"","postalCode":"448700000","stateProvince":"OH"},"bankName":"TD Bank, N.A.","isBusinessAccount":true,"lastModifiedPaymentSource":"FPDMCFADMIN","name":"CALLAHAN AUTO PARTS DIGIT","routingNumber":"031201360"}';
        String invoiceData = '[{"SequenceNum":0,"InvoiceNumber":"12345677","Amount":25.25},{"SequenceNum":1,"InvoiceNumber":"12345677","Amount":10}]';
        String paymentDetails = '{"cardNumber":"5614550028969000","paymentDate":"2021-04-08","totalPaidAmount":10}';
        String stmtResp='{"isSuccess":true,"message":"Payment made successfully. Confirmation number 263-31-21","resp":{"ConfirmationNumber":"263-31-21"}}';
        
        test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(stmtResp,200));
        Test.startTest();       
         System.runAs(usr){
             try{
                GC_MCF_API_Utility.ApiResponse response = GC_CA_CCA_MakePaymentHandler.handle(req, buildUserContext(acc.Id));
                GC_CA_Web_MakePaymentIB.WebResponse webRes =  GC_CA_MakePayment.makePaymentIB(payorData,invoiceData,paymentDetails,'TSYS_US');
                System.assertNotEquals(null, response, 'Response should not be null');
             }catch(Exception e){
                 System.debug('Exception Message: '+ e.getMessage() + ' Cause: ' + e.getCause() + ' At Line #: ' + e.getLineNumber() + ' Stack Trace: ' + e.getStackTraceString());            
      
             }
		}
		Test.stopTest();  
    }
}