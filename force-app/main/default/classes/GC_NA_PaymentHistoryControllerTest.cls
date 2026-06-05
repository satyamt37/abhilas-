@isTest
private class GC_NA_PaymentHistoryControllerTest {

	@testSetup
	static void setupTestData(){
		GC_TestUtil.createTestDataCountry();
		CP_TestData.addWPSUrlForTests();
		CP_TestData.addPageGroupsForTests();
		CP_TestData.addWSSecurity_crenditials();//kjhb ALM 653 GIS datapower integration Nov 2015
	}
	static testMethod void testPayHistory() {
		Account a = GC_TestUtil.createCustomerAccount('TestAccount');
		User user = GC_TestUtil.createUSUser(a);
		Contract_c__c contract = GP_TestData.createTestPortalContract();
		GC_TestUtil.shareContractWithUser(contract.Id, user.Id);

		Test.startTest();
		Test.setMock(WebServiceMock.class, new CP_IL_ServiceMock());
		System.runAs(user){
			Contract_c__c controllerContract = GC_NA_PaymentHistoryController.getContractDetails(contract.Id);
			System.assertEquals(contract.Id, controllerContract.Id);
			System.assertNotEquals(null, GC_NA_PaymentHistoryController.getCountrySettings(Contract.Id));

			List < GC_NA_PaymentHistoryController.vsDecimalPayHistory > relatedPayments = GC_NA_PaymentHistoryController.getPayments(contract.Id);
			System.assertNotEquals(null, relatedPayments);
		}
		Test.stopTest();
	}
}