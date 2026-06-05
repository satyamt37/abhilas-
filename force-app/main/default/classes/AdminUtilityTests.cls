@isTest
private class AdminUtilityTests {
	static String locale = 'fr_CA';
	static final string helpCenterProfile = '00eA0000000h3yh';
	static final string BTProfile = '00eA0000000h28A';

	@isTest(SeeAllData=true)
	static void testEnvironment(){
		string userEnv = AdminUtility.getEnvironmentByUser();
		system.assertNotEquals(userEnv, null);
		
		string customEnv = AdminUtility.getEnvironmentByCustomSetting();
		system.assertNotEquals(customEnv, null);
		
		//Test to ensure both methods match.  If they don't, the custom setting needs to be updated
		// (although that should have been handled by the refresh reset from VisionLinkScheduler...)
		system.assertEquals(userEnv.toUpperCase(), customEnv);
	}
	
	
	static testMethod void testPopulateFedId(){
		User testUser = new User();
		testUser.LastName = 'tester';
		testUser.email = 'test.user@cat.com';
		testUser.alias = 'test';
		testUser.TimeZoneSidKey = 'America/Chicago';
		testUser.EmailEncodingKey = 'ISO-8859-1';
		testUser.ProfileId = '00eA0000000WhE0IAK';
		testUser.LanguageLocaleKey = 'en_US';
		testUser.LocaleSidKey = 'en_US';
		testUser.username = 'test.user@cat.com';
		testUser.FederationIdentifier = 'test.user@cat.com';
		insert testUser;
		
		//AdminUtility.populateFederationIds();
		
		testUser = [select FederationIdentifier from user where id = :testUser.id];
		
		//system.assertEquals(testUser.FederationIdentifier, 'Test.User@cat.com');
	}
	
	static testMethod void testGetStates(){
		AdminUtility.getAllStates();
	}
	
	static testMethod void testGetProvincesCA(){
		AdminUtility.getAllStatesAbbrev('CA');
		//AdminUtility.locale = 'fr_CA';
	}
	static testMethod void testGetStatesUS(){
		AdminUtility.getAllStatesAbbrev('US');
		//AdminUtility.locale = 'fr_CA';
	}
	static testMethod void testGetProvinces(){
		AdminUtility.getAllStatesAbbrevCA();
		//AdminUtility.locale = 'fr_CA';
	
	}
	
	static testMethod void testGetCurrentDate(){
		AdminUtility.getCurrentDate();
	}
	
	static testMethod void testFedIdError(){
		//Run as non-admin user with create user permissions (Help Center or BT profile)
		User runUser = [select id from user where isactive = true and 
			(profileId = :helpCenterProfile or profileId = :BTProfile) limit 1];
		System.runAs(runUser){
			User testUser = new User();
			testUser.LastName = 'tester';
			testUser.email = 'test.user@cat.com';
			testUser.alias = 'test';
			testUser.TimeZoneSidKey = 'America/Chicago';
			testUser.EmailEncodingKey = 'ISO-8859-1';
			testUser.ProfileId = '00eA0000000WhE0IAK';
			testUser.LanguageLocaleKey = 'en_US';
			testUser.LocaleSidKey = 'en_US';
			testUser.username = 'test.user@cat.com';
			
	        try{    
	            insert testUser;
	        }
	        catch(exception e){
	                system.debug(e.getcause());
	        }
			//Verify no record is created because federation id was not entered
			system.assertEquals(0, [select count() from user where id = :testUser.id]);
		}
	}
	/*
	static testMethod void regLegacyBatchTest(){
		//Tests the placeholder batch class we use occasionally
        
        VL_RegBatchTests.generateTestData('legacy');
        
        list<Asset__c> assets = new list<Asset__c>();
        Asset__c a = new Asset__c();
        a = [select id, name, serialNumber__c, SIM_Number__c, Contract_Number__r.Contract_Type__c, 
                            Contract_Number__r.Program_Type__c, source__c from asset__c where serialNumber__c = 'test3'];
        assets.add(a);
        test.startTest();
        
        zVL_RegBatchLegacy regBatch = new zVL_RegBatchLegacy();
        regBatch.assets = assets;            
        ID batchprocessid = database.executebatch(regBatch, 1);
        Test.stopTest();
    }
    */
}