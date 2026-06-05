/**
 * @author  dbacher, salesforce.com
 * @date    8/14/18
 * @group   
 *
 * @description
 * Summary:      
 * Test Class:   
 *
 * @changes
 * -----------------------------------------------------------------------------
 * Date         Developer           Description
 * -----------------------------------------------------------------------------
 * 8/14/18      dbacher             US298
 */
@isTest
private class GC_PreferencesControllerTest {

	static testMethod void testDisplayInventoryDeliveryOptions_China() {
		User user = GP_Testdata.createTestPortalUser();
		GP_TestData.createCountrySettingsForChina();

		System.runas(user){
			Test.startTest();
			System.assertEquals(true, GC_PreferencesController.displayInventoryDeliveryOptions());
			Test.stopTest();
		}
	}

	static testMethod void testDisplayInventoryDeliveryOptions_Brazil() {
		User user = GP_Testdata.createTestPortalUser_Brazil();
		GP_TestData.createCountrySettingsForBrazil();

		System.runas(user){
			Test.startTest();
			System.assertEquals(false, GC_PreferencesController.displayInventoryDeliveryOptions());
			Test.stopTest();
		}
	}
}