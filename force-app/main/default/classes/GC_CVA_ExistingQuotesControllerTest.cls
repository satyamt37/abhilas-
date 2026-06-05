@IsTest 
public with sharing class GC_CVA_ExistingQuotesControllerTest {
	private static string cvaSerialNumber = '8675301';
	private static string eppSerialNumber = '87542146';

	@TestSetup
	static void makeData(){
		GC_CVA_TestUtilities.TestCVAData testData = GC_CVA_TestUtilities.generateCvaQuoteTestData();
		GC_CVA_TestUtilities.assignMcfCvaOperatorPermissionSet(testData.dealers[0].Id);
		GP_Properties__c adminSetting = new GP_Properties__c(Name = 'Admin Profile ID', Value__c = UserInfo.getProfileId()+'1');		
		GP_Properties__c nabcSetting = new GP_Properties__c(Name = 'NABC Profile ID', Value__c = UserInfo.getProfileId()+'1');
		insert new List<GP_Properties__c>{adminSetting, nabcSetting};
		Quote newQuote = new Quote(
			OpportunityId = testData.opportunities[0].Id,
			Name = 'Test Quote',
			CVA_Serial_Number__c = cvaSerialNumber,
            EPP_Serial_Number__c = eppSerialNumber,
            Labor_Rate_Code__c = 'TD00'
		);
		insert newQuote;
		insert new AccountShare(
			AccountId = testData.opportunities[0].AccountId, 
			AccountAccessLevel = 'Edit',
			OpportunityAccessLevel = 'Edit',
			CaseAccessLevel = 'Edit',
			RowCause = 'Manual',
			UserOrGroupId = testData.dealers[0].Id
		);
		testData.opportunities[0].Docusign_Envelope_Status__c = 'Test';
		update testData.opportunities[0];
	}

    @IsTest 
	static void getOpportunitiesTestDealer(){
		User testDealer = [
			SELECT Id, AccountId, ContactId 
			FROM User 
			WHERE UserName LIKE 'testDealer%@fpd.cat.com'
			LIMIT 1
		];
		Opportunity testOpportunity = [
			SELECT Id, AccountId, Dealer__c, CVA_Reference_Number_Auto__c, CreatedById, Quote_Status__c, CreatedDate
			FROM Opportunity 
			WHERE Dealer__c = :testDealer.AccountId
			LIMIT 1
		];
         
        
        testOpportunity.Dealer__c = testDealer.AccountId;
        update testOpportunity;
		String startDate = testOpportunity.CreatedDate.addDays(-1).format('yyyy-MM-dd');
		String endDate = testOpportunity.CreatedDate.addDays(1).format('yyyy-MM-dd');
		List<Opportunity> results;
		Test.startTest();
		//System.runAs(testDealer){
			results = GC_CVA_ExistingQuotesController.getOpportunities(
					testOpportunity.AccountId, 
					testOpportunity.Dealer__c, 
					testOpportunity.CVA_Reference_Number_Auto__c, 
					testOpportunity.CreatedById, 
					cvaSerialNumber, 
					testOpportunity.Quote_Status__c, startDate, endDate, 'Test'
			);
		//}
		Test.stopTest();
		Assert.areEqual(1, results.size());
	}
     @IsTest 
	static void getOpportunitiesTest(){
		User testDealer = [
			SELECT Id, AccountId, ContactId 
			FROM User 
			WHERE UserName LIKE 'testDealer%@fpd.cat.com'
			LIMIT 1
		];
		Opportunity testOpportunity = [
			SELECT Id, AccountId, Dealer__c, CVA_Reference_Number_Auto__c, CreatedById, Quote_Status__c, CreatedDate
			FROM Opportunity 
			WHERE Dealer__c = :testDealer.AccountId
			LIMIT 1
		];
         
        
        testOpportunity.Dealer__c = testDealer.AccountId;
        update testOpportunity;
		String startDate = testOpportunity.CreatedDate.addDays(-1).format('yyyy-MM-dd');
		String endDate = testOpportunity.CreatedDate.addDays(1).format('yyyy-MM-dd');
		List<Opportunity> results;
		Test.startTest();
		//System.runAs(testDealer){
			results = GC_CVA_ExistingQuotesController.getOpportunities(
					testOpportunity.AccountId, 
					testOpportunity.Dealer__c, 
					testOpportunity.CVA_Reference_Number_Auto__c, 
					testOpportunity.CreatedById, 
					cvaSerialNumber, 
					testOpportunity.Quote_Status__c, startDate, endDate, 'Test'
			);
		//}
		Test.stopTest();
		Assert.areEqual(1, results.size());
	}

	@IsTest
	static void getOpportunitiesNegativeTest(){
		User testDealer = [
			SELECT Id, AccountId, ContactId 
			FROM User 
			WHERE UserName LIKE 'testDealer%@fpd.cat.com'
			LIMIT 1
		];
		Opportunity testOpportunity = [
			SELECT Id, AccountId, Dealer__c, CVA_Reference_Number_Auto__c, CreatedById, Quote_Status__c, CreatedDate
			FROM Opportunity 
			WHERE Dealer__c = :testDealer.AccountId
			LIMIT 1
		];
		String startDate = testOpportunity.CreatedDate.addDays(-3).format('yyyy-MM-dd');
		String endDate = startDate;
		List<Opportunity> results;
		Test.startTest();
		System.runAs(testDealer){
			results = GC_CVA_ExistingQuotesController.getOpportunities(
					testOpportunity.AccountId, 
					testOpportunity.Dealer__c, 
					testOpportunity.CVA_Reference_Number_Auto__c, 
					testOpportunity.CreatedById, 
					cvaSerialNumber, 
					testOpportunity.Quote_Status__c, startDate, endDate, null
			);
		}
		Test.stopTest();
		Assert.areEqual(0, results.size());
	}
    
    @IsTest 
	static void getDealerOpportunitiesTest(){
		User testDealer = [
			SELECT Id, AccountId, ContactId 
			FROM User 
			WHERE UserName LIKE 'testDealer%@fpd.cat.com'
			LIMIT 1
		];
		Opportunity testOpportunity = [
			SELECT Id, AccountId, Dealer__c, CVA_Reference_Number_Auto__c, CreatedById, Quote_Status__c, CreatedDate
			FROM Opportunity 
			WHERE Dealer__c = :testDealer.AccountId
			LIMIT 1
		];
        testOpportunity.Aftermarket_Opportunity_Source__c = 'Customer';
        testOpportunity.Aftermarket_Oppty_Sub_Source__c = 'EPP Renewal';
		update testOpportunity;
		String startDate = testOpportunity.CreatedDate.addDays(-1).format('yyyy-MM-dd');
		String endDate = testOpportunity.CreatedDate.addDays(1).format('yyyy-MM-dd');
		List<Opportunity> results;
		Test.startTest();
		System.runAs(testDealer){
			results = GC_CVA_ExistingQuotesController.getOpportunities(
					testOpportunity.AccountId, 
					testOpportunity.Dealer__c, 
					testOpportunity.CVA_Reference_Number_Auto__c, 
					testOpportunity.CreatedById, 
					cvaSerialNumber, 
					testOpportunity.Quote_Status__c, startDate, endDate, 'Test'
			);
		}
		Test.stopTest();
		Assert.areEqual(0, results.size(), 'EPP Renewals should not be retrieved for a dealer.');
	}
	
	@IsTest
	static void searchByReferenceNumberTest(){
		User testDealer = [
			SELECT Id, AccountId, ContactId 
			FROM User 
			WHERE UserName LIKE 'testDealer%@fpd.cat.com'
			LIMIT 1
		];
		Opportunity testOpportunity = [
			SELECT Id, AccountId, Dealer__c, CVA_Reference_Number_Auto__c, CreatedById, Quote_Status__c, CreatedDate
			FROM Opportunity 
			WHERE Dealer__c = :testDealer.AccountId
			LIMIT 1
		];
		String searchString = testOpportunity.CVA_Reference_Number_Auto__c.substring(0, 5);
		List<Opportunity> results;
		Test.startTest();
        results = GC_CVA_ExistingQuotesController.searchByReferenceNumber(searchString);
		System.runAs(testDealer){
			results = GC_CVA_ExistingQuotesController.searchByReferenceNumber(searchString);
		}
		Test.stopTest();
		Assert.areEqual(1, results.size());
	}
	
	@IsTest
	static void searchByCustomerNameTest(){
		User testDealer = [
			SELECT Id, AccountId, ContactId 
			FROM User 
			WHERE UserName LIKE 'testDealer%@fpd.cat.com'
			LIMIT 1
		];
		Opportunity testOpportunity = [
			SELECT Id, AccountId, Account.Name, Dealer__c, CVA_Reference_Number_Auto__c, CreatedById, Quote_Status__c, CreatedDate
			FROM Opportunity 
			WHERE Dealer__c = :testDealer.AccountId
			LIMIT 1
		];
		String searchString = testOpportunity.Account.Name.substring(0, 5);
		List<Id> fixedSearchResults = new List<Id>{testOpportunity.AccountId};
		List<Account> test1;
		System.runAs(testDealer){
			Test.setFixedSearchResults(fixedSearchResults);
			Test.startTest();
			test1 = GC_CVA_ExistingQuotesController.searchByCustomerName('Test');
			Test.stopTest();
		}
	}
	
	@IsTest
	static void searchByCreatorTest(){
		User testDealer = [
			SELECT Id, AccountId, ContactId 
			FROM User 
			WHERE UserName LIKE 'testDealer%@fpd.cat.com'
			LIMIT 1
		];
        
        Id unisonCustomerAccountTypeId = Account.getSObjectType().getDescribe().getRecordTypeInfosByDeveloperName().get(FPD_RecordTypeConstants.UNISON_CUSTOMER_ACCOUNT_TYPE).getRecordTypeId();
		Account act =new Account(
					Name='Test Customer',
					CurrencyIsoCode = 'USD',
					RecordTypeId = unisonCustomerAccountTypeId,
					Account_Country__c = 'US',
					SOURCE__c = 'US_CFAS_OU'
				);	
			 
		insert act;
        
             String AFTERMARKET_OPPORTUNITY_RECORD_TYPE = 'Aftermarket_Opportunity_Record_Type';
Opportunity opp= new Opportunity(
						Name = 'Test Dealer Quote - ',
						AccountId = act.Id,
						CloseDate = System.today()+10,
						StageName = 'Dealer Quote',
						Dealer__c = testDealer.accountId,
						Down_Payment__c = 'Paid',
						Expiration_Date__c = System.date.newinstance(2000,10,10),
            			RecordTypeID = AdminUtility.getAccountRecordTypeId(AFTERMARKET_OPPORTUNITY_RECORD_TYPE),

						CurrencyIsoCode = 'USD');
        insert opp;
        
		Opportunity testOpportunity = [
			SELECT Id, AccountId, Dealer__c, CVA_Reference_Number_Auto__c, CreatedById, CreatedBy.Name, Quote_Status__c, CreatedDate
			FROM Opportunity 
			WHERE Id = :opp.Id
			LIMIT 1
		];
		String searchString = testOpportunity.CreatedBy.Name.substring(0, 5);
		List<Opportunity> results;
		Test.startTest();
		System.runAs(testDealer){
			results = GC_CVA_ExistingQuotesController.searchByCreator(searchString);
		}
		Test.stopTest();
		//Assert.areEqual(1, results.size());
	}
	
	@IsTest
	static void searchByDealerNameTest(){
		User testDealer = [
			SELECT Id, AccountId, ContactId 
			FROM User 
			WHERE UserName LIKE 'testDealer%@fpd.cat.com'
			LIMIT 1
		];
		List<Id> fixedSearchResults= new List<Id>{testDealer.AccountId};
		List<Account> accts = new List<Account>();
		for(Id acctId : fixedSearchResults){
			accts.add(new Account(Id=acctId, SOURCE__c = 'US_CFSC_OU'));
		}
		update accts;
		Test.setFixedSearchResults(fixedSearchResults);
		User testUser = GC_CVA_TestUtilities.generateTestUserForCountry('US');
		System.runAs(testUser){
			List<Account> test1 = GC_CVA_ExistingQuotesController.searchByDealerName('Test');
			Assert.areEqual(1, test1.size());
		}
	}
	
	@IsTest
	static void searchBySerialNumberTest(){
		User testDealer = [
			SELECT Id, AccountId, ContactId 
			FROM User 
			WHERE UserName LIKE 'testDealer%@fpd.cat.com'
			LIMIT 1
		];
		Opportunity testOpportunity = [
			SELECT Id, AccountId, Dealer__c, Dealer__r.Name, CVA_Reference_Number_Auto__c, CreatedById, Quote_Status__c, CreatedDate
			FROM Opportunity 
			WHERE Dealer__c = :testDealer.AccountId
			LIMIT 1
		];
		String searchString = cvaSerialNumber.substring(0, 5);
		List<Quote> results;
		Test.startTest();
		System.runAs(testDealer){
			results = GC_CVA_ExistingQuotesController.searchBySerialNumber(searchString);
		}
		Test.stopTest();
		Assert.areEqual(1, results.size());
	}
}