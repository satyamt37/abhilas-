@isTest
public with sharing class GP_AmortizationControllerTest{
    
    static testMethod void testConstructor() {
        GP_TestData.addLVLSettingsForTests();
        GP_TestData.addPortalManagerOverageIDForTests();
        GP_TestData.createCountrySettingsForChina();
        GP_TestData.addWPSUrlForTests();
        GP_TestData.addWSSecurity_crenditials();
        GP_TestData.addPageGroupsForTests();
        User user = GP_TestData.createTestPortalUser();
        Contract_c__c contract = GP_TestData.createTestPortalContract_US();
        System.debug('contract:'+contract);
        
        GP_CountrySettings__c newDealerProperties1 = new GP_CountrySettings__c ();
            newDealerProperties1.name = 'US';
            newDealerProperties1.GP_CompanyCode__c= 'CAT';
            newDealerProperties1.GP_Country_Code__c= 'US';
            newDealerProperties1.GP_LetterCode__c ='TEST~TEST;TEST~TEST';
            insert newDealerProperties1;  
        GP_CountrySettings__c newDealerProperties2 = new GP_CountrySettings__c ();
            newDealerProperties2.name = 'CN';
            newDealerProperties2.GP_CompanyCode__c= 'CAT';
            newDealerProperties2.GP_Country_Code__c= 'CN';
            newDealerProperties2.GP_LetterCode__c ='en_US~TEST;TEST~TEST';
            insert newDealerProperties2;
            
            
             GP_Properties__c newDealerProperties = new GP_Properties__c();
            newDealerProperties.name = 'GP_AmortEISIIBURL';
            newDealerProperties.long_value__c= 'https://google.com';
            insert newDealerProperties; 
            
        Test.setMock(WebServiceMock.class, new GP_Customerlib_EBS_getAmortScheduleMock());
        
        Test.startTest();
        PageReference pageRef = Page.GP_Amortization;        
        pageRef.getParameters().put('contractId', contract.Id);
        Test.setCurrentPage(pageRef);
        
        GP_AmortizationController con = new GP_AmortizationController();
        con.generatePDF();
        //con.generatePDFLightning();
        con.saveAttachment('TEST');
        con.renderAs='';
        Test.stopTest();

    }
    static testMethod void testgeneratePDFLightning() {
        GP_TestData.addLVLSettingsForTests();
        GP_TestData.addPortalManagerOverageIDForTests();
        GP_TestData.createCountrySettingsForChina();
        GP_TestData.addWPSUrlForTests();
        GP_TestData.addWSSecurity_crenditials();
        GP_TestData.addPageGroupsForTests();
        User user = GP_TestData.createTestPortalUser();

        
        GP_CountrySettings__c newDealerProperties1 = new GP_CountrySettings__c ();
            newDealerProperties1.name = 'US';
            newDealerProperties1.GP_CompanyCode__c= 'CAT';
            newDealerProperties1.GP_Country_Code__c= 'US';
            newDealerProperties1.GP_LetterCode__c ='TEST~TEST;TEST~TEST';
            insert newDealerProperties1;  
        GP_CountrySettings__c newDealerProperties2 = new GP_CountrySettings__c ();
            newDealerProperties2.name = 'CN';
            newDealerProperties2.GP_CompanyCode__c= 'CAT';
            newDealerProperties2.GP_Country_Code__c= 'CN';
            newDealerProperties2.GP_LetterCode__c ='en_US~TEST;TEST~TEST';
            insert newDealerProperties2;
            
            
             GP_Properties__c newDealerProperties = new GP_Properties__c();
            newDealerProperties.name = 'GP_AmortEISIIBURL';
            newDealerProperties.long_value__c= 'https://google.com';
            insert newDealerProperties; 
        
        Test.setMock(WebServiceMock.class, new GP_Customerlib_EBS_getAmortScheduleMock());
        User testUser = createTestPortalUser();
        System.debug('user:'+testUser);
        system.runAs(testUser){
        Test.startTest();
        Contract_c__c contract = GP_TestData.createTestPortalContract_US();
        System.debug('contract:'+contract);
        PageReference pageRef = Page.GP_Amortization;
        System.debug('contractId2'+contract.Id);
        pageRef.getParameters().put('contractId', contract.Id);
        Test.setCurrentPage(pageRef);
        
        GP_AmortizationController con = new GP_AmortizationController();
        con.generatePDFLightning();
        con.saveAttachment('TEST');
        con.renderAs='';
        Test.stopTest();
        }
    }
    public static User createTestPortalUser(){  
        
        addPortalManagerOverageIDForTests();    
        Account acct = createTestAccount('Customer_Account_Type');
        
        Contact contact = new Contact(
            AccountId = acct.Id,
            FirstName = 'Test', 
            LastName = 'Contact',
            Email = 'testemail@cat.com',
             Reason_for_No_Email__c ='Does not have email address',
            Reason_for_No_Mobile_Number__c ='Does not have mobile number.',
            Contact_Type__c ='Customer',Country_of_Residence__c ='United States',
            Contact_Source__c ='Online'      
            
        );
        insert contact;
        
        User user = new User(
            ContactId = contact.Id,
            Username = 'fpdportaltest2@portal.catfinancial.com',
            Email = 'testemail@cat.com',
            FederationIdentifier = 'fpdportaltest2',
            FirstName = 'Portal',
            LastName = 'Test',
            Alias = 'portest2',
            CommunityNickname = 'fpdporttest2',
            ProfileID = GP_Properties__c.getInstance('Portal Manager Overage ID').value__c,
            Portal_Challenge_Question__c = 'Question',
            PortalRole = 'Manager',
            FPD_Division__c = 'FPD',
            LocaleSidKey = 'en_US',
            LanguageLocaleKey = 'en_US',
            TimeZoneSidKey = 'America/Los_Angeles',
            EmailEncodingKey='UTF-8',
            Business_Division__c = 'Test DV', 
            FPD_Office__c = 'CFAS', 
            Country__c = 'US',
            Portal_Country__c ='US',
            Portal_Locale__c ='en_US '
        );
        insert user;
        return user;
    }
    public static void addPortalManagerOverageIDForTests(){
        insert new GP_Properties__c(name = 'Portal Manager Overage ID', value__c = '00eF0000001CBsBIAW');
        insert new GP_Properties__c(name = 'Portal Partner ID', value__c = '00eF0000000FWu9IAG');
        insert new GP_Properties__c(name = 'Dealer Logged-In Profile ID', value__c = '00eF0000000i6XZIAY'); // deys2 changed according to Train profile id 
        insert new GP_Properties__c(name = 'Admin Profile ID', value__c = '00eA0000000WhE0');
        insert new GP_Properties__c(name = 'NABC Profile ID', value__c = '00eF0000000FYdTIAW');
        insert new GP_Properties__c(name = 'Global_CWS_Login_URL', Long_Value__c = 'CWS URL');
        insert new GP_Properties__c(name = 'Global_DW_Calls', Long_Value__c = 'DW URL');
        insert new GP_Properties__c(name = 'Global_Registeration_URL', Long_Value__c = 'DW URL');
        insert new GP_Properties__c(name = 'GC_Cat.comURL', Long_Value__c = 'DW URL');
        insert new GP_Properties__c(name = 'GC_logouturl', Long_Value__c = 'REG URL');
        
        if (AdminUtility.getEnvironmentByUser() == 'Prod' ||
            AdminUtility.getEnvironmentByUser() == 'TRAIN' ||
            AdminUtility.getEnvironmentByUser() == 'PREPROD'){
            insert new GP_Properties__c(name = 'Portal Manager Overage ID', value__c = '00eF0000001CBsBIAW');
            insert new GP_Properties__c(name = 'Portal Partner ID', value__c = '00eF0000000FWu9IAG');
            insert new GP_Properties__c(name = 'Dealer Logged-In Profile ID', value__c = '00eF0000000i6XZIAY');// Added profile id - deys2
        }
    }
    public static Account createTestAccount(string recordType){
        if (recordType != 'Commercial_Account_Type'){
            Account acct = new Account(
            Name = 'Test Portal Account',
            recordTypeId = AdminUtility.getAccountRecordTypeId(recordType),
            Cust_Type_of_Business__c  = 'C',
            ccan__c = '13245',
            dealer_code_del__c = '00140000',
            source__c = 'CN',
            Account_Country__c = 'CN' // Data added...
        );
        insert acct;
        
        Contact contact = new Contact(
            AccountId = acct.Id,
            FirstName = 'Test', 
            LastName = 'Contact',
            Email = 'testemail@cat.com',
             Reason_for_No_Email__c ='Does not have email address',
            Reason_for_No_Mobile_Number__c ='Does not have mobile number.',
            Contact_Type__c ='Customer',Country_of_Residence__c ='United States',
            Contact_Source__c ='Online'      
            
        );
        insert contact;
        
        return acct;
        }
        else{
            Account acct = new Account(
            Name = 'Test Commercial Account',
            recordTypeId = AdminUtility.getAccountRecordTypeId(recordType),
            Cust_Type_of_Business__c  = 'C',
            ccan__c = '13245',
            dealer_code_del__c = '00140000',
            source__c = 'CN',
            account_ext_id__c = 'PORTAL_CA_13245',
            SIC_Code__c = 'IBU'
            //Account_Country__c = 'CN'
        );
        insert acct;
        
        Contact contact = new Contact(
            AccountId = acct.Id,
            FirstName = 'Test', 
            LastName = 'Contact',
            Email = 'testemail@cat.com',
             Reason_for_No_Email__c ='Does not have email address',
            Reason_for_No_Mobile_Number__c ='Does not have mobile number.',
            Contact_Type__c ='Customer',Country_of_Residence__c ='United States',
            Contact_Source__c ='Online'      
            
        );
        insert contact;
        
        return acct;
        }
    }

    static testMethod void testgenerateBRPDFLightning() {
        GP_TestData.addLVLSettingsForTests();
        GP_TestData.addPortalManagerOverageIDForTests();
        GP_TestData.createCountrySettingsForBrazil();
        GP_TestData.addWPSUrlForTests();
        GP_TestData.addWSSecurity_crenditials();
        GP_TestData.addPageGroupsForTests();
        User user = GP_TestData.createTestPortalUser();

        
        GP_CountrySettings__c newDealerProperties1 = new GP_CountrySettings__c ();
            newDealerProperties1.name = 'Brazil';
            newDealerProperties1.GP_CompanyCode__c= 'CAT';
            newDealerProperties1.GP_Country_Code__c= 'BR';
            newDealerProperties1.GP_LetterCode__c ='TEST~TEST;TEST~TEST';
            insert newDealerProperties1;  
            
             GP_Properties__c newDealerProperties = new GP_Properties__c();
            newDealerProperties.name = 'GP_AmortEISIIBURL';
            newDealerProperties.long_value__c= 'https://google.com';
            insert newDealerProperties; 
        
        String response = '{"transactionId":"12345678945","contractMirror":"JVBERi0xLjQNCjUgMCBvYmoNCjw8DQovVHlwZSAvUGFn=","status":{"statusCode":"200","message":"Invoice image returned successfully.","severity":"INFO"}}';
		test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(response,200));
        User testUser = createTestPortalUser();
        System.debug('user:'+testUser);
        system.runAs(testUser){
        
        Contract_c__c contract = GP_TestData.createTestPortalContract_Brazil();
        System.debug('contract:'+contract);
        PageReference pageRef = Page.GP_Amortization;
        System.debug('contractId2'+contract.Id);
        pageRef.getParameters().put('contractId', contract.Id);
        Test.setCurrentPage(pageRef);
        Test.startTest();
        GP_AmortizationController con = new GP_AmortizationController();
        con.generatePDFLightning();
        con.saveAttachment('TEST');
        con.renderAs='';
        Test.stopTest();
        }
    }
    
}