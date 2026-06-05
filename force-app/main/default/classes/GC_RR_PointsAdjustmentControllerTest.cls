@isTest
public with sharing class GC_RR_PointsAdjustmentControllerTest {
    @TestSetup
    static void setup(){
        Test.startTest();
        //Loyalty record Type
        String loyaltyTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Loyalty_Account_Type').getRecordTypeId();
        
        Account vanAcct = new Account(
            Name = 'testVanAcct',
            RecordTypeId = loyaltyTypeId,
            RR_Loyalty_Account_Status__c = 'Active',
            AccountNumber = '123456789',
            Source__c = 'US_LTY',
            CurrencyIsoCode ='USD',
            RR_Year_to_Date_Cat_Rewards_Earned__c = 100,
            RR_Lifetime_Cat_Rewards_Earned__c = 100,
            RR_Total_Cat_Rewards_Balance__c = 100,
            RR_CCID__c = '1234567'
        );
        insert vanAcct;
        
        //Add custom Permission to user needed for Apex Logic
        addPermission();
        Test.stopTest();
    }
    
    @future
    private static void addPermission(){
        PermissionSet ps = new PermissionSet(Label = 'mockPs', Name = 'mockPs');
        insert ps;
        
        // Given custom permission associated to the mocked PermissionSet
        SetupEntityAccess sea = new SetupEntityAccess(
            ParentId = ps.Id,
            SetupEntityId = [SELECT Id FROM CustomPermission
                             WHERE DeveloperName = 'Add_Manual_Adjustment'][0].Id
        );
        insert sea;
        
        // Given mocked Permission Set assigned to user for test
        PermissionSetAssignment psa = new PermissionSetAssignment(
            AssigneeId = UserInfo.getUserId(),
            PermissionSetId = ps.Id
        );
        insert psa;
    }
    
    @isTest
    static void testGetMaxAmount(){
                String accCountry = 'Cat_Vantage_Rewards_Get_Notified_US';
                String countryCode = accCountry;
                GC_RR_Countries_Config__mdt getProcessAccrualSetting = GC_RR_Countries_Config__mdt.getInstance(countryCode);
                Integer maxYearlyRewardsUnits = Integer.valueOf(getProcessAccrualSetting.Max_Yearly_Rewards_Units__c);
                Test.startTest();
                integer returnMaxAmount = GC_RR_PointsAdjustmentController.getMaxAmount('US_LTY');
                System.assertEquals(returnMaxAmount, maxYearlyRewardsUnits);
                Test.stopTest();
       
    }
    @isTest
    static void testinsertTransactionRecord(){
        System.runAs(new user(id = UserInfo.getUserId())){
            List<Account> updateAccountRecord = new List<Account>([Select Id, RR_Year_to_Date_Cat_Rewards_Earned__c, RR_Total_Cat_Rewards_Balance__c, RR_Lifetime_Cat_Rewards_Earned__c From Account Limit 1]);
            updateAccountRecord[0].RR_Year_to_Date_Cat_Rewards_Earned__c += 1; 
            updateAccountRecord[0].RR_Total_Cat_Rewards_Balance__c += 1;
            updateAccountRecord[0].RR_Lifetime_Cat_Rewards_Earned__c += 1;
            
            RR_Rewards_Transaction__c insertTransactionRecord = new RR_Rewards_Transaction__c(
                RR_Loyalty_Account_ID__c = updateAccountRecord[0].Id,
                Source__c = 'US_LTY',
                RR_Transaction_EXT_ID__c = null,
                RR_CCID__c =  '1234567',
                RR_Transaction_Reference_Number__c = null,
                RR_Reward_Transaction_Type__c = 'Manual Adjustment',
                RR_Reward_Units_Earned__c = 1,
                RR_Processing_Status__c = 'Processed',
                CurrencyIsoCode = 'USD',
                RR_Transaction_Date__c = System.today()
            );
            Test.startTest();
            GC_RR_PointsAdjustmentController.insertTransactionRecord(insertTransactionRecord, updateAccountRecord[0]);
            List<RR_Rewards_Transaction__c> createdTransactionRecord = new List<RR_Rewards_Transaction__c>([Select Id from RR_Rewards_Transaction__c Limit 1]);
            Integer numTransRecords = createdTransactionRecord.Size();
            System.assertEquals(1, numTransRecords);
            Test.stopTest();
        }
    }
    @isTest
    static void testInsertTransactionRecord_Exceptions() {
        Profile p = [SELECT Id FROM Profile WHERE Name = 'Standard User' LIMIT 1];
        User noPermUser = new User(
            Alias = 'nperm',
            FirstName = 'MsUX',
            LastName = 'US Tester',
            Email = 'npermuser@test.com',
            FederationIdentifier = 'fpdportaltest1',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_US',
            LocaleSidKey = 'en_US',
            ProfileId = p.Id,
            TimeZoneSidKey = 'America/New_York',
            UserName = 'npermuser' + System.currentTimeMillis() + '@test.com'
        );
        insert noPermUser;
        
        Account acc = [SELECT Id, Name FROM Account LIMIT 1];
        
        RR_Rewards_Transaction__c tx = new RR_Rewards_Transaction__c(
            RR_Loyalty_Account_ID__c = acc.Id,
            Source__c = 'US_LTY',
            RR_Transaction_EXT_ID__c = null,
            RR_CCID__c = '1234567',
            RR_Reward_Transaction_Type__c = 'Manual Adjustment',
            RR_Reward_Units_Earned__c = 1,
            RR_Processing_Status__c = 'Processed',
            CurrencyIsoCode = 'USD',
            RR_Transaction_Date__c = System.today()
        );
        
        System.runAs(noPermUser) {
            Test.startTest();
            try {
                GC_RR_PointsAdjustmentController.insertTransactionRecord(tx, acc);
            } catch (AuraHandledException e) {
                
            }
            Test.stopTest();
        }
    }
    @isTest
    static void testInsertTransactionRecord_InsertException() {
       
        Account acc = [SELECT Id, Name FROM Account LIMIT 1];
        
        
        RR_Rewards_Transaction__c tx = new RR_Rewards_Transaction__c();
        
        System.runAs(new User(Id = UserInfo.getUserId())) {
            Test.startTest();
            try {
                GC_RR_PointsAdjustmentController.insertTransactionRecord(tx, acc);
                System.assert(false, 'Exception should have been thrown');
            } catch (AuraHandledException e) {
                System.assert(e.getMessage() != null);
            }
            Test.stopTest();
        }
    }
    
    @isTest
    static void testInsertTransactionRecord_UpdateException() {
        Account acc = [SELECT Id, Name FROM Account LIMIT 1];
        RR_Rewards_Transaction__c tx = new RR_Rewards_Transaction__c(
            RR_Loyalty_Account_ID__c = acc.Id,
            Source__c = 'US_LTY',
            RR_CCID__c = '1234567',
            RR_Reward_Transaction_Type__c = 'Manual Adjustment',
            RR_Reward_Units_Earned__c = 1,
            RR_Processing_Status__c = 'Processed',
            CurrencyIsoCode = 'USD',
            RR_Transaction_Date__c = System.today()
        );
        
        
        System.runAs(new User(Id = UserInfo.getUserId())) {
            Test.startTest();
            try {
               
                acc.Name = null; 
                GC_RR_PointsAdjustmentController.insertTransactionRecord(tx, acc);
                System.assert(false, 'Exception should have been thrown');
            } catch (AuraHandledException e) {
                System.assert(e.getMessage() != null);
            }
            Test.stopTest();
        }
    }
}