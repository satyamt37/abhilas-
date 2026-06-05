@isTest
private class GC_CC_ContractsControllerTest {

    @testSetup
    static void setup() {
        GC_TestUtil.createGPProperties();
        TA_Country__c country = GC_TestUtil.createTestDataCountry();

        Account account = GC_TestUtil.createCustomerAccount('00Z56700000' + Math.random());
        Contract_c__c contract = GC_TestUtil.createContract(account);
    }

    static testMethod void testGetContracts() {
		Test.startTest();
        List<GC_Utility.contractWrapper> cw;
        cw = GC_CC_ContractsController.getContracts(true);
        if(cw.size()>0){
            GC_CC_ContractsController.checkNavigate(cw[0].Id);
        }

        for(GC_Utility.contractWrapper c : cw)
            System.assert(c.Active_Assets>0, 'All contracts should be active');

        cw = GC_CC_ContractsController.getContracts(false);
        if(cw.size()>0){
            GC_CC_ContractsController.checkNavigate(cw[0].Id);
        }

        for(GC_Utility.contractWrapper c : cw)
            System.assert(c.Active_Assets==0, 'All contracts should be inactive');
		Test.stopTest();
	}

    static testMethod void getCountrySettingsTest() {
        Test.startTest();
        TA_Country__c results = GC_CC_ContractsController.getCountrySettings();
        System.assert(results != null);
        Test.stopTest();
    }
}