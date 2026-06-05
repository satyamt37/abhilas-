@isTest
private class GP_UserMaintController_UT {
     
    static testmethod void testRunAsPortalUser() {
        GP_TestData.addPortalManagerOverageIDForTests();
        
        System.runAs(GP_TestData.createTestPortalUser()){
        
            PageReference pageRef = Page.GP_UserMaintenance;        
            Test.setCurrentPage(pageRef);
            ApexPages.currentPage().getHeaders().put('USER-AGENT','Desktop');
            GP_UserMaintController controller = new GP_UserMaintController();
            controller.resetInfoForm();
            system.assertNotEquals(null, controller.user);
        }
    }
    
    
    @isTest(SeeAllData=true)
    static void testUpdateInfo() {
        Test.startTest();
        PageReference pageRef = Page.GP_UserMaintenance;        
        Test.setCurrentPage(pageRef);
        ApexPages.currentPage().getHeaders().put('USER-AGENT','Desktop');
        GP_UserMaintController controller = new GP_UserMaintController();
        Test.setMock(WebServiceMock.class, new GP_CWSDirectoryMock());

        controller.user.Portal_Challenge_Question__c = 'question';
        controller.hintAnswer = 'answer';
        controller.user.Email = 'email@email.com';
        controller.confirmEmail = 'email@email.com'; 
        controller.user.FirstName = 'fname';
        controller.user.LastName = 'lname';
        controller.updateInfo();
        
        list<ApexPages.Message> errMessages = ApexPages.getMessages();
        //system.assertEquals(ApexPages.Severity.CONFIRM, errMessages[0].getSeverity());
        //system.assertEquals(ApexPages.Severity.ERROR, errMessages[0].getSeverity());
        Test.stopTest();
    }
    
    static testMethod void testUpdateInfoFail() {
        GP_TestData.addPortalManagerOverageIDForTests();
        GP_TestData.addWPSUrlForTests();
        GP_TestData.createCountrySettingsForChina();
        User user = GP_TestData.createTestPortalUser();
        Test.startTest();
        System.runAs(user)
        {
        PageReference pageRef = Page.GP_UserMaintenance;        
        Test.setCurrentPage(pageRef);
        ApexPages.currentPage().getHeaders().put('USER-AGENT','Desktop');
        GP_UserMaintController controller = new GP_UserMaintController();
        List<SelectOption> temp = controller.primaryLocObject;
        //Bad e-mail
        controller.user.Portal_Challenge_Question__c = 'question';
        controller.hintAnswer = 'answer';
        controller.user.Email = 'email@email.com';
        controller.user.FirstName = 'fname';
        controller.user.LastName = 'lname';
        controller.updateInfo();
        list<ApexPages.Message> errMessages = ApexPages.getMessages();
        system.assertEquals(ApexPages.Severity.ERROR, errMessages[0].getSeverity());
        
        
        //Test callout failure (throw exception by attempting a normal callout)
        controller.confirmEmail = 'email@email.com';
        controller.updateInfo();
        errMessages = ApexPages.getMessages();
        system.assertEquals(ApexPages.Severity.ERROR, errMessages[1].getSeverity());
        }
        Test.stopTest();
    }
   
}