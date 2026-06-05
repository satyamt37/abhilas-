@isTest(SeeAllData=false)
private class GP_ContactUs_Controller_UT {
    
    static testMethod void testMethod1() {
        
        GP_Properties__c cp = new GP_Properties__c();
        cp.Name= 'Portal Manager Overage ID';
        cp.value__c = '00eF0000000FYdOIAW';
        insert cp;
        
        GP_Properties__c cp1 = new GP_Properties__c();
        cp1.Name= 'Dealer RecordType';
        cp1.value__c = '012A0000000TaZBIA0';
        insert cp1;
        GP_Properties__c cp2 = new GP_Properties__c();
        cp2.Name= 'Portal Partner ID';
        cp2.value__c = '00eF0000000FWu9IAG';
        
        insert cp2;  
        //added test data - Suprotim.  
        GP_Properties__c cp3 = new GP_Properties__c();
        cp3.Name= 'Dealer Logged-In Profile ID';
        cp3.value__c = '00eF0000000i6XZIAY';
        insert cp3;
        
        Account commercialAccount = new Account();
        commercialAccount.name = 'Bob Smith';
        commercialAccount.CCAN__c = '123456';
        commercialAccount.SOURCE__c = '572F0000000CaRW123';
        commercialAccount.Account_Country__c = 'CN';		//Added test data - Suprotim
        insert commercialAccount;
        
        Contact contact = new Contact();
        contact.LastName = 'Bob';
        contact.FirstName = 'Smith';
        contact.AccountId = commercialAccount.Id;
        contact.Email = 'bob@example.com';
        contact.Phone = '555-123-1234';
        contact.Reason_for_No_Email__c ='Does not have email address';
        contact.Reason_for_No_Mobile_Number__c ='Does not have mobile number.';
        contact.Contact_Type__c ='Customer';
        contact.Country_of_Residence__c ='United States';
        contact.Contact_Source__c ='Online';    
        insert contact;
        
        String username = 'a'+Math.random() + '@example.com';
        User u1 = new User(
            ContactId = contact.Id,
            Username = username,
            Email = 'bob@example.com',
            FederationIdentifier = username,
            FirstName = 'bob',
            LastName = 'example',
            Alias = 'Bob',
            CommunityNickname = username,
            ProfileID = '00eF0000001CBsBIAW',
            PortalRole = 'Manager',
            LocaleSidKey = 'en_US',
            LanguageLocaleKey = 'en_US',
            TimeZoneSidKey = 'America/Los_Angeles',
            EmailEncodingKey='UTF-8',
            Portal_Country__c ='CN',
            Portal_Locale__c ='zh_CN'
        );
        insert u1;
        
        
        User testUser = GP_TestData.createTestPortalUser();
        
        GP_TestData.createCountrySettingsForChina();
        insert new GP_CountrySettings__c(GP_Country_Code__c='CN', name = 'CHINA',GP_Region__c='Asia', GP_EmailID__c = 'test@cat.com', GP_Contact_Info__c='615-111-1111');
        system.runas(testUser)
        {
            test.startTest();
            Test.setCurrentPage(Page.GP_ContactUs);
            apexPages.currentPage().getHeaders().put('USER-AGENT','Mobile');
            GP_ContactUs_Controller controller = new GP_ContactUs_Controller();
            controller.contactUs();
            controller.getLiveChatDeployment();
            controller.getBaseDomain();
            String check=controller.supportPhone;
            controller.lang = null;
            System.assertnotequals(null,controller.getPurpose());
            Case c1 = new Case();
            c1.SuppliedEmail='test@cat.com';
            controller.SR = c1;
            controller.isEmailForm = true;
            controller.contactUs();
            controller.confirmed = true;
            controller.tmpCountry = 'CN';
            System.assertnotequals(null,controller.buttonid);
            System.assertnotequals(null,controller.getSR());
            test.stopTest();
        }
        
    }
    
    static testMethod void testMethod2() {
        
        GP_Properties__c cp = new GP_Properties__c();
        cp.Name= 'Portal Manager Overage ID';
        cp.value__c = '00eF0000000FYdOIAW';
        insert cp;
        
        GP_Properties__c cp1 = new GP_Properties__c();
        cp1.Name= 'Dealer RecordType';
        cp1.value__c = '012A0000000TaZBIA0';
        insert cp1;
        GP_Properties__c cp2 = new GP_Properties__c();
        cp2.Name= 'Portal Partner ID';
        cp2.value__c = '00eF0000000FWu9IAG';
        
        insert cp2;  
        //added test data - Suprotim.  
        GP_Properties__c cp3 = new GP_Properties__c();
        cp3.Name= 'Dealer Logged-In Profile ID';
        cp3.value__c = '00eF0000000i6XZIAY';
        insert cp3;
        
        Account commercialAccount = new Account();
        commercialAccount.name = 'Bob Smith';
        commercialAccount.CCAN__c = '123456';
        commercialAccount.SOURCE__c = '572F0000000CaRW123';
        commercialAccount.Account_Country__c = 'CN';		//Added test data - Suprotim
        insert commercialAccount;
        
        Contact contact = new Contact();
        contact.LastName = 'Bob';
        contact.FirstName = 'Smith';
        contact.AccountId = commercialAccount.Id;
        contact.Email = 'bob@example.com';
        contact.Phone = '555-123-1234';
        contact.Reason_for_No_Email__c ='Does not have email address';
        contact.Reason_for_No_Mobile_Number__c ='Does not have mobile number.';
        contact.Contact_Type__c ='Customer';
        contact.Country_of_Residence__c ='United States';
        contact.Contact_Source__c ='Online';    
        insert contact;
        
        String username = 'a'+Math.random() + '@example.com';
        User u1 = new User(
            ContactId = contact.Id,
            Username = username,
            Email = 'bob@example.com',
            FederationIdentifier = username,
            FirstName = 'bob',
            LastName = 'example',
            Alias = 'Bob',
            CommunityNickname = username,
            ProfileID = '00eF0000001CBsBIAW',
            PortalRole = 'Manager',
            LocaleSidKey = 'en_US',
            LanguageLocaleKey = 'en_US',
            TimeZoneSidKey = 'America/Los_Angeles',
            EmailEncodingKey='UTF-8',
            Portal_Country__c ='CN',
            Portal_Locale__c ='zh_CN'
        );
        insert u1;
        
        
        
        
        GP_TestData.createCountrySettingsForChina();
        insert new GP_CountrySettings__c(GP_Country_Code__c='CN', name = 'CHINA',GP_Region__c='Asia', GP_EmailID__c = 'test@cat.com', GP_Contact_Info__c='615-111-1111');
        system.runas(u1)
        {
            test.startTest();
            Test.setCurrentPage(Page.GP_ContactUs);
            apexPages.currentPage().getHeaders().put('USER-AGENT','Mobile');
            GP_ContactUs_Controller controller = new GP_ContactUs_Controller();
            controller.contactUs();
            controller.getLiveChatDeployment();
            controller.getBaseDomain();
            String check=controller.supportPhone;
            controller.lang = null;
            System.assertnotequals(null,controller.getPurpose());
            Case c1 = new Case();
            c1.SuppliedEmail='test@cat.com';
            controller.SR = c1;
            controller.isEmailForm = true;
            controller.contactUs();
            controller.confirmed = true;
            controller.tmpCountry = 'CN';
            System.assertnotequals(null,controller.buttonid);
            System.assertnotequals(null,controller.getSR());
            test.stopTest();
        }
        
    }
    
    static testMethod void testMethod3() {
        
        GP_Properties__c cp = new GP_Properties__c();
        cp.Name= 'Portal Manager Overage ID';
        cp.value__c = '00eF0000000FYdOIAW';
        insert cp;
        
        GP_Properties__c cp1 = new GP_Properties__c();
        cp1.Name= 'Dealer RecordType';
        cp1.value__c = '012A0000000TaZBIA0';
        insert cp1;
        GP_Properties__c cp2 = new GP_Properties__c();
        cp2.Name= 'Portal Partner ID';
        cp2.value__c = '00eF0000000FWu9IAG';
        
        insert cp2;  
        //added test data - Suprotim.  
        GP_Properties__c cp3 = new GP_Properties__c();
        cp3.Name= 'Dealer Logged-In Profile ID';
        cp3.value__c = '00eF0000000i6XZIAY';
        insert cp3;
        
        Account commercialAccount = new Account();
        commercialAccount.name = 'Bob Smith';
        commercialAccount.CCAN__c = '123456';
        commercialAccount.SOURCE__c = '572F0000000CaRW123';
        commercialAccount.Account_Country__c = 'CN';		//Added test data - Suprotim
        insert commercialAccount;
        
        Contact contact = new Contact();
        contact.LastName = 'Bob';
        contact.FirstName = 'Smith';
        contact.AccountId = commercialAccount.Id;
        contact.Email = 'bob@example.com';
        contact.Phone = '555-123-1234';
        contact.Reason_for_No_Email__c ='Does not have email address';
        contact.Reason_for_No_Mobile_Number__c ='Does not have mobile number.';
        contact.Contact_Type__c ='Customer';
        contact.Country_of_Residence__c ='United States';
        contact.Contact_Source__c ='Online';    
        insert contact;
        
        
        
        User testUser = GP_TestData.createTestPortalUser();
        
        GP_TestData.createCountrySettingsForChina();
        insert new GP_CountrySettings__c(GP_Country_Code__c='CN', name = 'CHINA',GP_Region__c='Asia', GP_EmailID__c = 'test@cat.com', GP_Contact_Info__c='615-111-1111');
        system.runas(testUser)
        {
            test.startTest();
            Test.setCurrentPage(Page.GP_ContactUs);
            apexPages.currentPage().getHeaders().put('USER-AGENT','Mobile');
            GP_ContactUs_Controller controller = new GP_ContactUs_Controller();
            controller.contactUs();
            controller.getLiveChatDeployment();
            controller.getBaseDomain();
            String check=controller.supportPhone;
            controller.lang = null;
            System.assertnotequals(null,controller.getPurpose());
            Case c1 = new Case();
            c1.SuppliedEmail='';
            controller.SR = c1;
            controller.isEmailForm = true;
            controller.contactUs();
            controller.confirmed = true;
            controller.tmpCountry = 'CN';
            System.assertnotequals(null,controller.buttonid);
            System.assertnotequals(null,controller.getSR());
            test.stopTest();
        }
        
    }
}