@isTest
private class TA_MQA_AccountCreateEditControllerTest {
	@TestSetup
	static void setupTestData() {
		CP_TestData.addPortalManagerOverageIDForTests();
		GC_TestUtil.createGPProperties();
		GC_TestUtil.createTestDataCountry();
		Account prospAccount = GC_TestUtil.createProspectAccount('Test Prospect');
	}

	public static testMethod void testGetAccountInfo() {
		User u = GC_TestUtil.createOEBSUser('mqaUser');
		Account a = [SELECT Id FROM Account LIMIT 1];
		GC_TestUtil.shareAccountWithUser(a.Id, u.Id);

		Test.startTest();
		System.runAs(u) {
			TA_MQA_AccountCreateEditController.AccountInfoWrapper accountInfo = TA_MQA_AccountCreateEditController.getAccountInfo(a.Id);
		}
		Test.stopTest();
	}

	public static testMethod void testAccountInfoWrapper() {
		TA_MQA_AccountCreateEditController.AccountInfoWrapper wrapper = new TA_MQA_AccountCreateEditController.AccountInfoWrapper(null);
		System.assertEquals('Business', wrapper.acc.Business_Type__c);
	}
}