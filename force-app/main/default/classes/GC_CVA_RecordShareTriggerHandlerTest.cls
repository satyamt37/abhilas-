@IsTest 
public with sharing class GC_CVA_RecordShareTriggerHandlerTest {
	public static List<GC_CVA_Record_Share__e> testSharesToInsert;
	public static Boolean bypassShareBatch = false;

    @TestSetup
	static void makeData(){
		GC_CVA_TestUtilities.generateServiceIntervalTestData();
	}

	/**
	 * method for testing the mapSharesFromInvocable method
	*/
	@IsTest
	static void mapSharesFromInvocableNegativeTest(){
		Test.startTest();
		List<User> dealers = [SELECT Id, ContactId, AccountId, ProfileId, IsActive, IsPortalEnabled FROM User WHERE Username LIKE 'testDealer%'];
		GC_CVA_TestUtilities.generateUnisonCustomers(dealers, 1);
		List<Account> customers = [SELECT Id, Name FROM Account WHERE Name LIKE 'Test Customer%'];

		String shareType1 = 'RelatedRecord';
		String shareType2 = 'AccountShare';

		List<GC_CVA_RecordShareTriggerHandler.InvokedRecordShare> sharesToTest = new List<GC_CVA_RecordShareTriggerHandler.InvokedRecordShare>();
		GC_CVA_RecordShareTriggerHandler.InvokedRecordShare shareToTest = new GC_CVA_RecordShareTriggerHandler.InvokedRecordShare();
		GC_CVA_RecordShareTriggerHandler.InvokedRecordShare shareToTest2 = new GC_CVA_RecordShareTriggerHandler.InvokedRecordShare();
		shareToTest.ShareType = shareType1;

		// test a valid entry
		shareToTest.Record = dealers[0];
		shareToTest.RecordPrior = dealers[0];
		sharesToTest.add(shareToTest);
		GC_CVA_RecordShareTriggerHandler.MappedRecordShares result = GC_CVA_RecordShareTriggerHandler.mapSharesFromInvocable(sharesToTest);
		result = GC_CVA_RecordShareTriggerHandler.mapSharesFromInvocable(sharesToTest);
		Assert.isTrue(result.isValid);

		// test a mismatched sObjectType between Record and RecordPrior
		shareToTest.RecordPrior = customers[0];
		result = GC_CVA_RecordShareTriggerHandler.mapSharesFromInvocable(sharesToTest);
		Assert.isFalse(result.isValid);

		// test an Id mismatch between Record and RecordPrior
		shareToTest.Record = customers[0];
		shareToTest.RecordPrior = customers[1];
		result = GC_CVA_RecordShareTriggerHandler.mapSharesFromInvocable(sharesToTest);
		Assert.isFalse(result.isValid);

		// test records with different handler values
		shareToTest.Record = dealers[0];
		shareToTest.RecordPrior = dealers[0];
		shareToTest2.ShareType = shareType2;
		shareToTest2.Record = dealers[0];
		shareToTest2.RecordPrior = dealers[0];
		sharesToTest.add(shareToTest2);
		result = GC_CVA_RecordShareTriggerHandler.mapSharesFromInvocable(sharesToTest);
		Assert.isFalse(result.isValid);

		// test records with different sObjectTypes
		shareToTest.ShareType = shareType1;
		shareToTest2.ShareType = shareType1;
		shareToTest2.RecordPrior = customers[0];
		result = GC_CVA_RecordShareTriggerHandler.mapSharesFromInvocable(sharesToTest);
		Assert.isFalse(result.isValid);
		
		// test records with different sObjectTypes 2
		shareToTest2.Record = customers[0];
		result = GC_CVA_RecordShareTriggerHandler.mapSharesFromInvocable(sharesToTest);
		Assert.isFalse(result.isValid);	

		// test records with different Ids (subsequent to the first item)
		shareToTest2.Record = customers[1];
		shareToTest2.RecordPrior = customers[0];
		result = GC_CVA_RecordShareTriggerHandler.mapSharesFromInvocable(sharesToTest);
		Assert.isFalse(result.isValid);
		Test.stopTest();
	}

	public static void clearEventBus(){
		bypassShareBatch = true;
		Test.getEventBus().deliver();
		testSharesToInsert = null;
		bypassShareBatch = false;
	}
}