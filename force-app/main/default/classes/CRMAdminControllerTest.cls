@isTest
public with sharing class CRMAdminControllerTest {
	
	static testMethod void testCRMController(){
		CP_TestData.addLVLSettingsForTests();		
		PageReference pageRef = Page.crmAdmin;
        Test.setCurrentPage(pageRef);
        Test.startTest();
		CRMAdminController controller = new CRMAdminController();
		controller.checkRunning();
		system.AssertEquals(pageRef, controller.startDailyScheduler());
		system.AssertEquals(pageRef, controller.startHourlyScheduler());
		//system.AssertEquals(pageRef, controller.sendCANotify());
		
		//Set WPS setting to prod
		Admin_Setting__c wpsProp = new Admin_Setting__c();
		wpsProp.Name = 'WPS URL';
		wpsProp.text_value__c = 'https://fpdwsprd.cat.com/';
		insert wpsProp;
		
		VisionLink_Properties__c envProp = VisionLink_Properties__c.getInstance('Environment');
		envProp.text_value__c = 'PROD';
		update envProp;
		
		User u = CP_TestData.createTestAdminUser('testAdmin@cat.com.train');		
		
		system.runAs(u){
		
			system.assertEquals(true, controller.getIsSandboxRefreshed());
			system.assertEquals(false, controller.getIsProd());
			
			controller.resetSandboxRefresh();
			
			//Make sure wps URL is changed
			wpsProp = Admin_Setting__c.getInstance('WPS URL');
			boolean urlCheck = !(wpsProp.text_value__c.contains('prd'));
			system.assertEquals(true, urlCheck);
			
			//Make sure environment is changed
			envProp = VisionLink_Properties__c.getInstance('Environment');
			system.assertEquals('TRAIN', envProp.text_value__c);
			
			//Make sure controller now shows the sandbox refresh tasks are done
			system.assertEquals(false, controller.getIsSandboxRefreshed());
		}
		
		Test.stopTest();
		
		
		
		
	}

}