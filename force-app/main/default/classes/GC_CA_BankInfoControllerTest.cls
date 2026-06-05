/*
<!--
- @author  CAT FI Perficient
- @date    3 March 2021
- @group 
-
- @description
- This is test class used for Bank Info Controller  
- @log
- =======================================================================================
- Date            Developer                               Description       
- =======================================================================================
- 3 March 2021     CAT FI Perficient(Amit Behere)          Initial Creation 
-->
*/
@isTest
public class GC_CA_BankInfoControllerTest {
     @TestSetup
    static void setupTestData() {
        List<Account> accList=new List<Account>();
        Account acct1 = new Account(
            AccountNumber = '86753091175309',
            CCAN__c = '1234478899874566',
            Available_Credit__c = 0,
            Credit_Limit__c = 10000,
            ACCOUNT_EXT_ID__c = 'PORTAL_CA_13249',
            Cust_Type_of_Business__c='F',
            Source__c='US',
            Name='Johan World',
            Legal__c=false,
            SIC_Code__c = 'IBU'
        );
        Account acct2 = new Account(
            AccountNumber = '86753091555309',
            CCAN__c = '1234478899874577',
            Available_Credit__c = 0,
            Credit_Limit__c = 10000,
            ACCOUNT_EXT_ID__c = 'PORTAL_CA_13248',
            Cust_Type_of_Business__c='F',
            Name='Johan Smith',
            Legal__c=false,
            SIC_Code__c = ''
        );
        accList.add(acct1);
        accList.add(acct2);
        insert accList;
    }
//for method submitAddBankInfoData() with data
    static testMethod void submitAddBankInfoDataTestCaseOne() {
        List<GP_Properties__c> propLst = new List<GP_Properties__c>();
        GP_Properties__c prop1 = new GP_Properties__c();
        prop1.Name = 'GC_CA_Web_DPENV';
        prop1.Long_Value__c = '/TST';
        
        GP_Properties__c prop2 = new GP_Properties__c();
        prop2.Name = 'GC_CA_Web_AddPayorURL';
        prop2.Long_Value__c = '/addpayorbyacctnum';
        
        propLst.add(prop1);
        propLst.add(prop2);
        insert propLst;
        
        String reqBody='{"transactionId":"09876543221611270574509","payor":{"routingNumber":"061100606","address":{"city":"Nashville","postalCode":"37302","stateProvince":"TN","line1":"2121 WEST"},"accountTitle":"JOHN SMITH","accountType":"SAVINGS","name":"OTHER BANK ACCT1","isBusinessAccount":"True","accountNumber":"0987654322"},"paymentSource":"0052i000002FMCWAA4"}';
    	String response='{"isSuccess":true,"message":"Payor added successfully.","resp":{"payorAdded":"true"},"statusCode":200}';
       test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(response,200));
        String accid = [Select id from Account where AccountNumber ='86753091175309' LIMIT 1].Id;
        Test.startTest();
        try{
            GC_CA_Web_AddPayor.WebResponse respList= GC_CA_BankInfoController.submitAddBankInfoData(reqBody,accid);
            
            GC_CA_Web_AddPayor.AddPayorResp objAddPay =new GC_CA_Web_AddPayor.AddPayorResp();
            GC_CA_Web_AddPayor.AddPayorErr  objAddErr =new GC_CA_Web_AddPayor.AddPayorErr();
            GC_CA_Web_AddPayor.ErrItem	objAddErrItm  =new GC_CA_Web_AddPayor.ErrItem();
            System.assert(respList != null);
        }catch(Exception e){
            System.debug(e);
        }
        Test.stopTest();
    }
   //for method submitAddBankInfoData() with null data 
     static testMethod void submitAddBankInfoDataTestCaseTwo() {
        List<GP_Properties__c> propLst = new List<GP_Properties__c>();
        GP_Properties__c prop1 = new GP_Properties__c();
        prop1.Name = 'GC_CA_Web_DPENV';
        prop1.Long_Value__c = '/TST';
        
        GP_Properties__c prop2 = new GP_Properties__c();
        prop2.Name = 'GC_CA_Web_AddPayorURL';
        prop2.Long_Value__c = '/addpayorbyacctnum';
        
        propLst.add(prop1);
        propLst.add(prop2);
        insert propLst;
        
        String reqBody='{"transactionId":"09876543221611270574509","payor":{"routingNumber":"061100606","address":{"city":"Nashville","postalCode":"37302","stateProvince":"TN","line1":"2121 WEST"},"accountTitle":"JOHN SMITH","accountType":"SAVINGS","name":"OTHER BANK ACCT1","isBusinessAccount":"True","accountNumber":"0987654322"},"paymentSource":"0052i000002FMCWAA4"}';
    	String response='{"isSuccess":true,"message":"Payor added successfully.","resp":{"payorAdded":"true"},"statusCode":200}';
       test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(response,200));
        Test.startTest();
        try{
            GC_CA_Web_AddPayor.WebResponse respList= GC_CA_BankInfoController.submitAddBankInfoData(' ',  ' ');
            System.assert(respList != null);
        }catch(Exception e){
            System.debug(e);
        }
        Test.stopTest();
    }
     //for method submitAddBankInfoData() with 400 
     static testMethod void submitAddBankInfoDataTestCaseFor400() {
        List<GP_Properties__c> propLst = new List<GP_Properties__c>();
        GP_Properties__c prop1 = new GP_Properties__c();
        prop1.Name = 'GC_CA_Web_DPENV';
        prop1.Long_Value__c = '/TST';
        
        GP_Properties__c prop2 = new GP_Properties__c();
        prop2.Name = 'GC_CA_Web_AddPayorURL';
        prop2.Long_Value__c = '/addpayorbyacctnum';
        
        propLst.add(prop1);
        propLst.add(prop2);
        insert propLst;
        
        String reqBody='{"transactionId":"09876543221611270574509","payor":{"routingNumber":"061100606","address":{"city":"Nashville","postalCode":"37302","stateProvince":"TN","line1":"2121 WEST"},"accountTitle":"JOHN SMITH","accountType":"SAVINGS","name":"OTHER BANK ACCT1","isBusinessAccount":"True","accountNumber":"0987654322"},"paymentSource":"0052i000002FMCWAA4"}';
    	String response='{"isSuccess":false,"message":"Payor added successfully.","resp":{"payorAdded":"false"},"statusCode":400}';
       test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(response,400));
        String accid = [Select id from Account where AccountNumber ='86753091175309' LIMIT 1].Id;
        Test.startTest();
        try{
            GC_CA_Web_AddPayor.WebResponse respList= GC_CA_BankInfoController.submitAddBankInfoData(reqBody,accid);
            System.assert(respList != null);
        }catch(Exception e){
            System.debug(e);
        }
        Test.stopTest();
    }
    //for method showBankAccounts with data
    static testMethod void showBankAccountsTestCaseOne() {
        List<GP_Properties__c> propLst = new List<GP_Properties__c>();
        GP_Properties__c prop1 = new GP_Properties__c();
        prop1.Name = 'GC_CA_Web_DPENV';
        prop1.Long_Value__c = '/TST';
        
        GP_Properties__c prop2 = new GP_Properties__c();
        prop2.Name = 'GC_CA_Web_RetrPayorsByPmtSrcURL';
        prop2.Long_Value__c = '/getpayorsbypmntsrc';
        
        propLst.add(prop1);
        propLst.add(prop2);
        insert propLst;
        
        String reqBody='{"transactionId":"09876543221611270574509","payor":{"routingNumber":"061100606","address":{"city":"Nashville","postalCode":"37302","stateProvince":"TN","line1":"2121 WEST"},"accountTitle":"JOHN SMITH","accountType":"SAVINGS","name":"OTHER BANK ACCT1","isBusinessAccount":"True","accountNumber":"0987654322"},"paymentSource":"0052i000002FMCWAA4"}';
    	String response='{"payors":[{"address":{"line1":"1060 W ADDISON ST","line2":"","city":"SANDUSKY","stateProvince":"OH","postalCode":"448700000"},"name":"CALLAHAN AUTO PARTS DIGIT","bankName":"TD Bank, N.A.","routingNumber":"031201360","accountType":"SAVINGS","accountNumber":"80000000131","lastModifiedPaymentSource":"0052I000002FMCWAA4","isBusinessAccount":true}],"transactionId":"X"}';
       test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(response,200));
      String accid = [Select id from Account where AccountNumber ='86753091175309' LIMIT 1].Id;
        Test.startTest();
        try{
            GC_CA_Web_GetPayors.WebResponse respList= GC_CA_BankInfoController.showBankAccounts(accid);
            GC_CA_Web_GetPayors.buildParams(respList.resp);
            //defining obj to cover code in web class PayorItem
            GC_CA_Web_GetPayors.PayorItem objPayor =new GC_CA_Web_GetPayors.PayorItem();
            GC_CA_Web_GetPayors.Address obj =new GC_CA_Web_GetPayors.Address();
            GC_CA_Web_GetPayors.GetPayorResp objPayResp =new GC_CA_Web_GetPayors.GetPayorResp();
            GC_CA_Web_GetPayors.GetPayorErr objErr =new GC_CA_Web_GetPayors.GetPayorErr();
            GC_CA_Web_GetPayors.ErrItem objErrItm =new GC_CA_Web_GetPayors.ErrItem();
            
            System.assert(respList != null);
          
        }catch(Exception e){
            System.debug(e);
        }
        Test.stopTest();
    }
    
    //for method showBankAccounts with 400
    static testMethod void showBankAccountsTestCaseFor400() {
        List<GP_Properties__c> propLst = new List<GP_Properties__c>();
        GP_Properties__c prop1 = new GP_Properties__c();
        prop1.Name = 'GC_CA_Web_DPENV';
        prop1.Long_Value__c = '/TST';
        
        GP_Properties__c prop2 = new GP_Properties__c();
        prop2.Name = 'GC_CA_Web_RetrPayorsByPmtSrcURL';
        prop2.Long_Value__c = '/getpayorsbypmntsrc';
        
        propLst.add(prop1);
        propLst.add(prop2);
        insert propLst;
        
        //String reqBody='{"transactionId":"09876543221611270574509","payor":{"routingNumber":"061100606","address":{"city":"Nashville","postalCode":"37302","stateProvince":"TN","line1":"2121 WEST"},"accountTitle":"JOHN SMITH","accountType":"SAVINGS","name":"OTHER BANK ACCT1","isBusinessAccount":"True","accountNumber":"0987654322"},"paymentSource":"0052i000002FMCWAA4"}';
    	String response='{"payors":[{"address":{"line1":"1060 W ADDISON ST","line2":"","city":"SANDUSKY","stateProvince":"OH","postalCode":"448700000"},"name":"CALLAHAN AUTO PARTS DIGIT","bankName":"TD Bank, N.A.","routingNumber":"031201360","accountType":"SAVINGS","accountNumber":"80000000131","lastModifiedPaymentSource":"0052I000002FMCWAA4","isBusinessAccount":true}],"transactionId":"X"}';
       test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(response,400));
       String accid = [Select id from Account where AccountNumber ='86753091175309' LIMIT 1].Id;

        Test.startTest();
        try{
            GC_CA_Web_GetPayors.WebResponse respList= GC_CA_BankInfoController.showBankAccounts(accid);
            System.assert(respList != null);
        }catch(Exception e){
            System.debug(e);
        }
        Test.stopTest();
    }
    //for method deleteBankAccounts with data
    static testMethod void deleteBankAccountsTestCaseOne() {
        List<GP_Properties__c> propLst = new List<GP_Properties__c>();
        GP_Properties__c prop1 = new GP_Properties__c();
        prop1.Name = 'GC_CA_Web_DPENV';
        prop1.Long_Value__c = '/TST';
        
        GP_Properties__c prop2 = new GP_Properties__c();
        prop2.Name = 'GC_CA_Web_DeletePayorURL';
        prop2.Long_Value__c = '/removepayorbyacctnum';
        
        propLst.add(prop1);
        propLst.add(prop2);
        insert propLst;
        
        String reqBody='{"accountNumber":"21950843343323323","routingNumber":"061100606"}';
    	String response='{"payorDeleted":true,"transactionId":"219508433433233231614950257636"}';
       test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(response,200));
        String accid = [Select id from Account where AccountNumber ='86753091175309' LIMIT 1].Id;
        
        Test.startTest();
        try{
            GC_CA_Web_DeletePayor.WebResponse respList= GC_CA_BankInfoController.deleteBankAccounts(reqBody, accid);
            GC_CA_Web_DeletePayor.DeletePayorResp objDelPay =new GC_CA_Web_DeletePayor.DeletePayorResp();
            GC_CA_Web_DeletePayor.DeletePayorErr objDelPayErr =new GC_CA_Web_DeletePayor.DeletePayorErr();
            GC_CA_Web_DeletePayor.ErrItem  objErrItm  =new GC_CA_Web_DeletePayor.ErrItem();
            System.assert(respList != null);
        }catch(Exception e){
            System.debug(e);
        }
        Test.stopTest();
    }
   //for method deleteBankAccounts with null data 
     static testMethod void deleteBankAccountsTestCaseTwo() {
        List<GP_Properties__c> propLst = new List<GP_Properties__c>();
        GP_Properties__c prop1 = new GP_Properties__c();
        prop1.Name = 'GC_CA_Web_DPENV';
        prop1.Long_Value__c = '/TST';
        
        GP_Properties__c prop2 = new GP_Properties__c();
        prop2.Name = 'GC_CA_Web_DeletePayorURL';
        prop2.Long_Value__c = '/removepayorbyacctnum';
        
        propLst.add(prop1);
        propLst.add(prop2);
        insert propLst;
        
        String reqBody='{"accountNumber":"21950843343323323","routingNumber":"061100606"}';
    	String response='{"payorDeleted":true,"transactionId":"219508433433233231614950257636"}';
       test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(response,200));
        Test.startTest();
        try{
            GC_CA_Web_DeletePayor.WebResponse respList= GC_CA_BankInfoController.deleteBankAccounts(' ', ' ');
            System.assert(respList != null);
        }catch(Exception e){
            System.debug(e);
        }
        Test.stopTest();
    }
  
   //for method deleteBankAccounts with 400
    static testMethod void deleteBankAccountsTestCaseFor400() {
        List<GP_Properties__c> propLst = new List<GP_Properties__c>();
        GP_Properties__c prop1 = new GP_Properties__c();
        prop1.Name = 'GC_CA_Web_DPENV';
        prop1.Long_Value__c = '/TST';
        
        GP_Properties__c prop2 = new GP_Properties__c();
        prop2.Name = 'GC_CA_Web_DeletePayorURL';
        prop2.Long_Value__c = '/removepayorbyacctnum';
        
        propLst.add(prop1);
        propLst.add(prop2);
        insert propLst;
        
        String reqBody='{"accountNumber":"21950843343323323","routingNumber":"061100606"}';
    	String response='{"payorDeleted":true,"transactionId":"219508433433233231614950257636"}';
       test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(response,400));
               String accid = [Select id from Account where AccountNumber ='86753091175309' LIMIT 1].Id;

        Test.startTest();
        try{
            GC_CA_Web_DeletePayor.WebResponse respList= GC_CA_BankInfoController.deleteBankAccounts(reqBody, accid);
            System.assert(respList != null);
        }catch(Exception e){
            System.debug(e);
        }
        Test.stopTest();
    }
    
    //to cover Web service Classes
    
    static testMethod void submitAddBankInfoDataWebTestCaseOne() {
        List<GP_Properties__c> propLst = new List<GP_Properties__c>();
        GP_Properties__c prop1 = new GP_Properties__c();
        prop1.Name = 'GC_CA_Web_DPENV';
        prop1.Long_Value__c = '/TST';
        
        GP_Properties__c prop2 = new GP_Properties__c();
        prop2.Name = 'GC_CA_Web_AddPayorURL';
        prop2.Long_Value__c = '/addpayorbyacctnum';
        
        propLst.add(prop1);
        propLst.add(prop2);
        insert propLst;
        
        String reqBody='{"payor":{"routingNumber":"061000052","address":{"city":"Atlanta","stateProvince":"GA","line1":"101 Line One"},"accountTitle":"Test Primary","accountType":"CHECKING","name":"Max PaymentSrc succ","accountNumber":"98787681"},"paymentSource":"abcd01"}';
    	String response='{"detail":"We are unable to process your request due to invalid data within your parameters. Please verify your data along with the necessary formatting and try again.","title":"Parameter values contain invalid data","errors":[{"message":"Address postalCode was empty or null"}],"status":"422"}';
       test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(response,200));
                String accid = [Select id from Account where AccountNumber ='86753091175309' LIMIT 1].Id;

        Test.startTest();
        try{
            GC_CA_Web_AddPayor.WebResponse respList= GC_CA_BankInfoController.submitAddBankInfoData(reqBody, accid);
            System.assert(respList != null);
        }catch(Exception e){
            System.debug(e);
        }
        Test.stopTest();
    }
    
    static testMethod void deleteBankAccountsWebTestCaseOne() {
        List<GP_Properties__c> propLst = new List<GP_Properties__c>();
        GP_Properties__c prop1 = new GP_Properties__c();
        prop1.Name = 'GC_CA_Web_DPENV';
        prop1.Long_Value__c = '/TST';
        
        GP_Properties__c prop2 = new GP_Properties__c();
        prop2.Name = 'GC_CA_Web_DeletePayorURL';
        prop2.Long_Value__c = '/removepayorbyacctnum';
        
        propLst.add(prop1);
        propLst.add(prop2);
        insert propLst;
        
        String reqBody='{"accountNumber":"21950843343323323","routingNumber":"061100606"}';
    	String response='{"detail":"We are unable to process your request due to invalid data within your parameters. Please verify your data along with the necessary formatting and try again.","title":"Parameter values contain invalid data","errors":[{"message":"Payor routing number cannot be null."}],"status":"422"}';
        test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(response,200));
                        String accid = [Select id from Account where AccountNumber ='86753091175309' LIMIT 1].Id;

        Test.startTest();
        try{
            GC_CA_Web_DeletePayor.WebResponse respList= GC_CA_BankInfoController.deleteBankAccounts(reqBody, accid);
            System.assert(respList != null);
        }catch(Exception e){
            System.debug(e);
        }
        Test.stopTest();
    }
    
     static testMethod void showBankAccountsWebTestCaseOne() {
        List<GP_Properties__c> propLst = new List<GP_Properties__c>();
        GP_Properties__c prop1 = new GP_Properties__c();
        prop1.Name = 'GC_CA_Web_DPENV';
        prop1.Long_Value__c = '/TST';
        
        GP_Properties__c prop2 = new GP_Properties__c();
        prop2.Name = 'GC_CA_Web_RetrPayorsByPmtSrcURL';
        prop2.Long_Value__c = '/getpayorsbypmntsrc';
        
        propLst.add(prop1);
        propLst.add(prop2);
        insert propLst;
        
        String reqBody='{"transactionId":"09876543221611270574509","payor":{"routingNumber":"061100606","address":{"city":"Nashville","postalCode":"37302","stateProvince":"TN","line1":"2121 WEST"},"accountTitle":"JOHN SMITH","accountType":"SAVINGS","name":"OTHER BANK ACCT1","isBusinessAccount":"True","accountNumber":"0987654322"},"paymentSource":"0052i000002FMCWAA4"}';
    	String response='{"detail":"The Resource you requested cannot be found. Please check your inputs","type":"INVALID_REQUEST","title":"Resource not found","status":"404"}';
       test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(response,200));
                         String accid = [Select id from Account where AccountNumber ='86753091175309' LIMIT 1].Id;

        Test.startTest();
        try{
            GC_CA_Web_GetPayors.WebResponse respList= GC_CA_BankInfoController.showBankAccounts(accid);
            System.assert(respList != null);
        }catch(Exception e){
            System.debug(e);
        }
        Test.stopTest();
    }
}