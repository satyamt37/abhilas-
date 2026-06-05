@isTest
private class ModalPopupControllerTest {


	@IsTest
    public static void testModalPopupController(){
        user testAdminUser = CP_TestData.createTestInternalUser();
        System.runAs(testAdminUser){
            User u = [select id,GC_CookieConsent1__c ,GC_ConsentTime1__c FROM User Where id =: userInfo.getUserId()];
            system.assertequals(u.GC_CookieConsent1__c , false);
            system.assertequals(u.GC_ConsentTime1__c , null);
            test.startTest();
            ModalPopupController.updateCookieConsent('accepted');
            test.stopTest();
            User u1 = [select id,GC_CookieConsent1__c ,GC_ConsentTime1__c FROM User Where id =: userInfo.getUserId()];
            system.assertequals(u1.GC_CookieConsent1__c , true);
            system.assert(u1.GC_ConsentTime1__c != null);
        }
    }
    
    @IsTest
    public static void testModalPopupControllerDeclined(){
        user testAdminUser = CP_TestData.createTestInternalUser();
        System.runAs(testAdminUser){
            User u = [select id,GC_CookieConsent1__c ,GC_ConsentTime1__c FROM User Where id =: userInfo.getUserId()];
            system.assertequals(u.GC_CookieConsent1__c , false);
            system.assertequals(u.GC_ConsentTime1__c , null);
            test.startTest();
        
            ModalPopupController.updateCookieConsent('declined');
            test.stopTest();
            User u1 = [select id,GC_CookieConsent1__c ,GC_ConsentTime1__c FROM User Where id =: userInfo.getUserId()];
            system.assertequals(u1.GC_CookieConsent1__c , false);
        }
        
    }

	@IsTest
    public static void testCheckCookieConsent(){
        user testAdminUser = CP_TestData.createTestInternalUser();
        System.runAs(testAdminUser){
            User u = [select id,GC_CookieConsent1__c ,GC_ConsentTime1__c FROM User Where id =: userInfo.getUserId()];
            system.assertequals(u.GC_CookieConsent1__c , false);
            system.assertequals(u.GC_ConsentTime1__c , null);
        
            test.startTest();
            Boolean result = ModalPopupController.checkCookieConsent();
            test.stopTest();
            system.assertequals(result , true);
        }
    }
}