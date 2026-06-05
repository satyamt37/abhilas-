@IsTest 
public with sharing class GC_CVA_RelatedRecordNightlyBatchTest {
    public static GC_CVA_RelatedRecordNightlyBatch nextBatch;

    @TestSetup
    static void makeData(){
        Map<String, Set<String>> dealerCodeMap = GC_CVA_DealerCodeGroupController.getDealerGroupNameToDealerCodeMap();
        String dealerCode;
        String groupName;
        for(String dc : dealerCodeMap.keySet()){
            Set<String> codes = dealerCodeMap.get(dc);
            if(!codes.isEmpty()){
                for(String code : codes){
                    dealerCode = code;
                    groupName = dc;
                    break;
                }
            }
            if(dealerCode!=null && groupName!=null){
                break;
            }
        }
        Id groupId = [SELECT Id FROM Group WHERE DeveloperName = :groupName].Id;
        GC_CVA_TestUtilities.customDealerCode = new List<String>{dealerCode};
        GC_CVA_RelatedRecordShareHandlerTest.holdForTesting = true;
        List<User> dealers = GC_CVA_TestUtilities.generateUnisonDealers(1);
        List<Account> accounts = GC_CVA_TestUtilities.generateUnisonCustomers(dealers, 1);
        User dealer = dealers[0];
        dealer = [
            SELECT Id, AccountId, Account.Name, Account.Dealer_Code_del__c 
            FROM User WHERE Id = :dealer.Id
        ];
        GC_CVA_TestUtilities.assignMcfCvaOperatorPermissionSet(dealer.Id);
        System.runAs(new User(Id=UserInfo.getUserId())){
            insert new GroupMember(GroupId=groupId, UserOrGroupId=dealer.Id);
        }
    }

    @IsTest
    static void testNextBatchFunctionality(){
        GC_CVA_RelatedRecordShare__mdt testData;
        try{
            testData = [
                SELECT Id, Object_Name__c, RowCause__c, Access_Level__c FROM GC_CVA_RelatedRecordShare__mdt
                LIMIT 1
            ];
        } catch(Exception e){
            return;
        }
        if(testData!=null){
            nextBatch = null;
            GC_CVA_RelatedRecordNightlyBatch nightlyBatch = new GC_CVA_RelatedRecordNightlyBatch();
            if(nightlyBatch.actionOrderOfOperations.isEmpty() && nightlyBatch.contextOrderOfOperations.isEmpty()){
                return; // we don't have any metadata to test
            }
            Assert.areEqual(nightlyBatch.actionOrderOfOperations[0], nightlyBatch.action);
            Assert.areEqual(nightlyBatch.contextOrderOfOperations[0], nightlyBatch.context);
            Test.startTest();
            Database.executeBatch(nightlyBatch);
            Test.stopTest();
            if(nightlyBatch.actionOrderOfOperations.size()>1){
                Assert.isNotNull(nextBatch);
                Assert.areEqual(nightlyBatch.actionOrderOfOperations[1], nextBatch.action);
                Assert.areEqual(nightlyBatch.contextOrderOfOperations[0], nextBatch.context);
            } else if(nightlyBatch.contextOrderOfOperations.size()>1){
                Assert.isNotNull(nextBatch);
                Assert.areEqual(nightlyBatch.actionOrderOfOperations[0], nextBatch.action);
                Assert.areEqual(nightlyBatch.contextOrderOfOperations[1], nextBatch.context);
            } else {
                Assert.isNull(nextBatch);
            }
            Assert.isNotNull(nightlyBatch.lastRun);
            Assert.isNotNull(nightlyBatch.lastRun.Id);
        }
    }

    @IsTest
    static void testMissingCaseAssetShare(){
        GC_CVA_RelatedRecordShare__mdt testData;
        try{
            testData = [
                SELECT Id, Object_Name__c, RowCause__c, Access_Level__c FROM GC_CVA_RelatedRecordShare__mdt
                WHERE Object_Name__c = 'CaseAssets__c'
            ];
        } catch(Exception e){
            return;
        }
        if(testData!=null){

            Test.startTest();
            GC_CVA_Feature_Active__c lastRun = new GC_CVA_Feature_Active__c(
                Name = 'GC_CVA_RelatedRecordNightlyBatch',
                Active__c = true,
                Batch_Run__c = true,
                LastRun__c = Date.today()
            );
            insert lastRun;
            createTestServiceIntervalCase();
            User testDealer = getTestDealer();
            Id testAssetId = getTestAssetId(testDealer);
            GroupMember testGroup = getTestGroup(testDealer.Id);
            Id bogusGroupId = getBogusGroupId(testGroup);
            List<Id> groups = new List<Id>{
                testGroup.GroupId,
                bogusGroupId
            };
            List<Asset__Share> shares = [
                SELECT Id FROM Asset__Share WHERE ParentId = :testAssetId AND RowCause = :testData.RowCause__c
            ];
            if(!shares.isEmpty()){
                delete shares;
            }
            shares.clear();
            shares.add(new Asset__Share(
                ParentId = testAssetId,
                UserOrGroupId = bogusGroupId,
                AccessLevel = testData.Access_Level__c,
                RowCause = testData.RowCause__c
            ));
            insert shares;
            GC_CVA_RelatedRecordNightlyBatch nightlyBatch = new GC_CVA_RelatedRecordNightlyBatch(testData.Object_Name__c, 'missing');
            Database.executeBatch(nightlyBatch);
            Test.stopTest();
            shares = [
                SELECT Id, UserOrGroupId FROM Asset__Share WHERE ParentId = :testAssetId AND RowCause = :testData.RowCause__c
            ];
            Assert.areEqual(1, shares.size());
            Assert.areEqual(testGroup.GroupId, shares[0].UserOrGroupId);
            Assert.isNotNull(nightlyBatch.lastModified);
        }
    }

    @IsTest
    static void testOutdatedCaseAssetShare1(){
        GC_CVA_RelatedRecordShare__mdt testData;
        try{
            testData = [
                SELECT Id, Object_Name__c, RowCause__c, Access_Level__c FROM GC_CVA_RelatedRecordShare__mdt
                WHERE Object_Name__c = 'CaseAssets__c'
            ];
        } catch(Exception e){
            return;
        }
        if(testData!=null){
            Test.startTest();
            createTestServiceIntervalCase();
            User testDealer = getTestDealer();
            Id testAssetId = getTestAssetId(testDealer);
            GroupMember testGroup = getTestGroup(testDealer.Id);
            Id bogusGroupId = getBogusGroupId(testGroup);
            
            List<Asset__Share> shares = [
                SELECT Id FROM Asset__Share WHERE ParentId = :testAssetId AND RowCause = :testData.RowCause__c
            ];
            if(!shares.isEmpty()){
                delete shares;
            }
            shares.clear();
            shares.add(new Asset__Share(
                ParentId = testAssetId,
                UserOrGroupId = testGroup.GroupId,
                AccessLevel = testData.Access_Level__c,
                RowCause = testData.RowCause__c
            ));
            shares.add(new Asset__Share(
                ParentId = testAssetId,
                UserOrGroupId = bogusGroupId,
                AccessLevel = testData.Access_Level__c,
                RowCause = testData.RowCause__c
            ));
            insert shares;
            GC_CVA_RelatedRecordNightlyBatch nightlyBatch = new GC_CVA_RelatedRecordNightlyBatch(testData.Object_Name__c, 'outdated');
            Database.executeBatch(nightlyBatch);
            Test.stopTest();
            shares = [
                SELECT Id, UserOrGroupId FROM Asset__Share WHERE ParentId = :testAssetId AND RowCause = :testData.RowCause__c
            ];
            Assert.areEqual(1, shares.size());
            Assert.areEqual(testGroup.GroupId, shares[0].UserOrGroupId);

        }
    }

    @IsTest
    static void testOutdatedCaseAssetShare2(){
        GC_CVA_RelatedRecordShare__mdt testData;
        try{
            testData = [
                SELECT Id, Object_Name__c, RowCause__c, Access_Level__c FROM GC_CVA_RelatedRecordShare__mdt
                WHERE Object_Name__c = 'CaseAssets__c'
            ];
        } catch(Exception e){
            return;
        }
        if(testData!=null){
            Test.startTest();
            createTestServiceIntervalCase();
            User testDealer = getTestDealer();
            Id testAssetId = getTestAssetId(testDealer);
            GroupMember testGroup = getTestGroup(testDealer.Id);
            Id bogusGroupId = getBogusGroupId(testGroup);
            
            List<Asset__Share> shares = [
                SELECT Id FROM Asset__Share WHERE ParentId = :testAssetId AND RowCause = :testData.RowCause__c
            ];
            if(!shares.isEmpty()){
                delete shares;
            }
            delete [SELECT Id FROM CaseAssets__c WHERE Asset__c = :testAssetId];
            shares.clear();
            shares.add(new Asset__Share(
                ParentId = testAssetId,
                UserOrGroupId = testGroup.GroupId,
                AccessLevel = testData.Access_Level__c,
                RowCause = testData.RowCause__c
            ));
            shares.add(new Asset__Share(
                ParentId = testAssetId,
                UserOrGroupId = bogusGroupId,
                AccessLevel = testData.Access_Level__c,
                RowCause = testData.RowCause__c
            ));
            insert shares;
            GC_CVA_RelatedRecordNightlyBatch nightlyBatch = new GC_CVA_RelatedRecordNightlyBatch(testData.Object_Name__c, 'outdated');
            Database.executeBatch(nightlyBatch);
            Test.stopTest();
            shares = [
                SELECT Id, UserOrGroupId FROM Asset__Share WHERE ParentId = :testAssetId AND RowCause = :testData.RowCause__c
            ];
            Assert.areEqual(0, shares.size());

        }
    }

    @IsTest
    static void testMissingContractAssetShare(){
        GC_CVA_RelatedRecordShare__mdt testData;
        try{
            testData = [
                SELECT Id, Object_Name__c, RowCause__c, Access_Level__c FROM GC_CVA_RelatedRecordShare__mdt
                WHERE Object_Name__c = 'Asset__c'
            ];
        } catch(Exception e){
            return;
        }
        if(testData!=null){
            createTestContractsAndAssets();
            GC_CVA_Feature_Active__c lastRun = new GC_CVA_Feature_Active__c(
                Name = 'GC_CVA_RelatedRecordNightlyBatch',
                Active__c = true,
                Batch_Run__c = true,
                LastRun__c = Date.today()
            );
            insert lastRun;
            User testDealer = getTestDealer();
            Id testAssetId = getTestAssetId(testDealer);
            GroupMember testGroup = getTestGroup(testDealer.Id);
            Id bogusGroupId = getBogusGroupId(testGroup);
            List<Id> groups = new List<Id>{
                testGroup.GroupId,
                bogusGroupId
            };
            List<Asset__Share> shares = [
                SELECT Id FROM Asset__Share WHERE ParentId = :testAssetId AND RowCause = :testData.RowCause__c
            ];
            if(!shares.isEmpty()){
                delete shares;
            }
            shares.clear();
            shares.add(new Asset__Share(
                ParentId = testAssetId,
                UserOrGroupId = bogusGroupId,
                AccessLevel = testData.Access_Level__c,
                RowCause = testData.RowCause__c
            ));
            insert shares;
            Test.startTest();
            GC_CVA_RelatedRecordNightlyBatch nightlyBatch = new GC_CVA_RelatedRecordNightlyBatch(testData.Object_Name__c, 'missing');
            Database.executeBatch(nightlyBatch);
            Test.stopTest();
            shares = [
                SELECT Id, UserOrGroupId FROM Asset__Share WHERE ParentId = :testAssetId AND RowCause = :testData.RowCause__c
            ];
            Assert.areEqual(1, shares.size());
            Assert.areEqual(testGroup.GroupId, shares[0].UserOrGroupId);
            Assert.isNotNull(nightlyBatch.lastModified);

        }
    }

    
    @IsTest
    static void testOutdatedContractAssetShare1(){
        GC_CVA_RelatedRecordShare__mdt testData;
        try{
            testData = [
                SELECT Id, Object_Name__c, RowCause__c, Access_Level__c FROM GC_CVA_RelatedRecordShare__mdt
                WHERE Object_Name__c = 'Asset__c'
            ];
        } catch(Exception e){
            return;
        }
        if(testData!=null){
            createTestContractsAndAssets();
            User testDealer = getTestDealer();
            Id testAssetId = getTestAssetId(testDealer);
            GroupMember testGroup = getTestGroup(testDealer.Id);
            Id bogusGroupId = getBogusGroupId(testGroup);
            
            List<Asset__Share> shares = [
                SELECT Id FROM Asset__Share WHERE ParentId = :testAssetId AND RowCause = :testData.RowCause__c
            ];
            if(!shares.isEmpty()){
                delete shares;
            }
            shares.clear();
            shares.add(new Asset__Share(
                ParentId = testAssetId,
                UserOrGroupId = testGroup.GroupId,
                AccessLevel = testData.Access_Level__c,
                RowCause = testData.RowCause__c
            ));
            shares.add(new Asset__Share(
                ParentId = testAssetId,
                UserOrGroupId = bogusGroupId,
                AccessLevel = testData.Access_Level__c,
                RowCause = testData.RowCause__c
            ));
            insert shares;
            Test.startTest();
            GC_CVA_RelatedRecordNightlyBatch nightlyBatch = new GC_CVA_RelatedRecordNightlyBatch(testData.Object_Name__c, 'outdated');
            Database.executeBatch(nightlyBatch);
            Test.stopTest();
            shares = [
                SELECT Id, UserOrGroupId FROM Asset__Share WHERE ParentId = :testAssetId AND RowCause = :testData.RowCause__c
            ];
            Assert.areEqual(1, shares.size());
            Assert.areEqual(testGroup.GroupId, shares[0].UserOrGroupId);

        }
    }

    @IsTest
    static void testOutdatedContractAssetShare2(){
        GC_CVA_RelatedRecordShare__mdt testData;
        try{
            testData = [
                SELECT Id, Object_Name__c, RowCause__c, Access_Level__c FROM GC_CVA_RelatedRecordShare__mdt
                WHERE Object_Name__c = 'Asset__c'
            ];
        } catch(Exception e){
            return;
        }
        if(testData!=null){
            createTestContractsAndAssets();
            User testDealer = getTestDealer();
            Id testAssetId = getTestAssetId(testDealer);
            GroupMember testGroup = getTestGroup(testDealer.Id);
            Id bogusGroupId = getBogusGroupId(testGroup);
            
            List<Asset__Share> shares = [
                SELECT Id FROM Asset__Share WHERE ParentId = :testAssetId AND RowCause = :testData.RowCause__c
            ];
            if(!shares.isEmpty()){
                delete shares;
            }
            update new Asset__c(Id = testAssetId, Contract_Number__c = null);
            shares.clear();
            shares.add(new Asset__Share(
                ParentId = testAssetId,
                UserOrGroupId = testGroup.GroupId,
                AccessLevel = testData.Access_Level__c,
                RowCause = testData.RowCause__c
            ));
            shares.add(new Asset__Share(
                ParentId = testAssetId,
                UserOrGroupId = bogusGroupId,
                AccessLevel = testData.Access_Level__c,
                RowCause = testData.RowCause__c
            ));
            insert shares;
            Test.startTest();
            GC_CVA_RelatedRecordNightlyBatch nightlyBatch = new GC_CVA_RelatedRecordNightlyBatch(testData.Object_Name__c, 'outdated');
            Database.executeBatch(nightlyBatch);
            Test.stopTest();
            shares = [
                SELECT Id, UserOrGroupId FROM Asset__Share WHERE ParentId = :testAssetId AND RowCause = :testData.RowCause__c
            ];
            Assert.areEqual(0, shares.size());

        }
    }

    @IsTest
    static void testScheduler() {
        GC_CVA_RelatedRecordShare__mdt testData;try{
            testData = [
                SELECT Id, Object_Name__c, RowCause__c, Access_Level__c FROM GC_CVA_RelatedRecordShare__mdt
                LIMIT 1
            ];
        } catch(Exception e){
            return;
        }
        if(testData!=null){
            test.starttest();           
            GC_CVA_RelatedRecordNightlyScheduler scheduledBatch = new GC_CVA_RelatedRecordNightlyScheduler();  
                //String cronExpr = '0 0 0 15 * ? *';   
                //String jobId = System.schedule('testJob', cronExpr, callout);
                scheduledBatch.execute(null);       
            test.stoptest();
            Integer executedJobs = [
                SELECT count() FROM AsyncApexJob
                WHERE JobType = 'BatchApex'
                AND ApexClass.Name = 'GC_CVA_RelatedRecordNightlyBatch'
            ];
            system.debug('executed job = ' + executedJobs);
            Assert.areEqual(1, executedJobs);
        }
    }

    private static User getTestDealer(){
        Id unisonDealerAccountTypeId = Account.getSObjectType().getDescribe().getRecordTypeInfosByDeveloperName().get(FPD_RecordTypeConstants.UNISON_DEALER_ACCOUNT_TYPE).getRecordTypeId();
        List<Account> dealers = [
            SELECT Id, Dealer_Code_del__c
            FROM Account
            WHERE RecordTypeId = :unisonDealerAccountTypeId
            AND Name LIKE 'Test Dealer%'
        ];
        return [SELECT Id, AccountId, Account.Dealer_Code_del__c FROM User WHERE AccountId = :dealers[0].Id];
    }

    private static Account getTestCustomer(){
        Id unisonCustomerAccountTypeId = Account.getSObjectType().getDescribe().getRecordTypeInfosByDeveloperName().get(FPD_RecordTypeConstants.UNISON_CUSTOMER_ACCOUNT_TYPE).getRecordTypeId();
        return [
            SELECT Id, Name FROM Account 
            WHERE RecordTypeId = :unisonCustomerAccountTypeId
            AND Name LIKE 'Test Customer%'
            LIMIT 1
        ];
    }

    private static GroupMember getTestGroup(Id userId){
        Map<String, Set<String>> dealerGroupMap = GC_CVA_DealerCodeGroupController.getDealerGroupNameToDealerCodeMap();
        return [
            SELECT Id, GroupId, Group.DeveloperName, UserOrGroupId FROM GroupMember 
            WHERE UserOrGroupId = :userId
            AND Group.DeveloperName IN :dealerGroupMap.keySet()
        ];
    }

    private static Id getBogusGroupId(GroupMember testGroup){
        Map<String, Set<String>> dealerGroupMap = GC_CVA_DealerCodeGroupController.getDealerGroupNameToDealerCodeMap();
        Id bogusGroupId;
        String bogusGroupName;
        for(String dealerGroupName : dealerGroupMap.keySet()){
            if(dealerGroupName!=testGroup.Group.DeveloperName){
                bogusGroupName = dealerGroupName;
                break;
            }
        }
        return [SELECT Id FROM Group WHERE DeveloperName = :bogusGroupName].Id;
    }

    private static Id getTestAssetId(User testDealer){
    Id unisonDealerAccountTypeId = Account.getSObjectType().getDescribe().getRecordTypeInfosByDeveloperName().get(FPD_RecordTypeConstants.UNISON_DEALER_ACCOUNT_TYPE).getRecordTypeId();
    List<Account> dealers = [
      SELECT Id, Dealer_Code_del__c
      FROM Account
      WHERE RecordTypeId = :unisonDealerAccountTypeId
      AND Name LIKE 'Test Dealer%' LIMIT 1
    ];
        return [
            SELECT Id FROM Asset__c
            WHERE Contract_Number__r.Dealer_Name__c = :dealers[0].Id  LIMIT 1
        ].Id;
    }

    private static void createTestServiceIntervalCase(){
        List<User> dealers = new List<User>{getTestDealer()};
        List<Account> customers = new List<Account>{getTestCustomer()};
        GC_CVA_TestUtilities.generateServiceIntervals(dealers, customers);
        deleteShares(dealers[0].Id);
    }

    private static void createTestContractsAndAssets(){
        User dealer = getTestDealer();
        Account customer = getTestCustomer();
        List<Contract_c__c> contracts = new List<Contract_c__c>();
        List<Asset__c> assets = new List<Asset__c>();
        Id contractRecordTypeId = Contract_c__c.getSObjectType().getDescribe().getRecordTypeInfosByDeveloperName().get('Aftermarket_Contract_Record_Type').getRecordTypeId();
        contracts.add(
            new Contract_c__c(
                Name = 'CON-000-01', 
                Account__c=customer.Id, 
                Active_Assets__c=1,
                RecordTypeId = contractRecordTypeId,
                SOURCE__c = GC_CVA_TestUtilities.testSource,
                Dealer_Name__c = dealer.AccountId
            )
        );
        insert contracts;
        String snBase = 'ASSET-0';
        Integer i = 0;
        for(Contract_c__c c : contracts){
            assets.add(
                new Asset__c(
                    Contract_Number__c = c.Id, 
                    Account__c=c.Account__c,
                    CVA_Status__c = 'Active',
                    Agreement_Type__c = 'Used Asset',
                    SerialNumber__c = snBase + String.valueOf(i)
                )
            );
            i+=1;
        }
        insert assets;
        deleteShares(dealer.Id);
    }

    private static void deleteShares(Id userId){
        GroupMember testMember = getTestGroup(userId);
        List<Asset__Share> shares = [
            SELECT Id, ParentId, UserOrGroupId
            FROM Asset__Share
            WHERE UserOrGroupId = :testMember.GroupId
            AND RowCause IN ('CVA_Contracts__c', 'CVA_Case__c')
        ];
        if(!shares.isEmpty()){
            delete shares;
        }
    }
}