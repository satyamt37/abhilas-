@isTest
public class GP_SiteTemplateController_UT {
    
    static testMethod void testNormalContract(){
        GP_TestData.addLVLSettingsForTests();
        GP_TestData.addPageGroupsForTests();
        GP_TestData.addPortalManagerOverageIDForTests();        
        ApexPages.currentPage().getHeaders().put('USER-AGENT','Desktop');
        User user = GP_Testdata.createTestLLUser();
        GP_TestData.createCountrySettingsForChina();
        Contract_c__c cont = GP_TestData.createTestPortalContract();
        PageReference pageRef = Page.GP_OpenItemDetails;
        pageRef.getParameters().put('contractId', cont.Id);
        Test.setCurrentPage(pageRef);
        Test.startTest();
        System.RunAs(user){  
        //Added test data - Suprotim
        Cookie localeCookie = new Cookie('localeCookie', 'zh_CN', null, 1999990000, false);
        pageRef.setCookies(new Cookie[]{localeCookie}); 
        pageRef.getParameters().put('unauthorized', 'true');
        pageRef.getParameters().put('localeCookie', 'zh_CN');
        Test.setCurrentPage(pageRef);
        insert new GP_Properties__c(Name = 'GP_NARedirectionURL', Long_Value__c = 'Test');
        GP_SiteTemplateController controller1 = new GP_SiteTemplateController(new GP_LoginController());          
        GP_SiteTemplateController controller2 = new GP_SiteTemplateController(new GP_Global_Gateway_Controller());
        GP_SiteTemplateController controller = new GP_SiteTemplateController();
        controller.localeSelect = 'zh_CN';
        controller.country='CN';           
        controller.storeLocaleCookie();
        controller.storeGlobalGatewayLocaleCookie();
        controller.storeNorthAmericaInfoLeaseGatewayLocaleCookie();
        system.assertNotEquals(null, controller.isDealerUser);
        system.assertNotEquals(null, controller.language);
        system.assertNotEquals(null, controller.contractId);
        system.assertNotEquals(null, controller.supportPhone);
        system.assertNotEquals(null, controller.isSandbox);
        system.assertNotEquals(null, controller.getLiveChatDeployment());
        System.assertNotEquals(controller, null);
        controller.lang=null;
        controller.country=null;
        system.assertNotEquals(null, controller.supportPhone);
        controller.lang='CN';
        controller.country=null;
        system.assertNotEquals(null, controller.supportPhone);
        controller.language='en-mx';
        controller.lang='mx';
        controller.country='US';
        system.assertNotEquals(null, controller.supportPhone);
        controller.language='en-gb';
        controller.lang='gb';
        controller.country='IN';
        system.assertNotEquals(null, controller.supportPhone);
        }
        Test.stopTest();
    }
}