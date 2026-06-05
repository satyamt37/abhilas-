@IsTest
public class THelper_Case_AssetFlagUpdater2_UT {
        
    @TestSetup
    static void makeData(){
        //Record type id for End_Of_term
        String endOfTermRecordTypeID = Schema.getGlobalDescribe().get('Case').getDescribe().getRecordTypeInfosByDeveloperName().get('End_of_Term').getRecordTypeId();       
        
        List<Account> accountsToCreate = new List<Account>();
        //Account to relate with an pre-existing case
        Account account1 = new Account(name='Account1');
        insert account1;

        List<Case> casesSetup = new List<Case>();
        //Pre-existing case to relate with an asset
        Case case1 = new Case(subject='Case1', AccountId=account1.id, status='Open', recordTypeID=endOfTermRecordTypeID, Type='Legal Action');
        casesSetup.add(case1);
        //Pre-existing case to relate with an asset
        Case case2 = new Case(subject='case2', AccountId=account1.id, status='Open', recordTypeID=endOfTermRecordTypeID, Type='Repossession');
        casesSetup.add(case2);        
        insert casesSetup;

        List<Asset__c> assets = new List<Asset__c>();
        //Asset to relate with the Case1
        Asset__c assetTest1 = new Asset__c(Name='Asset1');
        assets.add(assetTest1);
        Asset__c assetTest2 = new Asset__c(Name='Asset2');
        assets.add(assetTest2);

        insert assets;

        List<CaseAssets__c> caseAssets = new List<CaseAssets__c>();
        //Junction object for create the Asset-Case relationship
        CaseAssets__c caseAssetTest1 = new CaseAssets__c();
        caseAssetTest1.case__c=case1.Id;
        caseAssetTest1.Asset__c=assetTest1.Id;
        caseAssets.add(caseAssetTest1);

        CaseAssets__c caseAssetTest2 = new CaseAssets__c();
        caseAssetTest2.case__c=case2.Id;
        caseAssetTest2.Asset__c=assetTest2.Id;
        caseAssets.add(caseAssetTest2);

        insert caseAssets;
    }

    @IsTest
    public static void afterInsertTest() {
        Test.startTest();
        List<Case> cases = [Select id, Type, AccountId, Status, isClosed, Subject from Case];
        //The old list is not used in assetFlagUpdater2
        THelper_Case_AssetFlagUpdater2 helper = new THelper_Case_AssetFlagUpdater2();
        helper.afterUpdate(cases, cases);
        CaseAssets__c caseAsset1 = [SELECT Id, Asset__r.Legal_Flag__c FROM CaseAssets__c WHERE Case__r.subject='Case1'];
        Assert.isFalse(CaseAsset1.Asset__r.Legal_Flag__c);
        CaseAssets__c caseAsset2 = [SELECT Id, Asset__r.Repossession__c FROM CaseAssets__c WHERE Case__r.subject='Case2'];
        Assert.isFalse(CaseAsset2.Asset__r.Repossession__c);
        Test.stopTest();        
    }
}