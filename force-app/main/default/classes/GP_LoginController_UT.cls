@isTest
private class GP_LoginController_UT {
    
    
    static testMethod void testMethod1(){
        User user = GP_Testdata.createTestPortalUser('zh_CN');        
        GP_TestData.createCountrySettingsForChina();
        GP_TestData.addGPCountrySettingsForTests();
        GP_TestData.addPortalManagerOverageIDForTests(); 
        GP_TestData.addWPSUrlForTests();
        GP_TestData.addLVLSettingsForTests();
        GP_TestData.addPageGroupsForTests();   
        
        
        Account acct = new Account();
        List<Account> acctList = new List<Account>();
        
        acct = new Account();
        acct.Name = 'TestAcctCustomer1';
        acctList.add(acct);
        Database.insert(acctList, false);
        // end Customer Accounts
        
        // Set up Dealer Accounts
        acctList = new List<Account>();
        
        acct = new Account();
        acct.Name = 'TestAcctDealer1';
        acct.RecordTypeId = UtilityCRMService.getRecordTypeBySobjAndDevName('Account', 'Dealer_Account_Type').Id;
        acct.Dealer_Code_del__c = '00XX110000';
        acct.Repossession__c = false;
        acct.Legal__c = false;
        acctList.add(acct);
        Database.insert(acctList, false);
        // end Dealer Accounts
        
        // Set up Contracts
        Contract_c__c contr;
        List<Contract_c__c> contrList = new List<Contract_c__c>();
        
        contr = new Contract_c__c();
        Account cAcct = [SELECT id FROM Account WHERE name ='TestAcctCustomer1' LIMIT 1];
        Account dAcct = [SELECT id FROM Account WHERE name ='TestAcctDealer1' LIMIT 1];
        contr.Account__c = cAcct.Id;
        contr.Dealer_Name__c = dAcct.Id;
        contr.Reportable_Collection_Status__c = 'Current';
        contr.Branch__c = '11 Nashville';
        contr.Commencement_Date__c = Date.newInstance(2010, 1, 1);
        contr.Active_Assets__c = 1;
        contr.Source__c = 'CA_CFSLU_OU';
        contr.Branch_Code__c = 'XXXX';
        contr.Product_Name__c = 'CFAL.OL.FXD';
        contrList.add(contr);
        Database.insert(contrList, false);
        
        
        Test.startTest();
        System.RunAs(user){
        PageReference pageRef = Page.GP_Login;
        Cookie localeCookie = new Cookie('localeCookie', 'zh_CN', null, 1999990000, false);
        pageRef.setCookies(new Cookie[]{localeCookie}); 
       // Test.setCurrentPage(pageRef);   
         
        pageRef.getParameters().put('unauthorized', 'true');
        pageRef.getParameters().put('localeCookie', 'zh_CN');
        Test.setCurrentPage(pageRef);
        GP_LoginController controller = new GP_LoginController();
        String plocal = controller.pageLocale;
        //Cookie localeCookie = new Cookie('localeCookie', 'en_test_test', null, 1999990000, false);
        //ApexPages.currentPage().setCookies(new Cookie[]{localeCookie});
        system.assertEquals('true', controller.unauthorized); 
        PageReference p1 = controller.loginCustomerNew();
        system.assertNotEquals(null, p1);
        
        }
        
        
        User user1 = GP_Testdata.createTestStandardUser('testCAT99');
        System.RunAs(user1){
        PageReference pageRef = Page.GP_Login;
        Cookie localeCookie = new Cookie('localeCookie', 'zh_CN', null, 1999990000, false);
        pageRef.setCookies(new Cookie[]{localeCookie});
        pageRef.getParameters().put('unauthorized', 'true');
        pageRef.getParameters().put('localeCookie', 'zh_CN');
        Test.setCurrentPage(pageRef);
        GP_LoginController controller = new GP_LoginController();
        controller.loggedInRedirect();
        controller.custSelect();
        controller.dealSelect();
        }
        
        User u = GP_TestData.createTestPortalUser();
        System.RunAs(u){
         TA_Country__c countr = new TA_Country__c();
        countr= new TA_Country__c();
        countr.Name='United States';
        countr.Country_Code__c='US';
        countr.CurrencyIsoCode = 'USD';
        countr.GP_Date_Format__c ='mm/dd/yyyy';
        countr.GP_Available_Language_Codes__c = 'en_US';
        countr.GP_is_Portal_Allowed_to_View__c =true;
        insert countr;
        
        PageReference pageRef = Page.GP_Login;
        Cookie localeCookie = new Cookie('localeCookie', 'zh_CN', null, 1999990000, false);
        pageRef.setCookies(new Cookie[]{localeCookie});
        pageRef.getParameters().put('unauthorized', 'true');
        pageRef.getParameters().put('localeCookie', 'zh_CN');
        Test.setCurrentPage(pageRef);
        GP_LoginController controller = new GP_LoginController();
        controller.custSelect();
        controller.dealSelect();
        try{
        controller.loggedInRedirect();
        }catch(Exception e){}
        }
       
        Test.stopTest();
    }
    
    
    
   
}