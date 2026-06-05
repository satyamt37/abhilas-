/**
 * @author  dbacher, salesforce.com
 * @date    8/23/18
 * @group   
 *
 * @description
 * Summary:      Tests GC_GlobalContactController
 * Test Class:   
 *
 * @changes
 * -----------------------------------------------------------------------------
 * Date         Developer           Description
 * -----------------------------------------------------------------------------
 * 8/23/18      dbacher             US280
 */

@isTest
private class GC_GlobalContactControllerTest {

	static testMethod void testBehavior() {
		GP_TestData.addGPCountrySettingsForTests();

		Test.startTest();
		List<GC_GlobalContactController.GlobalContactWrapper> contactWrappers = GC_GlobalContactController.getContactInfo();
		System.assertEquals(1, contactWrappers.size());
		Test.stopTest();
	}
}