@isTest
private class  GP_HeaderController_UT {
    
    static testMethod void testBanners()
    {
        User user = GP_Testdata.createTestPortalUser();
        User user1 = GP_Testdata.createTestPortalUser('zh_CN');
        GP_TestData.createCountrySettingsForChina();
        GP_TestData.addGPCountrySettingsForTests();
        Test.startTest();
        System.RunAs(user){
            GP_HeaderController gh = new GP_HeaderController();
            gh.label='test';
            gh.language='en_US';
            System.assertequals(2,gh.getBanners().size());
        }
        System.RunAs(user1){
            GP_HeaderController gh = new GP_HeaderController();
            System.assertequals(1,gh.getBanners().size());
        }
        
        Test.stopTest();
    }
}