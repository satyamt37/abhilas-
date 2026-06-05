/**
 * test class for GC_CVA_Utilities
 */

@IsTest 
public with sharing class GC_CVA_UtilitiesTest {
	@IsTest 
	static void getSettingsTest(){
		String type1, type2, type3, subType1, subType2, subtype3, apexClass, apexClass2, apexClass3;
		Map<String, GC_CVA_Utilities.CustomSetting> settingsToTest = new Map<String, GC_CVA_Utilities.CustomSetting>();
		Map<String, GC_CVA_Setting__mdt> settings = GC_CVA_Setting__mdt.getAll();
		User testUser = GC_CVA_TestUtilities.generateTestUserForCountry('US');
		System.runAs(testUser){
			for(String name : settings.keySet()){
				GC_CVA_Setting__mdt setting = settings.get(name);
				if(setting.Type2__c!='Source Database'){
					if(String.isNotBlank(setting.ApexClass__c) && apexClass==null){
						type1 = setting.Type2__c;
						subType1 = setting.SubType__c;
						apexClass = setting.ApexClass__c;
					} else if(String.isBlank(setting.ApexClass__c) && type2==null){
						type2 = setting.Type2__c;
						subType2 = setting.SubType__c;
					}
				} else if(String.isBlank(type3) && setting.CountryCode__c==GC_CVA_TestUtilities.testCountry){
					type3 = setting.Type2__c;
					subtype3 = setting.SubType__c;
					apexClass3 = setting.ApexClass__c;
				}
				if(String.isNotBlank(type1) && String.isNotBlank(type2) && String.isNotBlank(type3) && String.isNotBlank(apexClass)){
					break;
				}
			}
			GC_CVA_Utilities.CustomSetting cs1 = new GC_CVA_Utilities.CustomSetting(type1, subType1, apexClass);
			GC_CVA_Utilities.CustomSetting cs2 = new GC_CVA_Utilities.CustomSetting(type2, subType2, apexClass2);
			GC_CVA_Utilities.CustomSetting cs3 = new GC_CVA_Utilities.CustomSetting(type3, subtype3, apexClass3);
			cs3.countryCode = GC_CVA_TestUtilities.testCountry;

			if(String.isNotBlank(type1) && String.isNotBlank(apexClass)){
				Assert.isNotNull(GC_CVA_Utilities.getSetting(type1, subType1, apexClass, null));
				settingsToTest.put('test1', cs1);
			}
			if(String.isNotBlank(type2)){
				List<String> type2Result = GC_CVA_Utilities.getSettingList(type2, subType2, apexClass2);
				Assert.isNotNull(type2Result);
				Assert.isFalse(type2Result.isEmpty());
				settingsToTest.put('test2', cs2);
			}
			if(String.isNotBlank(type3)){
				Assert.isNotNull(GC_CVA_Utilities.getSetting(type3, subType3, apexClass3));
				settingsToTest.put('test3', cs3);
			}
			if(!settingsToTest.isEmpty()){
				Map<String, List<String>> results = GC_CVA_Utilities.getSettings(settingsToTest);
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
	static void getSourceDBMapTest(){
		String apexClass;
		Map<String, GC_CVA_Setting__mdt> settings = GC_CVA_Setting__mdt.getAll();
		for(String name : settings.keySet()){
			GC_CVA_Setting__mdt setting = settings.get(name);
			if(setting.Type2__c=='Source Database' && String.isNotBlank(setting.ApexClass__c) && setting.CountryCode__c==GC_CVA_TestUtilities.testCountry){
				apexClass = setting.ApexClass__c;
				break;
			}
		}
		if(String.isNotBlank(apexClass)){
			Map<String, List<String>> result = GC_CVA_Utilities.getSourceDBMap(apexClass);
			Assert.isFalse(result.isEmpty());
		}
	}

    @IsTest
	static void testGetUserInfo(){
		List<User> testDealers = GC_CVA_TestUtilities.generateUnisonDealers(2);
        GC_CVA_TestUtilities.assignMcfCvaOperatorPermissionSet(testDealers[0].Id);
        GC_CVA_TestUtilities.assignMcfCvaOperatorPermissionSet(testDealers[1].Id);
		GC_CVA_Utilities.GC_CVA_UserInfo testDealer;
		GC_CVA_Utilities.GC_CVA_UserInfo testInternal;
		System.runAs(testDealers[0]){
			testDealer = GC_CVA_Utilities.getUserInfo();
		}
		testInternal = GC_CVA_Utilities.getUserInfo();
		Assert.isTrue(testDealer.isDealer);
		Assert.isFalse(testInternal.isDealer);
	}

	
	@IsTest
	static void generateConditionalTest(){
		Map<String, Boolean> conditionals = new Map<String, Boolean>{
			'Case_Description__c=>Fred' => true,
			'CreatedDate=>2020-12-30T00:00:00' => true,
			'CreatedDate=>2020-12-30' => true,
			'CreatedDate=>12/10/2020' => true,
			'CreatedDate=>13/333/2321' => false,
			'Start_Date__c=>2020-12-30' => true,
			'Start_Date__c=>12/10/2020' => true,
			'Start_Date__c=>13/333/2321' => false, 
			'Amount__c=>20.30' => true,
			'Amount__c=>Bogus' => false,
			'IsClosedOnCreate=>true' => true,
			'IsClosedOnCreate=>false' => true,
			'IsClosedOnCreate=>1' => true,
			'IsClosedOnCreate=>0' => true,
			'IsClosedOnCreate=>blah' => false,
			'CVA_Fulfillment_Target_Hours__c=>19' => true,
			'CVA_Fulfillment_Target_Hours__c=>Bogus' => false
		};
		Map<String, Schema.SObjectField> fieldMap = Case.getSObjectType().getDescribe().fields.getMap();
		for(String condition : conditionals.keySet()){
			String fieldName = condition.substringBefore('=>').trim();
			String value = condition.substringAfter('=>').trim();
			String fieldType = fieldMap.get(fieldName.toLowerCase()).getDescribe().getType().name().toLowerCase();
			Boolean expected = conditionals.get(condition);
			String conditional = GC_CVA_Utilities.generateConditional(fieldName, fieldType, value);
			Boolean actual = String.isNotBlank(conditional);
            Assert.areEqual(expected, actual);
		}
		Object integerTest = GC_CVA_Utilities.getSfdcValue('integer', '21');
		Assert.isInstanceOfType(integerTest, Integer.class);
	}

	@IsTest 
	static void testIsSandbox(){
		Boolean isSandbox = [SELECT Id, IsSandbox FROM Organization WITH USER_MODE LIMIT 1].IsSandbox ;
		Assert.areEqual(isSandbox, GC_CVA_Utilities.isSandbox());
	}

	@IsTest
	static void testIsCvaUser(){
		List<User> dealers = GC_CVA_TestUtilities.generateUnisonDealers(1);
		Boolean isCvaUser = false;
		System.runAs(dealers[0]){
			isCvaUser = GC_CVA_Utilities.isCvaUser();
			Assert.isFalse(isCvaUser);
		}
        GC_CVA_TestUtilities.assignMcfCvaOperatorPermissionSet(dealers[0].Id);
		System.runAs(dealers[0]){
			isCvaUser = GC_CVA_Utilities.isCvaUser();
			Assert.isTrue(isCvaUser);
		}
	}

	@IsTest 
	static void createNewCaseTest() {
		User thisUser = [ select Id from User where Id = :UserInfo.getUserId()];
		Group gp;
		Id recordTypeId = Case.getSObjectType().getDescribe().getRecordTypeInfosByDeveloperName().get('Customer_Services').getRecordTypeId();
	   
		gp = insertnewGroup();
		GP_TestData.createCountrySettingsForChina();
		List<User> dealers = GC_CVA_TestUtilities.generateUnisonDealers(1);
		User user1 = dealers[0];
		System.runAs ( thisUser ) {
			user1.Country = 'CN';
			user1.Portal_Country__c = 'CN';
			update user1;
			GP_TestData.updateSeuportedObjectForQueue(gp);  
		}
        User testUser = GC_CVA_TestUtilities.generateTestUserForCountry('US');
        testUser.FPD_Division__c = 'CFAS';
        testUser.FPD_Office__c = 'Americas';
        testUser.Country = 'CN';
        testUser.Country__c = 'CN';
        update testUser;
		GC_CVA_TestUtilities.assignMcfCvaOperatorPermissionSet(testUser.Id);
		System.runAs(testUser){
			Test.startTest();
			GC_CVA_Utilities.CVACaseRecord caseRecord = new GC_CVA_Utilities.CVACaseRecord();
			caseRecord.subject = 'Subject';
			caseRecord.caseType = System.Label.GC_CVA_Dealer_CVA_Request;
			caseRecord.subType = System.Label.GC_CVA_Quotes_SubType;
			caseRecord.description = 'Description Test';
			caseRecord.owner = 'TEST-TEST';
			caseRecord.recordTypeId = recordTypeId;
			String response = GC_CVA_Utilities.createNewCase(caseRecord);
			caseRecord.owner = 'TEST-TEST-FAKE';
			String response2 = GC_CVA_Utilities.createNewCase(caseRecord);
			Test.stopTest();
			Assert.areEqual('success', response.toLowerCase());
			Assert.areEqual('failed', response2.toLowerCase());
		}
	}

	@IsTest
	static void getCountrySettingTest(){
		User thisUser = [ select Id from User where Id = :UserInfo.getUserId()];
        
        insertnewTACountry();
        
		//GP_TestData.createCountrySettingsForChina();
		List<User> dealers = GC_CVA_TestUtilities.generateUnisonDealers(1);
		User user1 = dealers[0];
		Object result;
		System.runAs ( thisUser ) {
			user1.Country = 'US';
			user1.Portal_Country__c = 'US';
			update user1;
		}
		System.runAs(user1){
			result = GC_CVA_Utilities.getCFASShippingNumber();
		}
		Assert.areEqual('1234', result);
	}

	@IsTest
	static void isFeatureActiveTest(){
		List<GC_CVA_Feature_Active__c> testSettings = new List<GC_CVA_Feature_Active__c>();
		testSettings.add(
			new GC_CVA_Feature_Active__c(
				Name = 'Test_Setting1',
				Active__c = true
			)
		);
		testSettings.add(
			new GC_CVA_Feature_Active__c(
				Name = 'Test_Setting2',
				Active__c = false
			)
		);
		insert testSettings;
		Test.startTest();
            List<String> features = new List<String>{
                'Test_Setting1', 'Test_Setting2', 'Test_Setting3'
            };
            Map<String, Boolean> results = GC_CVA_Utilities.areFeaturesActive(features);
		Test.stopTest();
		Assert.isTrue(results.get('Test_Setting1'));
		Assert.isFalse(results.get('Test_Setting2'));
		Assert.isFalse(results.get('Test_Setting3'));
	}

	@IsTest
	static void secureSaveTest(){
		List<User> dealers = GC_CVA_TestUtilities.generateUnisonDealers(1);
		User testDealer = [SELECT Id, AccountId, ContactId FROM User WHERE Id = :dealers[0].Id LIMIT 1];
		Id aftermarketProspectRecordTypeId = Account.getSObjectType().getDescribe().getRecordTypeInfosByDeveloperName().get('Aftermarket_Prospect_Account_Type').getRecordTypeId();
		Id contractRecordTypeId = Contract_c__c.getSObjectType().getDescribe().getRecordTypeInfosByDeveloperName().get('Aftermarket_Contract_Record_Type').getRecordTypeId();
		GC_CVA_TestUtilities.assignMcfCvaOperatorPermissionSet(testDealer.Id);
		Test.startTest();
		System.runAs(testDealer){
			Account testAccount = new Account(
				Name = 'Test Aftermarket Prospect1',
				CurrencyIsoCode = 'USD',
				RecordTypeId = aftermarketProspectRecordTypeId,
				CreatedById = testDealer.Id,
				OwnerId = testDealer.Id
			);
			GC_CVA_Utilities.SecureSave ssv = new GC_CVA_Utilities.SecureSave();
			GC_CVA_Utilities.SecureSave ssv2 = new GC_CVA_Utilities.SecureSave(System.AccessLevel.SYSTEM_MODE);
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

    
     @isTest
    public static void testGetTemporaryShareValidInputs() {
        // Arrange: Set up necessary mock data
        String testSObjectName = 'Account';
        String testRecordType = 'Business_Account';
        
        try {
            // Act: Invoke method with invalid record type
             GC_CVA_Utilities.getTemporaryShare(testSObjectName, testRecordType);
            System.assert(false, 'Exception should be thrown for invalid record type');
        } catch (Exception e) {
            // Assert: Validate expected exception
            System.assertEquals('Please provide a valid record type developer name.', e.getMessage());
        }
         
    }

    @isTest
    public static void testGetTemporaryShareInvalidSObject() {
        // Arrange: Provide an invalid sObject name
        String invalidSObjectName = 'InvalidObject';
        String testRecordType = 'Business_Account';
        
        try {
            // Act: Invoke method with invalid sObject
             GC_CVA_Utilities.getTemporaryShare(invalidSObjectName, testRecordType);
            System.assert(false, 'Exception should be thrown for invalid sObject');
        } catch (Exception e) {
            // Assert: Validate expected exception
            System.assertEquals('Please provide a valid sObject name', e.getMessage());
        }
    }

    @isTest
    public static void testGetTemporaryShareInvalidRecordType() {
        // Arrange: Provide an invalid record type
        String testSObjectName = 'Account';
        String invalidRecordType = 'InvalidRecordType';
        
        try {
            // Act: Invoke method with invalid record type
             GC_CVA_Utilities.getTemporaryShare(testSObjectName, invalidRecordType);
            System.assert(false, 'Exception should be thrown for invalid record type');
        } catch (Exception e) {
            // Assert: Validate expected exception
            System.assertEquals('Please provide a valid record type developer name.', e.getMessage());
        }
    }
    
	@IsTest
	static void getTemporaryShareTest(){
		GC_CVA_Temporary_Share__mdt testRecordFull;
		GC_CVA_Temporary_Share__mdt testRecordCountry;
		GC_CVA_Temporary_Share__mdt testRecordSource;
		Map<String, Object> testResultsFull;
		Map<String, Object> testResultsCountry;
		Map<String, Object> testResultsSource;
		for(GC_CVA_Temporary_Share__mdt rec : [
			SELECT Id, sObject__c, RecordType__c, Country__c, Country_Field__c, Source_Database__c, Source_Database_Field__c
			FROM GC_CVA_Temporary_Share__mdt
		]){
			if(rec.Country__c=='US' && rec.Country_Field__c!=null){
				if(rec.Source_Database__c!=null && rec.Source_Database_Field__c!=null){
					if(testRecordFull==null){
						testRecordFull = rec;
						continue;
					}
				}
				if(testRecordCountry==null){
					testRecordCountry = rec;
				}
			} else if(rec.Source_Database__c!=null && rec.Source_Database_Field__c!=null){
				if(testRecordSource==null){
					testRecordSource = rec;
				}
			}
		}
		User testUser = GC_CVA_TestUtilities.generateTestUserForCountry('US');
		Test.startTest();
		System.runAs(testUser){
			if(testRecordFull!=null){
				testResultsFull = GC_CVA_Utilities.getTemporaryShare(testRecordFull.sObject__c, testRecordFull.RecordType__c).bindMap;
			} else {
				if(testRecordCountry!=null){
					testResultsCountry = GC_CVA_Utilities.getTemporaryShare(testRecordCountry.sObject__c, testRecordCountry.RecordType__c).bindMap;
				}
				if(testRecordSource!=null){
					testResultsSource = GC_CVA_Utilities.getTemporaryShare(testRecordSource.sObject__c, testRecordSource.RecordType__c).bindMap;
				}
			}
			try{
				GC_CVA_Utilities.getTemporaryShare('NotAnObject', null);
				Assert.fail('this call should fail');
			} catch(Exception e){
				Assert.isInstanceOfType(e, GC_CVA_Utilities.GC_CVA_Exception.class);
				Assert.areEqual(GC_CVA_Utilities.TEMP_SHARE_FAIL_INVALID_SOBJECT, e.getMessage());
			}
			try{
				GC_CVA_Utilities.getTemporaryShare('Account', 'NotARecordType');
				Assert.fail('this call should fail');
			} catch(Exception e){
				Assert.isInstanceOfType(e, GC_CVA_Utilities.GC_CVA_Exception.class);
				Assert.areEqual(GC_CVA_Utilities.TEMP_SHARE_FAIL_INVALID_RECTYPE, e.getMessage());
			}
		}
		Test.stopTest();
		String testCountryField;
		String testCountryField0;
		if(testRecordFull!=null){
			testCountryField = testRecordFull.Country_Field__c;
			testCountryField0 = testCountryField + '0';
			Assert.isNotNull(testResultsFull);
			Assert.isTrue(testResultsFull.containsKey(testCountryField) || testResultsFull.containsKey(testCountryField0));
			Assert.isTrue(testResultsFull.get(testCountryField)!=null || testResultsFull.get(testCountryField0)!=null);
		} else {
			if(testRecordCountry!=null){
				testCountryField = testRecordCountry.Country_Field__c;
				testCountryField0 = testCountryField + '0';
				Assert.isNotNull(testResultsCountry);
				Assert.isTrue(testResultsCountry.containsKey(testCountryField) || testResultsCountry.containsKey(testCountryField0));
				Assert.isTrue(testResultsCountry.get(testCountryField)!=null || testResultsCountry.get(testCountryField0)!=null);
			}
			if(testRecordSource!=null){
				testCountryField = testRecordSource.Source_Database_Field__c;
				testCountryField0 = testCountryField + '0';
				Assert.isNotNull(testResultsSource);
				Assert.isTrue(testResultsSource.containsKey(testCountryField) || testResultsSource.containsKey(testCountryField0));
				Assert.isTrue(testResultsSource.get(testCountryField)!=null || testResultsSource.get(testCountryField0)!=null);
			}
		}
	}

	@IsTest
	static void getUserCountryTest(){
		User testUser = GC_CVA_TestUtilities.generateTestUserForCountry(GC_CVA_Utilities.DEFAULT_COUNTRY);
		String country;
		Test.startTest();
		System.runAs(testUser){
			country = GC_CVA_Utilities.getUserCountry(null);
		}
		Test.stopTest();
		Assert.areEqual(GC_CVA_Utilities.DEFAULT_COUNTRY, country);
	}
    @IsTest 
	static void createNewAndAssingFPDdivision() {
		User thisUser = [ select Id from User where Id = :UserInfo.getUserId()];
		Group gp;
		Id recordTypeId = Case.getSObjectType().getDescribe().getRecordTypeInfosByDeveloperName().get('Customer_Services').getRecordTypeId();
	   
		gp = insertnewGroup();
		GP_TestData.createCountrySettingsForChina();
		List<User> dealers = GC_CVA_TestUtilities.generateUnisonDealers(1);
		User user1 = dealers[0];
		System.runAs ( thisUser ) {
			user1.Country = 'CN';
			user1.Portal_Country__c = 'CN';
			update user1;
			GP_TestData.updateSeuportedObjectForQueue(gp);  
		}
        User testUser = GC_CVA_TestUtilities.generateTestUserForCountry('US');
        // Setting FPD Division to FPD to check is changed to CFAS
        testUser.FPD_Division__c = 'FPD';
        testUser.FPD_Office__c = 'Americas';
        testUser.Country = 'CN';
        testUser.Country__c = 'CN';
        update testUser;
		GC_CVA_TestUtilities.assignMcfCvaOperatorPermissionSet(testUser.Id);
		System.runAs(testUser){
			Test.startTest();
			GC_CVA_Utilities.CVACaseRecord caseRecord = new GC_CVA_Utilities.CVACaseRecord();
			caseRecord.subject = 'Subject';
			caseRecord.caseType = System.Label.GC_CVA_Dealer_CVA_Request;
			caseRecord.subType = System.Label.GC_CVA_Quotes_SubType;
			caseRecord.description = 'Description Test';
			caseRecord.owner = 'TEST-TEST';
			caseRecord.recordTypeId = recordTypeId;
			String response = GC_CVA_Utilities.createNewCase(caseRecord);
            GC_CVA_Utilities.getUsStates();
			Test.stopTest();
			
            // query case and assert for FPD division is CFAS
            System.debug('response:'+response);
            List<Case> caseList = [SELECT Id, FPD_Division__c FROM Case LIMIT 1];
            if (caseList.size() > 0) {
                Case c = caseList[0];
                Assert.areEqual('CFAS', c.FPD_Division__c);
            }
		}
	}
    
     public static Ta_Country__c insertnewTACountry(){
    Ta_Country__c countrysettings = new TA_Country__c();
        countrysettings.Country_Code__c ='US';
        countrysettings.GP_Available_Language_Codes__c  ='en_US;';
        countrysettings.GP_Date_Format__c   = 'MM/dd/yyyy';
        countrysettings.TA_Locale__c = 'en_US';
        countrysettings.GP_Currency_Code__c ='USD';
        countrysettings.GP_Operating_Unit__c    = 'US_CFAS_OU';
        countrysettings.GP_Primary_OU_Code__c   = 'US';
        countrysettings.Source_DB__c = 'US';
        countrysettings.CFAS_Shipping_Number__c ='1234';
        insert  countrysettings;
         
        return countrysettings;
     }
    public static Group insertnewGroup(){
            Group gp = new Group();
            gp.type='Queue';
            gp.name = 'NABC-CUSTREL';
            gp.DeveloperName = 'TEST_TEST';
            gp.DoesIncludeBosses = true;
            gp.DoesSendEmailToMembers = false;
            gp.Email ='nabc.customerservice@cat.com.train';
            insert gp;
            return  gp;
        }
}