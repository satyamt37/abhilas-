@isTest
private class GC_FormsLWC_Controller_Test {

    @testSetup
    static void testSetup(){
        GC_TestUtil.createGPProperties();
        GC_TestUtil.createTestDataCountry();
    }
    
	static testMethod void testPortalUser() {
	
		Account account = GC_TestUtil.createCustomerAccount('00Z56700000' + Math.random());
		User user = GC_TestUtil.createUSUser(account);
		
		Test.startTest();
		System.runAs(user) {
			System.assertEquals('en_US', GC_FormsLWC_Controller.getLocale());
			System.assertNotEquals(0, GC_FormsLWC_Controller.getDocOptions().size());
			System.assertEquals(1, GC_FormsLWC_Controller.getAttachments('en_US').size());
            System.assertNotEquals(null, GC_FormsLWC_Controller.getContentDocument('en_US'));
			System.assertNotEquals(null, GC_FormsLWC_Controller.getTabNames());
            System.assertNotEquals(null, GC_FormsLWC_Controller.getFormFactor());
            System.assertNotEquals(null, GC_FormsLWC_Controller.getGtmInfo());
		}
		Test.stopTest();
	}
	//Kevin A added for zh_CN
	static testMethod void testInternalUser() {
		
		User user = GC_TestUtil.createStandardUser('testInternal');

		Test.startTest();
		System.runAs(user) {
			System.assertEquals('zh_CN', GC_FormsLWC_Controller.getLocale());
			System.assertNotEquals(0, GC_FormsLWC_Controller.getDocOptions().size());
            List<Attachment> con = GC_FormsLWC_Controller.getAttachments('zh_CN');
			System.assertEquals(1, GC_FormsLWC_Controller.getAttachments('zh_CN').size());
            System.assertNotEquals(null, GC_FormsLWC_Controller.getContentDocument('en_US'));
			System.assertNotEquals(null, GC_FormsLWC_Controller.getTabNames());
            System.assertNotEquals(null, GC_FormsLWC_Controller.getCategoryValues(con[0].Id).size());
            System.assertNotEquals(null, GC_FormsLWC_Controller.getFormFactor());
            System.assertNotEquals(null, GC_FormsLWC_Controller.getGtmInfo());
		}
		Test.stopTest();
	}
   
}