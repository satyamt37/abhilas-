@isTest
private class GP_MenuController_UT {

    static testMethod void testMenuCustomer() {
        GP_TestData.addPortalManagerOverageIDForTests();
        GP_TestData.createCountrySettingsForChina();
        GP_TestData.addLVLSettingsForTests();
        GP_TestData.addPageGroupsForTests();
        Contract_c__c cont = GP_TestData.createTestPortalContract_Brazil();
        User testCustomer = GP_TestData.createTestPortalUser();
        Test.startTest();
        Account acct = GP_TestData.createTestAccount('Customer_Account_Type');
        cont.Account__c  = acct.Id;
        update cont;
        insert new AccountShare (accountId = acct.Id, UserOrGroupId = testCustomer.Id, AccountAccessLevel  = 'Read',OpportunityAccessLevel ='Read');
        insert new Contract_c__Share(ParentId = cont.Id, UserOrGroupId = testCustomer.Id, AccessLevel = 'Read');
        System.Runas(testCustomer){
            ApexPages.currentPage().getHeaders().put('USER-AGENT','Android');
            GP_Search cpSearch = new GP_Search();
            cpSearch.updateUserData();
            
            GP_TestData.setDualCustomer();
            
            PageReference pageRef = Page.GP_Home;        
            Test.setCurrentPage(pageRef);
            ApexPages.currentPage().getHeaders().put('USER-AGENT','Android');
            GP_MenuController mc = new GP_MenuController();
           
            mc.language = 'Portuguese';
            mc.isDealerUser = false;
            mc.isLeaseLoanUser();
            mc.isCommercialAccountUser();
            mc.isInternalPortalUser = true;

            
            
            List<GP_MenuController.menuField> main_menu_items = mc.main_menu_items;
            system.debug('menus: ' + main_menu_items);
            system.assertEquals(3, main_menu_items.size(), 'Customer Home');            
            
            pageRef = Page.GP_ContractSummary;
            pageRef.getParameters().put('contractId', cont.Id);                
            Test.setCurrentPage(pageRef);
            mc.contract = cont;
            main_menu_items = mc.main_menu_items;
            system.assertEquals(true, mc.showhome);
            system.assertEquals(3, main_menu_items.size(), 'Customer contract');
            System.debug('cont.Id:'+cont.Id);
            String str1 = mc.badStatus;
            String str2 = mc.cardNumber;
            System.assertnotequals(null,mc.getContractsMenu());
            System.assertNotEquals(null, mc.getLiveChatDeployment());
            System.assertNotEquals(false, mc.showpreference);
            System.assertNotEquals(null, mc.otherSubClass);
            System.assertNotEquals(null, mc.isSandbox);
            Test.stopTest();  
        }
    }
    
    static testMethod void testMenuInternal() {
        GP_TestData.addPortalManagerOverageIDForTests();
        GP_TestData.createCountrySettingsForChina();
        GP_TestData.addLVLSettingsForTests();
        GP_TestData.addPageGroupsForTests();
        User testCustomer = GP_TestData.createTestStandardUser('testuser1');
        Account testAcct = GP_TestData.createTestAccount('Commercial_Account_Type');
        Contract_c__c cont = GP_TestData.createTestPortalContract_Brazil();
        System.Runas(testCustomer){
        Test.startTest();
           ApexPages.currentPage().getHeaders().put('USER-AGENT','Android');
        GP_Search cpSearch = new GP_Search();
        
        PageReference pageRef = Page.GP_Search;        
        Test.setCurrentPage(pageRef);
        ApexPages.currentPage().getHeaders().put('USER-AGENT','Android');
        GP_MenuController mc = new GP_MenuController();
        List<GP_MenuController.menuField> main_menu_items = mc.main_menu_items;
        system.assertEquals(3, main_menu_items.size(), 'Internal Home');
        
        //Test contract drill-down
        pageRef = Page.GP_ContractSummary;
        pageRef.getParameters().put('contractId', cont.Id);                
        Test.setCurrentPage(pageRef);
        mc.contract = cont;
        main_menu_items = mc.main_menu_items;
        system.assertEquals(4, main_menu_items.size());
        System.debug('mc.showpreference:'+mc.showpreference);
        System.assertNotEquals(null, mc.getLiveChatDeployment());
        
        
        Test.stopTest();  
        }
    }
    
}