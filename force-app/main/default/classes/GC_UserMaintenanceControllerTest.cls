@isTest
private class GC_UserMaintenanceControllerTest {

	static testmethod void testGetLanguageList() {

		User testUser = GP_TestData.createTestPortalUser();
		System.runAs(testUser) {

			TA_Country__c countrySetting = new TA_Country__c();
			countrySetting.country_Code__c = testUser.Portal_Country__c;
			countrySetting.GP_Available_Language_Codes__c = 'en_US';
			insert countrySetting;

			List<GC_Utility.PicklistOption> languageList = GC_UserMaintenanceController.getLanguageList();
			system.assert(!languageList.isEmpty());

		}
	}

	static testmethod void testGetUserInfo() {

		User testUser = GP_TestData.createTestPortalUser();
		System.runAs(testUser) {

			GC_UserMaintenanceController.ResponseWrapper response = GC_UserMaintenanceController.getUserInfo();
			System.assertNotEquals(null, response.isSuccess);

		}
	}

	static testmethod void testRestForm() {

		User testUser = GP_TestData.createTestPortalUser();
		System.runAs(testUser) {

			GC_UserMaintenanceController.ResponseWrapper response = GC_UserMaintenanceController.resetForm();
			System.assert(response.isSuccess);

		}
	}

	static testmethod void testupdateUserInfo() {
		User testUser = GP_TestData.createTestPortalUser();
		System.runAs(testUser) {
			TA_Country__c countrySetting = new TA_Country__c();
			countrySetting.country_Code__c = testUser.Portal_Country__c;
			countrySetting.GP_Available_Language_Codes__c = 'en_US';
			countrySetting.GP_Currency_Code__c = 'USD';
			insert countrySetting;

			Test.startTest();
			User u = [
					select id, firstname, lastname, username, email, Portal_Challenge_Question__c,
							contactId, Portal_Locale__c, LocaleSidKey, Contact.MobilePhone, Portal_Country__c, Contact.Mobile_Country_Code__c,
                            Contact.Contact_Type__c, Contact.Role__c
					from User
					where id = :testUser.Id
			];
			GC_Utility.DetailedResponse response = GC_UserMaintenanceController.updateUserInfo(u.email, u, 'en_US', u.Contact.MobilePhone, u.Contact.Mobile_Country_Code__c, 'Manager');
			System.assert(response.isSuccess);
			Test.stopTest();
		}

	}
    static testmethod void testupdateUserInfoWithLocale() {
		User testUser = GP_TestData.createTestPortalUser();
        Contact c = [Select id,Contact_Type__c from Contact where email='testemail@cat.com' LIMIT 1];
        c.Contact_Type__c = 'Accounting';
        update c;
		System.runAs(testUser) {
			TA_Country__c countrySetting = new TA_Country__c();
			countrySetting.country_Code__c = testUser.Portal_Country__c;
			countrySetting.GP_Available_Language_Codes__c = 'en_US';
			countrySetting.GP_Currency_Code__c = 'USD';
			insert countrySetting;

			Test.startTest();
			User u = [
					select id, firstname, lastname, username, email, Portal_Challenge_Question__c,
							contactId, Portal_Locale__c, LocaleSidKey, Contact.MobilePhone, Portal_Country__c, Contact.Mobile_Country_Code__c,
                            Contact.Contact_Type__c, Contact.Role__c
					from User
					where id = :testUser.Id
			];
            try{
                GC_Utility.DetailedResponse response = GC_UserMaintenanceController.updateUserInfo(u.email, u, 'en_MX', u.Contact.MobilePhone, u.Contact.Mobile_Country_Code__c, 'Manager');
                System.assert(response.isSuccess);
                
                Test.stopTest();
            } catch(Exception ex){}
		}

	}
    
    
    static testmethod void testGetCustomerPortalUser() {
        Test.startTest();
        CP_testData.addPortalManagerOverageIDForTests();
        GP_Properties__c cp= new GP_Properties__c();
            cp.name = 'Portal Manager Overage ID';
            cp.value__c = 'test';
            insert cp;
        GC_UserMaintenanceController.GetCustomerPortalUser();
        Test.stopTest();
    }

    static testmethod void testGetDealerPortalUser() {
        Test.startTest();
        GP_TestData.createCountrySettingsForChina();
        GP_TestData.addPortalManagerOverageIDForTests();
        GP_TestData.addAllowedBranchCodesForTests();
        GP_TestData.addLVLSettingsForTests();
        
        User testUser = GP_TestData.createTestDealerUser();
        System.runAs(testuser) {
        	GC_UserMaintenanceController.getDealerPortalUser();
        }
        Test.stopTest();
    }

    static testmethod void getInternalPortalUser() {
        Test.startTest();
        User testUser = GP_TestData.createTestPortalUser();
        System.runAs(testUser) {
        	GC_UserMaintenanceController.getInternalPortalUser();
        }
        Test.stopTest();
    }
    
    
   	static testmethod void testGetInitializationData() {
		User testUser = GP_TestData.createTestPortalUser();
		System.runAs(testUser) {
			TA_Country__c countrySetting = new TA_Country__c();
			countrySetting.country_Code__c = testUser.Portal_Country__c;
			countrySetting.GP_Available_Language_Codes__c = 'en_US';
			countrySetting.GP_Currency_Code__c = 'USD';
			insert countrySetting;

			Test.startTest();
			
			GC_UserMaintenanceController.InitDataWrapper response = GC_UserMaintenanceController.getInitializationData();
			System.assert(response.countrySetting != null);
			Test.stopTest();
		}

	}
	static testmethod void testupdateUserInfoWithInvalidEmail() {
		User testUser = GP_TestData.createTestPortalUser();
		System.runAs(testUser) {
			User u = [
					select id, firstname, lastname, username, email, Portal_Challenge_Question__c,
							contactId, Portal_Locale__c, LocaleSidKey, Contact.MobilePhone, Portal_Country__c, Contact.Mobile_Country_Code__c,
                            Contact.Contact_Type__c, Contact.Role__c
					from User
					where id = :testUser.Id
			];
			u.email = 'invalidemail';

			try {
				GC_Utility.DetailedResponse response = GC_UserMaintenanceController.updateUserInfo('invalidemail', u, 'en_US', u.Contact.MobilePhone, u.Contact.Mobile_Country_Code__c, u.Contact.Role__c);
				System.assert(false, 'Should have been an error');
			}
			catch(Exception e){
				System.assert(e.getMessage() != null);
			}
		}

	}
    
    //Start new added for cover get Dependent picklist value
    static testmethod void testGetDependentPicklist() {
		User testUser = GP_TestData.createTestPortalUser();
		System.runAs(testUser) {
				 Map<String, List<String>> data = GC_UserMaintenanceController.getDependentPicklist();
                System.assert(data != null);
		}

	}
    // end new added for cover get Dependent picklist value
    
    static testmethod void testGetDependentPicklistValues() {
		User testUser = GP_TestData.createTestPortalUser();
		System.runAs(testUser) {
            Test.startTest();
			Map<String, List<GC_CA_Utility.RolePick>> data = GC_UserMaintenanceController.getDependentPicklistValues();
            System.assert(data != null);
            Test.stopTest();
		}
	}

	static testmethod void testGetSecuritySettingsURL() {
		List<B2C_Login__mdt> securityURLList = [SELECT value__c FROM B2C_Login__mdt WHERE DeveloperName = 'Profile_Edit_URL' LIMIT 1];
		String securityURL = securityURLList[0].value__c;
		User testUser = GP_TestData.createTestPortalUser();
		System.runAs(testUser){
			String userRunAsURL = GC_UserMaintenanceController.getSecuritySettingsURL();
			System.assertEquals(securityURL, userRunAsURL, 'URLs should match');
		}
	}
/*    
    static testmethod void testGetSettings() {
        TA_Country__c countryData;
		User testUser = GP_TestData.createTestPortalUser();
		System.runAs(testUser) {
            Test.startTest();
			countryData = GC_UserMaintenanceController.getSettings();
            System.assert(countryData != null);
            Test.stopTest();
		}
	}
    
    static testmethod void testGetInitializationData() {
        GC_UserMaintenanceController.InitDataWrapper initData;
		User testUser = GP_TestData.createTestPortalUser();
		System.runAs(testUser) {
            Test.startTest();
			initData = GC_UserMaintenanceController.getInitializationData();
            System.assert(initData != null);
            Test.stopTest();
		}
	}
*/
}