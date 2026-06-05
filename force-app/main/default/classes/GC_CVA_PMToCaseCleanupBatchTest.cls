@IsTest 
public with sharing class GC_CVA_PMToCaseCleanupBatchTest {
	@TestSetup
	static void makeData(){
		GC_CVA_TestUtilities.generateServiceIntervalTestData();
	}

    @IsTest
	static void testBatch(){
		String TYPE = GC_CVA_Utilities.getSetting('Field', 'Type', 'GC_CVA_OpenIntervalsController');
		Id customerServicesRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get(FPD_RecordTypeConstants.CUSTOMER_SERVICES).getRecordTypeId();

		List<Case> testCases = [SELECT Id, Preventative_Maintenance__c FROM Case WHERE RecordTypeId = :customerServicesRecordTypeId AND Type = :TYPE ];
		for(Case c : testCases){
			c.Preventative_Maintenance__c = null;
		}
		Test.startTest();
		update testCases;
		for(Case c : [SELECT Id, Preventative_Maintenance__c FROM Case WHERE RecordTypeId = :customerServicesRecordTypeId AND Type = :TYPE ]){
			Assert.isNull(c.Preventative_Maintenance__c);
		}
		GC_CVA_PMToCaseCleanupBatch myBatch = new GC_CVA_PMToCaseCleanupBatch();
		Database.executeBatch(myBatch, 20);
		Test.stopTest();
		
	}
    
    
}