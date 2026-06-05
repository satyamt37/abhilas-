/**
 * @description
 * Summary:      
 * Test Class:   
 *
 * @changes
 * -----------------------------------------------------------------------------
 * Date         Developer       Description
 * -----------------------------------------------------------------------------
 * 1/20/21      fusteeb         Initial
 */
@isTest
public class GC_FAQControllerTest {

    @testSetup
    static void testSetup(){
        GC_TestUtil.createGPProperties();
        GC_TestUtil.createTestDataCountry();
    }
    
    @isTest
    static void testPortalUser() {
		Account account = GC_TestUtil.createCustomerAccount('00Z56700000' + Math.random());
		User user = GC_TestUtil.createUSUser(account);
		
		Test.startTest();
		System.runAs(user) {
			System.assertEquals(true, GC_FAQController.getShowCatCard());
		}
		Test.stopTest();
	}

	@isTest
    static void testInternalUser() {
		User user = GC_TestUtil.createStandardUser('testInternal');

		Test.startTest();
		System.runAs(user) {
			System.assertEquals(false, GC_FAQController.getShowCatCard());
		}
		Test.stopTest();
	}
}