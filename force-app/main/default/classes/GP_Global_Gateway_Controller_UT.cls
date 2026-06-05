@isTest
private class GP_Global_Gateway_Controller_UT {
    
    static testMethod void testmethod1() {
        GP_TestData.addPortalManagerOverageIDForTests();
        GP_TestData.createCountrySettingsForChina();
        User user = GP_TestData.createTestPortalUser();
                insert new GP_Properties__c (name = 'GP_NARedirectionURL',Long_Value__c ='http://catfinancialna.force.com/');

        insert new GP_CountrySettings__c(name = 'CHINA',GP_Region__c='Asia', GP_EmailID__c = 'test@cat.com', GP_Contact_Info__c='615-111-1111');
        insert new GP_CountrySettings__c(name = 'con1',GP_Region__c='Europe', GP_EmailID__c = 'test@cat.com', GP_Contact_Info__c='615-111-1111');
        insert new GP_CountrySettings__c(name = 'con2',GP_Region__c='South America', GP_EmailID__c = 'test@cat.com', GP_Contact_Info__c='615-111-1111');
        insert new GP_CountrySettings__c(name = 'con3',GP_Region__c='North America', GP_EmailID__c = 'test@cat.com', GP_Contact_Info__c='615-111-1111');
        insert new GP_CountrySettings__c(name = 'con4',GP_Region__c='Central America & Caribbean', GP_EmailID__c = 'test@cat.com', GP_Contact_Info__c='615-111-1111');
        System.runas(user){
            PageReference pageRef = Page.GP_Home;        
            Test.setCurrentPage(pageRef);
            Cookie localeCookie = new Cookie('localeCookie', 'zh_CN', null, 1999990000, false);
            pageRef.setCookies(new Cookie[]{localeCookie});
            pageRef.getParameters().put('redirect','true');     
            Test.setCurrentPage(pageRef);
            GP_Global_Gateway_Controller ggc = new GP_Global_Gateway_Controller();
            PageReference pageRef1 = ggc.checkForCookie();
            System.debug('URl:'+pageRef1.getURL());
            System.assertequals('/apex/gp_login',pageRef1.getURL());
            //System.debug('ggc.checkForCookie:'+ggc.checkForCookie());
        }
    }
    
    static testMethod void testmethod2() {
        GP_TestData.addPortalManagerOverageIDForTests();
        GP_TestData.createCountrySettingsForChina();
        User user = GP_TestData.createTestPortalUser();
        insert new GP_Properties__c (name = 'GP_NARedirectionURL',Long_Value__c ='http://catfinancialna.force.com/');

        insert new GP_CountrySettings__c(name = 'CHINA',GP_Region__c='Asia', GP_EmailID__c = 'test@cat.com', GP_Contact_Info__c='615-111-1111');
        insert new GP_CountrySettings__c(name = 'con1',GP_Region__c='Europe', GP_EmailID__c = 'test@cat.com', GP_Contact_Info__c='615-111-1111');
        insert new GP_CountrySettings__c(name = 'con2',GP_Region__c='South America', GP_EmailID__c = 'test@cat.com', GP_Contact_Info__c='615-111-1111');
        insert new GP_CountrySettings__c(name = 'con3',GP_Region__c='North America', GP_EmailID__c = 'test@cat.com', GP_Contact_Info__c='615-111-1111');
        insert new GP_CountrySettings__c(name = 'con4',GP_Region__c='Central America & Caribbean', GP_EmailID__c = 'test@cat.com', GP_Contact_Info__c='615-111-1111');
        System.runas(user){
            PageReference pageRef = Page.GP_Home;        
            Test.setCurrentPage(pageRef);
            GP_Global_Gateway_Controller ggc = new GP_Global_Gateway_Controller();
            System.assertequals(null,ggc.checkForCookie());
            
        }
    }
    
}