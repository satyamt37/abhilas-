@isTest
private class GC_PrivacyControllerTest {
	
	@isTest 
	static void testGetCountry() {
		string country = GC_PrivacyController.getCountry('en_US');
		System.assert(country == 'US');
	}
	
	@isTest 
	static void testGetLoginCustomerNewURL() {
		//create custom setting
		GP_Properties__c globalRegUrl = new GP_Properties__c(Name = 'Global_Registeration_URL', Long_Value__c='https://register.cat.com/rs-webapp/rsInit.do?webAppName=CatGlobalFinancial&actionName=stdGlobalAccountVerificationFlow');
		insert globalRegUrl;

		string destinationURL = GC_PrivacyController.getLoginCustomerNewURL('en_US');
		system.assert(destinationURL != null);
	}
	
}