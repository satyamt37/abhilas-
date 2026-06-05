@isTest
private class GC_MCF_OCATabButtonControllerTest {

	static testmethod void testBaseUrlByCustomSetting() {
		insert new GP_Properties__c(name = 'Global_CWS_LoginMCF_URL', Long_Value__c = 'SomeLoginURL');

		GP_Properties__c customSetting = new GP_Properties__c(
				Name = GC_Utility.MYCATFINANCIAL_BASE_URL_KEY,
				Long_Value__c= 'http://test.site.com'
		);
		insert customSetting;

		GC_MCF_OCATabButtonController controller = new GC_MCF_OCATabButtonController();
		controller.language = 'en_US';
		controller.ocaRecordName = 'OCA-1234';
		controller.routeViaCWS = true;
		String link = controller.getOcaTabUrl();
        
		//System.assert(link.containsIgnoreCase('http://test.site.com'), link);
		System.assert(link.containsIgnoreCase('SomeLoginURL'), link);
	}

	static testmethod void testBaseUrlNonPortalContact() {
		insert new GP_Properties__c(name = 'Global_CWS_LoginMCF_URL', Long_Value__c = 'SomeLoginURL');

		GP_Properties__c customSetting = new GP_Properties__c(
				Name = GC_Utility.MYCATFINANCIAL_BASE_URL_KEY,
				Long_Value__c= 'http://test.site.com'
		);
		insert customSetting;

		Account a = GC_TestUtil.createCustomerAccount('Test Customer');
		Contact c = GC_TestUtil.createContact(a);

		GC_MCF_OCATabButtonController controller = new GC_MCF_OCATabButtonController();
		controller.language = 'en_US';
		controller.ocaRecordName = 'OCA-1234';
		controller.routeViaCWS = false;
		controller.currentContactId = c.Id;
		
		String link = controller.getOcaTabUrl();
        system.debug('link = ' + link);
		//System.assert(link.containsIgnoreCase('http://test.site.com'), link);
		System.assert(link.containsIgnoreCase('SomeLoginURL'), link);
	}

	static testmethod void testBaseUrlPortalContact() {
		insert new GP_Properties__c(name = 'Global_CWS_LoginMCF_URL', Long_Value__c = 'SomeLoginURL');

		GP_Properties__c customSetting = new GP_Properties__c(
				Name = GC_Utility.MYCATFINANCIAL_BASE_URL_KEY,
				Long_Value__c= 'http://test.site.com'
		);
		insert customSetting;

		Account a = GC_TestUtil.createCustomerAccount('Test Customer');
		User u = GC_TestUtil.createUser(a);

		GC_MCF_OCATabButtonController controller = new GC_MCF_OCATabButtonController();
		controller.language = 'en_US';
		controller.ocaRecordName = 'OCA-1234';
		controller.routeViaCWS = false;
		controller.currentContactId = u.ContactId;

		String link = controller.getOcaTabUrl();
		//System.assert(link.containsIgnoreCase('http://test.site.com'), link);
		System.assert(link.containsIgnoreCase('SomeLoginURL'), link);
	}

	static testmethod void testBaseUrlByNetwork() {
		insert new GP_Properties__c(name = 'Global_CWS_LoginMCF_URL', Long_Value__c = 'SomeLoginURL');

		GC_MCF_OCATabButtonController controller = new GC_MCF_OCATabButtonController();
		controller.language = 'en_US';
		controller.ocaRecordName = 'OCA-1234';
		controller.routeViaCWS = true;
		System.assert(controller.getOcaTabUrl() != null);
	}

}