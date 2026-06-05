@isTest
private class GC_NA_AmortizationControllerTest {

	private static testMethod void testAmortizationController() {
		Account acc = new Account();
		acc.Name = 'Test Account';
		insert acc;
		
		CP_TestData.addLVLSettingsForTests();
        CP_TestData.addWPSUrlForTests();
        
        Contract_c__c contr = CP_TestData.createTestPortalContract();
        contr.Source__c = 'LEad';
        contr.Name = '12345';
        contr.Account__c = acc.Id;
        update contr;
        
        ApexPages.CurrentPage().getParameters().put('contractId',contr.id);
        Test.setMock(WebServiceMock.class, new CP_IL_AdvancedServiceMock());
		
		Test.startTest();
        GC_NA_AmortizationController obj = new GC_NA_AmortizationController();
		
		System.assertNotEquals(null, GC_NA_AmortizationController.getAmortizationSchedule(contr.Id));
		
		Test.stopTest();
	}

	static testMethod void testGetDateFormatUS() {
		Test.startTest();
		System.assertEquals('MM/dd/yyyy', GC_NA_AmortizationController.getDateFormat('en_us'));
		Test.stopTest();
	}

	static testMethod void testGetDateFormatMX() {
		Test.startTest();
		System.assertEquals('dd/MM/yyyy', GC_NA_AmortizationController.getDateFormat('es_mx'));
		Test.stopTest();
	}
}