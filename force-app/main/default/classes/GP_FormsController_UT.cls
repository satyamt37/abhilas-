@isTest
private class GP_FormsController_UT {
    
    static testMethod void testLoadingForms() {
        
        User user = GP_Testdata.createTestPortalUser();
        GP_TestData.createCountrySettingsForChina();
        Test.startTest();
        
        System.RunAs(user){
        System.debug('user:'+userinfo.getUserType());           
        GP_FormsController fc = new GP_FormsController();
        fc.isLLUser = true;
        fc.isCAUser = false;
        fc.localeSelect ='zh_CN';
        fc.formLocale = 'zh_CN';
        fc.determineUserType();
        
        System.debug('fc.locDocumentOpts.size():'+fc.locDocumentOpts.size());
        System.debug('fc.attachments.size():'+fc.attachments.size());
        System.assertequals(1,fc.attachments.size());
        System.assertequals(2,fc.locDocumentOpts.size());
        }
        
        User user1 = GP_Testdata.createTestStandardUser('testGlobalUser');
        System.RunAs(user1){
        GP_FormsController fc = new GP_FormsController();
        System.debug('fc.locDocumentOpts.size():'+fc.locDocumentOpts.size());
        System.assertnotequals(2,fc.locDocumentOpts.size());
        }
        Test.stopTest();
        
        
    }
    
}