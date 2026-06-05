@IsTest
public class GC_CVA_TimeLineControllerTest {
   
	@TestSetup
	static void makeData(){
        Id aftermarketRecordTypeId = Asset__c.getSObjectType().getDescribe().getRecordTypeInfosByDeveloperName().get('Aftermarket').getRecordTypeId();
        Id contractRecordTypeId = Contract_c__c.getSObjectType().getDescribe().getRecordTypeInfosByDeveloperName().get('Contract_Record_Type').getRecordTypeId();

        Contract_c__c contract = new Contract_c__c(Name = 'CON-000' , 
                                                    Active_Assets__c=2,
                                                    RecordTypeId = contractRecordTypeId,
                                                    CVA_Status__c = 'Active');
        Insert contract;
		Asset__c asset = new Asset__c(Name = 'test asset', 
                                        RecordtypeId = aftermarketRecordTypeId,
                                        Contract_Number__c = contract.Id,
                                        Effective_Date__c =   date.newInstance(2011, 10, 14),
                                        PL_Machine_Status_TimeStamp__c = date.newInstance(2013, 10, 14),
                                        Expected_Termination_Date__c = date.newInstance(2025, 10, 14),
                                        Current_Hours__c = 500
                                    );

                                   
        insert asset;
        List<Preventative_Maintenance__c> pmList = new List<Preventative_Maintenance__c>();
        for(integer p = 0; p<4; p++){
            string completed = 'NO';
            if (p >= 3){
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

    @IsTest
	static void testBasicBehavior(){
        List<Asset__c> assets = [SELECT Id FROM Asset__c LIMIT 1 ];
        Asset__c asset = assets[0];
        GC_CVA_TimeLineController.AssetWrapper wrap = GC_CVA_TimeLineController.getAsset(asset.Id);

        System.assertEquals(500, wrap.currentHours);
        System.assertEquals(date.newInstance(2011, 10, 14), wrap.effectiveDate);
        System.assertEquals(date.newInstance(2025, 10, 14), wrap.expectedTerminationDate);
        System.assertEquals(date.newInstance(2013, 10, 14), wrap.machineStatusTimeStamp);
        System.assertEquals(500, wrap.nextInterval);
        System.assertEquals(0, wrap.overdueSequence);   
    }
    
    // To-do: Write a test for the case when the asset has no preventative maintenance records
    // To-do: Write a test for the case when the asset has preventative maintenance records and one of them is overdue

   


}