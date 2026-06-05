/**
 * @author  dbacher, salesforce.com
 * @date    8/24/18
 * @group   
 *
 * @description
 * Summary:      
 * Test Class:   
 *
 * @changes
 * -----------------------------------------------------------------------------
 * Date         Developer           Description
 * -----------------------------------------------------------------------------
 * 8/24/18      dbacher     
 */

@isTest
private class GC_BuyoutControllerTest {

	static testMethod void testBehavior_InternalUser() {
		GP_TestData.addLVLSettingsForTests();
		GP_TestData.addPortalManagerOverageIDForTests();
		GP_TestData.createCountrySettingsForChina();
		GP_TestData.addWPSUrlForTests();
		GP_TestData.addWSSecurity_crenditials();
		GP_TestData.addPageGroupsForTests();
		GP_TestData.addGPCountrySettingsForTests();

		TA_Country__c countr = new TA_Country__c();
		countr= new TA_Country__c();
		countr.Name='Canada';
		countr.Country_Code__c='CA';
		countr.CurrencyIsoCode = 'CAD';
		countr.GP_Date_Format__c ='dd/mm/yyyy';
		countr.GP_Available_Language_Codes__c = 'en_CA';
		countr.Add_Accounts__c = true;
		insert countr;

		User user = GP_TestData.createTestPortalUser();
		Contact testUserContact = [SELECT Id, AccountId FROM Contact WHERE Id = :user.ContactId LIMIT 1];
		// Contract_c__c contract = GP_TestData.createTestPortalContract();
		// contract.Country_Code__c = 'CA';
		// update contract;
		Contract_c__c contract = new Contract_c__c(
            Account__c = testUserContact.AccountId,
            Name = '999-999-999' + Math.random(),
            Branch__c = '11 Nashville',
            Commencement_Date__c = Date.newInstance(2010, 1, 1),
            Active_Assets__c = 1,
            Source__c = 'CA_CFSLU_OU',
            Branch_Code__c = 'XXXX',
            Product_Name__c = 'CFAL.OL.FXD',
            Mandate_Number__c = '423234',
            Mandate_Status__c = 'Pending',
            Net_Investment__c = 1000,
            Balance_Remaining__c = 2000,
			Country_Code__c = 'CA'
        );
        insert contract;
		System.debug('contract:'+contract);

		Asset__c testAsset = GC_TestUtil.createAsset(contract, '1234');

		GP_CountrySettings__c newDealerProperties1 = new GP_CountrySettings__c();
		newDealerProperties1.name = 'CA';
		newDealerProperties1.GP_CompanyCode__c= 'CFAL';
		newDealerProperties1.GP_Country_Code__c= 'CA';
		newDealerProperties1.GP_LetterCode__c ='TEST~TEST;TEST~TEST';
		newDealerProperties1.GP_Available_languages__c ='fr_CA';
		newDealerProperties1.GP_PayoffLetterCode__c = 'TEST~TEST;TEST~TEST';
		insert newDealerProperties1;

		GP_Properties__c newDealerProperties = new GP_Properties__c();
		newDealerProperties.Name = 'GP_PayoffEISIIBURL';
		newDealerProperties.Long_Value__c= 'https://fpdwsq.rd.cat.com:9443/DOC/TST/getbuyoutlettersfdc ';
		insert newDealerProperties;

		Test.setMock(WebServiceMock.class, new GP_Customerlib_EBS_getBuyoutQuoteMock());

		Test.startTest();
		System.runAs(new User(
				Id = UserInfo.getUserId(),
				Country__c = 'CA',
				Portal_Country__c='CA',
				Portal_Locale__c='Canada (English)',
				Portal_Language__c='en_CA',
				LanguageLocaleKey='en_CA',
				LocaleSidKey='en_CA'
		)) {
			contract = GC_BuyoutController.getContract(contract.Id);
			try {
				GC_BuyoutController.DataWrapper result = GC_BuyoutController.sendRequest(String.valueOf(System.today().addDays(1)), 'Early Payout', contract, false);
			}
			catch(Exception e){
				System.debug('Exception Error: ' + e.getMessage());
			}
			String attachmentResult = GC_BuyoutController.saveAttachment('fileName', 'filebody');
		}
		Test.stopTest();
	}

	static testMethod void testBehavior_ExternalUser() {
		GP_TestData.addLVLSettingsForTests();
		GP_TestData.addPortalManagerOverageIDForTests();
		GP_TestData.createCountrySettingsForChina();
		GP_TestData.addWPSUrlForTests();
		GP_TestData.addWSSecurity_crenditials();
		GP_TestData.addPageGroupsForTests();
		GP_TestData.addGPCountrySettingsForTests();

		TA_Country__c countr = new TA_Country__c();
		countr= new TA_Country__c();
		countr.Name='Canada';
		countr.Country_Code__c='CA';
		countr.CurrencyIsoCode = 'CAD';
		countr.GP_Date_Format__c ='dd/mm/yyyy';
		countr.GP_Available_Language_Codes__c = 'en_CA';
		countr.Add_Accounts__c = true;
		insert countr;

		User user = GP_TestData.createTestPortalUser();

		GP_CountrySettings__c newDealerProperties1 = new GP_CountrySettings__c();
		newDealerProperties1.name = 'CA';
		newDealerProperties1.GP_CompanyCode__c= 'CFAL';
		newDealerProperties1.GP_Country_Code__c= 'CA';
		newDealerProperties1.GP_LetterCode__c ='TEST~TEST;TEST~TEST';
		newDealerProperties1.GP_Available_languages__c ='fr_CA';
		newDealerProperties1.GP_PayoffLetterCode__c = 'TEST~TEST;TEST~TEST';
		insert newDealerProperties1;

		GP_Properties__c newDealerProperties = new GP_Properties__c();
		newDealerProperties.Name = 'GP_PayoffEISIIBURL';
		newDealerProperties.Long_Value__c= 'https://fpdwsq.rd.cat.com:9443/DOC/TST/getbuyoutlettersfdc ';
		insert newDealerProperties;

		Contract_c__c contract = GP_TestData.createTestPortalContract();
		contract.Country_Code__c = 'CA';
		update contract;
		System.debug('contract:'+contract);
		Asset__c testAsset = GC_TestUtil.createAsset(contract, '1234');

		insert new Contract_c__Share (ParentId = contract.Id, UserOrGroupId = user.Id, AccessLevel = 'Read');

		Test.setMock(WebServiceMock.class, new GP_Customerlib_EBS_getBuyoutQuoteMock());

		Test.startTest();
		System.runAs(user) {
			contract = GC_BuyoutController.getContract(contract.Id);
			try {
				GC_BuyoutController.DataWrapper result = GC_BuyoutController.sendRequest(String.valueOf(System.today().addDays(1)), 'Early Payout', contract, false);
			}
			catch(Exception e){}
			String attachmentResult = GC_BuyoutController.saveAttachment('fileName', 'filebody');
		}
		Test.stopTest();
	}

	static testMethod void testSendRequestWithPastDate() {
		GP_TestData.addLVLSettingsForTests();
		GP_TestData.addPortalManagerOverageIDForTests();
		GP_TestData.createCountrySettingsForChina();
		GP_TestData.addWPSUrlForTests();
		GP_TestData.addWSSecurity_crenditials();
		GP_TestData.addPageGroupsForTests();
		GP_TestData.addGPCountrySettingsForTests();

		TA_Country__c countr = new TA_Country__c();
		countr= new TA_Country__c();
		countr.Name='Canada';
		countr.Country_Code__c='CA';
		countr.CurrencyIsoCode = 'CAD';
		countr.GP_Date_Format__c ='dd/mm/yyyy';
		countr.GP_Available_Language_Codes__c = 'en_CA';
		countr.Add_Accounts__c = true;
		insert countr;

		User user = GP_TestData.createTestPortalUser();


		GP_CountrySettings__c newDealerProperties1 = new GP_CountrySettings__c();
		newDealerProperties1.name = 'CA';
		newDealerProperties1.GP_CompanyCode__c= 'CFAL';
		newDealerProperties1.GP_Country_Code__c= 'CA';
		newDealerProperties1.GP_LetterCode__c ='TEST~TEST;TEST~TEST';
		newDealerProperties1.GP_Available_languages__c ='fr_CA';
		newDealerProperties1.GP_PayoffLetterCode__c = 'TEST~TEST;TEST~TEST';
		insert newDealerProperties1;

		GP_Properties__c newDealerProperties = new GP_Properties__c();
		newDealerProperties.Name = 'GP_PayoffEISIIBURL';
		newDealerProperties.Long_Value__c= 'https://fpdwsq.rd.cat.com:9443/DOC/TST/getbuyoutlettersfdc ';
		insert newDealerProperties;

		Test.setMock(WebServiceMock.class, new GP_Customerlib_EBS_getBuyoutQuoteMock());

		Contract_c__c contract = GP_TestData.createTestPortalContract();
		contract.Country_Code__c = 'CA';
		update contract;
		System.debug('contract:'+contract);
		Asset__c testAsset = GC_TestUtil.createAsset(contract, '1234');

		insert new Contract_c__Share (ParentId = contract.Id, UserOrGroupId = user.Id, AccessLevel = 'Read');

		Test.startTest();
		System.runAs(user) {
			contract = GC_BuyoutController.getContract(contract.Id);
			try {
				GC_BuyoutController.DataWrapper result = GC_BuyoutController.sendRequest(String.valueOf(System.today().addDays(-1)), 'Early Payout', contract, false);
				System.assertEquals(Label.GP_Buyout_Date_must_be_greater_than_todays_date, result.message);
			}
			catch(Exception e){}
			String attachmentResult = GC_BuyoutController.saveAttachment('fileName', 'filebody');
		}
		Test.stopTest();
	}
    
    //----------
    static testMethod void testSendRequestWithPastDate2() {
		GP_TestData.addLVLSettingsForTests();
		GP_TestData.addPortalManagerOverageIDForTests();
		GP_TestData.createCountrySettingsForChina();
		GP_TestData.addWPSUrlForTests();
		GP_TestData.addWSSecurity_crenditials();
		GP_TestData.addPageGroupsForTests();
		GP_TestData.addGPCountrySettingsForTests();

		TA_Country__c countr = new TA_Country__c();
		countr= new TA_Country__c();
		countr.Name='US';
		countr.Country_Code__c='US';
		countr.CurrencyIsoCode = 'USD';
		countr.GP_Date_Format__c ='dd/mm/yyyy';
		countr.GP_Available_Language_Codes__c = 'en_US';
		countr.Add_Accounts__c = true;
		insert countr;

		User user = GP_TestData.createTestDealerUser();


		GP_CountrySettings__c newDealerProperties1 = new GP_CountrySettings__c();
		newDealerProperties1.name = 'US';
		newDealerProperties1.GP_CompanyCode__c= 'CFAL';
		newDealerProperties1.GP_Country_Code__c= 'US';
		newDealerProperties1.GP_LetterCode__c ='TEST~TEST;TEST~TEST';
		newDealerProperties1.GP_Available_languages__c ='en_US';
		newDealerProperties1.GP_PayoffLetterCode__c = 'TEST~TEST;TEST~TEST';
		insert newDealerProperties1;

		GP_Properties__c newDealerProperties = new GP_Properties__c();
		newDealerProperties.Name = 'GP_PayoffEISIIBURL';
		newDealerProperties.Long_Value__c= 'https://fpdwsq.rd.cat.com:9443/DOC/TST/getbuyoutlettersfdc ';
		insert newDealerProperties;

		Test.setMock(WebServiceMock.class, new GP_Customerlib_EBS_getBuyoutQuoteMock());
		//String response='{"BuyoutAmount":5000, "DocumentResponse1"=10, "DocumentResponse2"=20, "DocumentResponse"=30, "NumberOfDocuments"=5, "TotalBuyoutAmount"=40}';
		//test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(response,200));

		Contract_c__c contract = GP_TestData.createTestPortalContract();
		contract.Country_Code__c = 'US';
		update contract;
		System.debug('contract:'+contract);
		Asset__c testAsset = GC_TestUtil.createAsset(contract, '1234');

		insert new Contract_c__Share (ParentId = contract.Id, UserOrGroupId = user.Id, AccessLevel = 'Read');
        
        GC_BuyoutController.DataWrapper objDataWrapper=new GC_BuyoutController.DataWrapper();
        objDataWrapper.displayLetter=true;
        objDataWrapper.pdfurl='pdfurl';
        objDataWrapper.pdfurl1='pdfurl1';
        objDataWrapper.currencyCode='currencyCode';
        objDataWrapper.wireAddress='wireAddress';
        objDataWrapper.overnightAddress='overnightAddress';
        //objDataWrapper.assets={};
        objDataWrapper.TotalBuyoutAmount=500;

		Test.startTest();
		System.runAs(user) {
			contract = GC_BuyoutController.getContract(contract.Id);
			try {
				GC_BuyoutController.DataWrapper result = GC_BuyoutController.sendRequest(String.valueOf(System.today()), 'Early Payout', contract, false);
				System.assertEquals(Label.GP_Buyout_Date_must_be_greater_than_todays_date, result.message);
			}
			catch(Exception e){}

			String attachmentResult = GC_BuyoutController.saveAttachment('fileName', 'filebody');
		}
		Test.stopTest();
	}

    static testMethod void testSendRequestWithWrongCategory() {
		GP_TestData.addLVLSettingsForTests();
		GP_TestData.addPortalManagerOverageIDForTests();
		GP_TestData.createCountrySettingsForChina();
		GP_TestData.addWPSUrlForTests();
		GP_TestData.addWSSecurity_crenditials();
		GP_TestData.addPageGroupsForTests();
		GP_TestData.addGPCountrySettingsForTests();

		TA_Country__c countr = new TA_Country__c();
		countr= new TA_Country__c();
		countr.Name='US';
		countr.Country_Code__c='US';
		countr.CurrencyIsoCode = 'USD';
		countr.GP_Date_Format__c ='dd/mm/yyyy';
		countr.GP_Available_Language_Codes__c = 'en_US';
		countr.Add_Accounts__c = true;
		insert countr;

		 User user = GP_TestData.createTestDealerUser();


		GP_CountrySettings__c newDealerProperties1 = new GP_CountrySettings__c();
		newDealerProperties1.name = 'US';
		newDealerProperties1.GP_CompanyCode__c= 'CFAL';
		newDealerProperties1.GP_Country_Code__c= 'US';
		newDealerProperties1.GP_LetterCode__c ='TEST~TEST;TEST~TEST';
		newDealerProperties1.GP_Available_languages__c ='en_US';
		newDealerProperties1.GP_PayoffLetterCode__c = 'TEST~TEST;TEST~TEST';
		insert newDealerProperties1;

		GP_Properties__c newDealerProperties = new GP_Properties__c();
		newDealerProperties.Name = 'GP_PayoffEISIIBURL';
		newDealerProperties.Long_Value__c= 'https://fpdwsq.rd.cat.com:9443/DOC/TST/getbuyoutlettersfdc ';
		insert newDealerProperties;

		Test.setMock(WebServiceMock.class, new GP_Customerlib_EBS_getBuyoutQuoteMock());
       // Test.setMock(WebServiceMock.class, new GP_Customerlib_EBS_getBuyoutQuoteMock());

        Contract_c__c contract = GP_TestData.createTestPortalContract();
        contract.Country_Code__c = 'US';
        update contract;
        System.debug('contract:'+contract);
        Asset__c testAsset = GC_TestUtil.createAsset(contract, '1234');

		insert new Contract_c__Share (ParentId = contract.Id, UserOrGroupId = user.Id, AccessLevel = 'Read');
        
        GC_BuyoutController.DataWrapper objDataWrapper=new GC_BuyoutController.DataWrapper();
        objDataWrapper.displayLetter=true;
        objDataWrapper.pdfurl='pdfurl';
        objDataWrapper.pdfurl1='pdfurl1';
        objDataWrapper.currencyCode='currencyCode';
        objDataWrapper.wireAddress='wireAddress';
        objDataWrapper.overnightAddress='overnightAddress';
        //objDataWrapper.assets={};
        objDataWrapper.TotalBuyoutAmount=500;

		Test.startTest();
		System.runAs(user) {
		    contract = GC_BuyoutController.getContract(contract.Id);
			try {
				TA_Country__c settings = GC_BuyoutController.getCountrySettings();   
                GC_BuyoutController.DataWrapper result = GC_BuyoutController.sendRequest(String.valueOf(System.today()), 'Test Case Failure', contract, false);
                System.assertEquals('Error Test case', result.message);
                result = GC_BuyoutController.sendRequest(String.valueOf(System.today()), 'Test Case Unhandled', contract, false);
                System.assertEquals('Unhandled Test case', result.message);
			}
			catch(Exception e){

            }

			
		}
		Test.stopTest();
	}
    
	static testMethod void testGetErrorText() {
		User oebsUser = GC_TestUtil.createOEBSUser('oebsUser');
		oebsUser.LocaleSidKey = 'nl_NL';
		oebsUser.LanguageLocaleKey = 'nl_NL';
		oebsUser.Country__c = 'NL';
		oebsUser.Portal_Country__c = 'NL';
		oebsUser.Portal_Locale__c = 'nl_NL';
		update oebsUser;
		
		GC_NEUR_Payoff__mdt metadataForNL = [SELECT Dutch_Version__c,
													EBS_Message_Format__c,
													English_Version__c
											FROM GC_NEUR_Payoff__mdt 
											WHERE DeveloperName = 'Error_1'
											WITH USER_MODE];

		Test.startTest();
		System.runAs(oebsUser){
			string result = GC_BuyoutController.getErrorText('EBS :Quote Term Date must be greater than System Date');
			System.Assert.areEqual(metadataForNL.Dutch_Version__c, result);

			result = GC_BuyoutController.getErrorText('EBS: An error that is not present in metadata');
			System.Assert.areEqual('EBS: An error that is not present in metadata', result);
		}
		Test.stopTest();
	}

	static testMethod void testGetAccountInfo() {
		Account testAccount = GC_TestUtil.createCustomerAccount('ABC Test Account');
		User testCustomer = GC_TestUtil.createUSUser(testAccount);

		Contract_c__c contract = GC_TestUtil.createContract(testAccount);

		Contract_c__Share conshare = new Contract_c__Share();
        conshare.ParentId = contract.Id;
        conshare.AccessLevel = 'Read';
        conshare.UserOrGroupId = testCustomer.Id;
        insert conshare;

		Test.startTest();
		System.runAs(testCustomer) {
			GC_Utility.GtmAcctInfo result = GC_BuyoutController.getAccountInfo(contract.Id);
			System.Assert.areEqual('ABC Test Account', result.companyName);
		}
		Test.stopTest();
	}
}