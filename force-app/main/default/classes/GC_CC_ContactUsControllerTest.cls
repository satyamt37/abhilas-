/**
 * @author  dbacher, salesforce.com
 * @date    8/9/18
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
 * 8/9/18      dbacher     
 */

@isTest
private class GC_CC_ContactUsControllerTest {

    static testMethod void testBehavior() {
        GC_TestUtil.createGPProperties();
        GP_TestData.createCountrySettingsForChina();

        Account account = GC_TestUtil.createCustomerAccount('00Z56700000');
        User user = GC_TestUtil.createUser(account);

        System.runAs(user){
            Test.startTest();

            GC_CC_ContactUsController.ContactUsData data = GC_CC_ContactUsController.initializeData(null);
            //System.assertEquals('deploymentJSURL', data.deploymentUrl);
            //System.assertEquals('chatEndpointURL', data.endpointUrl);
            //System.assertEquals('573290000000043', data.chatButtonId);
            //System.assertEquals('400-810-3322', data.supportPhone);

            Contact c = GC_CC_ContactUsController.getContact();
            System.assertEquals(user.ContactId, c.Id);

            Test.stopTest();
        }
    }
}