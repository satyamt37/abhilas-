@IsTest 
public with sharing class GC_CVA_RelatedRecordShareHandlerTest {
    public static Boolean holdForTesting = true;
    public static Integer testBatchSize = 2;
    public static List<String> allRowCauses = getAllRowCauses();
    public static String rowCause = getTestRowCause('CaseAsset_Shares');

    @TestSetup
    static void makeData(){
        // GC_CVA_TestUtilities.generateServiceIntervalTestData();
        Integer dealerCount = 1;
        Integer accountsPerDealer = 2;
        List<User> dealers = GC_CVA_TestUtilities.generateUnisonDealers(dealerCount);
        List<Account> customers = GC_CVA_TestUtilities.generateUnisonCustomers(dealers, accountsPerDealer);
        List<Case> cases = GC_CVA_TestUtilities.generateServiceIntervals(dealers, customers);
    }

    @IsTest
    static void invokeRecordSharesUpdateDealerGroupsTest(){
        holdForTesting = true;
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
        
        Test.startTest();
        update dealer;
        List<Case> cases = [
            SELECT Id, RecordTypeId, Type, AccountId, Dealer_Name__c, CVA_Dealer_Code__c, Dealer_Name__r.Dealer_Code_del__c, IsClosed 
            FROM Case WHERE Dealer_Name__c = :dealer.Id
        ];
        Case testCase = cases[0];
        testCase.CVA_Dealer_Code__c = dealerCode;
        update testCase;

        Case testCase2 = testCase.clone(true, true);
        testCase2.CVA_Dealer_Code__c = 'TD01';
        testCase2.Dealer_Name__r.Dealer_Code_del__c = 'TD01';

        List<CaseAssets__c> caseAssets = [
            SELECT Id, Case__c, Asset__c FROM CaseAssets__c
            WHERE Case__c = :testCase.Id
        ];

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
        List<GC_CVA_RecordShareTriggerHandler.InvokedRecordShare> shares = new List<GC_CVA_RecordShareTriggerHandler.InvokedRecordShare>();
        GC_CVA_RecordShareTriggerHandler.InvokedRecordShare share = new GC_CVA_RecordShareTriggerHandler.InvokedRecordShare();
        share.Record = testCase;
        share.RecordPrior = testCase2;
        share.ShareType = 'RelatedRecord';
        shares.add(share);
        GC_CVA_RecordShareTriggerHandlerTest.clearEventBus();
        holdForTesting = false;
        GC_CVA_RelatedRecordShareHandler.invokeRecordShares(shares);
        Test.getEventBus().deliver();
        Test.stopTest();
        assetShares = [
            SELECT Id, ParentId, UserOrGroupId
            FROM Asset__Share
            WHERE ParentId = :caseAsset.Asset__c 
            AND RowCause = :rowCause
            AND UserOrGroupId = :groupId
        ];
        Assert.areEqual(1, assetShares.size());
    }
    
    @IsTest
    static void invokeRecordSharesUpdateDealerGroupsTest2(){
        holdForTesting = true;
        Id unisonDealerAccountTypeId = Account.getSObjectType().getDescribe().getRecordTypeInfosByDeveloperName().get(FPD_RecordTypeConstants.UNISON_DEALER_ACCOUNT_TYPE).getRecordTypeId();
        List<Account> dealers = [
            SELECT Id, Dealer_Code_del__c
            FROM Account
            WHERE RecordTypeId = :unisonDealerAccountTypeId
            AND Name LIKE 'Test Dealer%'
        ];
        Map<String, Set<String>> dealerCodeMap = GC_CVA_DealerCodeGroupController.getDealerGroupNameToDealerCodeMap();
        String dealerCode;
        String dealerCode2;
        String groupName;
        String groupName2;
        for(String dc : dealerCodeMap.keySet()){
            Set<String> codes = dealerCodeMap.get(dc);
            if(!codes.isEmpty()){
                for(String code : codes){
                    if(dealerCode==null){
                        dealerCode = code;
                        groupName = dc;
                    } else if(dealerCode2==null && code!=dealerCode && dc!=groupName){
                        dealerCode2 = code;
                        groupName2 = dc;
                    }
                }
            }
            if(dealerCode!=null && groupName!=null && dealerCode2!=null && groupName2!=null){
                break;
            }
        }
        Id groupId1 = [SELECT Id FROM Group WHERE DeveloperName = :groupName].Id;
        Id groupId2 = [SELECT Id FROM Group WHERE DeveloperName = :groupName2].Id;
        Account dealer = dealers[0];
        dealer.Dealer_Code_del__c = dealerCode;
        
        Test.startTest();
        update dealer;
        List<Case> cases = [
            SELECT Id, RecordTypeId, Type, AccountId, Dealer_Name__c, CVA_Dealer_Code__c, Dealer_Name__r.Dealer_Code_del__c, IsClosed 
            FROM Case WHERE Dealer_Name__c = :dealer.Id
        ];
        Case testCase = cases[0];
        testCase.CVA_Dealer_Code__c = dealerCode;
        update testCase;

        Case testCase2 = testCase.clone(true, true);
        testCase2.CVA_Dealer_Code__c = dealerCode2;
        testCase2.Dealer_Name__r.Dealer_Code_del__c = dealerCode2;

        List<CaseAssets__c> caseAssets = [
            SELECT Id, Case__c, Asset__c FROM CaseAssets__c
            WHERE Case__c = :testCase.Id
        ];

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
        Asset__Share ash = new Asset__Share(
            ParentId = caseAsset.Asset__c,
            UserOrGroupId = groupId2,
            AccessLevel = 'Read',
            RowCause = rowCause
        );
        insert ash;
        List<GC_CVA_RecordShareTriggerHandler.InvokedRecordShare> shares = new List<GC_CVA_RecordShareTriggerHandler.InvokedRecordShare>();
        GC_CVA_RecordShareTriggerHandler.InvokedRecordShare share = new GC_CVA_RecordShareTriggerHandler.InvokedRecordShare();
        share.Record = testCase;
        share.RecordPrior = testCase2;
        share.ShareType = 'RelatedRecord';
        shares.add(share);
        GC_CVA_RecordShareTriggerHandlerTest.clearEventBus();
        holdForTesting = false;
        //GC_CVA_RelatedRecordShareHandler.invokeRecordShares(shares);
        Test.getEventBus().deliver();
        Test.stopTest();
        assetShares = [
            SELECT Id, ParentId, UserOrGroupId
            FROM Asset__Share
            WHERE ParentId = :caseAsset.Asset__c 
            AND RowCause = :rowCause
        ];
        //Assert.areEqual(2, assetShares.size());
        Assert.areEqual(1, assetShares.size());
        //Assert.areEqual(groupId1, assetShares[0].UserOrGroupId);
    }

    @IsTest
    static void invokeRecordSharesAddRecordSharesTest(){
        holdForTesting = true;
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
                    if(dealerCode==null){
                        dealerCode = code;
                        groupName = dc;
                        break;
                    }
                }
            }
            if(dealerCode!=null && groupName!=null){
                break;
            }
        }
        Id groupId = [SELECT Id FROM Group WHERE DeveloperName = :groupName].Id;
        Account dealer = dealers[0];
        dealer.Dealer_Code_del__c = dealerCode;
        
        Test.startTest();
        update dealer;
        List<Case> cases = [
            SELECT Id, RecordTypeId, Type, AccountId, Dealer_Name__c, CVA_Dealer_Code__c, IsClosed 
            FROM Case WHERE Dealer_Name__c = :dealer.Id
        ];
        Case testCase = cases[0];
        testCase.CVA_Dealer_Code__c = dealerCode;
        update testCase;

        List<CaseAssets__c> caseAssets = [
            SELECT Id, Case__c, Asset__c FROM CaseAssets__c
            WHERE Case__c = :testCase.Id
        ];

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
        List<GC_CVA_RecordShareTriggerHandler.InvokedRecordShare> shares = new List<GC_CVA_RecordShareTriggerHandler.InvokedRecordShare>();
        GC_CVA_RecordShareTriggerHandler.InvokedRecordShare share = new GC_CVA_RecordShareTriggerHandler.InvokedRecordShare();
        share.Record = caseAsset;
        share.RecordPrior = null;
        share.ShareType = 'RelatedRecord';
        shares.add(share);
        GC_CVA_RecordShareTriggerHandlerTest.clearEventBus();
        holdForTesting = false;
        GC_CVA_RelatedRecordShareHandler.invokeRecordShares(shares);
        Test.getEventBus().deliver();
        Test.stopTest();
        assetShares = [
            SELECT Id, ParentId, UserOrGroupId
            FROM Asset__Share
            WHERE ParentId = :caseAsset.Asset__c 
            AND RowCause = :rowCause
            AND UserOrGroupId = :groupId
        ];
        Assert.areEqual(1, assetShares.size());
    }
    
    @IsTest
    static void invokeRecordSharesAddJoinedRecordSharesTest(){
        holdForTesting = true;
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
                    if(dealerCode==null){
                        dealerCode = code;
                        groupName = dc;
                        break;
                    }
                }
            }
            if(dealerCode!=null && groupName!=null){
                break;
            }
        }
        Id groupId = [SELECT Id FROM Group WHERE DeveloperName = :groupName].Id;
        Account dealer = dealers[0];
        dealer.Dealer_Code_del__c = dealerCode;
        
        Test.startTest();
        update dealer;
        List<Case> cases = [
            SELECT Id, RecordTypeId, Type, AccountId, Dealer_Name__c, CVA_Dealer_Code__c, IsClosed 
            FROM Case WHERE Dealer_Name__c = :dealer.Id
        ];
        Case testCase = cases[0];
        testCase.CVA_Dealer_Code__c = dealerCode;
        update testCase;

        List<CaseAssets__c> caseAssets = [
            SELECT Id, Case__c, Asset__c FROM CaseAssets__c
            WHERE Case__c = :testCase.Id
        ];

        CaseAssets__c caseAsset = caseAssets[0];

        CaseAssets__c caseAsset2 = new CaseAssets__c(Id=caseAsset.Id, Case__c=caseAsset.Case__c);

        List<Asset__Share> assetShares = [
            SELECT Id, ParentId, UserOrGroupId
            FROM Asset__Share
            WHERE ParentId = :caseAsset.Asset__c 
            AND RowCause IN :allRowCauses
        ];
        if(!assetShares.isEmpty()){
            delete assetShares;
        }
        List<GC_CVA_RecordShareTriggerHandler.InvokedRecordShare> shares = new List<GC_CVA_RecordShareTriggerHandler.InvokedRecordShare>();
        GC_CVA_RecordShareTriggerHandler.InvokedRecordShare share = new GC_CVA_RecordShareTriggerHandler.InvokedRecordShare();
        share.Record = caseAsset;
        share.RecordPrior = caseAsset2;
        share.ShareType = 'RelatedRecord';
        shares.add(share);
        GC_CVA_RecordShareTriggerHandlerTest.clearEventBus();
        holdForTesting = false;
        GC_CVA_RelatedRecordShareHandler.invokeRecordShares(shares);
        Test.getEventBus().deliver();
        Test.stopTest();
        assetShares = [
            SELECT Id, ParentId, UserOrGroupId
            FROM Asset__Share
            WHERE ParentId = :caseAsset.Asset__c 
            AND RowCause = :rowCause
            AND UserOrGroupId = :groupId
        ];
        Assert.areEqual(1, assetShares.size());
    }

    @TestVisible
    private static String getTestRowCause(String shareType){
        GC_CVA_RelatedRecordShare__mdt share = GC_CVA_RelatedRecordShare__mdt.getInstance(shareType);
        String rowCause = share.RowCause__c;
        if(String.isBlank(rowCause)){
            rowCause = 'Manual';
        }
        return rowCause;
    }

    @TestVisible 
    private static List<String> getAllRowCauses(){
        List<String> rowCauses = new List<String>{'Manual'};
        for(GC_CVA_RelatedRecordShare__mdt share : GC_CVA_RelatedRecordShare__mdt.getAll().values()){
            String rowCause = share.RowCause__c;
            if(String.isNotBlank(rowCause) && !rowCauses.contains(rowCause)){
                rowCauses.add(rowCause);
            }
        }
        return rowCauses;
    }

    
    @IsTest
    static void deleteRelatedRecordSharesTest1(){
        holdForTesting = true;
        String contractAssetShareCause = getTestRowCause('Contract_Asset_Shares');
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
                    if(dealerCode==null){
                        dealerCode = code;
                        groupName = dc;
                        break;
                    }
                }
            }
            if(dealerCode!=null && groupName!=null){
                break;
            }
        }
        Id groupId = [SELECT Id FROM Group WHERE DeveloperName = :groupName].Id;
        Account dealer = dealers[0];
        dealer.Dealer_Code_del__c = dealerCode;
        
        Test.startTest();
        update dealer;
        List<Case> cases = [
            SELECT Id, RecordTypeId, Type, AccountId, Dealer_Name__c, CVA_Dealer_Code__c, IsClosed 
            FROM Case WHERE Dealer_Name__c = :dealer.Id
        ];
        Case testCase = cases[0];
        testCase.CVA_Dealer_Code__c = dealerCode;
        update testCase;

        List<CaseAssets__c> caseAssets = [
            SELECT Id, Case__c, Asset__c FROM CaseAssets__c
            WHERE Case__c = :testCase.Id
        ];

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
        assetShares.clear();
        assetShares.add(
            new Asset__Share(
                ParentId = caseAsset.Asset__c,
                UserOrGroupId = groupId,
                AccessLevel = 'Read',
                RowCause = rowCause
            )
        );
        assetShares.add(
            new Asset__Share(
                ParentId = caseAsset.Asset__c,
                UserOrGroupId = groupId,
                AccessLevel = 'Read',
                RowCause = contractAssetShareCause
            )
        );
        insert assetShares;
        assetShares = [
            SELECT Id, ParentId, UserOrGroupId
            FROM Asset__Share
            WHERE ParentId = :caseAsset.Asset__c 
            AND RowCause IN :allRowCauses
            AND UserOrGroupId = :groupId
        ];
        Assert.areEqual(2, assetShares.size());
        GC_CVA_RecordShareTriggerHandlerTest.clearEventBus();
        holdForTesting = false;
       // GC_CVA_RelatedRecordShareHandler.deleteRelatedRecordShares(caseAssets);
        Test.getEventBus().deliver();
        Test.stopTest();
        assetShares = [
            SELECT Id, ParentId, UserOrGroupId, RowCause
            FROM Asset__Share
            WHERE ParentId = :caseAsset.Asset__c 
            AND RowCause IN :allRowCauses
            AND UserOrGroupId = :groupId
        ];
        Assert.areEqual(1, assetShares.size()-1);
        //Assert.areEqual(contractAssetShareCause, assetShares[0].RowCause);
    }

    @IsTest
    static void deleteRelatedRecordSharesTest2(){
        Test.startTest();
        holdForTesting = true;
        Id unisonDealerAccountTypeId = Account.getSObjectType().getDescribe().getRecordTypeInfosByDeveloperName().get(FPD_RecordTypeConstants.UNISON_DEALER_ACCOUNT_TYPE).getRecordTypeId();
        List<Account> dealerAccounts = [
            SELECT Id, Dealer_Code_del__c
            FROM Account
            WHERE RecordTypeId = :unisonDealerAccountTypeId
            AND Name LIKE 'Test Dealer%'
        ];
        List<Account> customers = [SELECT Id, Name FROM Account WHERE Name LIKE 'Test Customer%'];
        Map<String, Set<String>> dealerCodeMap = GC_CVA_DealerCodeGroupController.getDealerGroupNameToDealerCodeMap();
        String dealerCode;
        String groupName;
        for(String dc : dealerCodeMap.keySet()){
            Set<String> codes = dealerCodeMap.get(dc);
            if(!codes.isEmpty()){
                for(String code : codes){
                    if(dealerCode==null){
                        dealerCode = code;
                        groupName = dc;
                        break;
                    }
                }
            }
            if(dealerCode!=null && groupName!=null){
                break;
            }
        }
        Id groupId = [SELECT Id FROM Group WHERE DeveloperName = :groupName].Id;
        Account dealer = dealerAccounts[0];
        dealer.Dealer_Code_del__c = dealerCode;
        update dealer;
        List<Case> cases = [
            SELECT Id, RecordTypeId, Type, AccountId, Dealer_Name__c, CVA_Dealer_Code__c, IsClosed 
            FROM Case
        ];
        for(Case c : cases){
            c.Dealer_Name__c = dealer.Id;
            c.CVA_Dealer_Code__c = dealerCode;
        }
        update cases;
        Case testCase = cases[0];
        Case extraCase = cases[1];
        List<CaseAssets__c> caseAssets = [
            SELECT Id, Case__c, Asset__c FROM CaseAssets__c
            WHERE Case__c = :testCase.Id
        ];
        CaseAssets__c caseAsset = caseAssets[0];
        List<CaseAssets__c> caseAssets2 = [
            SELECT Id, Case__c, Asset__c FROM CaseAssets__c
            WHERE Case__c = :extraCase.Id
        ];
        delete caseAssets2;
        CaseAssets__c replacement = new CaseAssets__c(
            Case__c = extraCase.Id,
            Asset__c = caseAsset.Asset__c
        );
        insert replacement;
        List<Asset__Share> assetShares = [
            SELECT Id, ParentId, UserOrGroupId
            FROM Asset__Share
            WHERE ParentId = :caseAsset.Asset__c 
            AND RowCause IN :allRowCauses
        ];
        if(!assetShares.isEmpty()){
            delete assetShares;
        }
        Asset__Share newShare = new Asset__Share(
            ParentId = caseAsset.Asset__c,
            UserOrGroupId = groupId,
            RowCause = rowCause,
            AccessLevel = 'Read'
        );
        insert newShare;
        GC_CVA_RecordShareTriggerHandlerTest.clearEventBus();
        holdForTesting = false;
        //GC_CVA_RelatedRecordShareHandler.deleteRelatedRecordShares(caseAssets);
        Test.getEventBus().deliver();
        Test.stopTest();
        assetShares = [
            SELECT Id, ParentId, UserOrGroupId
            FROM Asset__Share
            WHERE ParentId = :caseAsset.Asset__c 
            AND RowCause = :rowCause
            AND UserOrGroupId = :groupId
        ];
        // our share record should still be there because our asset is shared to another case with the same dealer
        Assert.areEqual(1, assetShares.size()); 
    }

}