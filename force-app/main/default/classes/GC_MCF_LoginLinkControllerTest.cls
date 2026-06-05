@isTest
private class GC_MCF_LoginLinkControllerTest {
	
	@isTest static void testVariableInitialization() {
		insert new GP_Properties__c(name = 'Global_CWS_LoginMCF_URL', Long_Value__c = 'SomeLoginURL');

		Test.startTest();
		GC_MCF_LoginLinkController controller = new GC_MCF_LoginLinkController();
		controller.language = 'en_US';
		System.assertNotEquals(null, controller.getLoginLink());
		Test.stopTest();
	}
}