@isTest
private class GP_ContractsControllerTest {

    static testMethod void testConstructor() {
        
        GP_TestData.addPortalManagerOverageIDForTests();
        GP_TestData.createCountrySettingsForChina();
        User testuser = GP_TestData.createTestPortalUser();
        User tesrDealerUser = GP_TestData.createTestDealerUser();
        system.runAs(testuser){
            GP_ContractsController ctrl = new GP_ContractsController();
        }
        system.runAs(tesrDealerUser){
            GP_ContractsController dealerctrl = new GP_ContractsController();
        }
    }
    static testMethod void testDealerConstructor() {
        GP_TestData.addPortalManagerOverageIDForTests();
        GP_TestData.createCountrySettingsForChina();
        User tesrDealerUser = GP_TestData.createTestDealerUser();
        
        system.runAs(tesrDealerUser){
            system.debug('User Profile Id = ' + userinfo.getProfileId());
            system.debug('Dealer Profile = ' + GP_Properties__c.getInstance('Portal Partner ID').value__c);
            system.debug('isDealerPortalUser result = ' + GP_Utility.isDealerPortalUser());
            GP_ContractsController dealerctrl = new GP_ContractsController();
        }
    }

    static testMethod void testConstructorLoadsContracts() {
        GP_TestData.addPortalManagerOverageIDForTests();
        GP_TestData.addLVLSettingsForTests();
        GP_TestData.addAllowedBranchCodesForTests();
        GP_TestData.addPageGroupsForTests();
        GP_TestData.addGPCountrySettingsForTests();
        GP_TestData.createCountrySettingsForChina();
        GP_TestData.addAllowedBranchCodesForTests();
        User testUser = GP_TestData.createTestPortalUser();
        Account acct = GP_TestData.createTestAccount('Customer_Account_Type');
        
        list<Contract_c__c> conts = new list<Contract_c__c>();
        list<Contract_c__Share> contShareList = new list<Contract_c__Share>();
        for (integer i = 0; i <=10; i++){
            //create 10 test Contracts
            Contract_c__c contract = new Contract_c__c();           
            contract.Account__c = acct.Id;
            contract.name = '12345';
            contract.Active_Assets__c = 1;
            contract.Contract_Status__c = '1';
            conts.add(contract);
        }
        insert conts;
        for (Contract_c__c c: conts){
            Contract_c__Share contShare = new Contract_c__Share(ParentId = c.Id, UserOrGroupId = testUser.Id, AccessLevel = 'Read');
            contShareList.add(contShare);
        }
        insert contShareList;
        system.debug('after contract insert');
        //create searched-for Contract
        Contract_c__c contract = new Contract_c__c();
        contract.name = '12345';
        contract.Account__c = acct.Id;
        contract.Active_Assets__c = 1;
        contract.Contract_Status__c = '1';
        insert contract;
        insert new Contract_c__Share(ParentId = contract.Id, UserOrGroupId = testUser.Id, AccessLevel = 'Read');
        
        PageReference pageRef = Page.GP_Contracts;
        Cookie contCookie = new cookie('searchContract', contract.Id, null, -1, false);
        pageRef.setCookies(new Cookie[]{contCookie});
        Test.setCurrentPage(pageRef);
        system.runas(testUser){
            //createController
            ApexPages.currentPage().getHeaders().put('USER-AGENT','Android');
            GP_ContractsController controller = new GP_ContractsController();
            
            //verifyContract
            system.assertEquals(10, controller.contracts.size());
            
            //Test page change to 20
            controller.page_size_select = '20';
            controller.runQuery();
            system.assertEquals(12, controller.contracts.size());
            
            //Check active and inactive (will pull all 12)
            system.assertEquals(12, controller.getActiveAndInactiveContracts().size());
                
            //Test change address checkbox logic
            system.assertEquals(false, controller.showCheckboxes);
            pageRef = Page.GP_ChangeAddress;
            Test.setCurrentPage(pageRef);
            //system.assertEquals(true, controller.showCheckboxes);
            
            //Test fromPreferences page
            controller.contracts = null;
            pageRef = Page.GP_Contracts;
            pageRef.getParameters().put('contract', contract.Id);
            Test.setCurrentPage(pageRef);
            system.debug('testing: ' + ApexPages.currentPage().getUrl());
            //system.assertEquals(0, controller.contracts.size());
            
            //Test sort call
            pageRef.getParameters().put('srtColumn', 'Commencement_Date__c');
            pageRef.getParameters().put('srtDir', 'asc');
            Test.setCurrentPage(pageRef);
            controller.doSortAndReload();
        }
    }
    
    static testMethod void testSearch(){
        GP_TestData.addPortalManagerOverageIDForTests();
        GP_TestData.addLVLSettingsForTests();
        GP_TestData.addAllowedBranchCodesForTests();
        GP_TestData.addPageGroupsForTests();
        GP_TestData.addGPCountrySettingsForTests();
        GP_TestData.createCountrySettingsForChina();
        User testUser = GP_TestData.createTestPortalUser();
        
        Account acct = GP_TestData.createTestAccount('Customer_Account_Type');
        Contract_c__c contract = new Contract_c__c();
        contract.name = '12345';
        contract.Account__c = acct.Id;
        contract.Active_Assets__c = 1;
        insert contract;
        insert new Contract_c__Share(ParentId = contract.Id, UserOrGroupId = testUser.Id, AccessLevel = 'Read');
        
        //Create dummy contracts/accounts. These should not appear in the search
        Account acct2 = GP_TestData.createTestAccount('Customer_Account_Type');
        Contract_c__c cont2 = GP_TestData.createTestPortalContract();
        cont2.Account__c = acct2.Id;
        update cont2;
        insert new Contract_c__Share(ParentId = cont2.Id, UserOrGroupId = testUser.Id, AccessLevel = 'Read');
        
        Account acct3 = GP_TestData.createTestAccount('Customer_Account_Type');
        Contract_c__c cont3 = GP_TestData.createTestPortalContract();
        cont3.Account__c = acct3.Id;
        update cont3;
        insert new Contract_c__Share(ParentId = cont3.Id, UserOrGroupId = testUser.Id, AccessLevel = 'Read');
        
        //Test passed-in accountId
        PageReference pageRef = Page.GP_Contracts;
        
        
        Cookie acctCookie = new cookie('searchAccount', contract.Account__c, null, -1, false);
        pageRef.setCookies(new Cookie[]{acctCookie});
        Test.setCurrentPage(pageRef);
        
        Test.StartTest();
        system.runAs(testUser){
            ApexPages.currentPage().getHeaders().put('USER-AGENT','Android');
            GP_ContractsController controller = new GP_ContractsController();
            system.assertEquals(1, controller.contracts.size());
            system.assertEquals(contract.Id, controller.contracts[0].Id);
            Test.StopTest();
        }
    }
    
    static testMethod void testHomePage() {
        GP_TestData.addPortalManagerOverageIDForTests();
        GP_TestData.addLVLSettingsForTests();
        GP_TestData.addAllowedBranchCodesForTests();
        GP_TestData.addPageGroupsForTests();
        GP_TestData.addGPCountrySettingsForTests();
        GP_TestData.createCountrySettingsForChina();
        
        PageReference pageRef = Page.GP_Home;
        Test.setCurrentPage(pageRef);
        
        Test.StartTest();           
        System.RunAs(GP_TestData.createTestLLUser()){
         ApexPages.currentPage().getHeaders().put('USER-AGENT','Android');
            GP_ContractsController controller = new GP_ContractsController();
            //system.assertEquals(1, controller.contracts.size());
        }
        Test.StopTest();
    }
    
    static testMethod void testNoContracts() {
        GP_TestData.addPortalManagerOverageIDForTests();
        GP_TestData.addLVLSettingsForTests();
        GP_TestData.addAllowedBranchCodesForTests();
        GP_TestData.addPageGroupsForTests();
        GP_TestData.addGPCountrySettingsForTests();
        GP_TestData.createCountrySettingsForChina();
        Account acct = GP_TestData.createTestAccount('Customer_Account_Type');
        User testUser = GP_TestData.createTestPortalUser();
        
        
        //create searched-for Contract
        Contract_c__c contract = new Contract_c__c();
        contract.name = '12345';
        contract.Account__c = acct.Id;
        contract.Active_Assets__c = 1;
        insert contract;
        insert new Contract_c__Share(ParentId = contract.Id, UserOrGroupId = testUser.Id, AccessLevel = 'Read');
        
        PageReference pageRef = Page.GP_Contracts;
        Cookie contCookie = new cookie('searchContract', contract.Id, null, -1, false);
        pageRef.setCookies(new Cookie[]{contCookie});
        Test.setCurrentPage(pageRef);
        
        //createController
        system.runas(testUser){
            Test.startTest();
            ApexPages.currentPage().getHeaders().put('USER-AGENT','Android');
            GP_ContractsController controller = new GP_ContractsController();
            Test.stopTest();
            system.assertEquals(1, controller.contracts.size());
        }
    }
    
    static testMethod void testLegalStatus() {
        GP_TestData.addPortalManagerOverageIDForTests();
        GP_TestData.addLVLSettingsForTests();
        GP_TestData.addAllowedBranchCodesForTests();
        GP_TestData.addPageGroupsForTests();
        GP_TestData.addGPCountrySettingsForTests();
        GP_TestData.createCountrySettingsForChina();
        //Account acct = CP_TestData.createTestAccount('Customer_Account_Type');
        User user = GP_TestData.createTestPortalUser();
        
        //create searched-for Contract w/ bad legal code
        Contract_c__c contract = new Contract_c__c();
        contract.name = '12345';
        contract.Account__c = [select accountId from User where id = :user.Id].accountId;
        contract.Active_Assets__c = 1;
        contract.Contract_Status__c = '99 bad';
        insert contract;
        
        //Grant customer access to the contract
        insert new Contract_c__Share (ParentId = contract.Id, UserOrGroupId = user.Id, AccessLevel = 'Read');
        
        PageReference pageRef = Page.GP_Contracts;        
        Test.setCurrentPage(pageRef);
        
        system.runAs(user){
            Test.startTest();
            //createController
            ApexPages.currentPage().getHeaders().put('USER-AGENT','Android');
            GP_ContractsController controller = new GP_ContractsController();
            system.assertEquals(1, controller.contracts.size());
            
            
            //controller = new GP_ContractsController();
            //system.assertEquals(1, controller.contracts.size());
            
            Test.stopTest();
        }
        
    }
    
    static testMethod void testContractFilter() {
        GP_TestData.addPortalManagerOverageIDForTests();
        GP_TestData.addLVLSettingsForTests();
        GP_TestData.addAllowedBranchCodesForTests();
        GP_TestData.addPageGroupsForTests();
        GP_TestData.addGPCountrySettingsForTests();
        GP_TestData.createCountrySettingsForChina();
        Account acct = GP_TestData.createTestAccount('Customer_Account_Type');
        User user = GP_TestData.createTestPortalUser();
        
        //create searched-for Contract
        Contract_c__c contract = new Contract_c__c();
        contract.name = '001-0617248-000';
        contract.Account__c = acct.Id;
        contract.Active_Assets__c = 1;
        contract.Commencement_Date__c = date.today();
        contract.Net_Investment__c = 100.50;
        contract.Contract_State_Province__c = 'TN';
        insert contract;
        insert new Contract_c__Share (ParentId = contract.Id, UserOrGroupId = user.Id, AccessLevel = 'Read');
        insert new Asset__c(Name='test serial asset', contract_number__c = contract.Id, account__c = acct.Id, serialnumber__c = '12345Serial');
        
        //create inactive searched for contract
        Contract_c__c inactiveContract = new Contract_c__c();
        inactiveContract.name = '001-0617248-001';
        inactiveContract.Account__c = acct.Id;
        inactiveContract.Active_Assets__c = 0;
        inactiveContract.Commencement_Date__c = Date.parse('01/01/2016');
        inactiveContract.Net_Investment__c = 100.50;
        inactiveContract.Contract_State_Province__c = 'TN';
        insert inactiveContract;
        insert new Contract_c__Share (ParentId = inactiveContract.Id, UserOrGroupId = user.Id, AccessLevel = 'Read');
        insert new Asset__c(Name='test serial asset', contract_number__c = inactiveContract.Id, account__c = acct.Id, serialnumber__c = '123456Serial');
        
        ID[] searchResults = new ID[1];
        searchResults[0] = contract.Id;
        Test.setFixedSearchResults(searchResults);
        
        PageReference pageRef = Page.GP_Contracts;
        Test.setCurrentPage(pageRef);
        
        ApexPages.currentPage().getHeaders().put('USER-AGENT','Android');
        system.runAs(user){
            GP_ContractsController controller = new GP_ContractsController();
            system.assertEquals(1, controller.contracts.size());
            set<string> ccans = controller.getCCANs();
            //Do a search by name
            controller.mySearch = '001-0617248-000';
            controller.mySearchInactive = '12,test';
            controller.executeSearch();
            // system.assertEquals(1, controller.contracts.size());
            Test.setFixedSearchResults(null);
            controller.clearSearch();
            
            //Search by date
            system.debug('search by date');
            controller.mySearch = date.today().year() + '/'+date.today().month() + '/' + date.today().day();
            controller.mySearchInactive = '2016/01/01';
            controller.executeSearch();
            controller.sortingFilter();
            system.assertEquals(2, controller.contracts.size());
            controller.clearSearch();
            
            //Search by inactive date
            system.debug('search by date');
            //controller.mySearch = date.today().month() + '/' + date.today().day() + '/' + date.today().year();
            controller.mySearchInactive = '01/01/2016';
            controller.executeSearch();
            controller.sortingFilter();
            system.assertEquals(2, controller.contracts.size());
            controller.clearSearch();
            
            //Search by net investment
            controller.mySearch = '100.50';
            controller.mySearchInactive = '100.50';
            controller.executeSearch();
            system.assertEquals(2, controller.contracts.size());
            controller.clearSearch();
            
            //Search by state
            controller.mySearch = 'TN';
            controller.mySearchInactive = 'TN';
            controller.executeSearch();
            system.assertEquals(2, controller.contracts.size());
            controller.clearSearch();
                
            //Search by nothing
            controller.mySearch = 'TN1';
            controller.mySearchInactive = 'TN1';
            controller.executeSearch();
            //system.assertEquals(0, controller.contracts.size());
            controller.clearSearch();
            
            //Search by serial #
            
            /*controller.mySearch = '12345Serial';
            controller.mySearchInactive = '12345Serial';
            controller.executeSearch();*/
            //system.assertEquals(1, controller.contracts.size());
        }
        
    }
    
    static testMethod void testGetContractName() {
        GP_TestData.addPortalManagerOverageIDForTests();
        GP_TestData.addLVLSettingsForTests();
        GP_TestData.addAllowedBranchCodesForTests();
        GP_TestData.addPageGroupsForTests();
        GP_TestData.addGPCountrySettingsForTests();
        GP_TestData.createCountrySettingsForChina();
        User user = GP_TestData.createTestPortalUser();
        Account acct = GP_TestData.createTestAccount('Customer_Account_Type');
        
        //create searched-for Contract
        Contract_c__c contract = new Contract_c__c();
        contract.name = '12345';
        contract.Account__c = acct.Id;
        contract.Active_Assets__c = 1;
        insert contract;
        insert new Contract_c__Share (ParentId = contract.Id, UserOrGroupId = user.Id, AccessLevel = 'Read');
        
        PageReference pageRef = Page.GP_Contracts;
        Cookie contCookie = new cookie('searchContract', contract.Id, null, -1, false);
        pageRef.setCookies(new Cookie[]{contCookie});
        Test.setCurrentPage(pageRef);
        
        Test.startTest();
        //createController
        
        system.runAs(user){
            ApexPages.currentPage().getHeaders().put('USER-AGENT','Android');
            GP_ContractsController controller = new GP_ContractsController();
            set<string> ccans = controller.getCCANs();
            system.assertEquals(1, controller.contracts.size());
        }
        Test.stopTest();
    }
                
    static testMethod void testNavigate(){
        GP_TestData.addPortalManagerOverageIDForTests();
        GP_TestData.addLVLSettingsForTests();
        GP_TestData.addAllowedBranchCodesForTests();
        GP_TestData.addPageGroupsForTests();
        GP_TestData.addGPCountrySettingsForTests();
        GP_TestData.createCountrySettingsForChina();
        User testUser = GP_TestData.createTestPortalUser();
        
        Account acct = GP_TestData.createTestAccount('Customer_Account_Type');
        Contract_c__c contract = new Contract_c__c();
        contract.name = '12345';
        contract.Account__c = acct.Id;
        contract.Active_Assets__c = 1;
        insert contract;
        insert new Contract_c__Share(ParentId = contract.Id, UserOrGroupId = testUser.Id, AccessLevel = 'Read');
        
        //Create dummy contracts/accounts. These should not appear in the search
        Account acct2 = GP_TestData.createTestAccount('Customer_Account_Type');
        Contract_c__c cont2 = GP_TestData.createTestPortalContract();
        cont2.Account__c = acct2.Id;
        update cont2;
        insert new Contract_c__Share(ParentId = cont2.Id, UserOrGroupId = testUser.Id, AccessLevel = 'Read');
        
        Account acct3 = GP_TestData.createTestAccount('Customer_Account_Type');
        Contract_c__c cont3 = GP_TestData.createTestPortalContract();
        cont3.Account__c = acct3.Id;
        update cont3;
        insert new Contract_c__Share(ParentId = cont3.Id, UserOrGroupId = testUser.Id, AccessLevel = 'Read');
        
        //Test passed-in accountId
        PageReference pageRef = Page.GP_Contracts;
        pageref.getParameters().put('contractId', contract.id);
        Test.setCurrentPage(pageRef);
        system.runAs(testUser){
            Test.startTest();
            GP_ContractsController controller = new GP_ContractsController();
            pagereference page = controller.navigate();
            Test.stopTest();
        }
        
    }
    
    static testMethod void testgetInActivecontract(){
        GP_TestData.addPortalManagerOverageIDForTests();
        GP_TestData.addLVLSettingsForTests();
        GP_TestData.addAllowedBranchCodesForTests();
        GP_TestData.addPageGroupsForTests();
        GP_TestData.addGPCountrySettingsForTests();
        GP_TestData.createCountrySettingsForChina();
        User testUser = GP_TestData.createTestPortalUser();
        
        Account acct = GP_TestData.createTestAccount('Customer_Account_Type');
        Contract_c__c contract = new Contract_c__c();
        contract.name = '12345';
        contract.Account__c = acct.Id;
        contract.Active_Assets__c = 1;
        insert contract;
        insert new Contract_c__Share(ParentId = contract.Id, UserOrGroupId = testUser.Id, AccessLevel = 'Read');
        
        //Create dummy contracts/accounts. These should not appear in the search
        Account acct2 = GP_TestData.createTestAccount('Customer_Account_Type');
        Contract_c__c cont2 = GP_TestData.createTestPortalContract();
        cont2.Account__c = acct2.Id;
        update cont2;
        insert new Contract_c__Share(ParentId = cont2.Id, UserOrGroupId = testUser.Id, AccessLevel = 'Read');
        
        Account acct3 = GP_TestData.createTestAccount('Customer_Account_Type');
        Contract_c__c cont3 = GP_TestData.createTestPortalContract();
        cont3.Account__c = acct3.Id;
        update cont3;
        insert new Contract_c__Share(ParentId = cont3.Id, UserOrGroupId = testUser.Id, AccessLevel = 'Read');
        
        //Test passed-in accountId
        PageReference pageRef = Page.GP_Contracts;
        pageref.getParameters().put('contractId', contract.id);
        Test.setCurrentPage(pageRef);
        system.runAs(testUser){
            Test.startTest();
            GP_ContractsController controller = new GP_ContractsController();
			controller.mySearchInactive = '';
			controller.mysearch = '';
            controller.getInActivecontract();
            Test.stopTest();
        }
        
    }
    
}