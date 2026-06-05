@IsTest
public with sharing class GC_INS_UtilityTest {
	public static final string testCountry = 'US';

	@IsTest 
	static void getSettingsTest(){
		String type1, type2, type3, subType1, subType2, subtype3, apexClass, apexClass2, apexClass3;
		Map<String, GC_INS_Utility.CustomSetting> settingsToTest = new Map<String, GC_INS_Utility.CustomSetting>();
		Map<String, GC_INS_Setting__mdt> settings = GC_INS_Setting__mdt.getAll();
		User testUser = GC_INS_TestUtility.generateTestUserForCountry('US');
		System.runAs(testUser){
			for(String name : settings.keySet()){
				GC_INS_Setting__mdt setting = settings.get(name);
				if(setting.Type__c!='Source Database'){
					if(String.isNotBlank(setting.ApexClass__c) && apexClass==null){
						type1 = setting.Type__c;
						subType1 = setting.SubType__c;
						apexClass = setting.ApexClass__c;
					} else if(String.isBlank(setting.ApexClass__c) && type2==null){
						type2 = setting.Type__c;
						subType2 = setting.SubType__c;
					}
				} else if(String.isBlank(type3) && setting.CountryCode__c==GC_INS_UtilityTest.testCountry){
					type3 = setting.Type__c;
					subtype3 = setting.SubType__c;
					apexClass3 = setting.ApexClass__c;
				}
				if(String.isNotBlank(type1) && String.isNotBlank(type2) && String.isNotBlank(type3) && String.isNotBlank(apexClass)){
					break;
				}
			}
			GC_INS_Utility.CustomSetting cs1 = new GC_INS_Utility.CustomSetting(type1, subType1, apexClass);
			GC_INS_Utility.CustomSetting cs2 = new GC_INS_Utility.CustomSetting(type2, subType2, apexClass2);
			GC_INS_Utility.CustomSetting cs3 = new GC_INS_Utility.CustomSetting();
			cs3.type = type3;
			cs3.subType = subtype3;
			cs3.apexClass = apexClass3;
			cs3.countryCode = GC_INS_UtilityTest.testCountry;

			if(String.isNotBlank(type1) && String.isNotBlank(apexClass)){
				Assert.isNotNull(GC_INS_Utility.getSetting(type1, subType1, apexClass, null));
				settingsToTest.put('test1', cs1);
			}
			if(String.isNotBlank(type2)){
				List<String> type2Result = GC_INS_Utility.getSettingList(type2, subType2, apexClass2);
				Assert.isNotNull(type2Result);
				Assert.isFalse(type2Result.isEmpty());
				settingsToTest.put('test2', cs2);
			}
			if(String.isNotBlank(type3)){
				Assert.isNotNull(GC_INS_Utility.getSetting(type3, subType3, apexClass3));
				settingsToTest.put('test3', cs3);
			}
			if(!settingsToTest.isEmpty()){
				Map<String, List<String>> results = GC_INS_Utility.getSettings(settingsToTest);
				Assert.isNotNull(results);
				Assert.isFalse(results.isEmpty());
				for(String prop : results.keySet()){
					Assert.isNotNull(results.get(prop));
					Assert.isFalse(results.get(prop).isEmpty());
				}
			}
		}
	}

	@IsTest
	static void isFeatureActiveTest(){
		List<GC_INS_Feature_Active__c> testSettings = new List<GC_INS_Feature_Active__c>();
		testSettings.add(
			new GC_INS_Feature_Active__c(
				Name = 'Test_Setting1',
				Active__c = true
			)
		);
		testSettings.add(
			new GC_INS_Feature_Active__c(
				Name = 'Test_Setting2',
				Active__c = false
			)
		);
		insert testSettings;
		Test.startTest();
			Boolean result1 = GC_INS_Utility.isFeatureActive('Test_Setting1');
			Boolean result2 = GC_INS_Utility.isFeatureActive('Test_Setting2');
			Boolean result3 = GC_INS_Utility.isFeatureActive('Test_Setting3');
		Test.stopTest();
		Assert.isTrue(result1);
		Assert.isFalse(result2);
		Assert.isFalse(result3);
	}
	
	@IsTest
	static void secureSaveTest(){
		User testUser = GC_INS_TestUtility.generateTestUserForCountry('US');
		Id aftermarketProspectRecordTypeId = Account.getSObjectType().getDescribe().getRecordTypeInfosByDeveloperName().get('Aftermarket_Prospect_Account_Type').getRecordTypeId();
		Test.startTest();
		System.runAs(testUser){
			Account testAccount = new Account(
				Name = 'Test Aftermarket Prospect1',
				CurrencyIsoCode = 'USD',
				RecordTypeId = aftermarketProspectRecordTypeId,
				CreatedById = testUser.Id,
				OwnerId = testUser.Id
			);
			GC_INS_Utility.SecureSave ssv = new GC_INS_Utility.SecureSave();
			GC_INS_Utility.SecureSave ssv2 = new GC_INS_Utility.SecureSave(System.AccessLevel.SYSTEM_MODE);
			List<Database.SaveResult> sr = ssv.doInsert(new List<Account>{testAccount});
			Assert.isTrue(sr[0].isSuccess());
			testAccount.Id = sr[0].getId();
			testAccount.Name += ' Updated';
			List<Database.UpsertResult> ur = ssv.doUpsert(testAccount);
			Assert.isFalse(ur[0].isCreated());
			testAccount.Name += ' Again';
			sr = ssv.doUpdate(testAccount);
			Assert.isTrue(sr[0].isSuccess());
			sr = ssv.doInsert('hello');
			Assert.isNull(sr);
		}
		Test.stopTest();
	}

	@IsTest
	static void validateIdsTest(){
		GC_INS_TestUtility.TestRequestWrapper wrapper = GC_INS_TestUtility.buildTestRequest();
		GC_INS_Utility.validateIds validIds;
		// String requestId, String dealerId, String accountId, String contactId
		Test.startTest();
		System.runAs(wrapper.testDealer){
			validIds = new GC_INS_Utility.validateIds(wrapper.request.Id, wrapper.dealacc.Id, wrapper.acc.Id, wrapper.cont.Id);
		}
		Test.stopTest();
		Assert.areEqual(wrapper.request.Id, validIds.reqId);
		Assert.areEqual(wrapper.dealacc.Id, validIds.dealerId);
		Assert.areEqual(wrapper.acc.Id, validIds.accId);
		Assert.areEqual(wrapper.cont.Id, validIds.contactId);
	}
	
	@IsTest
	static void validateIdsTestBadRequestId(){
		GC_INS_TestUtility.TestRequestWrapper wrapper = GC_INS_TestUtility.buildTestRequest();
		String badReqId = String.valueOf(wrapper.request.Id).replaceFirst('a5r', '001');
		GC_INS_Utility.validateIds validIds;
		Boolean isException = false;
		Test.startTest();
		System.runAs(wrapper.testDealer){
			try{
				validIds = new GC_INS_Utility.validateIds((Id) badReqId, wrapper.dealacc.Id, wrapper.acc.Id, wrapper.cont.Id);
			} catch(Exception e){
				isException = true;
			}
		}
		Test.stopTest();
		Assert.isTrue(isException, 'should have thrown an exception');
	}

	@IsTest
	static void validateIdsTestBadDealerId(){
		GC_INS_TestUtility.TestRequestWrapper wrapper = GC_INS_TestUtility.buildTestRequest();
		String badDealId = String.valueOf(wrapper.dealacc.Id).replaceFirst('001', '005');
		GC_INS_Utility.validateIds validIds;
		Boolean isException = false;
		Test.startTest();
		System.runAs(wrapper.testDealer){
			try{
				validIds = new GC_INS_Utility.validateIds(wrapper.request.Id, (Id)badDealId, wrapper.acc.Id, wrapper.cont.Id);
			} catch(Exception e){
				isException = true;
			}
		}
		Test.stopTest();
		Assert.isTrue(isException, 'should have thrown an exception');
	}
	
	@IsTest
	static void validateIdsTestBadAccountId(){
		GC_INS_TestUtility.TestRequestWrapper wrapper = GC_INS_TestUtility.buildTestRequest();
		String badAccId = String.valueOf(wrapper.acc.Id).replaceFirst('001', '005');
		GC_INS_Utility.validateIds validIds;
		Boolean isException = false;
		Test.startTest();
		System.runAs(wrapper.testDealer){
			try{
				validIds = new GC_INS_Utility.validateIds(wrapper.request.Id, wrapper.dealacc.Id, (Id)badAccId, wrapper.cont.Id);
			} catch(Exception e){
				isException = true;
			}
		}
		Test.stopTest();
		Assert.isTrue(isException, 'should have thrown an exception');
	}

	@IsTest
	static void validateIdsTestBadContactId(){
		GC_INS_TestUtility.TestRequestWrapper wrapper = GC_INS_TestUtility.buildTestRequest();
		User testUser = GC_INS_TestUtility.generateTestUserForCountry('US');
		GC_INS_Utility.validateIds validIds;
		Boolean isException = false;
		Test.startTest();
		System.runAs(testUser){
			try{
				validIds = new GC_INS_Utility.validateIds(wrapper.request.Id, wrapper.dealacc.Id, wrapper.dealacc.Id, wrapper.cont.Id);
			} catch(Exception e){
				isException = true;
			}
		}
		Test.stopTest();
		Assert.isTrue(isException, 'should have thrown an exception');
	}
	
}