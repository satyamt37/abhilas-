/**
 * @author  dbacher, salesforce.com
 * @date    10/2/18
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
 * 10/2/18      dbacher 
 * 1/12/20      fusteeb           Add getCatCardAttachments() and move testSetup
 */

@isTest
private class GC_FormsControllerTest {

    @testSetup
    static void testSetup(){
        GC_TestUtil.createGPProperties();
        GC_TestUtil.createTestDataCountry();
    }
    
	static testMethod void testPortalUser() {
		/*GC_TestUtil.createGPProperties();
		GC_TestUtil.createTestDataCountry();*/
		Account account = GC_TestUtil.createCustomerAccount('00Z56700000' + Math.random());
		User user = GC_TestUtil.createUSUser(account);
		
		Test.startTest();
		System.runAs(user) {
			System.assertEquals('en_US', GC_FormsController.getLocale());
			System.assertNotEquals(0, GC_FormsController.getDocOptions().size());
			System.assertEquals(1, GC_FormsController.getAttachments('en_US').size());
            System.assertEquals(1, GC_FormsController.getCatCardAttachments('en_US').size());
		}
		Test.stopTest();
	}

	static testMethod void testInternalUser() {
		/*GC_TestUtil.createGPProperties();
		GC_TestUtil.createTestDataCountry();*/
		User user = GC_TestUtil.createStandardUser('testInternal');

		Test.startTest();
		System.runAs(user) {
			System.assertEquals('zh_CN', GC_FormsController.getLocale());
			System.assertNotEquals(0, GC_FormsController.getDocOptions().size());
			System.assertEquals(1, GC_FormsController.getAttachments('zh_CN').size());
            System.assertEquals(1, GC_FormsController.getCatCardAttachments('zh_CN').size());
		}
		Test.stopTest();
	}
}