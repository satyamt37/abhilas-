@IsTest 
public with sharing class GC_CVA_RelatedRecordCleanupBatchTest {
    @TestSetup
    static void makeData(){
        GC_CVA_RelatedRecordShareHandlerTest.holdForTesting = true;
        GC_CVA_TestUtilities.generateServiceIntervalTestData();
    }

    @IsTest
    static void cleanupBatchhWithPassedInIdsTest(){
        Test.startTest();
        GC_CVA_RelatedRecordShareHandlerTest.holdForTesting = true;
        String rowCause = GC_CVA_RelatedRecordShareHandlerTest.getTestRowCause('Contract_Asset_Shares');
        List<String> allRowCauses = GC_CVA_RelatedRecordShareHandlerTest.getAllRowCauses();
        Id unisonDealerAccountTypeId = Account.getSObjectType().getDescribe().getRecordTypeInfosByDeveloperName().get(FPD_RecordTypeConstants.UNISON_DEALER_ACCOUNT_TYPE).getRecordTypeId();
        List<Account> dealers = [
            SELECT Id, Dealer_Code_del__c
            FROM Account
            WHERE RecordTypeId = :unisonDealerAccountTypeId
            AND Name LIKE 'Test Dealer%'
        ];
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
        Account dealer = dealers[0];
        dealer.Dealer_Code_del__c = dealerCode;
        update dealer;
        List<Case> cases = [
            SELECT Id, RecordTypeId, Type, AccountId, Dealer_Name__c, CVA_Dealer_Code__c 
            FROM Case
        ];
        Case testCase = cases[0];

        List<CaseAssets__c> caseAssets = [
            SELECT Id, Case__c, Asset__c, Asset__r.Contract_Number__c 
            FROM CaseAssets__c
            WHERE Case__c = :testCase.Id
        ];
        System.debug('caseAssets = ' + caseAssets.size());
        CaseAssets__c caseAsset = caseAssets[0];

        List<Asset__Share> assetShares = [
            SELECT Id, ParentId, UserOrGroupId
            FROM Asset__Share
            WHERE ParentId = :caseAsset.Asset__c 
            AND RowCause IN :allRowCauses
        ];
        if(!assetShares.isEmpty()){
            delete assetShares;
        }
        Set<Id> assetIds = new Set<Id>{caseAsset.Asset__c};
        GC_CVA_RecordShareTriggerHandlerTest.clearEventBus();
        GC_CVA_RelatedRecordShareHandlerTest.holdForTesting = false;
        GC_CVA_RelatedRecordCleanupBatch testBatch = new GC_CVA_RelatedRecordCleanupBatch('Asset__c', assetIds, assetIds);
        Database.executeBatch(testBatch, 200);
        Test.getEventBus().deliver();
        Test.stopTest();
        Assert.isNotNull(GC_CVA_RecordShareTriggerHandlerTest.testSharesToInsert);
        Integer shareCount = 0;
        for(GC_CVA_Record_Share__e record : GC_CVA_RecordShareTriggerHandlerTest.testSharesToInsert){
            Assert.isNotNull('RelatedRecord', record.Context__c);
            GC_CVA_RelatedRecordShareHandler.RelatedRecordShare share = (GC_CVA_RelatedRecordShareHandler.RelatedRecordShare) JSON.deserialize(record.Parameters__c, GC_CVA_RelatedRecordShareHandler.RelatedRecordShare.class);
            if(share.RecordId==caseAsset.Asset__c){
                Assert.areEqual(caseAsset.Asset__r.Contract_Number__c, share.ParentId);
                Assert.areEqual('AddRecordShares', share.context);
                Assert.areEqual(rowCause, share.model.rowCause);
                shareCount+=1;
            }
        }
        Assert.areEqual(1, shareCount);
    }
/*
    @IsTest
    static void cleanupBatchhWithPassedInIdsTest2(){
        Test.startTest();
        GC_CVA_RelatedRecordShareHandlerTest.holdForTesting = true;
        String rowCause = GC_CVA_RelatedRecordShareHandlerTest.getTestRowCause('CaseAsset_Shares');
        List<String> allRowCauses = GC_CVA_RelatedRecordShareHandlerTest.getAllRowCauses();
        Id unisonDealerAccountTypeId = Account.getSObjectType().getDescribe().getRecordTypeInfosByDeveloperName().get(FPD_RecordTypeConstants.UNISON_DEALER_ACCOUNT_TYPE).getRecordTypeId();
        List<Account> dealers = [
            SELECT Id, Dealer_Code_del__c
            FROM Account
            WHERE RecordTypeId = :unisonDealerAccountTypeId
            AND Name LIKE 'Test Dealer%'
        ];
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
        Account dealer = dealers[0];
        dealer.Dealer_Code_del__c = dealerCode;
        update dealer;
        List<Case> cases = [
            SELECT Id, RecordTypeId, Type, AccountId, Dealer_Name__c, CVA_Dealer_Code__c 
            FROM Case
        ];
        Case testCase = cases[0];

        List<CaseAssets__c> caseAssets = [
            SELECT Id, Case__c, Asset__c, Asset__r.Contract_Number__c 
            FROM CaseAssets__c
            WHERE Case__c = :testCase.Id
        ];
        System.debug('caseAssets = ' + caseAssets.size());
        CaseAssets__c caseAsset = caseAssets[0];

        List<Asset__Share> assetShares = [
            SELECT Id, ParentId, UserOrGroupId
            FROM Asset__Share
            WHERE ParentId = :caseAsset.Asset__c 
            AND RowCause IN :allRowCauses
        ];
        if(!assetShares.isEmpty()){
            delete assetShares;
        }
        
    Set<Id> assetIds = new Set<Id>{caseAsset.Asset__c};
        GC_CVA_RecordShareTriggerHandlerTest.clearEventBus();
        GC_CVA_RelatedRecordShareHandlerTest.holdForTesting = false;
        GC_CVA_RelatedRecordCleanupBatch testBatch = new GC_CVA_RelatedRecordCleanupBatch('CaseAssets__c', assetIds, assetIds);
        // Database.executeBatch(testBatch, 200);
        Test.getEventBus().deliver();
        Test.stopTest();
        Assert.isNotNull(GC_CVA_RecordShareTriggerHandlerTest.testSharesToInsert);
        Integer shareCount = 0;
        for(GC_CVA_Record_Share__e record : GC_CVA_RecordShareTriggerHandlerTest.testSharesToInsert){
            Assert.areEqual('RelatedRecord', record.Context__c);
            GC_CVA_RelatedRecordShareHandler.RelatedRecordShare share = (GC_CVA_RelatedRecordShareHandler.RelatedRecordShare) JSON.deserialize(record.Parameters__c, GC_CVA_RelatedRecordShareHandler.RelatedRecordShare.class);
            if(share.RecordId==caseAsset.Id){
                Assert.areEqual(caseAsset.Case__c, share.ParentId);
                if(share.context=='AddJoinedRecordShares'){
                    Assert.areEqual(caseAsset.Asset__c, share.JoinedId);
                }
                Assert.isTrue(new List<String>{'AddRecordShares','AddJoinedRecordShares'}.contains(share.context));
                Assert.areEqual(rowCause, share.model.rowCause);
                shareCount+=1;
            }
        }
        Assert.areEqual(2, shareCount);
    }*/
}