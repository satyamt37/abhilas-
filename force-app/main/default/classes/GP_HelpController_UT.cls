@isTest
private class GP_HelpController_UT {
    
    static testMethod void test1()
    {
        User user = GP_Testdata.createTestPortalUser();
        GP_TestData.createCountrySettingsForChina();
        GP_TestData.addGPCountrySettingsForTests();
        Test.startTest();
        System.RunAs(user){
            GP_HelpController gh = new GP_HelpController();
            System.assertequals(true,gh.loggedIn);
        }
        Test.stopTest();
    }
}