@isTest
public with sharing class GP_InvoiceDeliveryOptionsController_UT {
    static testMethod void testConstructor() {
        GP_TestData.addPortalManagerOverageIDForTests();
        GP_TestData.addWPSUrlForTests();
        GP_TestData.addWSSecurity_crenditials();//kjhb ALM 653 GIS datapower integration Nov 2015
        
        Account acct = GP_TestData.createTestAccount('Customer_Account_Type');      
        acct.ccan__c = 'invDeliv';
        acct.source__c = 'FCC';
        update acct;
        
        GP_Session_Data__c accountStore = GP_Session_Data__c.getInstance();
        accountStore.text_value__c = acct.Id;
        upsert accountStore;
       
    }
    static testMethod void testgetLongName() {
       GP_TestData.addPortalManagerOverageIDForTests();
        GP_TestData.addWPSUrlForTests();
        GP_TestData.createCountrySettingsForChina();
        GP_TestData.addWSSecurity_crenditials();
        User user = GP_TestData.createTestPortalUser();
        
        Account acct = GP_TestData.createTestAccount('Customer_Account_Type');      
       Contact c = [select Id,AccountId from Contact where ID =:user.ContactId];
        System.debug('c:'+c);
        c.AccountId = acct.id;
        update c;
        System.RunAs(user){
        //Test.setMock(WebServiceMock.class, new GP_IL_AdvancedServiceMock());
        Test.startTest();
        GP_InvoiceDeliveryOptionsController controller = new GP_InvoiceDeliveryOptionsController();
        
        controller.getLongNameForOption('');        
        controller.getLongNameForOption('B');
        controller.getLongNameForOption('P');
        controller.getLongNameForOption('E');
        controller.getLongNameForOption('N');
        controller.getLongNameForOption(null);
        controller.resetForm();
        //system.assertEquals(null, controller.selectedAccount);
        controller.getAccounts();
        }
        Test.stopTest();
        
        //system.AssertEquals(1,controller.accts.size());
        //system.assertEquals('Both', controller.originalOptions[0].deliveryFlag);
        //system.assertEquals('test@cat.com', controller.originalOptions[0].emailAddress);
       // system.assertEquals('', controller.originalOptions[1].emailAddress);
    }
    
    
    static testMethod void testConstructorCustomer() {
      GP_TestData.addLVLSettingsForTests();
        GP_TestData.addPortalManagerOverageIDForTests();
        GP_TestData.addWPSUrlForTests();
        GP_TestData.addWSSecurity_crenditials();//kjhb ALM 653 GIS datapower integration Nov 2015
        
        User u = GP_TestData.createTestLLUser();
        //User u = [select id from user where id = :userinfo.getUserId()];
     //   Test.setMock(WebServiceMock.class, new GP_IL_AdvancedServiceMock());
        
        
        System.RunAs(u){
            Test.startTest();
            //GP_InvoiceDeliveryOptionsController controller = new GP_InvoiceDeliveryOptionsController();
            Test.stopTest();
        }
    }
    
    static testMethod void testSaveOptionDifferent() {
        GP_TestData.addPortalManagerOverageIDForTests();
        GP_TestData.addWPSUrlForTests();
        GP_TestData.createCountrySettingsForChina();
        GP_TestData.addWSSecurity_crenditials();//kjhb ALM 653 GIS datapower integration Nov 2015
        
        User user = GP_TestData.createTestPortalUser();
        
        Account acct = GP_TestData.createTestAccount('Customer_Account_Type');
        Contact c = [select Id,AccountId from Contact where ID =:user.ContactId];
        System.debug('c:'+c);
        c.AccountId = acct.id;
        update c;
        System.RunAs(user){
       // Test.setMock(WebServiceMock.class, new GP_IL_AdvancedServiceMock());
        Test.startTest();
        GP_InvoiceDeliveryOptionsController controller = new GP_InvoiceDeliveryOptionsController();
        
        //Test bad e-mail save
        controller.email = 'test@cat.com';
        controller.emailConfirm  = 'fail@cat.com';
        controller.saveInvoiceDeliveryOptions();
        list<ApexPages.Message> errMessages = ApexPages.getMessages();
        system.assertEquals(ApexPages.Severity.ERROR, errMessages[0].getSeverity());
        
        //Test good save
        controller.emailConfirm  = 'test@cat.com';
        controller.sameOrDifferent = 'Same';
        controller.getAccounts();
        controller.saveInvoiceDeliveryOptions();
        errMessages = ApexPages.getMessages();
        system.assertEquals(true, controller.confirmed);
        system.assertEquals(ApexPages.Severity.CONFIRM, errMessages[1].getSeverity());
        
        controller.sameOrDifferent = 'Different';
        controller.saveInvoiceDeliveryOptions();
        
      
        }       
        Test.stopTest();
        
    }
     static testMethod void myUnitTest2() {
            Test.startTest();
        GP_InvoiceDeliveryOptionsController.InvoiceDeliveryOption controller8 = new GP_InvoiceDeliveryOptionsController.InvoiceDeliveryOption();
              Test.stopTest();
           controller8.CCAN = '';
          controller8.deliveryFlag ='';
         controller8.emailAddress ='mail@cat.com';
            
        }
    
    static testMethod void testSaveOptionEmail() {
        GP_TestData.addPortalManagerOverageIDForTests();
        GP_TestData.addWPSUrlForTests();
        GP_TestData.createCountrySettingsForChina();
        GP_TestData.addWSSecurity_crenditials();//kjhb ALM 653 GIS datapower integration Nov 2015
        
        User user = GP_TestData.createTestPortalUser();
        
        Account acct = GP_TestData.createTestAccount('Customer_Account_Type');
        Contact c = [select Id,AccountId from Contact where ID =:user.ContactId];
        System.debug('c:'+c);
        c.AccountId = acct.id;
        update c;
        System.RunAs(user){
       // Test.setMock(WebServiceMock.class, new GP_IL_AdvancedServiceMock());
        Test.startTest();
        GP_InvoiceDeliveryOptionsController controller = new GP_InvoiceDeliveryOptionsController();
        
        //Test bad e-mail save
        controller.email = 'test@cat.com';
        controller.emailConfirm  = 'fail@cat.com';
        controller.saveInvoiceDeliveryOptions();
        list<ApexPages.Message> errMessages = ApexPages.getMessages();
        system.assertEquals(ApexPages.Severity.ERROR, errMessages[0].getSeverity());
        
        //Test good save
        controller.emailConfirm  = 'test@cat.com';
        controller.sameOrDifferent = 'Same';
        controller.getAccounts();
        controller.saveInvoiceDeliveryOptions();
        errMessages = ApexPages.getMessages();
        system.assertEquals(true, controller.confirmed);
        system.assertEquals(ApexPages.Severity.CONFIRM, errMessages[1].getSeverity());
        
        //controller.sameOrDifferent = 'Different';
        //controller.saveInvoiceDeliveryOptions();
        
        //Test good save (e-mail)
        controller.choice = 'Email';        
        controller.saveInvoiceDeliveryOptions();
        
        //Test good save (both)
        //controller.choice = 'Both';        
        //controller.saveInvoiceDeliveryOptions();
        }       
        Test.stopTest();
        
    }
    static testMethod void testresetForm() {
        GP_TestData.addPortalManagerOverageIDForTests();
        GP_TestData.addWPSUrlForTests();
        GP_TestData.createCountrySettingsForChina();
        GP_TestData.addWSSecurity_crenditials();//kjhb ALM 653 GIS datapower integration Nov 2015
        
        User user = GP_TestData.createTestPortalUser();
        
        Account acct = GP_TestData.createTestAccount('Customer_Account_Type');
        Contact c = [select Id,AccountId from Contact where ID =:user.ContactId];
        System.debug('c:'+c);
        c.AccountId = acct.id;
        update c;
        System.RunAs(user){
    //    Test.setMock(WebServiceMock.class, new GP_IL_AdvancedServiceMock());
        Test.startTest();
        GP_InvoiceDeliveryOptionsController controller = new GP_InvoiceDeliveryOptionsController();
        
        //Test bad e-mail save
        controller.email = 'null';
        controller.emailConfirm  = 'null';
        controller.setInitialValues();
                controller.resetForm();

      
        //Test good save
        controller.emailConfirm  = 'null';
        controller.sameOrDifferent = 'null';
        controller.getAccounts();
        controller.setInitialValues();
           
        controller.choice = 'null';        
        controller.resetForm();
        
       
        }       
        Test.stopTest();
        
    }
    
    static testMethod void testSaveOptionBoth() {
        GP_TestData.addPortalManagerOverageIDForTests();
        GP_TestData.addWPSUrlForTests();
        GP_TestData.createCountrySettingsForChina();
        GP_TestData.addWSSecurity_crenditials();//kjhb ALM 653 GIS datapower integration Nov 2015
        
        User user = GP_TestData.createTestPortalUser();
        
        Account acct = GP_TestData.createTestAccount('Customer_Account_Type');
        Contact c = [select Id,AccountId from Contact where ID =:user.ContactId];
        System.debug('c:'+c);
        c.AccountId = acct.id;
        update c;
        System.RunAs(user){
        //Test.setMock(WebServiceMock.class, new GP_IL_AdvancedServiceMock());
        Test.startTest();
        GP_InvoiceDeliveryOptionsController controller = new GP_InvoiceDeliveryOptionsController();
        
        //Test bad e-mail save
        controller.email = 'test@cat.com';
        controller.emailConfirm  = 'fail@cat.com';
        controller.saveInvoiceDeliveryOptions();
        list<ApexPages.Message> errMessages = ApexPages.getMessages();
        system.assertEquals(ApexPages.Severity.ERROR, errMessages[0].getSeverity());
        
        //Test good save
        controller.emailConfirm  = 'test@cat.com';
        controller.sameOrDifferent = 'Same';
        controller.getAccounts();
        controller.saveInvoiceDeliveryOptions();
        errMessages = ApexPages.getMessages();
        system.assertEquals(true, controller.confirmed);
        system.assertEquals(ApexPages.Severity.CONFIRM, errMessages[1].getSeverity());
        
        //controller.sameOrDifferent = 'Different';
        //controller.saveInvoiceDeliveryOptions();
        
        //Test good save (e-mail)
       // controller.choice = 'Email';        
        //controller.saveInvoiceDeliveryOptions();
        
        //Test good save (both)
        controller.choice = 'Both';        
        controller.saveInvoiceDeliveryOptions();
        }       
        Test.stopTest();
        
    }
    /*
    static testMethod void testSaveOptionError() {
        GP_TestData.addPortalManagerOverageIDForTests();
        GP_TestData.addWPSUrlForTests();
        Account acct = GP_TestData.createTestAccount('Customer_Account_Type');
        acct.Name = 'Test Portal Account';
        acct.ccan__c = '000'; //Important for mock service to know to throw error
        update acct;
        
       // Test.setMock(WebServiceMock.class, new GP_IL_AdvancedServiceMock());
        Test.startTest();
        GP_InvoiceDeliveryOptionsController controller = new GP_InvoiceDeliveryOptionsController();
        
        //Test good save
        Test.setMock(WebServiceMock.class, new GP_SiebelMock());
        controller.choice = 'Mail';       
        controller.sameOrDifferent = 'Same';
        controller.getAccounts();
        controller.saveInvoiceDeliveryOptions();
        Test.stopTest();
        
        list<ApexPages.Message> errMessages = ApexPages.getMessages();
        system.assertEquals(ApexPages.Severity.CONFIRM, errMessages[0].getSeverity());
        
    }*/
}