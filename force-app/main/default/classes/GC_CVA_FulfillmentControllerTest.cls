@IsTest 
public with sharing class GC_CVA_FulfillmentControllerTest {
    //public static GC_CVA_TestUtilities.TestCVAData testData = new GC_CVA_TestUtilities.TestCVAData();
    @TestSetup
	static void makeData(){
        Id aftermarketRecordTypeId = Asset__c.getSObjectType().getDescribe().getRecordTypeInfosByDeveloperName().get('Aftermarket').getRecordTypeId();
        Id contractRecordTypeId = Contract_c__c.getSObjectType().getDescribe().getRecordTypeInfosByDeveloperName().get('Aftermarket_Contract_Record_Type').getRecordTypeId();

        Contract_c__c contract = new Contract_c__c(Name = 'CON-000' , 
                                                    Active_Assets__c=2,
                                                    RecordTypeId = contractRecordTypeId,
                                                    CVA_Status__c = 'Active');
        insert contract;
		Asset__c asset = new Asset__c(Name = 'test asset', 
                                        RecordtypeId = aftermarketRecordTypeId,
                                        Contract_Number__c = contract.Id,
                                        CVA_Status__c = 'Active',
                                        Agreement_Type__c = 'Used Asset',
                                        SerialNumber__c = '12345',
                                        Equipment_Configuration__c = 'test',
                                        Preventative_Maintenance__c = 'test',
                                        Model__c = 'test', 
                                        Product_Family__c = 'test', 
                                        Description__c = 'test', 
                                        Generation__c = 'test'
                                    );
        insert asset;
        Case tempCase = new Case(CVA_Dealer_Code__c = 'B240');
        insert tempCase;
        CaseAssets__c ca = new CaseAssets__c(Asset__c = asset.Id, Case__c = tempCase.id);
        insert ca;
        List<Preventative_Maintenance__c> pmList = new List<Preventative_Maintenance__c>();
        for(integer p = 1; p<4; p++){
            string completed = 'NO';
            if (p > 2){
                completed = 'YES';
            }
            pmList.add(
                new Preventative_Maintenance__c(
                    Asset__c = asset.Id,
                    Completed__c = completed,
                    Interval_Name__c = 'interval ' + string.valueof(p*500),
                    Interval_Sequence__c = p*500
                )
            );
        }
        insert pmList;

	}

    @isTest
    static void testGetAsset(){
        //GC_CVA_TestUtilities.TestCVAData testData= GC_CVA_TestUtilities.generateServiceIntervalTestData();
        Asset__c asset = [select id from Asset__c where Name = 'test asset' limit 1];
        GC_CVA_Fulfillment_Controller.AssetWrapper testWrapper = GC_CVA_Fulfillment_Controller.getAsset(Asset.Id);
        system.assertNotEquals(0, testWrapper.pastPmList.size());
    }
}