@isTest(seeAllData=false)
public class SiteTemplateControllerTest {
    /*
    static testMethod void testNormalContract(){
        CP_TestData.addPageGroupsForTests();
        Contract_c__c cont = CP_TestData.createTestPortalContract();
        
        PageReference pageRef = Page.CP_PayHistory;
        pageRef.getParameters().put('contractId', cont.Id);
        Test.setCurrentPage(pageRef);
         insert new CP_Properties__c(name = 'Dealer Logged-In Profile ID', value__c = '00eF0000000i6XZIAY');    //kjhb 6/2016 - ALM 667 (Dealer License Migration Project) changed 'Portal Partner ID' to 'Dealer Logged-In Profile ID'
     insert new CP_Properties__c(name = 'Portal Partner ID', value__c = '00eF0000000FWu9IAG'); 
        insert new CP_Properties__c(name = 'Portal Manager Overage ID', value__c = '00eF0000000FYdOIAW'); 
        insert new Admin_Setting__c(name = 'Admin Profile ID', text_value__c = '00eA0000000WhE0IAK'); 
        
       // insert new CP_Properties__c(name = 'Direct Debit', Checkbox_value__c = true);//kjhb
        
        ApexPages.currentPage().getHeaders().put('USER-AGENT','Desktop');
        
        SiteTemplateController controller = new SiteTemplateController();
        Test.startTest();
        
        system.assertEquals(cont.Id, controller.contractId);
        
        boolean amDirectDebit = controller.directdebit;//kjhb directdebit
        system.assertEquals(false, amDirectDebit);//kjhb
        
        boolean US_spanishUser = controller.us_spanish_ext_user;
        system.assertEquals(true, US_spanishUser);//kjhb
        
        Test.stopTest();
        System.assertNotEquals(controller, null);
    }



    static testMethod void testNormalContract_Overloading_cp_privacycontroller(){ //kjhb oct 2016 - adding test coverage by invoking controller overloaded method
        CP_TestData.addPageGroupsForTests();
        Contract_c__c cont = CP_TestData.createTestPortalContract();
        
        PageReference pageRef = Page.CP_PayHistory;
        pageRef.getParameters().put('contractId', cont.Id);
        Test.setCurrentPage(pageRef);
         insert new CP_Properties__c(name = 'Dealer Logged-In Profile ID', value__c = '00eF0000000i6XZIAY');    //kjhb 6/2016 - ALM 667 (Dealer License Migration Project) changed 'Portal Partner ID' to 'Dealer Logged-In Profile ID'
     insert new CP_Properties__c(name = 'Portal Partner ID', value__c = '00eF0000000FWu9IAG'); 
        insert new CP_Properties__c(name = 'Portal Manager Overage ID', value__c = '00eF0000000FYdOIAW'); 
        insert new Admin_Setting__c(name = 'Admin Profile ID', text_value__c = '00eA0000000WhE0IAK'); 
        ApexPages.currentPage().getHeaders().put('USER-AGENT','Desktop');
        CP_PrivacyController p_controller = new CP_PrivacyController();
        SiteTemplateController controller = new SiteTemplateController(p_controller);
        Test.startTest();
        
        system.assertNotEquals(controller.localeSelect, null);
        Test.stopTest();
        System.assertNotEquals(controller, null);
    }



    static testMethod void testNormalContract_Overloading_cp_logincontroller(){ //kjhb oct 2016 - adding test coverage by invoking controller overloaded method
        CP_TestData.addPageGroupsForTests();
        Contract_c__c cont = CP_TestData.createTestPortalContract();
        
        PageReference pageRef = Page.CP_PayHistory;
        pageRef.getParameters().put('contractId', cont.Id);
        Test.setCurrentPage(pageRef);
         insert new CP_Properties__c(name = 'Dealer Logged-In Profile ID', value__c = '00eF0000000i6XZIAY');    //kjhb 6/2016 - ALM 667 (Dealer License Migration Project) changed 'Portal Partner ID' to 'Dealer Logged-In Profile ID'
     insert new CP_Properties__c(name = 'Portal Partner ID', value__c = '00eF0000000FWu9IAG'); 
        insert new CP_Properties__c(name = 'Portal Manager Overage ID', value__c = '00eF0000000FYdOIAW'); 
        insert new Admin_Setting__c(name = 'Admin Profile ID', text_value__c = '00eA0000000WhE0IAK'); 
        ApexPages.currentPage().getHeaders().put('USER-AGENT','Desktop');
        CP_LoginController l_controller = new CP_LoginController();
        SiteTemplateController controller = new SiteTemplateController(l_controller);
        controller.getLiveChatDeployment();
        Test.startTest();
        
        system.assertNotEquals(controller.localeSelect, null);
        Test.stopTest();
        System.assertNotEquals(controller, null);
    }

    
    static testMethod void testFallbackContract(){
        CP_TestData.addPageGroupsForTests();
        Contract_c__c fallbackContract = CP_TestData.createTestPortalContract();
       // CP_SessionData__c sessionCont = CP_SessionData__c.getInstance();
       // sessionCont.Last_Contract_ID__c = fallbackContract.Id;
       // upsert sessionCont;
        insert new CP_Properties__c(name = 'Portal Partner ID', value__c = '00eF0000000FWu9IAG'); 
    insert new CP_Properties__c(name = 'Dealer Logged-In Profile ID', value__c = '00eF0000000i6XZIAY'); //kjhb 6/2016 - ALM 667 (Dealer License Migration Project) changed 'Portal Partner ID' to 'Dealer Logged-In Profile ID'
        insert new CP_Properties__c(name = 'Portal Manager Overage ID', value__c = '00eF0000000FYdOIAW'); 
        insert new Admin_Setting__c(name = 'Admin Profile ID', text_value__c = '00eA0000000WhE0IAK'); 
        
        PageReference pageRef = Page.CP_PayHistory;
        pageRef.getParameters().put('contractId', 'fakeid');        
        Test.setCurrentPage(pageRef);   
        ApexPages.currentPage().getHeaders().put('USER-AGENT','Android');
        SiteTemplateController controller = new SiteTemplateController();
        Test.startTest();
        
        system.assertEquals(fallbackContract.Id, controller.contractId);
        
        pageRef.getParameters().put('contractId', '');
        Test.setCurrentPage(pageRef);
        controller = new SiteTemplateController();
        system.assertEquals(fallbackContract.Id, controller.contractId);
        Test.stopTest();
        System.assertNotEquals(controller, null);
    }

    static testMethod void testMethod1(){
        CP_TestData.addPortalManagerOverageIDForTests();
        CP_TestData.addPageGroupsForTests();
        Contract_c__c fallbackContract = CP_TestData.createTestPortalContract();
       // CP_SessionData__c sessionCont = CP_SessionData__c.getInstance();
       // sessionCont.Last_Contract_ID__c = fallbackContract.Id;
       // upsert sessionCont;
        insert new Admin_Setting__c(name = 'Admin Profile ID', text_value__c = '00eA0000000WhE0IAK'); 
        PageReference pageRef = Page.CP_PayHistory;
        pageRef.getParameters().put('contractId', 'fakeid');
        Test.setCurrentPage(pageRef);   
        ApexPages.currentPage().getHeaders().put('USER-AGENT','Android');
        SiteTemplateController controller = new SiteTemplateController();
        Test.startTest();
        controller.country = 'US';
        controller.lang = 'US';
        controller.tmpCountry = 'US';
        controller.storeLocaleCookie();
        
        CP_CountrySettings__c cp = new CP_CountrySettings__c();
        cp.Name = 'US';
        cp.Support_Phone__c = '1234';
        insert cp;        
        system.assertEquals(fallbackContract.Id, controller.contractId);
        
        pageRef.getParameters().put('contractId', '');
        Test.setCurrentPage(pageRef);
        controller = new SiteTemplateController();
        string ph = controller.supportPhone;
        system.assertEquals(fallbackContract.Id, controller.contractId);
        Test.stopTest();
        System.assertNotEquals(controller, null);
    }
    
  static testMethod void testMethod2(){
        CP_TestData.addPortalManagerOverageIDForTests();
        CP_TestData.addPageGroupsForTests();
        Contract_c__c fallbackContract = CP_TestData.createTestPortalContract();
       // CP_SessionData__c sessionCont = CP_SessionData__c.getInstance();
       // sessionCont.Last_Contract_ID__c = fallbackContract.Id;
//        upsert sessionCont;
        insert new Admin_Setting__c(name = 'Admin Profile ID', text_value__c = '00eA0000000WhE0IAK'); 
        PageReference pageRef = Page.CP_PayHistory;
        pageRef.getParameters().put('contractId', 'fakeid');
        Test.setCurrentPage(pageRef);   
        ApexPages.currentPage().getHeaders().put('USER-AGENT','Android');
        SiteTemplateController controller = new SiteTemplateController();
        boolean temp=controller.isGuestUser;
        boolean temp1=controller.dealerHeader;
        Test.startTest();
        controller.country = 'US';
        controller.lang = 'US';
        controller.tmpCountry = 'US';
        controller.storeLocaleCookie();
        
        CP_CountrySettings__c cp = new CP_CountrySettings__c();
        cp.Name = 'US';
        cp.Support_Phone__c = '1234';
        insert cp;        
        system.assertEquals(fallbackContract.Id, controller.contractId);
        
        pageRef.getParameters().put('contractId', '');
        Test.setCurrentPage(pageRef);
        ApexPages.currentPage().getHeaders().put('USER-AGENT','Android');
        controller = new SiteTemplateController();
        string ph = controller.supportPhone;
       Cookie companyName = new Cookie('localeCookie','test_test',null,315569260,false);

       ApexPages.currentPage().setCookies(new Cookie[]{companyName});
      ApexPages.currentPage().getHeaders().put('Accept-Language','en-ca');
      ApexPages.currentPage().getHeaders().put('Accept-Language','en-AU');
      SiteTemplateController controller1 = new SiteTemplateController();
      ph = controller1.supportPhone;
        controller1.addCCANPage = pageRef;
        system.assertEquals(fallbackContract.Id, controller.contractId);
        Test.stopTest();
        System.assertNotEquals(controller, null);
    }*/
}