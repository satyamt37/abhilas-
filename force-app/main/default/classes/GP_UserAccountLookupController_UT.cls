@isTest
public with sharing class GP_UserAccountLookupController_UT {
    
    private static void generateTestData(){
        GP_TestData.addPortalManagerOverageIDForTests();
        GP_TestData.addLVLSettingsForTests();       
        GP_TestData.addAllowedBranchCodesForTests();
        GP_TestData.createCountrySettingsForChina();
        //Main user we're checking with
        User u = GP_TestData.createTestPortalUser();
        u = [select id, contactid from User where id = :u.id];
        
        //User's primary account
        Account acct = [select id from account where id in (select accountId from Contact where id = :u.contactid)]; 
        
        //Secondary account user can see
        Account acct2 = new Account(
            Name = 'testAccount',
            RecordTypeId = AdminUtility.getAccountRecordTypeId('Customer_Account_Type')
        );
        insert acct2;
        
        AccountShare share = new AccountShare(
            AccountId = acct2.id,            
            UserorGroupId = u.id,
            AccountAccessLevel = 'Read',
            OpportunityAccessLevel = 'Read'
        );
        insert share;
        
        
        //Comm Acct user can see
        Account comAcct = new Account(
            Name = 'testCommAcct',
            RecordTypeId = AdminUtility.getAccountRecordTypeId('Commercial_Account_Type'),
            account_ext_id__c  = 'PORTAL_CA_000123'
        );
        insert comAcct;
        
        AccountShare comAcctshare = new AccountShare(
            AccountId = comAcct.id,            
            UserorGroupId = u.id,
            AccountAccessLevel = 'Read',
            OpportunityAccessLevel = 'Read'
        );
        insert comAcctshare;
        
        //Good contract under user's primary account
        Contract_c__c goodCont = GP_TestData.createTestPortalContract();
        goodCont.account__c = acct.id;
        update goodCont;
        
        //Bad contracts under user's secondary account
        Contract_c__c badBranchCont = new Contract_c__c(
            Name = 'badBranch',
            Account__c = acct.Id,
            Source__c = 'CN_CCFL_OU',
            Branch__c = '99 nowhere'
        );
        insert badBranchCont;
        
        Contract_c__c legalCont = new Contract_c__c(
            Name = 'badLegal',
            Account__c = acct.Id, 
            Source__c = 'CN_CCFL_OU',
            Branch__c = '11 Harrisburg',
            Contract_status__c = '10 u no pay bills'
        );
        insert legalCont;
        
        Contract_c__c blockedCont = new Contract_c__c(
            Name = 'blocked',
            Account__c = acct.Id, 
            Source__c = 'CN_CCFL_OU',
            Branch__c = '11 Harrisburg',
            Blocked_from_portal__c = true
        );
        insert blockedCont;
        
        AEUser__c ae = new AEUser__c(
            Name = 'fpdportaltest1',
            CCAN__c = '13245',
            Source__c = 'CN'
        );
        insert ae;
        
        //Random Account user can't see
        Account acct3 = new Account(
            Name = 'secret',
            RecordTypeId = AdminUtility.getAccountRecordTypeId('Customer_Account_Type'),
            Source__c = 'CN_CCFL_OU',
            CCAN__c = '9876'
        );
        insert acct3;
    }
        
    
    static testMethod void testUsernameLookup(){
        generateTestData();
        GP_UserAccountLookupController controller = new GP_UserAccountLookupController();
        system.assertNotEquals(null, controller.getSearchOptions());
                //system.assertNotEquals(null, GP_Utility.getDualDateFormat());

        controller.searchChoice  = 'Username';
        controller.searchField = 'fpdportaltest1';
        controller.doSearch();
        
        system.assertNotEquals(0, controller.accts.size());
        system.assertNotEquals(0, controller.commAccts.size());
        system.assertNotEquals(0, controller.conts.size());
        system.assertNotEquals(0, controller.badConts.size());
        system.assertNotEquals(0, controller.AEUsers.size());
        
        //Delete account access for user and validate access is gone
        Account acct = [select id from Account where name = 'testAccount'];        
        controller.removeAcctId = acct.Id;
        controller.removeAccount();
        
        controller.doSearch();
        system.assertEquals(0, controller.accts.size());
    }
    
 /*   static testMethod void testUsernameLookupBadName(){
        GP_TestData.addLVLSettingsForTests();
        GP_UserAccountLookupController controller = new GP_UserAccountLookupController();
        controller.searchChoice  = 'Username';
        controller.searchField = 'nobody';
        controller.doSearch();
        
        list<ApexPages.Message> errMessages = ApexPages.getMessages();
        system.assertEquals(1, errMessages.size());
    }
    */
    static testMethod void testContractLookup(){
        generateTestData();
        
        GP_UserAccountLookupController controller = new GP_UserAccountLookupController();
        
        //Normal good contract (under user's primary acct)
        controller.searchChoice  = 'Contract';
        controller.searchField = '001-test-000';
        controller.databaseChoice = 'CN_CCFL_OU';
        controller.doSearch();
        system.assertNotEquals(0, controller.accessUsers .size());
       
        //Ineligible branch code
        controller.searchChoice  = 'Contract';
        controller.searchField = 'badBranch';
        controller.databaseChoice = 'CN_CCFL_OU';
        controller.doSearch();
        //system.assertEquals(true, controller.isBadBranch);
        
        //Legal Status
        controller.searchChoice  = 'Contract';
        controller.searchField = 'badLegal';
        controller.databaseChoice = 'CN_CCFL_OU';
        controller.doSearch();
        //system.assertEquals(true, controller.isLegal);
        
        //Blocked
        controller.searchChoice  = 'Contract';
        controller.searchField = 'blocked';
        controller.databaseChoice = 'CN_CCFL_OU';
        controller.doSearch();
        //system.assertEquals(true, controller.isBlocked);
        
        //Fake contract
        controller.searchChoice  = 'Contract';
        controller.searchField = 'doesntexist';
        controller.databaseChoice = 'CN_CCFL_OU';
        controller.doSearch();
        list<ApexPages.Message> errMessages = ApexPages.getMessages();
        //system.assertEquals(1, errMessages.size());
    }
    
    static testMethod void testCCANLookup(){
        generateTestData();
        GP_UserAccountLookupController controller = new GP_UserAccountLookupController();
        
        //Normal CCAN user can see
        controller.searchChoice  = 'CCAN';
        controller.searchField = '13245';
        controller.databaseChoice = 'CN_CCFL_OU';
        controller.doSearch();
        system.assertNotEquals(0, controller.accessUsers .size());
        
        //Real CCAN, no users accessing
        controller.searchChoice  = 'CCAN';
        controller.searchField = '9876';
        controller.databaseChoice = 'CN_CCFL_OU';
        controller.doSearch();
        system.assertEquals(true, controller.noUsers);
        
        //Real CCAN, no users accessing
        controller.searchChoice  = 'CCAN';
        controller.searchField = 'notreal';
        controller.databaseChoice = 'CN_CCFL_OU';
        controller.doSearch();
        list<ApexPages.Message> errMessages = ApexPages.getMessages();
        system.assertEquals(1, errMessages.size());
    }
}