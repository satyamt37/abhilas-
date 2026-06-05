@isTest
public with sharing class GP_LiveChatController_UT {
    static testMethod void liveChatTest() {
        GP_TestData.addLVLSettingsForTests();
        GP_TestData.addPortalManagerOverageIDForTests();
        User unauthUser = new User();
        unauthUser.FirstName = 'CustomerPortal';
        unauthUser.LastName = 'Test';
        unauthUser.email = 'test.user@cat.com';
        unauthUser.alias = 'unAuth';
        unauthUser.TimeZoneSidKey = 'America/Chicago';
        unauthUser.EmailEncodingKey = 'ISO-8859-1';
        unauthUser.ProfileId = '00eA0000000WhE0IAK';
        unauthUser.LanguageLocaleKey = 'zh_CN';
        unauthUser.LocaleSidKey = 'zh_CN';
        unauthUser.username = 'unauthuser@cat.com';
        unauthUser.FederationIdentifier = 'unauthuser.user@cat.com';
        insert unauthUser;
        
        Test.startTest();
        
        GP_LiveChatController chatController = new GP_LiveChatController();
        chatController.getCCans();
        
        
        Test.setCurrentPageReference(new PageReference('Page.GP_LiveChat'));
        System.currentPageReference().getHeaders().put('Referer', 'force.com/dealer');
        
        User portalUser = GP_TestData.createTestLLUser();
        
        system.runAs(unauthUser){
            chatController = new GP_LiveChatController();
            chatController.getLastItem();
            chatController.getCCans();
            chatController.getCommAccts();
            
            
            chatController.getCCans();
            chatController.getCommAccts();
            
            system.AssertEquals(null, chatController.getCustomerName());
            system.AssertEquals(null, chatController.getCustomerEmail());
        }
        
        system.runAs(portalUser){
            
            chatController = new GP_LiveChatController();
            
            GP_Session_Data__c sessionCont = GP_Session_Data__c.getInstance();
            sessionCont.Comm_Acct_Num__c = '12345';
            upsert sessionCont;
            chatController.getLastItem();
            
            sessionCont.Last_Contract__c = 'CS12345';
            upsert sessionCont;
            chatController.getLastItem();
            
            chatController.getCCans();
            chatController.getCommAccts();
            system.AssertEquals('Portal Test', chatController.getCustomerName());
            system.AssertEquals('testemail@cat.com', chatController.getCustomerEmail());
        }
        Test.stopTest();
    }
}