@isTest
private class GP_PreferencesController_UT {

    static testMethod void testShowLeaseLoanOptions() {
        User user = GP_TEstdata.createTestPortalUser();
        GP_TestData.createCountrySettingsForChina();
        System.runas(user){
        GP_PreferencesController controller = new GP_PreferencesController();
        system.assertEquals(false, controller.showLeaseLoanOptions);
        }
     }
     
    static testMethod void testShowComAcctNotification() {
        User user = GP_TEstdata.createTestPortalUser();
        GP_TestData.createCountrySettingsForChina();
        System.runas(user){
        GP_PreferencesController controller = new GP_PreferencesController();
        system.assertEquals(false, controller.showComAcctNotification);
        }
     }

    static testMethod void testContracts() {
        User user = GP_TEstdata.createTestPortalUser();
        GP_TestData.createCountrySettingsForChina();
        System.runas(user){
        GP_PreferencesController controller = new GP_PreferencesController();
        List<Contract_c__c> contracts = controller.contracts;
        system.assertEquals(0, contracts.size());
        }
     }
}