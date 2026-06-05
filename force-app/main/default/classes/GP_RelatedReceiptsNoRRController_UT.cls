@isTest
public with sharing class GP_RelatedReceiptsNoRRController_UT {
    
    static testMethod void testConstructor() {
        GP_TestData.addLVLSettingsForTests();
        GP_TestData.addPortalManagerOverageIDForTests();
        GC_TestUtil.createTestDataCountry();
        // GP_TestData.createCountrySettingsForChina();
        GP_TestData.addWPSUrlForTests();
        GP_TestData.addWSSecurity_crenditials();
        GP_TestData.addPageGroupsForTests();
        
         GP_Properties__c newDealerProperties = new GP_Properties__c();
            newDealerProperties.Name = 'GP_OpenItemsEISIIBURL';
            newDealerProperties.Long_Value__c= 'https://fpdwsq.rd.cat.com/EBS_Customer_WSWeb/sca/EBS_CustomerServiceExport';
            insert newDealerProperties;
            
            GP_Properties__c newDealerProperties1 = new GP_Properties__c();
            newDealerProperties1.Name = 'GP_PaymentHistoryEISIIBURL';
            newDealerProperties1.Long_Value__c= 'https://fpdwsq.rd.cat.com/EBS_Customer_WSWeb/sca/EBS_CustomerServiceExport';
            insert newDealerProperties1;
        List<TA_Country__c> usCountries = [SELECT Id, GC_Enable_CatCard_Enroll_Direct_DebitPay__c, 
                                              GC_Enroll_Direct_Debit_Pay_Enabled__c, 
                                              GC_CEA_PayHistoryView__c ,Country_Code__c
                                       FROM TA_Country__c 
                                       WHERE Country_Code__c = 'US' 
                                       LIMIT 1];
    system.debug('usCountries = ' + usCountries);
    if (usCountries.isEmpty()) {
        TA_Country__c unitedStatesSettings = new TA_Country__c();
        unitedStatesSettings.Name = 'United States';
        unitedStatesSettings.Country_Code__c = 'US';
        unitedStatesSettings.GC_Enable_CatCard_Enroll_Direct_DebitPay__c = true;
        unitedStatesSettings.GC_Enroll_Direct_Debit_Pay_Enabled__c = true;
        unitedStatesSettings.GC_CEA_PayHistoryView__c = true;
        insert unitedStatesSettings;
    } else {
        TA_Country__c usCountry = usCountries[0];
        usCountry.GC_Enable_CatCard_Enroll_Direct_DebitPay__c = true;
        usCountry.GC_Enroll_Direct_Debit_Pay_Enabled__c = true;
        usCountry.GC_CEA_PayHistoryView__c = true;
        update usCountry;
    }
        
        
        Account a = GC_TestUtil.createCustomerAccount('TestAccount');
		User user = GC_TestUtil.createUser(a);
		User user2 = GC_TestUtil.createUSUser(a);
		Contract_c__c contract = GP_TestData.createTestPortalContract();

		GC_TestUtil.shareContractWithUser(contract.Id, user.Id);
		GC_TestUtil.shareContractWithUser(contract.Id, user2.Id);
        Test.startTest();
        Test.setMock(WebServiceMock.class, new GP_CustomerLibEbsCustomerserviceMock());
        system.RunAs(user){
        
        PageReference pageRef = Page.GP_RelatedReceipts;
        pageRef.getParameters().put('contractId', contract.Id);
        Test.setCurrentPage(pageRef);
        system.debug('user portal country = ' + GP_Utility.getUsersPortalCountry());
        system.debug('user portal settings = ' + GC_Utility.getCountrySettings());
             
            

        GP_RelatedReceiptsNoRRController con = new GP_RelatedReceiptsNoRRController();
        con.runquery();
        GP_RelatedReceiptsNoRRController.sortlist(con.relatedReceiptsPages,'paymentAmount','Asc');
        GP_RelatedReceiptsNoRRController.sortlist(con.relatedReceiptsPages,'postDate','Asc');
        GP_RelatedReceiptsNoRRController.sortlist(con.relatedReceiptsPages,'checkNbr','Asc');
        GP_RelatedReceiptsNoRRController.sortlist(con.relatedReceiptsPages,'checkNbr','desc');
        GP_RelatedReceiptsNoRRController.sortlist(con.relatedReceiptsPages,'test','Asc');
        con.runquery();
        Case c = con.getProxyObject();
        c.Start_Date__c = Date.Today()-1;
        c.End_Date__c = Date.Today()+1;
        con.dateFilter();
        con.clearDateFilter();
        con.renderPDF();
        System.assertEquals(con.relatedReceiptsPages.size(),1);
        Test.stopTest();
        }
    }
        static testMethod void testConstructorUS() {
        GP_TestData.addLVLSettingsForTests();
        GP_TestData.addPortalManagerOverageIDForTests();
        GC_TestUtil.createTestDataCountry();
        // GP_TestData.createCountrySettingsForChina();
        GP_TestData.addWPSUrlForTests();
        GP_TestData.addWSSecurity_crenditials();
        GP_TestData.addPageGroupsForTests();
        
         GP_Properties__c newDealerProperties = new GP_Properties__c();
            newDealerProperties.Name = 'GP_OpenItemsEISIIBURL';
            newDealerProperties.Long_Value__c= 'https://fpdwsq.rd.cat.com/EBS_Customer_WSWeb/sca/EBS_CustomerServiceExport';
            insert newDealerProperties;
            
            GP_Properties__c newDealerProperties1 = new GP_Properties__c();
            newDealerProperties1.Name = 'GP_PaymentHistoryEISIIBURL';
            newDealerProperties1.Long_Value__c= 'https://fpdwsq.rd.cat.com/EBS_Customer_WSWeb/sca/EBS_CustomerServiceExport';
            insert newDealerProperties1;
        List<TA_Country__c> usCountries = [SELECT Id, GC_Enable_CatCard_Enroll_Direct_DebitPay__c, 
                                              GC_Enroll_Direct_Debit_Pay_Enabled__c, 
                                              GC_CEA_PayHistoryView__c ,Country_Code__c
                                       FROM TA_Country__c 
                                       WHERE Country_Code__c = 'US' 
                                       LIMIT 1];
    if (usCountries.isEmpty()) {
        TA_Country__c unitedStatesSettings = new TA_Country__c();
        unitedStatesSettings.Name = 'United States';
        unitedStatesSettings.Country_Code__c = 'US';
        unitedStatesSettings.GC_Enable_CatCard_Enroll_Direct_DebitPay__c = true;
        unitedStatesSettings.GC_Enroll_Direct_Debit_Pay_Enabled__c = true;
        unitedStatesSettings.GC_CEA_PayHistoryView__c = true;
        insert unitedStatesSettings;
    } else {
        TA_Country__c usCountry = usCountries[0];
        usCountry.GC_Enable_CatCard_Enroll_Direct_DebitPay__c = true;
        usCountry.GC_Enroll_Direct_Debit_Pay_Enabled__c = true;
        usCountry.GC_CEA_PayHistoryView__c = true;
        update usCountry;
    }
        
        
        Account a = GC_TestUtil.createCustomerAccount('TestAccount');
		User user = GC_TestUtil.createUser(a);
		User user2 = GC_TestUtil.createUSUser(a);
		Contract_c__c contract = GP_TestData.createTestPortalContract();

		GC_TestUtil.shareContractWithUser(contract.Id, user.Id);
		GC_TestUtil.shareContractWithUser(contract.Id, user2.Id);
        Test.startTest();
        Test.setMock(WebServiceMock.class, new GP_CustomerLibEbsCustomerserviceMock());
        system.RunAs(user2){
        
        PageReference pageRef = Page.GP_RelatedReceipts;
        pageRef.getParameters().put('contractId', contract.Id);
        Test.setCurrentPage(pageRef);
        GP_RelatedReceiptsNoRRController con = new GP_RelatedReceiptsNoRRController();
        con.runquery();
        GP_RelatedReceiptsNoRRController.sortlist(con.relatedReceiptsPages,'paymentAmount','Asc');
        GP_RelatedReceiptsNoRRController.sortlist(con.relatedReceiptsPages,'postDate','Asc');
        GP_RelatedReceiptsNoRRController.sortlist(con.relatedReceiptsPages,'checkNbr','Asc');
        GP_RelatedReceiptsNoRRController.sortlist(con.relatedReceiptsPages,'checkNbr','desc');
        GP_RelatedReceiptsNoRRController.sortlist(con.relatedReceiptsPages,'test','Asc');
        con.runquery();
        Case c = con.getProxyObject();
        c.Start_Date__c = Date.Today()-1;
        c.End_Date__c = Date.Today()+1;
        con.dateFilter();
        con.clearDateFilter();
        con.renderPDF();
        con.printPDF();
        System.assertEquals(con.relatedReceiptsPages.size(),1);
        Test.stopTest();
        }
    }
    
     static testMethod void testGetRelatedRecieptsNonEnglishLocale() {
                 GP_TestData.addLVLSettingsForTests();
        GP_TestData.addPortalManagerOverageIDForTests();
        GC_TestUtil.createTestDataCountry();
        // GP_TestData.createCountrySettingsForChina();
        GP_TestData.addWPSUrlForTests();
        GP_TestData.addWSSecurity_crenditials();
        GP_TestData.addPageGroupsForTests();
        
         GP_Properties__c newDealerProperties = new GP_Properties__c();
            newDealerProperties.Name = 'GP_OpenItemsEISIIBURL';
            newDealerProperties.Long_Value__c= 'https://fpdwsq.rd.cat.com/EBS_Customer_WSWeb/sca/EBS_CustomerServiceExport';
            insert newDealerProperties;
            
            GP_Properties__c newDealerProperties1 = new GP_Properties__c();
            newDealerProperties1.Name = 'GP_PaymentHistoryEISIIBURL';
            newDealerProperties1.Long_Value__c= 'https://fpdwsq.rd.cat.com/EBS_Customer_WSWeb/sca/EBS_CustomerServiceExport';
            insert newDealerProperties1;
    Account a = GC_TestUtil.createCustomerAccount('TestAccount');
    Contact contact = new Contact(
        FirstName = 'Test',
        LastName = 'User',
        AccountId = a.Id,
        Email = 'testuser@test.com'
    );
    insert contact;
    
   
    Id profileId = [SELECT Id FROM Profile WHERE Name ='FPD-Global Portal Manager Overage'][0].Id;
    
   
    String userName = 'testfruser' + System.currentTimeMillis();
    User user = new User(
        Alias = userName.substring(0, 8),
        Email = userName + '@test.com',
        EmailEncodingKey = 'UTF-8',
        LastName = 'TestUser',
        LanguageLocaleKey = 'fr',  
        LocaleSidKey = 'fr_FR',
        FederationIdentifier = username,
        ProfileId = profileId,
        TimeZoneSidKey = 'Europe/Paris',  
        UserName = userName + '@test.com.frtest',  
        ContactId = contact.Id,
        Portal_Country__c = 'FR',
                Portal_Locale__c = 'fr_FR'
    );
    insert user;
    
    TA_Country__c country = new TA_Country__c();
    country.Name = 'France';
    country.Country_Code__c = 'fr';
         country.GP_Date_Format__c = 'yyyy/MM/dd';
    country.GC_Enable_CatCard_Enroll_Direct_DebitPay__c = true;
    country.GC_Enroll_Direct_Debit_Pay_Enabled__c = true;
    country.GC_CEA_PayHistoryView__c = true;
    country.GP_Currency_Format__c = 'USD : ###,##0.00;CAD : ###,##0.00';
    insert country; 
    
    Contract_c__c contract = GP_TestData.createTestPortalContract();
    GC_TestUtil.shareContractWithUser(contract.Id, user.Id);

    Test.startTest();
    Test.setMock(WebServiceMock.class, new GP_CustomerLibEbsCustomerserviceMock());
    System.runAs(user) {
        
        PageReference pageRef = Page.GP_RelatedReceipts;
        pageRef.getParameters().put('contractId', contract.Id);
        Test.setCurrentPage(pageRef);
        GP_RelatedReceiptsNoRRController con = new GP_RelatedReceiptsNoRRController();
        con.runquery();
        GP_RelatedReceiptsNoRRController.sortlist(con.relatedReceiptsPages,'paymentAmount','Asc');
        GP_RelatedReceiptsNoRRController.sortlist(con.relatedReceiptsPages,'postDate','Asc');
        GP_RelatedReceiptsNoRRController.sortlist(con.relatedReceiptsPages,'checkNbr','Asc');
        GP_RelatedReceiptsNoRRController.sortlist(con.relatedReceiptsPages,'checkNbr','desc');
        GP_RelatedReceiptsNoRRController.sortlist(con.relatedReceiptsPages,'test','Asc');
        con.runquery();
        Case c = con.getProxyObject();
        c.Start_Date__c = Date.Today()-1;
        c.End_Date__c = Date.Today()+1;
        con.dateFilter();
        con.clearDateFilter();
        con.renderPDF();
        con.printPDF();
        System.assertEquals(con.relatedReceiptsPages.size(),1);
        Test.stopTest();
        }
}
}