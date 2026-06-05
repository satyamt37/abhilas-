/**
    * test class for GC_CVA_AccountShareHandler
    * 
    * @Author Perficient
    * @Date 06/26/2022 
*/

@IsTest 
public class GC_CVA_AccountShareHandlerTest {
    static public String testSource = 'US_CFAS_OU';
    static public String testCountry = 'US';
    static public String testCountryPrior;
    static public String testSourcePrior;
    static public String unisonCustomer = 'Unison_Customer';
    static public String aftermarketProspect = 'Aftermarket_Prospect';
    static public Boolean holdForTesting = true;
    static public Integer testBatchSize = 1;
    static public Map<Id, Map<Id, GC_CVA_AccountShareBatch.AccountShareObject>> testRecordShareMap;
    
    /********************************
     * 'Unison Customer' context
    *********************************/

    /**
     * method for testing the handling of existing shares
    */
    @IsTest
    static void prepareAccountsForUnisonCustomerSharesInsertTestWithExistingShares(){
        holdForTesting = true;
        testRecordShareMap = new Map<Id, Map<Id, GC_CVA_AccountShareBatch.AccountShareObject>>();
        Map<String, Object> testData = generateUnisonAccountTestData();
        List<User> dealers = (List<User>) testData.get('dealers');
        List<Account> customers = (List<Account>) testData.get('customers');
        GC_CVA_AccountShare_Type__mdt shareType = GC_CVA_AccountShare_Type__mdt.getInstance(unisonCustomer);
        customers = [SELECT Id, RecordTypeId, CreatedById, SOURCE__c, Dealer_Account__c FROM Account WHERE Id IN :customers];
        Account testCustomer = customers[0];
        List<Id> groupIds = getGroupIdList(testCountry);
        List<AccountShare> testShares = [
            SELECT Id, AccountId, UserOrGroupId FROM AccountShare
            WHERE RowCause='Manual' AND AccountAccessLevel='Read' AND AccountId = :testCustomer.Id
        ];
        if(!testShares.isEmpty()){
            delete testShares;
        }
        for(Account customer : customers){
            Map<Id, GC_CVA_AccountShareBatch.AccountShareObject> groups = new Map<Id, GC_CVA_AccountShareBatch.AccountShareObject>();
            testShares.add(
                new AccountShare(
                    AccountId = customer.Id,
                    UserOrGroupId = groupIds[0],
                    AccountAccessLevel = 'Edit',
                    OpportunityAccessLevel = 'Edit',
                    CaseAccessLevel = 'Edit'
                )
            );
        }
        insert testShares;
        List<GC_CVA_RecordShareTriggerHandler.InvokedRecordShare> sharesToTest = new List<GC_CVA_RecordShareTriggerHandler.InvokedRecordShare>();
        GC_CVA_RecordShareTriggerHandler.InvokedRecordShare shareToTest = new GC_CVA_RecordShareTriggerHandler.InvokedRecordShare(); 
        shareToTest.ShareType = shareType.DeveloperName;
        shareToTest.Record = testCustomer;
        sharesToTest.add(shareToTest);
        Test.startTest();
        holdForTesting = false;
        GC_CVA_AccountShareHandler.invokeRecordShares(sharesToTest);
        Test.getEventBus().deliver();
        Test.stopTest();
        testShares = [
            SELECT Id, AccountId, UserOrGroupId, AccountAccessLevel, OpportunityAccessLevel, CaseAccessLevel FROM AccountShare 
            WHERE RowCause='Manual' AND AccountId = :testCustomer.Id
        ];
        System.assertEquals(groupIds.size(), testShares.size());
        for(AccountShare cs : testShares){
            if(cs.UserOrGroupId==groupIds[0]){
                System.assertEquals('Edit', cs.AccountAccessLevel);
                System.assertEquals('Edit', cs.OpportunityAccessLevel);
                System.assertEquals('Edit', cs.CaseAccessLevel);
            } else {
                System.assertEquals('Read', cs.AccountAccessLevel);
                System.assertEquals('None', cs.OpportunityAccessLevel);
                System.assertEquals('None', cs.CaseAccessLevel);
            }
        }
    }

    /**
     * method for testing the prepareAccountsForShares method from an 'after update' and 'Unison Customer' context
     * where SOURCE__c has been updated to a value not supported by our custom setting
    */
    @IsTest
    static void prepareAccountsForUnisonCustomerSharesUpdateTest(){
        holdForTesting = true;
        testRecordShareMap = null;
        Map<String, Object> testData = generateUnisonAccountTestData();
        List<User> dealers = (List<User>) testData.get('dealers');
        List<Account> customers = (List<Account>) testData.get('customers');
        customers = [SELECT Id, RecordTypeId, CreatedById, SOURCE__c, Dealer_Account__c FROM Account WHERE Id IN :customers];
        Account testCustomer = customers[0];
        GC_CVA_AccountShare_Type__mdt shareType = GC_CVA_AccountShare_Type__mdt.getInstance(unisonCustomer);
        Account testCustomerClone = testCustomer.clone(true, true);
        testCustomerClone.SOURCE__c = 'bogus value';
        List<AccountShare> testShares = new List<AccountShare>();
        List<Id> groupIds = getGroupIdList(testCountry);
        for(Id groupId : groupIds){
            testShares.add(new AccountShare(
                AccountAccessLevel = 'Read',
                OpportunityAccessLevel = 'None',
                AccountId = testCustomer.Id,
                RowCause = 'Manual',
                UserOrGroupId = groupId
            ));
        }
        Database.insert(testShares, false);
        testShares = [
            SELECT Id, AccountId FROM AccountShare 
            WHERE RowCause='Manual' AND AccountAccessLevel='Read' AND AccountId = :testCustomer.Id
        ];
        System.assertEquals(groupIds.size(), testShares.size());
        List<GC_CVA_RecordShareTriggerHandler.InvokedRecordShare> sharesToTest = new List<GC_CVA_RecordShareTriggerHandler.InvokedRecordShare>();
        GC_CVA_RecordShareTriggerHandler.InvokedRecordShare shareToTest = new GC_CVA_RecordShareTriggerHandler.InvokedRecordShare(); 
        shareToTest.ShareType = shareType.DeveloperName;
        shareToTest.Record = testCustomerClone;
        shareToTest.RecordPrior = testCustomer;
        sharesToTest.add(shareToTest);
        Test.startTest();
        holdForTesting = false;
        GC_CVA_AccountShareHandler.invokeRecordShares(sharesToTest);
        Test.getEventBus().deliver();
        Test.stopTest();
        testShares = [
            SELECT Id, AccountId, UserOrGroupId FROM AccountShare 
            WHERE RowCause='Manual' AND AccountAccessLevel='Read' AND AccountId = :testCustomer.Id
        ];
        System.assertEquals(0, testShares.size());
    }

    /**
     * method for testing the prepareAccountsForShares method from an 'after update' and 'Unison Customer' context
     * where SOURCE__c has been updated from a value not supported by our custom setting to one that is
    */
    @IsTest
    static void prepareAccountsForUnisonCustomerSharesUpdateTest2(){
        holdForTesting = true;
        testRecordShareMap = null;
        Map<String, Object> testData = generateUnisonAccountTestData();
        List<User> dealers = (List<User>) testData.get('dealers');
        List<Account> customers = (List<Account>) testData.get('customers');
        customers = [SELECT Id, RecordTypeId, CreatedById, SOURCE__c, Dealer_Account__c FROM Account WHERE Id IN :customers];
        Account testCustomer = customers[0];
        GC_CVA_AccountShare_Type__mdt shareType = GC_CVA_AccountShare_Type__mdt.getInstance(unisonCustomer);
        Account testCustomerClone = testCustomer.clone(true, true);
        testCustomerClone.SOURCE__c = 'bogus value';
        List<Id> groupIds = getGroupIdList(testCountry);
        List<AccountShare> testShares = [
            SELECT Id, AccountId, UserOrGroupId FROM AccountShare
            WHERE RowCause='Manual' AND AccountAccessLevel='Read' AND AccountId = :testCustomer.Id
        ];
        if(!testShares.isEmpty()){
            delete testShares;
        }
        List<GC_CVA_RecordShareTriggerHandler.InvokedRecordShare> sharesToTest = new List<GC_CVA_RecordShareTriggerHandler.InvokedRecordShare>();
        GC_CVA_RecordShareTriggerHandler.InvokedRecordShare shareToTest = new GC_CVA_RecordShareTriggerHandler.InvokedRecordShare(); 
        shareToTest.ShareType = shareType.DeveloperName;
        shareToTest.Record = testCustomer;
        shareToTest.RecordPrior = testCustomerClone;
        sharesToTest.add(shareToTest);
        Test.startTest();
        holdForTesting = false;
        GC_CVA_AccountShareHandler.invokeRecordShares(sharesToTest);
        Test.getEventBus().deliver();
        Test.stopTest();
        testShares = [
            SELECT Id, AccountId, UserOrGroupId FROM AccountShare 
            WHERE RowCause='Manual' AND AccountAccessLevel='Read' AND AccountId = :testCustomer.Id
        ];
        System.assertEquals(groupIds.size(), testShares.size());
        for(AccountShare cs : testShares){
            System.assertEquals(true, groupIds.contains(cs.UserOrGroupId));
        }
    }
    
    /********************************
     * 'Aftermarket_Prospect' context
    *********************************/
    
    /**
     * method for testing the prepareAccountsForShares method from an 'Aftermarket_Prospect' context when an account's OwnerId is
     * changed from the CreatedById to a different user
    */
    @IsTest
    static void prepareAccountsForAftermarketProspectSharesTest1(){
        holdForTesting = true;
        testRecordShareMap = null;
        User curUser = new User(Id=UserInfo.getUserId());
        List<User> dealers = GC_CVA_TestUtilities.generateUnisonDealers(1);
        Set<Id> customerIds = new Set<Id>();
        Id aftermarketProspectRecordTypeId = Account.getSObjectType().getDescribe().getRecordTypeInfosByDeveloperName().get('Aftermarket_Prospect_Account_Type').getRecordTypeId();
        dealers = [SELECT Id, ContactId, AccountId, ProfileId, IsActive, IsPortalEnabled FROM User WHERE Id IN :dealers];
        User testDealer = dealers[0];
        GC_CVA_AccountShare_Type__mdt shareType = GC_CVA_AccountShare_Type__mdt.getInstance(aftermarketProspect);
        Account testAccount = new Account(
            Name = 'Test Aftermarket Prospect',
            CurrencyIsoCode = 'USD',
            RecordTypeId = aftermarketProspectRecordTypeId,
            CreatedById = testDealer.Id,
            OwnerId = testDealer.Id
        );
        System.runAs(testDealer){
            insert testAccount;
        }
        testAccount.OwnerId = UserInfo.getUserId();
        update testAccount;
        Account testAccountClone = [SELECT Id, Name, RecordTypeId, CreatedById, OwnerId FROM Account WHERE Id = :testAccount.Id];
        testAccountClone.OwnerId = testDealer.Id;
        List<AccountShare> testShares = [
            SELECT Id, AccountId, AccountAccessLevel, RowCause, UserOrGroupId FROM AccountShare 
            WHERE RowCause='Manual' AND AccountAccessLevel='Read' AND AccountId = :testAccount.Id AND UserOrGroupId = :testDealer.Id
        ];
        if(!testShares.isEmpty()){
            delete testShares;
        }
        List<GC_CVA_RecordShareTriggerHandler.InvokedRecordShare> sharesToTest = new List<GC_CVA_RecordShareTriggerHandler.InvokedRecordShare>();
        GC_CVA_RecordShareTriggerHandler.InvokedRecordShare shareToTest = new GC_CVA_RecordShareTriggerHandler.InvokedRecordShare(); 
        shareToTest.ShareType = shareType.DeveloperName;
        shareToTest.Record = testAccount;
        shareToTest.RecordPrior = testAccountClone;
        sharesToTest.add(shareToTest);
        Test.startTest();
        holdForTesting = false;
        GC_CVA_AccountShareHandler.invokeRecordShares(sharesToTest);
        Test.getEventBus().deliver();
        Test.stopTest();
        List<AccountShare> shares = [
            SELECT Id, AccountId, AccountAccessLevel, RowCause, UserOrGroupId FROM AccountShare 
            WHERE RowCause='Manual' AND AccountAccessLevel='Read' AND AccountId = :testAccount.Id AND UserOrGroupId = :testDealer.Id
        ];
        System.assertEquals(1, shares.size());
    }

    /**
     * method for testing the prepareAccountsForShares method from an 'Aftermarket_Prospect' context when an account's OwnerId is
     * changed from a different user to the CreatedById user
    */
    @IsTest
    static void prepareAccountsForAftermarketProspectSharesTest2(){
        holdForTesting = true;
        testRecordShareMap = null;
        User curUser = new User(Id=UserInfo.getUserId());
        List<User> dealers = GC_CVA_TestUtilities.generateUnisonDealers(1);
        Set<Id> customerIds = new Set<Id>();
        Id aftermarketProspectRecordTypeId = Account.getSObjectType().getDescribe().getRecordTypeInfosByDeveloperName().get('Aftermarket_Prospect_Account_Type').getRecordTypeId();
        dealers = [SELECT Id, ContactId, AccountId, ProfileId, IsActive, IsPortalEnabled FROM User WHERE Id IN :dealers];
        User testDealer = dealers[0];
        GC_CVA_AccountShare_Type__mdt shareType = GC_CVA_AccountShare_Type__mdt.getInstance(aftermarketProspect);
        Account testAccount = new Account(
            Name = 'Test Aftermarket Prospect',
            CurrencyIsoCode = 'USD',
            RecordTypeId = aftermarketProspectRecordTypeId,
            CreatedById = testDealer.Id,
            OwnerId = testDealer.Id
        );
        System.runAs(testDealer){
            insert testAccount;
        }
        testAccount.OwnerId = UserInfo.getUserId();
        update testAccount;
        Account testAccountClone = [SELECT Id, Name, RecordTypeId, CreatedById, OwnerId FROM Account WHERE Id = :testAccount.Id];
        testAccountClone.OwnerId = testDealer.Id;
        List<AccountShare> testShares = [
            SELECT Id, AccountId, AccountAccessLevel, RowCause, UserOrGroupId FROM AccountShare 
            WHERE RowCause='Manual' AND AccountAccessLevel='Read' AND AccountId = :testAccount.Id AND UserOrGroupId = :testDealer.Id
        ];
        if(testShares.isEmpty()){
            testShares.add(new AccountShare(
                AccountAccessLevel = 'Read',
                OpportunityAccessLevel = 'None',
                AccountId = testAccount.Id,
                RowCause = 'Manual',
                UserOrGroupId = testDealer.Id
            ));
            Database.insert(testShares, false);
        }
        testShares = [
            SELECT Id, AccountId, AccountAccessLevel, RowCause, UserOrGroupId FROM AccountShare 
            WHERE RowCause='Manual' AND AccountAccessLevel='Read' AND AccountId = :testAccount.Id AND UserOrGroupId = :testDealer.Id
        ];
        System.assertEquals(1, testShares.size());
        List<GC_CVA_RecordShareTriggerHandler.InvokedRecordShare> sharesToTest = new List<GC_CVA_RecordShareTriggerHandler.InvokedRecordShare>();
        GC_CVA_RecordShareTriggerHandler.InvokedRecordShare shareToTest = new GC_CVA_RecordShareTriggerHandler.InvokedRecordShare(); 
        shareToTest.ShareType = shareType.DeveloperName;
        shareToTest.Record = testAccountClone;
        shareToTest.RecordPrior = testAccount;
        sharesToTest.add(shareToTest);
        Test.startTest();
        holdForTesting = false;
        GC_CVA_AccountShareHandler.invokeRecordShares(sharesToTest);
        Test.getEventBus().deliver();
        Test.stopTest();
        List<AccountShare> shares = [
            SELECT Id, AccountId, AccountAccessLevel, RowCause, UserOrGroupId FROM AccountShare 
            WHERE RowCause='Manual' AND AccountAccessLevel='Read' AND AccountId = :testAccount.Id AND UserOrGroupId = :testDealer.Id
        ];
        System.assertEquals(0, shares.size());
    }

    public static Map<String, Object> generateUnisonAccountTestData(){
        Map<String, Object> returnMap = new Map<String, Object>();
        Integer dealerCount = 2;
        Integer accountsPerDealer = 2;
        List<User> dealers = GC_CVA_TestUtilities.generateUnisonDealers(dealerCount);
        List<Account> customers = GC_CVA_TestUtilities.generateUnisonCustomers(dealers, accountsPerDealer);
        for(Account acc : customers){
            acc.SOURCE__c = testSource;
        }
        update customers;
        returnMap.put('dealers', dealers);
        returnMap.put('customers', customers);
        return returnMap;
    }

    private static List<Id> getGroupIdList(String countryCode){
        List<Id> groupIds = new List<Id>();
        Set<String> groupNames = GC_CVA_DealerCodeGroupController.getDealerGroupsByCountryCode(countryCode);
        for(Group g : [SELECT Id, DeveloperName FROM Group WHERE DeveloperName IN :groupNames]){
            groupIds.add(g.Id);
        }
        return groupIds;
    }
}