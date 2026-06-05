/*<!--
- @author  CAT FI Perficient
- @date    1 jan 2021
- @group
-
- @description
- This is test class used for GC_CA_MakePayment 
- @log
- =======================================================================================
- Date            Developer                               Description      
- =======================================================================================
-  1 jan 2021     CAT FI Perficient(Amol)          Initial Creation
-->*/
@isTest
public class GC_CA_MakePaymentTest extends GC_CA_DomainLayer{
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
    static testMethod void testGetAccountData() {
        //List<Account> accList=[Select Name,AccountNumber,Available_Credit__c,CCAN__c,Legal__c,Credit_Limit__c, ACCOUNT_EXT_ID__c,Cust_Type_of_Business__c,SIC_Code__c FROM Account WHERE Name='Johan World' LIMIT 1];
        //List<Account> accountList = new List<Account>();
        Account testAccount = [SELECT Id FROM Account WHERE Name = 'Johan World' LIMIT 1];
        
        Test.startTest();
        List<Account> accountList = GC_CA_MakePayment.getAccountData(testAccount.id);
        System.assertEquals(1, accountList.size(),'Expected one account to be returned.');
        System.assertEquals(testAccount.Id, accountList[0].Id);
        Test.stopTest();
    }
    @isTest
    static void testGetAccountDataWithNullId() {
        try {
            List<Account> accounts = GC_CA_MakePayment.getAccountData('');
            System.assertEquals(0,accounts.size(), 'Expected an empty list when null ID is passed.');
        } catch (CalloutException e) {
            System.assertEquals('This is a constructed exception for test class!', e.getMessage());
        }
    }
    @isTest
    static void testGetAccountDataWithInvalidId() {
        List<Account> accounts = GC_CA_MakePayment.getAccountData('invalidId123');
        System.assertEquals(0, accounts.size());
    }


    // MakePayment with 200 status code
    static testMethod void testMakePayment() {
        //List<Account> accList=[Select Name,AccountNumber,Available_Credit__c,CCAN__c,Legal__c,Credit_Limit__c, ACCOUNT_EXT_ID__c,Cust_Type_of_Business__c,SIC_Code__c FROM Account WHERE Name='Johan World' LIMIT 1];
        //List<GP_Properties__c> propLst = new List<GP_Properties__c>();
        
        Account testAccount = [SELECT ID FROM Account WHERE Name = 'Johan World' LIMIT 1];
        List <GP_Properties__c> propLst = new List<GP_Properties__c>{
        new GP_Properties__c(Name = 'GC_CA_Web_DPENV', Long_Value__c='/TST'),
        new GP_Properties__c(Name = 'GC_CA_Web_MakePaymentURL', Long_Value__c='/makepaymentbycard')
        };
       insert propLst;
        
        String payor = '{"accountNumber":"80000000131","accountType":"SAVINGS","address":{"city":"SANDUSKY","line1":"1060 W ADDISON ST","line2":"","postalCode":"448700000","stateProvince":"OH"},"bankName":"TD Bank, N.A.","isBusinessAccount":true,"lastModifiedPaymentSource":"0052I000002FMCWAA4","name":"CALLAHAN AUTO PARTS DIGIT","routingNumber":"031201360"}';
        String paymentData = '{"cardNumber":"5614550028969260","date":"2021-03-19","currency":"USD","value":"2"}';
        
        String stmtResp='{"WebResponse":{"error":null,"isSuccess":true,"message":UNIT.TEST UNIT.TEST null,"resp":{"MakePaymentResp":[{"confirmationNumber":"252","identifiers":"2021-02-15"}]},"statusCode":200}}';
        
        Test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(stmtResp,200));
        
        Test.startTest();
        try{
        GC_CA_Web_MakePayment.WebResponse response = GC_CA_MakePayment.makePayment(paymentData,testAccount.Id,payor);
             System.assertNotEquals(null, response, 'Response should not be null');
             System.assert(response.isSuccess, 'Payment should be successful');
        } catch (AuraHandledException e) {
        System.debug(e);
    }    
    Test.stopTest();   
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
     static testMethod void testGetInvoicePaymentDataTestCaseTwo() {
        //List<Account> accList=[Select Name,AccountNumber,Available_Credit__c,CCAN__c,Legal__c,Credit_Limit__c, ACCOUNT_EXT_ID__c,Cust_Type_of_Business__c,SIC_Code__c FROM Account WHERE Name='Johan World' LIMIT 1];
        String paymentData = '{"cardNumber":null,"date":"2021-03-19","currency":"USD","value":"2"}';
         
        Test.startTest();
        try {
        GC_CA_Web_GetInvoicesIB.WebResponse response = GC_CA_MakePayment.getInvoicePaymentData(paymentData);
        System.assert(false, 'Expected an AuraHandledException due to null card number');
        }
         catch (AuraHandledException e) {
          System.debug(e);
    }
        Test.stopTest();
        
    }
     static testMethod void testGetInvoicePaymentDataTestCaseThree() {
        //List<Account> accList=[Select Name,AccountNumber,Available_Credit__c,CCAN__c,Legal__c,Credit_Limit__c, ACCOUNT_EXT_ID__c,Cust_Type_of_Business__c,SIC_Code__c FROM Account WHERE Name='Johan World' LIMIT 1];
        String paymentData = '{"cardNumber":"8884550028969260","date":"2021-03-19","currency":"USD","value":"2"}';
        Test.startTest();
      try{
        GC_CA_Web_GetInvoicesIB.WebResponse response = GC_CA_MakePayment.getInvoicePaymentData(paymentData);
        System.assertNotEquals(null, response, 'Response should not be null');
        }
        catch (AuraHandledException e) {
        System.debug(e);
    }
        Test.stopTest();
    }
    // makePaymentIB with 200 status code
    static testMethod void testMakePaymentIB() {
        List<Account> accList=[Select Name,AccountNumber,Available_Credit__c,CCAN__c,Legal__c,Credit_Limit__c, ACCOUNT_EXT_ID__c,Cust_Type_of_Business__c,SIC_Code__c FROM Account WHERE AccountNumber='5614550028969260' LIMIT 1];
        //List<GP_Properties__c> propLst = new List<GP_Properties__c>();
       Account testAccount = [SELECT ID FROM Account WHERE AccountNumber='5614550028969260' LIMIT 1];
        List <GP_Properties__c> propLst = new List<GP_Properties__c>{
        new GP_Properties__c(Name = 'GC_CA_Web_DPENV', Long_Value__c='/TST'),
        new GP_Properties__c(Name = 'GC_CA_Web_MakePaymentURL', Long_Value__c='/makepaymentbycard'),
            new GP_Properties__c(Name = 'GC_CA_Web_MakePaymentIBURL', Long_Value__c='/makeinvoicebillingpayment')
        };
            
            
       insert propLst;

        String payorData = '{"accountNumber":"5614550028969260","accountType":"SAVINGS","accountTitle" : "Title", "address":{"city":"SANDUSKY","line1":"1060 W ADDISON ST","line2":"","postalCode":"448700000","stateProvince":"OH"},"bankName":"TD Bank, N.A.","isBusinessAccount":true,"lastModifiedPaymentSource":"FPDMCFADMIN","name":"CALLAHAN AUTO PARTS DIGIT","routingNumber":"031201360"}';
        String invoiceData = '[{"SequenceNum":0,"InvoiceNumber":"12345677","Amount":25.25},{"SequenceNum":1,"InvoiceNumber":"12345677","Amount":10}]';
        String paymentDetails = '{"cardNumber":"5614550028969260","paymentDate":"2021-04-08","totalPaidAmount":10}';
        String stmtResp='{"isSuccess":true,"message":"Payment made successfully. Confirmation number 263-31-21","resp":{"ConfirmationNumber":"263-31-21"},"statusCode":200}';
        
        test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(stmtResp,200));
                       //String accid = 'TSYS_US';
       
        
        Test.startTest();       
        try{
        GC_CA_Web_MakePaymentIB.WebResponse response = GC_CA_MakePayment.makePaymentIB(payorData,invoiceData,paymentDetails, 'TSYS_US');
        
        //GC_CA_Web_MakePaymentIB.MakePaymentIBResp objPayResp=new  GC_CA_Web_MakePaymentIB.MakePaymentIBResp();
        //GC_CA_Web_MakePaymentIB.MakePaymentIBErr objIBErr=new  GC_CA_Web_MakePaymentIB.MakePaymentIBErr();
       // GC_CA_Web_MakePaymentIB.GenericMsgItem objGenericMsg =new GC_CA_Web_MakePaymentIB.GenericMsgItem();
        //GC_CA_Web_MakePaymentIB.InvoicePmtItem objInvoicePmt =new GC_CA_Web_MakePaymentIB.InvoicePmtItem();
        //GC_CA_Web_MakePaymentIB.PayorItem objPayItm =new GC_CA_Web_MakePaymentIB.PayorItem();
        //GC_CA_Web_MakePaymentIB.Address objAdd=new GC_CA_Web_MakePaymentIB.Address();
         System.assertNotEquals(null, response, 'Response should not be null');
        System.assert(response.isSuccess, 'Payment IB should be successful');
       }  
        catch (AuraHandledException e) {
        System.debug(e);
    }
      Test.stopTest();
       
    } 
    
    //to cover web classes
    static testMethod void testMakePaymentWeb() {
        List<Account> accList=[Select Name,AccountNumber,Available_Credit__c,CCAN__c,Legal__c,Credit_Limit__c, ACCOUNT_EXT_ID__c,Cust_Type_of_Business__c,SIC_Code__c FROM Account WHERE Name='Johan World' LIMIT 1];
        List<GP_Properties__c> propLst = new List<GP_Properties__c>();
        GP_Properties__c prop1 = new GP_Properties__c();
        prop1.Name = 'GC_CA_Web_DPENV';
        prop1.Long_Value__c = '/TST';
        
        GP_Properties__c prop2 = new GP_Properties__c();
        prop2.Name = 'GC_CA_Web_MakePaymentURL';
        prop2.Long_Value__c = '/makepaymentbycard';
        
        propLst.add(prop1);
        propLst.add(prop2);
        insert propLst;
        
        String payor = '{"accountNumber":"80000000131","accountType":"SAVINGS","address":{"city":"SANDUSKY","line1":"1060 W ADDISON ST","line2":"","postalCode":"448700000","stateProvince":"OH"},"bankName":"TD Bank, N.A.","isBusinessAccount":true,"lastModifiedPaymentSource":"0052I000002FMCWAA4","name":"CALLAHAN AUTO PARTS DIGIT","routingNumber":"031201360"}';
        String paymentData = '{"cardNumber":"5614550028969260","date":"2021-03-19","currency":"USD","value":"2"}';
        
        String stmtResp='{"detail":"The Resource you requested cannot be found. Please check your inputs","type":"INVALID_REQUEST","title":"Resource not found","status":"404"}';
        test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(stmtResp,200));
                       String accid = 'TSYS_US';

        Test.startTest();
        try{
        GC_CA_Web_MakePayment.WebResponse response = GC_CA_MakePayment.makePayment(paymentData,accid,payor);
        System.assert(response!=null);
        }
        catch (AuraHandledException e) {
        System.debug(e);
    }
  Test.stopTest();
    }
    
    static testMethod void testMakePaymentWebError() {
        List<Account> accList=[Select Name,AccountNumber,Available_Credit__c,CCAN__c,Legal__c,Credit_Limit__c, ACCOUNT_EXT_ID__c,Cust_Type_of_Business__c,SIC_Code__c FROM Account WHERE Name='Johan World' LIMIT 1];
        List<GP_Properties__c> propLst = new List<GP_Properties__c>();
        GP_Properties__c prop1 = new GP_Properties__c();
        prop1.Name = 'GC_CA_Web_DPENV';
        prop1.Long_Value__c = '/TST';
        
        GP_Properties__c prop2 = new GP_Properties__c();
        prop2.Name = 'GC_CA_Web_MakePaymentURL';
        prop2.Long_Value__c = '/makepaymentbycard';
        
        propLst.add(prop1);
        propLst.add(prop2);
        insert propLst;
        
        String payor = '{"accountNumber":"80000000131","accountType":"SAVINGS","address":{"city":"SANDUSKY","line1":"1060 W ADDISON ST","line2":"","postalCode":"448700000","stateProvince":"OH"},"bankName":"TD Bank, N.A.","isBusinessAccount":true,"lastModifiedPaymentSource":"0052I000002FMCWAA4","name":"CALLAHAN AUTO PARTS DIGIT","routingNumber":"031201360"}';
        String paymentData = '{"cardNumber":"5614550028969260","date":"2021-03-19","currency":"USD","value":"2"}';
        
        String stmtResp='{"detail":"The Resource you requested cannot be found. Please check your inputs","type":"INVALID_REQUEST","title":"Resource not found","status":"404"}';
        test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(stmtResp,400));
                       String accid = 'TSYS_US';

        Test.startTest();
        try{
        GC_CA_Web_MakePayment.WebResponse response = GC_CA_MakePayment.makePayment(paymentData,accid,payor);
        System.assert(response!=null);
        }
        catch (AuraHandledException e) {
        System.debug(e);
    }
  Test.stopTest();
    }
    
    static testMethod void testMakePaymentWebTwo() {
        List<Account> accList=[Select Name,AccountNumber,Available_Credit__c,CCAN__c,Legal__c,Credit_Limit__c, ACCOUNT_EXT_ID__c,Cust_Type_of_Business__c,SIC_Code__c FROM Account WHERE Name='Johan World' LIMIT 1];
        List<GP_Properties__c> propLst = new List<GP_Properties__c>();
        GP_Properties__c prop1 = new GP_Properties__c();
        prop1.Name = 'GC_CA_Web_DPENV';
        prop1.Long_Value__c = '/TST';
        
        GP_Properties__c prop2 = new GP_Properties__c();
        prop2.Name = 'GC_CA_Web_MakePaymentURL';
        prop2.Long_Value__c = '/makepaymentbycard';
        
        propLst.add(prop1);
        propLst.add(prop2);
        insert propLst;
        
        String payor = '{"accountNumber":"80000000131","accountType":"SAVINGS","address":{"city":"SANDUSKY","line1":"1060 W ADDISON ST","line2":"","postalCode":"448700000","stateProvince":"OH"},"bankName":"TD Bank, N.A.","isBusinessAccount":true,"lastModifiedPaymentSource":"0052I000002FMCWAA4","name":"CALLAHAN AUTO PARTS DIGIT","routingNumber":"031201360"}';
        String paymentData = '{"cardNumber":"5614550028969260","date":"2021-03-19","currency":"USD","value":"2"}';
        String stmtResp='{"WebResponse":{"error":null,"isSuccess":true,"message":UNIT.TEST UNIT.TEST null,"resp":{"MakePaymentResp":[{"confirmationNumber":"252","identifiers":"2021-02-15"}]},"statusCode":200}}';
        
        GC_CA_Web_MakePayment.MakePaymentResp res = new GC_CA_Web_MakePayment.MakePaymentResp();
        res.confirmationNumber = '252';
        GC_CA_Web_MakePayment.Identifiers ide = new GC_CA_Web_MakePayment.Identifiers();
        ide.accountId='TSYS_US';
        ide.cardLast4 ='2528';
        res.identifiers =  ide;
        test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(JSON.serialize(res),200));
                       String accid = 'TSYS_US';

        Test.startTest();
        try{
        GC_CA_Web_MakePayment.WebResponse response = GC_CA_MakePayment.makePayment(paymentData,accid,payor);
        System.assert(response!=null);
        }
        catch (AuraHandledException e) {
        System.debug(e);
    }
  Test.stopTest();
    }
    static testMethod void testMakePaymentIBWeb() {
        List<Account> accList=[Select Name,AccountNumber,Available_Credit__c,CCAN__c,Legal__c,Credit_Limit__c, ACCOUNT_EXT_ID__c,Cust_Type_of_Business__c,SIC_Code__c FROM Account WHERE Name='Johan World' LIMIT 1];
        List<GP_Properties__c> propLst = new List<GP_Properties__c>();
        GP_Properties__c prop1 = new GP_Properties__c();
        prop1.Name = 'GC_CA_Web_DPENV';
        prop1.Long_Value__c = '/TST';
        
        GP_Properties__c prop2 = new GP_Properties__c();
        prop2.Name = 'GC_CA_Web_MakePaymentIBURL';
        prop2.Long_Value__c = '/makeinvoicebillingpayment';
        
        propLst.add(prop1);
        propLst.add(prop2);
        insert propLst;
        
        String payorData = '{"accountNumber":"80000000131","accountType":"SAVINGS","address":{"city":"SANDUSKY","line1":"1060 W ADDISON ST","line2":"","postalCode":"448700000","stateProvince":"OH"},"bankName":"TD Bank, N.A.","isBusinessAccount":true,"lastModifiedPaymentSource":"FPDMCFADMIN","name":"CALLAHAN AUTO PARTS DIGIT","routingNumber":"031201360"}';
        String invoiceData = '[{"SequenceNum":0,"InvoiceNumber":"12345677","Amount":25.25},{"SequenceNum":1,"InvoiceNumber":"12345677","Amount":10}]';
        String paymentDetails = '{"cardNumber":"6280730002078325","paymentDate":"2021-04-08","totalPaidAmount":10}';
        String stmtResp='{"detail":"Account not found.","title":"Account not found","status":"404", "Errors":"Payment Failed"}';
        test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(stmtResp,200));
                       String accid = 'TSYS_US';

        Test.startTest();
        try{
        GC_CA_Web_MakePaymentIB.WebResponse response = GC_CA_MakePayment.makePaymentIB(payorData,invoiceData,paymentDetails, accid);
        System.assert(response!=null);
        }
        catch (AuraHandledException e) {
        System.debug(e);
    }
        Test.stopTest();
      
    }

        @isTest
        static void testGetCountrySettings(){
            list<TA_Country__c> lstCountry = new list<TA_Country__c>();
            TA_Country__c testCountrySetting = new TA_Country__c(Name = 'Test Country', Country_Code__c = 'US');  
            lstCountry.add(testCountrySetting);
            TA_Country__c testCountrySettingCN = new TA_Country__c(Name = 'Test Country CN', Country_Code__c = 'CN');    
            lstCountry.add(testCountrySettingCN);
            insert lstCountry; 
    
        Test.startTest();
        user usr = [select Id,LocaleSidKey from user where email = 'testuserMP@example1.com'];
        system.runAs(usr){
            TA_Country__c result = GC_CA_MakePayment.getCountrySettings();
            System.assertNotEquals(null,result,'Expecting Null Result');
            System.assertEquals('Test Country',result.Name,'Expecting Country Name to match');
        }
        
        Test.stopTest();
       }    
    
       @isTest
       static void testGetAccountCountrySettings(){
         TA_Country__c country = new TA_Country__c(Name = 'Test Country', Country_Code__c = 'US');    
          insert country; 
         
        Test.startTest();
        
        
        TA_Country__c result = GC_CA_MakePayment.getAccountCountrySettings(country.Name);
        Test.stopTest();
    }
    @isTest
       static void testGetAccountCountrySettingsException(){
         
        Test.startTest();
           try{
               TA_Country__c result = GC_CA_MakePayment.getAccountCountrySettings(' ');
           }catch(Exception e){
               System.debug(e);
           }
        
        Test.stopTest();
    }
    
    @isTest
    static void testGetCatCardWireInstructions(){
        User testUser = new User(
        Username = 'testuser1@exampleMP1.com',
        Email = 'testuser@exampleMP1.com',
        Alias = 'tuser',
        ProfileId = [SELECT Id FROM Profile WHERE Name = 'Standard User' LIMIT 1].Id,
        LastName ='User',
        TimeZoneSidKey = 'America/New_York',
        LanguageLocaleKey = 'en_US',
        EmailEncodingKey = 'UTF-8',
        LocaleSidKey = 'en_US'
        );
        insert testUser;
        
        Account acc = new Account(
            Name = 'Test Account',
            AccountNumber = '86753091175309'
            );
            insert acc;
         List<Account> accList=[Select Name,AccountNumber,Available_Credit__c,CCAN__c,Legal__c,Credit_Limit__c, ACCOUNT_EXT_ID__c,Cust_Type_of_Business__c,SIC_Code__c FROM Account WHERE AccountNumber='5614550028969260' LIMIT 1];
        
             
        List<GC_WireInstruction_Mapping__mdt> wireInstruction = new List<GC_WireInstruction_Mapping__mdt>{
            new GC_WireInstruction_Mapping__mdt(
            Account_Source_DB__C ='US',
            Language__c = 'en_US',
            Payment_Instructions__c = 'Wire Transfer Instructions',
            isCatCard__c = true
        ),
            new GC_WireInstruction_Mapping__mdt(
            Account_Source_DB__C ='US',
            Language__c = 'en_US',
            Payment_Instructions__c = 'Instrucciones de transferencia bancaria',
            isCatCard__c = true
            )
   };
          
        System.debug('wireInstruction' + wireInstruction);
         Test.startTest();
        //  Using try-catch to test valid case
        try{
        System.runAs(testUser){
        String result = GC_CA_MakePayment.getCatCardWireInstructions('US', accList[0].Id);
        System.assertEquals('Wire Transfer Instructions',result,'The wire instructions should match the expected value.');
            }
        }catch (AuraHandledException e) {
        System.debug(e);
    } catch (Exception e) {
        System.assert(false, 'An unexpected exception was thrown: ' + e.getMessage());
    }
     Test.stopTest();
  }              
          
    @isTest
    static void testGetInvoicePaymentDataInvalidData(){
        String invalidPaymentData = '{"cardNumber" : "invalidCardNumber","date":"not-a-date","Currency":"USD","value":"invalid"}';
        
        Test.startTest();
            try{
                GC_CA_Web_GetInvoicesIB.WebResponse response = GC_CA_MakePayment.getInvoicePaymentData(invalidPaymentData);
                System.assert(false,'Exception should have been thrown for invalid data');
            }
            catch(AuraHandledException e){
               System.debug(e);
            }
            Test.stopTest();
        }
    }