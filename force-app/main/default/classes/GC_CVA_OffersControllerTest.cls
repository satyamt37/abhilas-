@IsTest 
public with sharing class GC_CVA_OffersControllerTest {
	public static String testModel = 'abcdefg';
	
    @IsTest
    static void testModelSearchResults() {
		List<CVA_Quote_Catalog__c> testData = new List<CVA_Quote_Catalog__c>();
		String cvaOffersRecordType = GC_CVA_Utilities.getSetting('Record Type', 'CVA Quote Catalog Offers', null);
			Id recTypeId = Schema.SObjectType.CVA_Quote_Catalog__c.getRecordTypeInfosByDeveloperName().get(cvaOffersRecordType).getRecordTypeId();
		CVA_Quote_Catalog__c cvas = new CVA_Quote_Catalog__c(
			Name = 'Test Offer',
			Model__c = '1234',
			RecordTypeId = recTypeId
		);
		testData.add(cvas);
		insert testData;
    
		Test.startTest();
		List<CVA_Quote_Catalog__c> testData1 = GC_CVA_OffersController.getCvaOfferModel('1234');
    	Test.stopTest();
		Assert.areEqual(testData.size(), testData1.size());
    }
	//US28704
	/*@IsTest
	static void testGetNewStatusCVADiscount(){
		List<CVA_Quote_Catalog__c> discounts = buildTestDiscounts(2);
		List<CVA_Quote_Catalog__c> testResult1 = GC_CVA_OffersController.getNewStatusCVADiscount(testModel,null, 'New');
		List<CVA_Quote_Catalog__c> testResult2 = GC_CVA_OffersController.getNewStatusCVADiscount(testModel,null, 'Used');
		Assert.areEqual(2, discounts.size());
		Assert.areEqual(1, testResult1.size());
		Assert.areEqual(1, testResult2.size());
	}*/
	
	public static List<CVA_Quote_Catalog__c> buildTestDiscounts(Integer numberOfRecords){
		List<CVA_Quote_Catalog__c> discounts = new List<CVA_Quote_Catalog__c>();
		String cvaDiscountsRecordType = GC_CVA_Utilities.getSetting('Record Type', 'CVA Quote Catalog Discounts', null);
		Id recTypeId = Schema.SObjectType.CVA_Quote_Catalog__c.getRecordTypeInfosByDeveloperName().get(cvaDiscountsRecordType).getRecordTypeId();
		for(Integer i=0; i<numberOfRecords; i++){
			discounts.add(
				new CVA_Quote_Catalog__c(
					Name = 'Test Discount ' + String.valueOf(i),
					Effective_Date__c = Date.today().addDays(-1),
					Expiration_Date__c = Date.today().addDays(1),
					Model__c = testModel,
					Discount_Amount__c = 222.33,
					Machine_Status__c = (Math.mod(i, 2) == 0) ? 'New' : 'Not New',
					RecordTypeId = recTypeId
				)
			);
		}
		insert discounts;
		return discounts;
	}

	@IsTest
	static void testGetCvaOffersFilteredInternalUser(){
		List<CVA_Quote_Catalog__c> testData = new List<CVA_Quote_Catalog__c>();
		String cvaOffersRecordType = GC_CVA_Utilities.getSetting('Record Type', 'CVA Quote Catalog Offers', null);
		Id recTypeId = Schema.SObjectType.CVA_Quote_Catalog__c.getRecordTypeInfosByDeveloperName().get(cvaOffersRecordType).getRecordTypeId();

		Id unisonDealerAccountTypeId = Account.getSObjectType().getDescribe().getRecordTypeInfosByDeveloperName().get(FPD_RecordTypeConstants.UNISON_DEALER_ACCOUNT_TYPE).getRecordTypeId();
		Account testDealer = new Account(
			Name='Test Dealer',
			CurrencyIsoCode = 'USD', 
			RecordTypeId = unisonDealerAccountTypeId,
			Dealer_Code_del__c = 'TD0',
			Account_Country__c = 'US',
			SOURCE__c = 'US_CFAS_OU',
			GC_Record_Type__c = FPD_RecordTypeConstants.UNISON_DEALER_ACCOUNT_TYPE
		);
		insert testDealer;	
		
		Dealer_Preference_Profile__c dpp = new Dealer_Preference_Profile__c(
			CVA_Participant__c = true, 
			Machine_Status_New__c = true, 
			Machine_Status_Used__c = false, 
			Machine_Status_Rental_Conversion__c = false, 
			BCP_Core__c = false, 
			CCE__c = true, 
			GCI__c = false, 
			With_Labor_Offer__c = true, 
			With_EPP_Offers__c = true, 
			With_Labor_And_TTM__c = false,
			Dealer__c = testDealer.Id
		);
		insert dpp;

      	for(Integer i = 0; i < 10; i++) {
			testData.add(
				new CVA_Quote_Catalog__c(
					Name = 'Test Offer ' + String.valueOf(i),
					Model__c = '1234',
					Effective_Date__c = Date.today().addDays(-1),
					Expiration_Date__c = Date.today().addDays(1),
					Digital_Service__c = 'VisionLink',
					Machine_Status__c = (Math.mod(i, 2) == 0) ? 'New' : 'Not New',
					Product_Group__c = (Math.mod(i, 2) == 0) ? 'CCE' : 'GCI',
					Product_Category__c = (Math.mod(i, 2) == 0) ? 'w/labor' : 'w/out labor',
					Hours__c = (Math.mod(i, 2) == 0) ? '3000 (PM), 5000 (EPP) Hours' : '3000 Hours',
					Term__c = '2 Years',
					Default_Offer__c = false,
					RecordTypeId = recTypeId
				)
			);
		}
		insert testData;

		Test.startTest();
		List<CVA_Quote_Catalog__c> results = GC_CVA_OffersController.getCvaOffersFiltered('1234', '1', '3', '500', '4000', 'VisionLink', false, testDealer.Id, 'New', false);
		System.debug('Results: ' + results);
    	Test.stopTest();
		Assert.areEqual(testData.size()/2, results.size());
	}

	
	@IsTest
	static void testGetCvaOffersBasedOnDealerCode(){
		List<CVA_Quote_Catalog__c> testData = new List<CVA_Quote_Catalog__c>();
		String cvaOffersRecordType = GC_CVA_Utilities.getSetting('Record Type', 'CVA Quote Catalog Offers', null);
		Id recTypeId = Schema.SObjectType.CVA_Quote_Catalog__c.getRecordTypeInfosByDeveloperName().get(cvaOffersRecordType).getRecordTypeId();

		Id unisonDealerAccountTypeId = Account.getSObjectType().getDescribe().getRecordTypeInfosByDeveloperName().get(FPD_RecordTypeConstants.UNISON_DEALER_ACCOUNT_TYPE).getRecordTypeId();
		String dealerCode1;
		String dealerCode2;
		Map<String, Set<String>> dealerCodeMap = GC_CVA_DealerCodeGroupController.getDealerCodeMap();
		for(String code : dealerCodeMap.keySet()){
			Set<String> codes = dealerCodeMap.get(code);
			if(codes.size()>1 && dealerCode1==null){
				for(String c : codes){
					if(dealerCode1==null){
						dealerCode1 = c;
					} else if(dealerCode2==null){
						dealerCode2 = c;
					} else {
						break;
					}
				}
				break;
			}
		}

		List<Account> testDealers = new List<Account>();
		testDealers.add(
			new Account(
				Name='Test Dealer',
				CurrencyIsoCode = 'USD', 
				RecordTypeId = unisonDealerAccountTypeId,
				Dealer_Code_del__c = dealerCode1,
				Account_Country__c = 'US',
				SOURCE__c = 'US_CFAS_OU'
			)
		);
		testDealers.add(
			new Account(
				Name='Test Dealer',
				CurrencyIsoCode = 'USD', 
				RecordTypeId = unisonDealerAccountTypeId,
				Dealer_Code_del__c = dealerCode2,
				Account_Country__c = 'US',
				SOURCE__c = 'US_CFAS_OU'
			)
		);
		insert testDealers;
		
		Dealer_Preference_Profile__c dpp = new Dealer_Preference_Profile__c(
			CVA_Participant__c = true, 
			Machine_Status_New__c = false, 
			Machine_Status_Used__c = true, 
			Machine_Status_Rental_Conversion__c = false, 
			BCP_Core__c = false, 
			CCE__c = false, 
			GCI__c = true, 
			With_Labor_Offer__c = false, 
			With_EPP_Offers__c = false, 
			With_Labor_And_TTM__c = false,
			Dealer__c = testDealers[1].Id
		);
		insert dpp;

      	for(Integer i = 0; i < 10; i++) {
			testData.add(
				new CVA_Quote_Catalog__c(
					Name = 'Test Offer ' + String.valueOf(i),
					Model__c = '1234',
					Effective_Date__c = Date.today().addDays(-1),
					Expiration_Date__c = Date.today().addDays(1),
					Digital_Service__c = 'VisionLink',
					Machine_Status__c = (Math.mod(i, 2) == 0) ? 'New' : 'Not New',
					Product_Group__c = (Math.mod(i, 2) == 0) ? 'CCE' : 'GCI',
					Product_Category__c = (Math.mod(i, 2) == 0) ? 'w/labor' : 'w/out labor',
					Hours__c = (Math.mod(i, 2) == 0) ? '3000 (PM), 5000 (EPP) Hours' : '3000 Hours',
					Term__c = '2 Years',
					Default_Offer__c = true,
					RecordTypeId = recTypeId
				)
			);
		}
		insert testData;

		Test.startTest();
		List<CVA_Quote_Catalog__c> results = GC_CVA_OffersController.getCvaOffersFiltered('1234', '1', '3', '500', '4000', 'VisionLink', true, testDealers[0].Id, 'Not New', false);
		System.debug('Results: ' + results);
    	Test.stopTest();
		Assert.areEqual(testData.size()/2, results.size());
	}

	@IsTest
	static void testGetCvaOffersFilteredDealerUser(){
		List<CVA_Quote_Catalog__c> testData = new List<CVA_Quote_Catalog__c>();
		List<User> testUser = GC_CVA_TestUtilities.generateUnisonDealers(1);
        GC_CVA_TestUtilities.assignMcfCvaOperatorPermissionSet(testUser[0].Id);
		String cvaOffersRecordType = GC_CVA_Utilities.getSetting('Record Type', 'CVA Quote Catalog Offers', null);
		Id recTypeId = Schema.SObjectType.CVA_Quote_Catalog__c.getRecordTypeInfosByDeveloperName().get(cvaOffersRecordType).getRecordTypeId();
      	for(Integer i = 0; i < 10; i++) {
			testData.add(
				new CVA_Quote_Catalog__c(
					Name = 'Test Offer ' + String.valueOf(i),
					Model__c = '1234',
					Effective_Date__c = Date.today().addDays(-1),
					Expiration_Date__c = Date.today().addDays(1),
					Digital_Service__c = 'VisionLink',
					Machine_Status__c = (Math.mod(i, 2) == 0) ? 'New' : 'Not New',
					Product_Group__c = (Math.mod(i, 2) == 0) ? 'CCE' : 'GCI',
					Product_Category__c = (Math.mod(i, 2) == 0) ? 'w/labor' : 'w/out labor',
					Hours__c = (Math.mod(i, 2) == 0) ? '3000 (PM), 5000 (EPP) Hours' : '3000 Hours',
					Term__c = '2 Years',
					Default_Offer__c = false,
					RecordTypeId = recTypeId
				)
			);
		}
		insert testData;

		System.runAs(testUser[0]){
			Test.startTest();
			List<CVA_Quote_Catalog__c> results = GC_CVA_OffersController.getCvaOffersFiltered('1234', '1', '3', '500', '5000', 'VisionLink', false, null, 'New', false);
			System.debug('Results: ' + results);
			Test.stopTest();
			Assert.areEqual(5, results.size());
		}
	}

	@IsTest
	static void testGetRecordToDelete(){
		GC_CVA_TestUtilities.TestCVAData testData = GC_CVA_TestUtilities.generateCvaQuoteTestData();
		Id aftermarketQuoteRecTypeId = Schema.Quote.getSObjectType().getDescribe().getRecordTypeInfosByDeveloperName().get('Aftermarket_Quote_Type').getRecordTypeId();
		List<Quote> quotes = new List<Quote>();
		for(Integer i=0; i<2; i++){
			quotes.add(
				new Quote(
					OpportunityId = testData.opportunities[0].Id,
					Name = 'Test Quote ' + String.valueOf(i),
					RecordTypeId = aftermarketQuoteRecTypeId
				)
			);
		}
		insert quotes;
		Assert.areEqual(2, quotes.size());
		Id quoteId = quotes[0].Id;
		Test.startTest();
		GC_CVA_OffersController.getRecordToDelete(quoteId);
		Test.stopTest();
		quotes = [SELECT Id FROM Quote WHERE OpportunityId = :testData.opportunities[0].Id];
		Assert.areEqual(1, quotes.size());
	}
    
    @IsTest
    static void testsearchSerialNoForModelNumber(){
        Test.startTest();
        String result = GC_CVA_OffersController.searchSerialNoForModelNumber('test1234');
        Test.stopTest();
        Assert.areEqual('error', result);
    }
}