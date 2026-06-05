@isTest
private class GP_Search_UT {
    static testMethod void testSearchContract() {
        
        GP_TestData.addPortalManagerOverageIDForTests();
        GP_TestData.addLVLSettingsForTests();
        Account acct = GP_TestData.createTestAccount('Customer_Account_Type');
        Contract_c__c cont = GP_TestData.createTestPortalContract();
        cont.Account__c = acct.Id;
        cont.Name = '001-1234567-000';
        update cont;
        PageReference pageRef = Page.GP_Search;
        Test.setCurrentPage(pageRef);
        Test.startTest();
        ApexPages.currentPage().getHeaders().put('USER-AGENT','Desktop');
        GP_Search controller = new GP_Search();
        controller.contNum = '001-1234567-000';
        controller.searchContracts();
        controller.updateUserData();
        controller.selectContract();
        
        //Duplicate cont #'s'
        Contract_c__c cont2 = GP_TestData.createTestPortalContract();
        cont2.Account__c = acct.Id;
        cont2.Name = '001-1234567-000';
        cont2.source__c = 'FCC';
        update cont2;
        controller.contNum = '001-1234567-000';
        controller.searchContracts();
        
        Test.stopTest();
    }
    
    static testMethod void testSearchContractSerial() {
        
        GP_TestData.addPortalManagerOverageIDForTests();
        GP_TestData.addLVLSettingsForTests();
        Account acct = GP_TestData.createTestAccount('Customer_Account_Type');
        Contract_c__c cont = GP_TestData.createTestPortalContract();
        cont.Account__c = acct.Id;
        cont.Name = '12345';
        update cont;
        PageReference pageRef = Page.GP_Search;
        Test.setCurrentPage(pageRef);
        Test.startTest();
        ApexPages.currentPage().getHeaders().put('USER-AGENT','Desktop');
        GP_Search controller = new GP_Search();
        controller.contNum = '12345';
        controller.searchContracts();
        Test.stopTest();
    }
    
    static testMethod void testSearchContractDealer() {
        GP_TestData.createCountrySettingsForChina();
        GP_TestData.addPortalManagerOverageIDForTests();
        GP_TestData.addAllowedBranchCodesForTests();
        GP_TestData.addLVLSettingsForTests();
        User u = GP_TestData.createTestDealerUser();
        u = [select contactId from user where id = :u.id];
        Account acct = [select id from account where id in (select accountId from contact where id = :u.contactId)];
        
        
        //Move contract underneath dealer account
        Contract_c__c cont = GP_TestData.createTestPortalContract();
        cont.Name = '001-1234567-000';
        cont.Account__c = acct.Id;
        cont.Dealer_Name__c = acct.Id;
        update cont;
        
        //Test contract dealer can't see
        Contract_c__c cont2 = GP_TestData.createTestPortalContract();
        cont2.Name = '001-7654321-000';
        update cont2;
        
        Test.startTest();
        system.runAs(u){
            PageReference pageRef = Page.GP_Search;
            Test.setCurrentPage(pageRef);
            ApexPages.currentPage().getHeaders().put('USER-AGENT','Desktop');
            GP_Search controller = new GP_Search();
            controller.contNum = '001-1234567-000';
            controller.searchContracts();
            //system.assertEquals(acct.Id, controller.ccan);
            
            //Test contract dealer can't see
            controller.contNum = '001-7654321-000';
            controller.searchContracts();
            system.assertEquals(true, controller.invalidCont);
        }
        Test.stopTest();
    }
    
    static testMethod void testSearchContractDealerSerial() {
        GP_TestData.createCountrySettingsForChina();
        GP_TestData.addPortalManagerOverageIDForTests();
        GP_TestData.addAllowedBranchCodesForTests();
        GP_TestData.addLVLSettingsForTests();
        User u = GP_TestData.createTestDealerUser();
        u = [select contactId from user where id = :u.id];
        Account acct = [select id from account where id in (select accountId from contact where id = :u.contactId)];
        
        
        //Move contract underneath dealer account
        Contract_c__c cont = GP_TestData.createTestPortalContract();
        cont.Name = '001-1234567-000';
        cont.Account__c = acct.Id;
        cont.Dealer_Name__c = acct.Id;
        update cont;
        
        insert new Asset__c (Name = 'A', contract_number__c = cont.Id, account__c = acct.Id, serialnumber__c = '12345');
        insert new Contract_c__Share(ParentId = cont.Id, UserOrGroupId = u.Id, AccessLevel = 'Read');
        Test.startTest();
        system.runAs(u){
            PageReference pageRef = Page.GP_Search;
            Test.setCurrentPage(pageRef);
            ApexPages.currentPage().getHeaders().put('USER-AGENT','Desktop');
            GP_Search controller = new GP_Search();
            controller.contNum = '001-1234567-000';
            controller.searchContracts();
            //system.assertEquals(acct.Id, controller.ccan);
            
            //Try serial that doesn't exist
            controller.contNum = '001-1234567-000';
            controller.searchContracts();
            
        }
        Test.stopTest();
    }
    
    static testMethod void testSearchAsset() {
        
        GP_TestData.addPortalManagerOverageIDForTests();
        GP_TestData.addLVLSettingsForTests();        
        Account acct = GP_TestData.createTestAccount('Customer_Account_Type');
        Asset__c asst = new Asset__c();
        asst.SerialNumber__c = '12345';
        asst.Account__c = acct.Id;
        insert asst;
        
        PageReference pageRef = Page.GP_Search;
        Test.setCurrentPage(pageRef);
        Test.startTest();
        ApexPages.currentPage().getHeaders().put('USER-AGENT','Desktop');
        GP_Search controller = new GP_Search();
        controller.contNum = '12345';
        controller.searchContracts();
        Test.stopTest();
    }
    
    static testMethod void testSearchCommAcct() {
        
        GP_TestData.addPortalManagerOverageIDForTests();
        insert new ta_country__c(Country_Code__c = 'CN', Commercial_Account_Enable__c = TRUE); //Suprotim
        Account acct = GP_TestData.createTestAccount('Commercial_Account_Type');
        acct.CCAN__c = '12345';
        acct.Cust_Type_of_Business__c = 'C';
        update acct;
        
        Account acct2 = new Account();
        acct2.Name = 'commChild';
        acct2.account_ext_id__c = 'PORTAL_CA_123456';
        acct2.RecordTypeId = AdminUtility.getAccountRecordTypeId('Commercial_Account_Type');
        acct2.Cust_Type_of_Business__c = 'I';
        acct2.Account_Country__c='US';//jo
        acct2.ParentId = acct.Id;
        insert acct2;
        
        PageReference pageRef = Page.GP_Search;
        Test.setCurrentPage(pageRef);
        Test.startTest();
        ApexPages.currentPage().getHeaders().put('USER-AGENT','Desktop');
        GP_Search controller = new GP_Search();
        controller.caNum = '123456';
        //controller.searchComAccts();
        Test.stopTest();
    }
    
    static testMethod void testSearchContractNoResult() {
        GP_TestData.addLVLSettingsForTests();
        GP_TestData.addPortalManagerOverageIDForTests();
        Account acct = GP_TestData.createTestAccount('Customer_Account_Type');
        Contract_c__c cont = GP_TestData.createTestPortalContract();
        PageReference pageRef = Page.GP_Search;
        Test.setCurrentPage(pageRef);
        Test.startTest();
        ApexPages.currentPage().getHeaders().put('USER-AGENT','Desktop');
        GP_Search controller = new GP_Search();
        controller.contNum = '123';
        controller.searchContracts();
        Test.stopTest();
    }
    
    static testMethod void testSearchCommAcctNoResult() {
        GP_TestData.addLVLSettingsForTests();
        GP_TestData.addPortalManagerOverageIDForTests();
        Account acct = GP_TestData.createTestAccount('Commercial_Account_Type');
        PageReference pageRef = Page.GP_Search;
        Test.setCurrentPage(pageRef);
        Test.startTest();
        ApexPages.currentPage().getHeaders().put('USER-AGENT','Desktop');
        GP_Search controller = new GP_Search();
        controller.caNum = '123';
        //controller.searchComAccts();
        Test.stopTest();
    }
    
    static testMethod void testException(){            
        ApexPages.currentPage().getHeaders().put('USER-AGENT','Android');
        GP_TestData.addPortalManagerOverageIDForTests();
        insert new Ta_country__c(Country_Code__c = 'CN', Commercial_Account_Enable__c = TRUE);
        //Force exception to fire by running 'UpdateUserData' as  Chatter External 
        User u = new User(
            Username = 'fpdportaltest1@portal.catfinancial.com',
            Email = 'testemail@cat.com',
            FederationIdentifier = 'fpdportaltest1',
            FirstName = 'Portal',
            LastName = 'Test',
            Alias = 'porttest',
            CommunityNickname = 'fpdporttest',
            ProfileID = GP_TestData.chatterProfId,
            Portal_Challenge_Question__c = 'Question',
            PortalRole = 'Manager',
            FPD_Division__c = 'FPD',
            LocaleSidKey = 'en_US',
            LanguageLocaleKey = 'en_US',
            TimeZoneSidKey = 'America/Los_Angeles',
            EmailEncodingKey='UTF-8',
            Portal_Country__c ='CN',
            Portal_Locale__c ='zh_CN'
        );
        insert u;
        system.runAs(u){            
            GP_Search controller = new GP_Search();
            controller.updateUserData();
        }
    }
    
}