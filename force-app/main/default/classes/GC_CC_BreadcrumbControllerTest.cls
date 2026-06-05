/**
 * @author  dbacher, salesforce.com
 * @date    6/29/18
 * @group   
 *
 * @description
 * Summary:
 *
 * @changes
 * -----------------------------------------------------------------------------
 * Date         Developer           Description
 * -----------------------------------------------------------------------------
 * 6/29/18      dbacher             Initial Creation (US321)
 */

@isTest
private class GC_CC_BreadcrumbControllerTest {
    @testSetup
	static void setup() {
		GC_TestUtil.createGPProperties();
		GC_TestUtil.createTestDataCountry();
		GP_TestData.addLVLSettingsForTests();
		GP_TestData.addPageGroupsForTests();
	}

	static testMethod void testGetBreadcrumbs() {
		List<GC_CC_BreadcrumbController.Breadcrumb> breadcrumbs;
        
        Account testAccount = GC_TestUtil.createCustomerAccount('XX Test Account');
		User testCustomer = GC_TestUtil.createUser(testAccount);

		System.runAs(testCustomer) {
		Test.startTest();

            // get just the home link
            breadcrumbs = GC_CC_BreadcrumbController.getBreadcrumbs(null);
            System.assertEquals(1, breadcrumbs.size());
    
            // get the help link
            breadcrumbs = GC_CC_BreadcrumbController.getBreadcrumbs('gc-help');
            System.assertEquals(2, breadcrumbs.size());
    
            // get the contract detail link
            breadcrumbs = GC_CC_BreadcrumbController.getBreadcrumbs('contract-c');
            System.assertEquals(3, breadcrumbs.size());
        }
	}
}