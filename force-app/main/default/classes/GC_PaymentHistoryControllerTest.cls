@isTest
private class GC_PaymentHistoryControllerTest {

	@testSetup
	static void setupTestData(){
		TA_Country__c country = GC_TestUtil.createTestDataCountry();
		GP_TestData.addLVLSettingsForTests();
		GP_TestData.addPortalManagerOverageIDForTests();
		GP_TestData.addWPSUrlForTests();
		GP_TestData.addWSSecurity_crenditials();
		GP_TestData.addPageGroupsForTests();

		GP_Properties__c newDealerProperties = new GP_Properties__c();
		newDealerProperties.Name = 'GP_OpenItemsEISIIBURL';
		newDealerProperties.Long_Value__c= 'https://fpdwsq.rd.cat.com/EBS_Customer_WSWeb/sca/EBS_CustomerServiceExport';

		GP_Properties__c newDealerProperties1 = new GP_Properties__c();
		newDealerProperties1.Name = 'GP_PaymentHistoryEISIIBURL';
		newDealerProperties1.Long_Value__c= 'https://fpdwsq.rd.cat.com/EBS_Customer_WSWeb/sca/EBS_CustomerServiceExport';

		insert new List<GP_Properties__c>{newDealerProperties, newDealerProperties1};
	}

	static testMethod void testGeneral() {
		Account a = GC_TestUtil.createCustomerAccount('TestAccount');
		User user = GC_TestUtil.createUser(a);
		Contract_c__c contract = GP_TestData.createTestPortalContract();
		GC_TestUtil.shareContractWithUser(contract.Id, user.Id);

		Test.startTest();
		System.runAs(user){
			Contract_c__c pulledContract = GC_PaymentHistoryController.getContractDetails(contract.Id);
			System.assertEquals(contract.Id, pulledContract.Id);

			System.assertNotEquals(null, GC_PaymentHistoryController.getCountrySettings(Contract.Id));
		}
		Test.stopTest();
	}

	static testMethod void testGetRelatedReciepts() {
		Account a = GC_TestUtil.createCustomerAccount('TestAccount');
		User user = GC_TestUtil.createUser(a);
		User user2 = GC_TestUtil.createUSUser(a);
		Contract_c__c contract = GP_TestData.createTestPortalContract();
        System.debug('Contracts list 1: '+ contract);
		GC_TestUtil.shareContractWithUser(contract.Id, user.Id);
		GC_TestUtil.shareContractWithUser(contract.Id, user2.Id);

		Test.startTest();
		Test.setMock(WebServiceMock.class, new GP_CustomerLibEbsCustomerserviceMock());
		System.runAs(user){
			List < GC_Utility.vsDecimalOpenItem > relatedReciepts = GC_PaymentHistoryController.getRelatedReciepts(contract.Id);
			System.assertNotEquals(null, relatedReciepts);
					}
		System.runAs(user2){
			List < GC_Utility.vsDecimalOpenItem > relatedRecieptsUS = GC_PaymentHistoryController.getRelatedReciepts(contract.Id);
			System.assertNotEquals(null, relatedRecieptsUS);
		}
		Test.stopTest();
	}
    
   static testMethod void testGetRelatedRecieptsCEA() {
    Account a = GC_TestUtil.createCustomerAccount('TestAccount');
    User user2 = GC_TestUtil.createUSUser(a);
    Contract_c__c contract = GP_TestData.createTestPortalContract();
   
    List<TA_Country__c> usCountries = [SELECT Id, GC_Enable_CatCard_Enroll_Direct_DebitPay__c, 
                                              GC_Enroll_Direct_Debit_Pay_Enabled__c, 
                                              GC_CEA_PayHistoryView__c 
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
    
    GC_TestUtil.shareContractWithUser(contract.Id, user2.Id);

    Test.startTest();
    Test.setMock(WebServiceMock.class, new GP_CustomerLibEbsCustomerserviceMock());
    System.runAs(user2) {
        List<GC_Utility.vsDecimalOpenItem> relatedRecieptsUS = GC_PaymentHistoryController.getRelatedReciepts(contract.Id);
        System.assertNotEquals(null, relatedRecieptsUS);
    }
    Test.stopTest();
}
   static testMethod void testGetRelatedRecieptsNonEnglishLocale() {
    Account a = GC_TestUtil.createCustomerAccount('TestAccount');
    Contact c = new Contact(
        FirstName = 'Test',
        LastName = 'User',
        AccountId = a.Id,
        Email = 'testuser@test.com'
    );
    insert c;
    
   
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
        ContactId = c.Id
    );
    insert user;
    
    TA_Country__c country = new TA_Country__c();
    country.Name = 'France';
    country.Country_Code__c = 'fr';
    country.GC_Enable_CatCard_Enroll_Direct_DebitPay__c = true;
    country.GC_Enroll_Direct_Debit_Pay_Enabled__c = true;
    country.GC_CEA_PayHistoryView__c = true;
    insert country; 
    
    Contract_c__c contract = GP_TestData.createTestPortalContract();
    GC_TestUtil.shareContractWithUser(contract.Id, user.Id);

    Test.startTest();
    Test.setMock(WebServiceMock.class, new GP_CustomerLibEbsCustomerserviceMock());
    System.runAs(user) {
        system.debug('userlocale: '+UserInfo.getLocale());
        List<GC_Utility.vsDecimalOpenItem> relatedReciepts = GC_PaymentHistoryController.getRelatedReciepts(contract.Id);
        System.assertNotEquals(null, relatedReciepts);
        
    }
    Test.stopTest();
}

	static testMethod void testGetRelatedRecieptsOffSystem() {
		Account a = GC_TestUtil.createCustomerAccount('TestAccount');
		User user = GC_TestUtil.createUser(a);
		User user2 = GC_TestUtil.createUSUser(a);
		Contract_c__c contract = GP_TestData.createTestPortalContract();

		GC_TestUtil.shareContractWithUser(contract.Id, user.Id);
		GC_TestUtil.shareContractWithUser(contract.Id, user2.Id);

		Test.startTest();
		Test.setMock(WebServiceMock.class, new GP_RelatedReceipts_BrazilMock());
		System.runAs(user){
			List < GC_Utility.vsDecimalOpenItemOffSystem > relatedRecieptsOffSystem = GC_PaymentHistoryController.getRelatedRecieptsOffSystem(contract.Id);
			System.assertNotEquals(null, relatedRecieptsOffSystem);
		}
		System.runAs(user2){
			List < GC_Utility.vsDecimalOpenItemOffSystem > relatedRecieptsOffSystemUS = GC_PaymentHistoryController.getRelatedRecieptsOffSystem(contract.Id);
			System.assertNotEquals(null, relatedRecieptsOffSystemUS);
		}
		Test.stopTest();
	}
    
    static testMethod void testGetPathPrefix() {
        String pathPrefix;
        Test.startTest();
        pathPrefix = GC_PaymentHistoryController.getPathPrefix();
        System.assertNotEquals(null, pathPrefix);
        Test.stopTest();
    }
    
    static testMethod void testGetUrlToRedirect() {
        insert new GP_Properties__c(name = 'MCF_ErrorPageURL', Long_Value__c = 'test');
        String redirectUrl;
        Test.startTest();
        redirectUrl = GC_PaymentHistoryController.getUrlToRedirect();
        System.assertNotEquals(null, redirectUrl);
        Test.stopTest();
    }
}