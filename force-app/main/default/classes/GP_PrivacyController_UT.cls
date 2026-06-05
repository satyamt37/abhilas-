@isTest(seeAllData=false)
public with sharing class GP_PrivacyController_UT{
    
    static testMethod void testMethod1(){
        GP_TestData.addPortalManagerOverageIDForTests();
        GP_TestData.addPageGroupsForTests();
        User user = GP_TEstData.createTestPortalUser();
        GP_TEstData.createCountrySettingsForChina();
        GP_TestData.addLVLSettingsForTests();
        GP_Utility.getLocale();
        GP_Utility.getCountry();
//        GP_Utility.getCountrySettings();  
        Contract_c__c fallbackContract = GP_TestData.createTestPortalContract();
        GP_Session_Data__c sessionCont = GP_Session_Data__c.getInstance();
        sessionCont.Last_Contract_ID__c = fallbackContract.Id;
        upsert sessionCont;
        insert new Admin_Setting__c(name = 'Registeration_URL', text_value__c = '00eA0000000WhE0IAK'); 
        PageReference pageRef = Page.GP_OpenItemDetails;
        pageRef.getParameters().put('contractId', 'fakeid');
        Test.setCurrentPage(pageRef);   
        System.runAs(user){
        GP_PrivacyController controller = new GP_PrivacyController();
        Test.startTest();
        Cookie localeCookie = new Cookie('localeCookie', 'en_test_test', null, 1999990000, false);

       ApexPages.currentPage().setCookies(new Cookie[]{localeCookie});
       ApexPages.currentPage().getHeaders().put('Accept-Language','en-ca');
       ApexPages.currentPage().getHeaders().put('Accept-Language','en-AU');  

        controller.language = 'zh_CN';
        controller.localeSelect = 'CN';
        controller.pageLocale = 'test';
        controller.loginCustomerNew();
        controller.storeLocaleCookie();              
        
        
        pageRef.getParameters().put('contractId', '');
        Test.setCurrentPage(pageRef);
        controller = new GP_PrivacyController();
        }
        Test.stopTest();
        
    }   
}