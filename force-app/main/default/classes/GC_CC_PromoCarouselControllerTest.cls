@isTest
private class GC_CC_PromoCarouselControllerTest {
	
	static testMethod void testGetBanners()
    {
        User user = GP_Testdata.createTestPortalUser();
        User user1 = GP_Testdata.createTestPortalUser('zh_CN');
        GP_TestData.createCountrySettingsForChina();
        GP_TestData.addGPCountrySettingsForTests();

        Test.startTest();
        System.RunAs(user){
            List<GC_CC_PromoCarouselController.GC_Banner> banners = GC_CC_PromoCarouselController.getBanners(null, null);
            System.assertequals(2,banners.size());
        }
        System.RunAs(user1){
             List<GC_CC_PromoCarouselController.GC_Banner> banners = GC_CC_PromoCarouselController.getBanners(null, null);
            System.assertequals(1,banners.size());
        }
        
        Test.stopTest();
    }	
	
}