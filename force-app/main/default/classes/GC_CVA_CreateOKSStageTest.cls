@IsTest 
public with sharing class GC_CVA_CreateOKSStageTest {
	private static String testCCAN = '98767890';
	private static String testRegistryId = '87654321';
	private static String testSourceId = '9876543';
	private static String standardOppRecTypeId = Schema.SObjectType.Opportunity.getRecordTypeInfosByDeveloperName().get(FPD_RecordTypeConstants.STANDARD_OPPORTUNITY_RECORD_TYPE).getRecordTypeId();
	@TestSetup
	static void makeData(){
		Account testAccount = GC_TestUtil.createAccount('TEST CUSTOMER', FPD_RecordTypeConstants.UNISON_CUSTOMER_ACCOUNT_TYPE);
		testAccount.SOURCE__c = 'US_CFSC_OU';
		testAccount.CCAN__c = testCCAN;
		testAccount.Registry_ID__c = testRegistryId;
		insert testAccount;
		Opportunity testOpp = GC_TestUtil.newPartnerOpportunity('TEST CUSTOMER CS QUOTE', testAccount.Id, 30, 'Closed Won', 'Closed');
		testOpp.RecordTypeId = standardOppRecTypeId;
		testOpp.Origination_System__c = 'Capitalstream';
		insert testOpp;
	}

	@IsTest
	static void testWithNewCustomer(){
		String unisonCustomerAccountType = FPD_RecordTypeConstants.UNISON_CUSTOMER_ACCOUNT_TYPE;
		Id prospectAccountRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get(FPD_RecordTypeConstants.PROSPECT_ACCOUNT_TYPE).getRecordTypeId();
		Id aftermarketRecTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Aftermarket_Prospect_Account_Type').getRecordTypeId();
		List<Account> testAccts = [
			SELECT Id, CCAN__c, SOURCE__c, Registry_ID__c, RecordTypeId FROM Account 
			WHERE Name = 'TEST CUSTOMER' AND SOURCE__c = 'US_CFSC_OU' AND CCAN__c = :testCCAN AND Registry_ID__c = :testRegistryId
			AND RecordType.DeveloperName = :unisonCustomerAccountType
		];
		for(Account testAcct : testAccts){
			testAcct.CCAN__c = null;
			testAcct.Registry_ID__c = null;
			testAcct.RecordTypeId = prospectAccountRecordTypeId;
		}
		Opportunity opp = [
			SELECT Id, Name, CreatedDate, AccountId, CloseDate
			FROM Opportunity WHERE RecordTypeId = :standardOppRecTypeId
			AND Name = 'TEST CUSTOMER CS QUOTE'
		];
		GC_CVA_CreateOKSStage_Models.Request req = testRequest(opp);
		for(GC_CVA_CreateOKSStage_Models.CVAContractInfoWrapper info : req.CVAContractStagingToSFDC.CVAContractInfo){
			info.CVA.registryId = testRegistryId;
			info.Party.registryId = testRegistryId;
			info.CVA.cvaMachineStatusCode = 'Not New';
		}
		update testAccts;
		User testUser = GC_CVA_TestUtilities.generateTestUserForCountry('US');
		GC_CVA_TestUtilities.assignMcfCvaOperatorPermissionSet(testUser.Id);
		RestRequest request = new RestRequest();
		RestResponse response = new RestResponse();
		request.requestUri ='/services/apexrest/createOKSStage';
		request.httpMethod = 'POST';
		request.requestBody = Blob.valueOf(JSON.serialize(req));
		RestContext.request = request;
		RestContext.response = response;
		Test.startTest();
		System.runAs(testUser){
			GC_CVA_CreateOKSStage.run();
		}
		Test.stopTest();
		System.debug(response.statusCode);
		System.debug(response.responseBody.toString());
		GC_CVA_CreateOKSStage_Models.Response resp = (GC_CVA_CreateOKSStage_Models.Response) JSON.deserialize(response.responseBody.toString(), GC_CVA_CreateOKSStage_Models.Response.class);
		Assert.areEqual(200, resp.response.CVAContractStagingToSFDC[0].code);
		Assert.areEqual(testSourceId, resp.response.CVAContractStagingToSFDC[0].sourceId);
		Assert.isTrue(resp.response.CVAContractStagingToSFDC[0].message.startsWithIgnoreCase(System.Label.GC_CVA_Created_Staging_Record));
		List<CVA_EBS_Staging__c> stagingRecords = [
			SELECT Id, Filter_Discount_Code__c, Machine_Status__c, Account_Name__c, Account_Name__r.CCAN__c, Account_Name__r.Registry_ID__c, Account_Name__r.RecordTypeId, Account_Name__r.SOURCE__c, Equipment_Configuration__c
			FROM CVA_EBS_Staging__c WHERE Opportunity_Id__c = :opp.Id
		];
		Assert.isTrue(stagingRecords.size()>0);
		Assert.areEqual('.00', stagingRecords[0].Filter_Discount_Code__c);
		Map<String, Object> prodGroupToEquipConfigDefaults = GC_CVA_CreateStagingObjects.getProdGroupToEquipConfigDefaults();
		String equipConfig;
		if(!prodGroupToEquipConfigDefaults.isEmpty()){
			for(String prodGroup : prodGroupToEquipConfigDefaults.keySet()){
				equipConfig = (String) prodGroupToEquipConfigDefaults.get(prodGroup);
				break;
			}
		}
		for(CVA_EBS_Staging__c rec : stagingRecords){
			Assert.areEqual(aftermarketRecTypeId, rec.Account_Name__r.RecordTypeId);
			Assert.areEqual(null, rec.Account_Name__r.CCAN__c);
			Assert.areEqual(testRegistryId, rec.Account_Name__r.Registry_ID__c);
			Assert.areEqual(GC_CVA_TestUtilities.testSource, rec.Account_Name__r.SOURCE__c);
			Assert.areEqual('Used', rec.Machine_Status__c);
			if(String.isNotBlank(equipConfig)){
				Assert.areEqual(equipConfig, rec.Equipment_Configuration__c);
			}
		}
	}
	
    @IsTest
	static void testWithExistingCustomerNoCFASCustomer(){
		Opportunity opp = [
			SELECT Id, Name, CreatedDate, AccountId, CloseDate
			FROM Opportunity WHERE RecordTypeId = :standardOppRecTypeId
			AND Name = 'TEST CUSTOMER CS QUOTE'
		];
		Id aftermarketRecTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().
						get('Aftermarket_Prospect_Account_Type').getRecordTypeId();
		GC_CVA_CreateOKSStage_Models.Request req = testRequest(opp);
		User testUser = GC_CVA_TestUtilities.generateTestUserForCountry('US');
		GC_CVA_TestUtilities.assignMcfCvaOperatorPermissionSet(testUser.Id);
		RestRequest request = new RestRequest();
		RestResponse response = new RestResponse();
		request.requestUri ='/services/apexrest/createOKSStage';
		request.httpMethod = 'POST';
		request.requestBody = Blob.valueOf(JSON.serialize(req));
		RestContext.request = request;
		RestContext.response = response;
		Test.startTest();
		System.runAs(testUser){
			GC_CVA_CreateOKSStage.run();
		}
		Test.stopTest();
		System.debug(response.statusCode);
		System.debug(response.responseBody.toString());
		GC_CVA_CreateOKSStage_Models.Response resp = (GC_CVA_CreateOKSStage_Models.Response) JSON.deserialize(response.responseBody.toString(), GC_CVA_CreateOKSStage_Models.Response.class);
		Assert.areEqual(200, resp.response.CVAContractStagingToSFDC[0].code);
		Assert.areEqual(testSourceId, resp.response.CVAContractStagingToSFDC[0].sourceId);
		Assert.isTrue(resp.response.CVAContractStagingToSFDC[0].message.startsWithIgnoreCase(System.Label.GC_CVA_Created_Staging_Record));
		List<CVA_EBS_Staging__c> stagingRecords = [
			SELECT Id, Account_Name__c, Account_Name__r.CCAN__c, Account_Name__r.Registry_ID__c, Account_Name__r.SOURCE__c, Account_Name__r.RecordTypeId
			FROM CVA_EBS_Staging__c WHERE Opportunity_Id__c = :opp.Id
		];
		Assert.isTrue(stagingRecords.size()>0);
		for(CVA_EBS_Staging__c rec : stagingRecords){
			Assert.areEqual(aftermarketRecTypeId, rec.Account_Name__r.RecordTypeId);
			Assert.areEqual(testCCAN, rec.Account_Name__r.CCAN__c);
			Assert.areEqual(testRegistryId, rec.Account_Name__r.Registry_ID__c);
			Assert.areEqual(GC_CVA_TestUtilities.testSource, rec.Account_Name__r.SOURCE__c);
		}
	}

    @IsTest
	static void testWithExistingCustomerAndCFASCustomer(){
		Id unisonCustomerAccountId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().
						get(FPD_RecordTypeConstants.UNISON_CUSTOMER_ACCOUNT_TYPE).getRecordTypeId();
		Opportunity opp = [
			SELECT Id, Name, CreatedDate, AccountId, CloseDate
			FROM Opportunity WHERE RecordTypeId = :standardOppRecTypeId
			AND Name = 'TEST CUSTOMER CS QUOTE'
		];
		List<Account> cfasAccts = new List<Account>();
		for(Account acc : [
			SELECT Id, Name, BillingStreet, BillingCity, BillingState, BillingPostalCode, RecordTypeId, 
					SOURCE__c, Account_Ship_To_Address1__c, Account_Ship_To_City__c, Account_Ship_To_Country__c, 
					Account_Ship_To_County__c, Account_Ship_To_Region__c, Account_Ship_To_State_Province__c, 
					Account_Ship_To_Zip_Postal_Code__c, CCAN__c, Registry_ID__c
				FROM Account WHERE Id = :opp.AccountId
		]){
			cfasAccts.add(
				new Account(
					Name = acc.Name,
					Account_Country__c = acc.Account_Ship_To_Country__c,
					SOURCE__c = GC_CVA_TestUtilities.testSource,
					RecordTypeId = unisonCustomerAccountId,
					BillingStreet = acc.Account_Ship_To_Address1__c,
					BillingCity = acc.Account_Ship_To_City__c,
					BillingState = acc.Account_Ship_To_State_Province__c,
					BillingPostalCode = acc.Account_Ship_To_Zip_Postal_Code__c,
					CCAN__c = acc.CCAN__c,
					Registry_ID__c = acc.Registry_ID__c
				)
			);
		}
		insert cfasAccts;
		GC_CVA_CreateOKSStage_Models.Request req = testRequest(opp);
		User testUser = GC_CVA_TestUtilities.generateTestUserForCountry('US');
		GC_CVA_TestUtilities.assignMcfCvaOperatorPermissionSet(testUser.Id);
		RestRequest request = new RestRequest();
		RestResponse response = new RestResponse();
		request.requestUri ='/services/apexrest/createOKSStage';
		request.httpMethod = 'POST';
		request.requestBody = Blob.valueOf(JSON.serialize(req));
		RestContext.request = request;
		RestContext.response = response;
		Test.startTest();
		System.runAs(testUser){
			GC_CVA_CreateOKSStage.run();
		}
		Test.stopTest();
		System.debug(response.statusCode);
		System.debug(response.responseBody.toString());
		GC_CVA_CreateOKSStage_Models.Response resp = (GC_CVA_CreateOKSStage_Models.Response) JSON.deserialize(response.responseBody.toString(), GC_CVA_CreateOKSStage_Models.Response.class);
		Assert.areEqual(200, resp.response.CVAContractStagingToSFDC[0].code);
		Assert.areEqual(testSourceId, resp.response.CVAContractStagingToSFDC[0].sourceId);
		Assert.isTrue(resp.response.CVAContractStagingToSFDC[0].message.startsWithIgnoreCase(System.Label.GC_CVA_Created_Staging_Record));
		List<CVA_EBS_Staging__c> stagingRecords = [
			SELECT Id, Account_Name__c, Account_Name__r.CCAN__c, Account_Name__r.Registry_ID__c, Account_Name__r.SOURCE__c, Account_Name__r.RecordTypeId
			FROM CVA_EBS_Staging__c WHERE Opportunity_Id__c = :opp.Id
		];
		Assert.isTrue(stagingRecords.size()>0);
		for(CVA_EBS_Staging__c rec : stagingRecords){
			Assert.areEqual(unisonCustomerAccountId, rec.Account_Name__r.RecordTypeId);
			Assert.areEqual(testCCAN, rec.Account_Name__r.CCAN__c);
			Assert.areEqual(testRegistryId, rec.Account_Name__r.Registry_ID__c);
			Assert.areEqual(GC_CVA_TestUtilities.testSource, rec.Account_Name__r.SOURCE__c);
			Assert.areEqual(cfasAccts[0].Id, rec.Account_Name__c);
		}
	}

    @IsTest
	static void testWithExistingCustomerAndCFASCustomer2(){
		Id unisonCustomerAccountId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().
						get(FPD_RecordTypeConstants.UNISON_CUSTOMER_ACCOUNT_TYPE).getRecordTypeId();
		Opportunity opp = [
			SELECT Id, Name, CreatedDate, AccountId, CloseDate
			FROM Opportunity WHERE RecordTypeId = :standardOppRecTypeId
			AND Name = 'TEST CUSTOMER CS QUOTE'
		];
		List<Account> testAccts = [
			SELECT Id, CCAN__c, SOURCE__c, Registry_ID__c, RecordTypeId FROM Account 
			WHERE Name = 'TEST CUSTOMER' AND SOURCE__c = 'US_CFSC_OU' AND CCAN__c = :testCCAN AND Registry_ID__c = :testRegistryId
			AND RecordTypeId = :unisonCustomerAccountId
		];
		for(Account testAcct : testAccts){
			testAcct.Registry_ID__c = null;
		}
		for(Account acc : [
			SELECT Id, Name, BillingStreet, BillingCity, BillingState, BillingPostalCode, RecordTypeId, 
					SOURCE__c, Account_Ship_To_Address1__c, Account_Ship_To_City__c, Account_Ship_To_Country__c, 
					Account_Ship_To_County__c, Account_Ship_To_Region__c, Account_Ship_To_State_Province__c, 
					Account_Ship_To_Zip_Postal_Code__c, CCAN__c, Registry_ID__c
				FROM Account WHERE Id = :opp.AccountId
		]){
			testAccts.add(
				new Account(
					Name = acc.Name,
					Account_Country__c = acc.Account_Ship_To_Country__c,
					SOURCE__c = GC_CVA_TestUtilities.testSource,
					RecordTypeId = unisonCustomerAccountId,
					BillingStreet = acc.Account_Ship_To_Address1__c,
					BillingCity = acc.Account_Ship_To_City__c,
					BillingState = acc.Account_Ship_To_State_Province__c,
					BillingPostalCode = acc.Account_Ship_To_Zip_Postal_Code__c,
					CCAN__c = acc.CCAN__c,
					Registry_ID__c = acc.Registry_ID__c
				)
			);
		}
		upsert testAccts;
		Integer lastIndex = testAccts.size() - 1;
		GC_CVA_CreateOKSStage_Models.Request req = testRequest(opp);
		for(GC_CVA_CreateOKSStage_Models.CVAContractInfoWrapper info : req.CVAContractStagingToSFDC.CVAContractInfo){
			info.CVA.registryId = testRegistryId;
			info.Party.registryId = testRegistryId;
		}
		User testUser = GC_CVA_TestUtilities.generateTestUserForCountry('US');
		GC_CVA_TestUtilities.assignMcfCvaOperatorPermissionSet(testUser.Id);
		RestRequest request = new RestRequest();
		RestResponse response = new RestResponse();
		request.requestUri ='/services/apexrest/createOKSStage';
		request.httpMethod = 'POST';
		request.requestBody = Blob.valueOf(JSON.serialize(req));
		RestContext.request = request;
		RestContext.response = response;
		Test.startTest();
		System.runAs(testUser){
			GC_CVA_CreateOKSStage.run();
		}
		Test.stopTest();
		System.debug(response.statusCode);
		System.debug(response.responseBody.toString());
		GC_CVA_CreateOKSStage_Models.Response resp = (GC_CVA_CreateOKSStage_Models.Response) JSON.deserialize(response.responseBody.toString(), GC_CVA_CreateOKSStage_Models.Response.class);
		Assert.areEqual(200, resp.response.CVAContractStagingToSFDC[0].code);
		Assert.areEqual(testSourceId, resp.response.CVAContractStagingToSFDC[0].sourceId);
		Assert.isTrue(resp.response.CVAContractStagingToSFDC[0].message.startsWithIgnoreCase(System.Label.GC_CVA_Created_Staging_Record));
		List<CVA_EBS_Staging__c> stagingRecords = [
			SELECT Id, Account_Name__c, Account_Name__r.CCAN__c, Account_Name__r.Registry_ID__c, Account_Name__r.SOURCE__c, Account_Name__r.RecordTypeId
			FROM CVA_EBS_Staging__c WHERE Opportunity_Id__c = :opp.Id
		];
		Assert.isTrue(stagingRecords.size()>0);
		for(CVA_EBS_Staging__c rec : stagingRecords){
			Assert.areEqual(unisonCustomerAccountId, rec.Account_Name__r.RecordTypeId);
			Assert.areEqual(testCCAN, rec.Account_Name__r.CCAN__c);
			Assert.areEqual(testRegistryId, rec.Account_Name__r.Registry_ID__c);
			Assert.areEqual(GC_CVA_TestUtilities.testSource, rec.Account_Name__r.SOURCE__c);
			Assert.areEqual(testAccts[lastIndex].Id, rec.Account_Name__c);
		}
	}

	
    @IsTest
	static void testWithExistingCustomerAndCFASCustomer3(){
		Id unisonCustomerAccountId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().
						get(FPD_RecordTypeConstants.UNISON_CUSTOMER_ACCOUNT_TYPE).getRecordTypeId();
		Opportunity opp = [
			SELECT Id, Name, CreatedDate, AccountId, CloseDate
			FROM Opportunity WHERE RecordTypeId = :standardOppRecTypeId
			AND Name = 'TEST CUSTOMER CS QUOTE'
		];
		List<Account> testAccts = [
			SELECT Id, CCAN__c, SOURCE__c, Registry_ID__c, RecordTypeId FROM Account 
			WHERE Name = 'TEST CUSTOMER' AND SOURCE__c = 'US_CFSC_OU' AND CCAN__c = :testCCAN AND Registry_ID__c = :testRegistryId
			AND RecordTypeId = :unisonCustomerAccountId
		];
		for(Account testAcct : testAccts){
			testAcct.CCAN__c = null;
			testAcct.Registry_ID__c = null;
		}
		for(Account acc : [
			SELECT Id, Name, BillingStreet, BillingCity, BillingState, BillingPostalCode, RecordTypeId, 
					SOURCE__c, Account_Ship_To_Address1__c, Account_Ship_To_City__c, Account_Ship_To_Country__c, 
					Account_Ship_To_County__c, Account_Ship_To_Region__c, Account_Ship_To_State_Province__c, 
					Account_Ship_To_Zip_Postal_Code__c, CCAN__c, Registry_ID__c
				FROM Account WHERE Id = :opp.AccountId
		]){
			testAccts.add(
				new Account(
					Name = acc.Name,
					Account_Country__c = acc.Account_Ship_To_Country__c,
					SOURCE__c = GC_CVA_TestUtilities.testSource,
					RecordTypeId = unisonCustomerAccountId,
					BillingStreet = acc.Account_Ship_To_Address1__c,
					BillingCity = acc.Account_Ship_To_City__c,
					BillingState = acc.Account_Ship_To_State_Province__c,
					BillingPostalCode = acc.Account_Ship_To_Zip_Postal_Code__c,
					CCAN__c = acc.CCAN__c,
					Registry_ID__c = acc.Registry_ID__c
				)
			);
		}
		upsert testAccts;
		Integer lastIndex = testAccts.size() - 1;
		GC_CVA_CreateOKSStage_Models.Request req = testRequest(opp);
		for(GC_CVA_CreateOKSStage_Models.CVAContractInfoWrapper info : req.CVAContractStagingToSFDC.CVAContractInfo){
			info.CVA.registryId = testRegistryId;
			info.Party.registryId = testRegistryId;
		}
		User testUser = GC_CVA_TestUtilities.generateTestUserForCountry('US');
		GC_CVA_TestUtilities.assignMcfCvaOperatorPermissionSet(testUser.Id);
		RestRequest request = new RestRequest();
		RestResponse response = new RestResponse();
		request.requestUri ='/services/apexrest/createOKSStage';
		request.httpMethod = 'POST';
		request.requestBody = Blob.valueOf(JSON.serialize(req));
		RestContext.request = request;
		RestContext.response = response;
		Test.startTest();
		System.runAs(testUser){
			GC_CVA_CreateOKSStage.run();
		}
		Test.stopTest();
		System.debug(response.statusCode);
		System.debug(response.responseBody.toString());
		GC_CVA_CreateOKSStage_Models.Response resp = (GC_CVA_CreateOKSStage_Models.Response) JSON.deserialize(response.responseBody.toString(), GC_CVA_CreateOKSStage_Models.Response.class);
		Assert.areEqual(200, resp.response.CVAContractStagingToSFDC[0].code);
		Assert.areEqual(testSourceId, resp.response.CVAContractStagingToSFDC[0].sourceId);
		Assert.isTrue(resp.response.CVAContractStagingToSFDC[0].message.startsWithIgnoreCase(System.Label.GC_CVA_Created_Staging_Record));
		List<CVA_EBS_Staging__c> stagingRecords = [
			SELECT Id, Account_Name__c, Account_Name__r.CCAN__c, Account_Name__r.Registry_ID__c, Account_Name__r.SOURCE__c, Account_Name__r.RecordTypeId
			FROM CVA_EBS_Staging__c WHERE Opportunity_Id__c = :opp.Id
		];
		Assert.isTrue(stagingRecords.size()>0);
		for(CVA_EBS_Staging__c rec : stagingRecords){
			Assert.areEqual(unisonCustomerAccountId, rec.Account_Name__r.RecordTypeId);
			Assert.areEqual(testCCAN, rec.Account_Name__r.CCAN__c);
			Assert.areEqual(testRegistryId, rec.Account_Name__r.Registry_ID__c);
			Assert.areEqual(GC_CVA_TestUtilities.testSource, rec.Account_Name__r.SOURCE__c);
			Assert.areEqual(testAccts[lastIndex].Id, rec.Account_Name__c);
		}
	}

    @IsTest
	static void testCalloutWithDuplicateContacts(){
		Opportunity opp = [
			SELECT Id, Name, CreatedDate, AccountId, CloseDate
			FROM Opportunity WHERE RecordTypeId = :standardOppRecTypeId
			AND Name = 'TEST CUSTOMER CS QUOTE'
		];
		GC_CVA_CreateOKSStage_Models.Request req = testRequest(opp);
		Account oppAccount = [
			SELECT Id, Name, BillingStreet, BillingCity, BillingState, BillingPostalCode, RecordTypeId, 
				SOURCE__c, Account_Ship_To_Address1__c, Account_Ship_To_City__c, Account_Ship_To_Country__c, 
				Account_Ship_To_County__c, Account_Ship_To_Region__c, Account_Ship_To_State_Province__c, 
				Account_Ship_To_Zip_Postal_Code__c, CCAN__c, Registry_ID__c
			FROM Account WHERE Id = :opp.AccountId
		];
		Account testAccount = oppAccount.clone(false, false, false, false);
		testAccount.Account_Country__c = 'US';
		testAccount.SOURCE__c = 'US_CFAS_OU';
		testAccount.recordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().
				get('Aftermarket_Prospect_Account_Type').getRecordTypeId();
		insert testAccount;
		List<Contact> contactsToAdd = new List<Contact>();
		for(GC_CVA_CreateOKSStage_Models.PartyContact pc : req.CVAContractStagingToSFDC.CVAContractInfo[0].Party.contacts.contact){
			if(pc.contactMobile!=null||pc.contactPhone!=null){
				contactsToAdd.add(
					new Contact(
						FirstName = pc.contactFirstName,
						LastName = pc.contactLastName,
						Email = pc.contactEmail,
						Phone = pc.contactMobile,
						MobilePhone = pc.contactPhone,
						AccountId = testAccount.Id
					)
				);
			}
		}
		if(!contactsToAdd.isEmpty()){
			insert contactsToAdd;
		}
		User testUser = GC_CVA_TestUtilities.generateTestUserForCountry('US');
		GC_CVA_TestUtilities.assignMcfCvaOperatorPermissionSet(testUser.Id);
		RestRequest request = new RestRequest();
		RestResponse response = new RestResponse();
		request.requestUri ='/services/apexrest/createOKSStage';
		request.httpMethod = 'POST';
		request.requestBody = Blob.valueOf(JSON.serialize(req));
		RestContext.request = request;
		RestContext.response = response;
		Test.startTest();
		System.runAs(testUser){
			GC_CVA_CreateOKSStage.run();
		}
		Test.stopTest();
		System.debug(response.statusCode);
		System.debug(response.responseBody.toString());
		GC_CVA_CreateOKSStage_Models.Response resp = (GC_CVA_CreateOKSStage_Models.Response) JSON.deserialize(response.responseBody.toString(), GC_CVA_CreateOKSStage_Models.Response.class);
		Assert.areEqual(200, resp.response.CVAContractStagingToSFDC[0].code);
		Assert.areEqual(testSourceId, resp.response.CVAContractStagingToSFDC[0].sourceId);
		Assert.isTrue(resp.response.CVAContractStagingToSFDC[0].message.startsWithIgnoreCase(System.Label.GC_CVA_Created_Staging_Record));
	}

    @IsTest
	static void testCalloutWithDuplicateContacts2(){
		Opportunity opp = [
			SELECT Id, Name, CreatedDate, AccountId, CloseDate
			FROM Opportunity WHERE RecordTypeId = :standardOppRecTypeId
			AND Name = 'TEST CUSTOMER CS QUOTE'
		];
		GC_CVA_CreateOKSStage_Models.Request req = testRequest(opp);
		Account oppAccount = [
			SELECT Id, Name, BillingStreet, BillingCity, BillingState, BillingPostalCode, RecordTypeId, 
				SOURCE__c, Account_Ship_To_Address1__c, Account_Ship_To_City__c, Account_Ship_To_Country__c, 
				Account_Ship_To_County__c, Account_Ship_To_Region__c, Account_Ship_To_State_Province__c, 
				Account_Ship_To_Zip_Postal_Code__c, CCAN__c, Registry_ID__c
			FROM Account WHERE Id = :opp.AccountId
		];
		Account testAccount = oppAccount.clone(false, false, false, false);
		testAccount.Account_Country__c = 'US';
		testAccount.SOURCE__c = 'US_CFAS_OU';
		testAccount.recordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().
				get('Aftermarket_Prospect_Account_Type').getRecordTypeId();
		insert testAccount;
		List<Contact> contactsToAdd = new List<Contact>();
		for(GC_CVA_CreateOKSStage_Models.PartyContact pc : req.CVAContractStagingToSFDC.CVAContractInfo[0].Party.contacts.contact){
			if(pc.contactMobile!=null||pc.contactPhone!=null){
				contactsToAdd.add(
					new Contact(
						FirstName = pc.contactFirstName,
						LastName = pc.contactLastName,
						Email = pc.contactEmail,
						Phone = '+1 ' + pc.contactMobile,
						MobilePhone = '+1' + pc.contactPhone,
						AccountId = testAccount.Id
					)
				);
			}
		}
		if(!contactsToAdd.isEmpty()){
			insert contactsToAdd;
		}
		User testUser = GC_CVA_TestUtilities.generateTestUserForCountry('US');
		GC_CVA_TestUtilities.assignMcfCvaOperatorPermissionSet(testUser.Id);
		RestRequest request = new RestRequest();
		RestResponse response = new RestResponse();
		request.requestUri ='/services/apexrest/createOKSStage';
		request.httpMethod = 'POST';
		request.requestBody = Blob.valueOf(JSON.serialize(req));
		RestContext.request = request;
		RestContext.response = response;
		Test.startTest();
		System.runAs(testUser){
			GC_CVA_CreateOKSStage.run();
		}
		Test.stopTest();
		System.debug(response.statusCode);
		System.debug(response.responseBody.toString());
		GC_CVA_CreateOKSStage_Models.Response resp = (GC_CVA_CreateOKSStage_Models.Response) JSON.deserialize(response.responseBody.toString(), GC_CVA_CreateOKSStage_Models.Response.class);
		Assert.areEqual(200, resp.response.CVAContractStagingToSFDC[0].code);
		Assert.areEqual(testSourceId, resp.response.CVAContractStagingToSFDC[0].sourceId);
		Assert.isTrue(resp.response.CVAContractStagingToSFDC[0].message.startsWithIgnoreCase(System.Label.GC_CVA_Created_Staging_Record));
	}

    @IsTest
	static void testCalloutBadOppId(){
		Opportunity opp = [
			SELECT Id, Name, CreatedDate, AccountId, CloseDate
			FROM Opportunity WHERE RecordTypeId = :standardOppRecTypeId
			AND Name = 'TEST CUSTOMER CS QUOTE'
		];
		GC_CVA_CreateOKSStage_Models.Request req = testRequest(opp);
		String badId = GC_CVA_TestUtilities.alterId(opp.Id);
		req.CVAContractStagingToSFDC.CVAContractInfo[0].opportunityId = badId;
		User testUser = GC_CVA_TestUtilities.generateTestUserForCountry('US');
		GC_CVA_TestUtilities.assignMcfCvaOperatorPermissionSet(testUser.Id);
		RestRequest request = new RestRequest();
		RestResponse response = new RestResponse();
		request.requestUri ='/services/apexrest/createOKSStage';
		request.httpMethod = 'POST';
		request.requestBody = Blob.valueOf(JSON.serialize(req));
		RestContext.request = request;
		RestContext.response = response;
		Test.startTest();
		System.runAs(testUser){
			GC_CVA_CreateOKSStage.run();
		}
		Test.stopTest();
		System.debug(response.statusCode);
		System.debug(response.responseBody.toString());
		GC_CVA_CreateOKSStage_Models.Response resp = (GC_CVA_CreateOKSStage_Models.Response) JSON.deserialize(response.responseBody.toString(), GC_CVA_CreateOKSStage_Models.Response.class);
		Assert.areEqual(400, resp.response.CVAContractStagingToSFDC[0].code);
		Assert.areEqual(testSourceId, resp.response.CVAContractStagingToSFDC[0].sourceId);
		Assert.areEqual(System.Label.GC_CVA_No_Opportunity_Found, resp.response.CVAContractStagingToSFDC[0].message);
	}

    @IsTest
	static void testCalloutBadAccountId(){
		Opportunity opp = [
			SELECT Id, Name, CreatedDate, AccountId, CloseDate
			FROM Opportunity WHERE RecordTypeId = :standardOppRecTypeId
			AND Name = 'TEST CUSTOMER CS QUOTE'
		];
		opp.AccountId = null;
		update opp;
		GC_CVA_CreateOKSStage_Models.Request req = testRequest(opp);
		User testUser = GC_CVA_TestUtilities.generateTestUserForCountry('US');
		GC_CVA_TestUtilities.assignMcfCvaOperatorPermissionSet(testUser.Id);
		RestRequest request = new RestRequest();
		RestResponse response = new RestResponse();
		request.requestUri ='/services/apexrest/createOKSStage';
		request.httpMethod = 'POST';
		request.requestBody = Blob.valueOf(JSON.serialize(req));
		RestContext.request = request;
		RestContext.response = response;
		Test.startTest();
		System.runAs(testUser){
			GC_CVA_CreateOKSStage.run();
		}
		Test.stopTest();
		System.debug(response.statusCode);
		System.debug(response.responseBody.toString());
		GC_CVA_CreateOKSStage_Models.Response resp = (GC_CVA_CreateOKSStage_Models.Response) JSON.deserialize(response.responseBody.toString(), GC_CVA_CreateOKSStage_Models.Response.class);
		Assert.areEqual(400, resp.response.CVAContractStagingToSFDC[0].code);
		Assert.areEqual(testSourceId, resp.response.CVAContractStagingToSFDC[0].sourceId);
		Assert.areEqual(System.Label.GC_CVA_No_Account_Found_for_Contact_Attachment, resp.response.CVAContractStagingToSFDC[0].message);
	}

    @IsTest
	static void testCalloutBadRequest(){
		Opportunity opp = [
			SELECT Id, Name, CreatedDate, AccountId, CloseDate
			FROM Opportunity WHERE RecordTypeId = :standardOppRecTypeId
			AND Name = 'TEST CUSTOMER CS QUOTE'
		];
		opp.AccountId = null;
		update opp;
		GC_CVA_CreateOKSStage_Models.Request req = testRequest(opp);
		User testUser = GC_CVA_TestUtilities.generateTestUserForCountry('US');
		GC_CVA_TestUtilities.assignMcfCvaOperatorPermissionSet(testUser.Id);
		RestRequest request = new RestRequest();
		RestResponse response = new RestResponse();
		request.requestUri ='/services/apexrest/createOKSStage';
		request.httpMethod = 'POST';
		request.requestBody = Blob.valueOf('{}');
		RestContext.request = request;
		RestContext.response = response;
		Test.startTest();
		System.runAs(testUser){
			GC_CVA_CreateOKSStage.run();
		}
		Test.stopTest();
		System.debug(response.statusCode);
		System.debug(response.responseBody.toString());
		GC_CVA_CreateOKSStage_Models.Response resp = (GC_CVA_CreateOKSStage_Models.Response) JSON.deserialize(response.responseBody.toString(), GC_CVA_CreateOKSStage_Models.Response.class);
		Assert.areEqual(400, resp.response.CVAContractStagingToSFDC[0].code);
		Assert.areEqual(null, resp.response.CVAContractStagingToSFDC[0].sourceId);
		Assert.areEqual('Bad data', resp.response.CVAContractStagingToSFDC[0].message);
	}

    @IsTest
	static void testCalloutAlreadyExists(){
		String autoQuoteNew = GC_CVA_Utilities.getSetting('Field', 'AutoQuoteNew', null);
		String autoQuoteUsed = GC_CVA_Utilities.getSetting('Field', 'AutoQuoteUsed', null);
		//List<String> usedStatusCodes = new List<String>{'Used','Rental Conversion'};
		String csMachineStatus = GC_CVA_Utilities.getSetting('Field','CSMachineStatus', null);
		Map<String, Object> csMachineStatusMap = new Map<String, Object>();
		if(csMachineStatus!=null && csMachineStatus.startsWith('{') && csMachineStatus.endsWith('}')){
			csMachineStatusMap = (Map<String, Object>) JSON.deserializeUntyped(csMachineStatus);
		}
		Opportunity opp = [
			SELECT Id, Name, CreatedDate, AccountId, CloseDate
			FROM Opportunity WHERE RecordTypeId = :standardOppRecTypeId
			AND Name = 'TEST CUSTOMER CS QUOTE'
		];
		GC_CVA_CreateOKSStage_Models.Request req1 = testRequest(opp);
		GC_CVA_CreateOKSStage_Models.CVAContractInfoWrapper req = req1.CVAContractStagingToSFDC.CVAContractInfo[0];
		Decimal cvaNetCost = (String.isBlank(req.CVA.cvaNetCost)) ? 0 : Decimal.valueOf(req.CVA.cvaNetCost);
		Decimal cvaTax = (String.isBlank(req.CVA.cvaTax)) ? 0 : Decimal.valueOf(req.CVA.cvaTax);
		Decimal cvaUnitPrice = (String.isBlank(req.CVA.cvaUnitPrice)) ? 0 : Decimal.valueOf(req.CVA.cvaUnitPrice);
		Decimal cvaStateSalesTax = (String.isBlank(req.CVA.cvaStateSalesTax)) ? 0 : Decimal.valueOf(req.CVA.cvaStateSalesTax);
		Decimal cvaCountySalesTax = (String.isBlank(req.CVA.cvaCountySalesTax)) ? 0 : Decimal.valueOf(req.CVA.cvaCountySalesTax);
		Decimal cvaCitySalesTax = (String.isBlank(req.CVA.cvaCitySalesTax)) ? 0 : Decimal.valueOf(req.CVA.cvaCitySalesTax);
		Decimal cvaDistrictSalesTax = (String.isBlank(req.CVA.cvaDistrictSalesTax)) ? 0 : Decimal.valueOf(req.CVA.cvaDistrictSalesTax);
		String cvaHours = req.CVA.cvaHours;
		if(String.isNotBlank(cvaHours) && cvaHours.length()>10){
			cvaHours = cvaHours.substring(0, 10);
		}
		String machineStatus = (String) csMachineStatusMap.get(req.CVA.cvaMachineStatusCode);
		if(machineStatus==null){
			machineStatus = req.CVA.cvaMachineStatusCode;
		}
		CVA_EBS_Staging__c stagingRecord = new CVA_EBS_Staging__c(
			Opportunity_ID__c = req.opportunityId,
			Opportunity_Name__c = req.opportunityId,
			Machine_Status__c = machineStatus,
			Contract_Type__c = (machineStatus=='New') ? autoQuoteNew : autoQuoteUsed,
			Effective_Date__c = Date.valueOf(req.startDate),
			Start_Date__c = Date.valueOf(req.startDate),
			Serial_Number__c = req.CVA.machineSerialNumber,
			Model__c = req.CVA.machineModelNumber,
			CVA_Price_ID__c = req.CVA.cvaProductId,
			Term__c = Integer.valueOf(req.CVA.cvaTermValue.replaceAll('[^0-9]', '')),
			Registry_ID__c = req.CVA.registryId,
			Customer_Cost__c = cvaNetCost + cvaTax,
			CVA_Price__c = cvaUnitPrice,
			Price_ID_Description__c = req.CVA.cvaDescription,
			CVA_Hours__c = cvaHours,
			PM_Description__c = req.CVA.cvaPM,
			Digital_Service__c = req.CVA.cvaDigital,
			CVA_City_Tax__c = cvaCitySalesTax,
			CVA_County_Tax__c = cvaCountySalesTax,
			CVA_District_Tax__c = cvaDistrictSalesTax,
			CVA_State_Tax__c = cvaStateSalesTax,
			Quote_Source__c = 'CS',
			CVA_Source__c = 'OLFM',
			Account_Name__c = opp.AccountId
		);
		insert stagingRecord;
		User testUser = GC_CVA_TestUtilities.generateTestUserForCountry('US');
		GC_CVA_TestUtilities.assignMcfCvaOperatorPermissionSet(testUser.Id);
		RestRequest request = new RestRequest();
		RestResponse response = new RestResponse();
		request.requestUri ='/services/apexrest/createOKSStage';
		request.httpMethod = 'POST';
		request.requestBody = Blob.valueOf(JSON.serialize(req1));
		RestContext.request = request;
		RestContext.response = response;
		Test.startTest();
		System.runAs(testUser){
			GC_CVA_CreateOKSStage.run();
		}
		Test.stopTest();
		System.debug(response.statusCode);
		System.debug(response.responseBody.toString());
		GC_CVA_CreateOKSStage_Models.Response resp = (GC_CVA_CreateOKSStage_Models.Response) JSON.deserialize(response.responseBody.toString(), GC_CVA_CreateOKSStage_Models.Response.class);
		Assert.areEqual(400, resp.response.CVAContractStagingToSFDC[0].code);
		Assert.areEqual(testSourceId, resp.response.CVAContractStagingToSFDC[0].sourceId);
		Assert.areEqual(System.Label.GC_CVA_Staging_Record_Already_Exists, resp.response.CVAContractStagingToSFDC[0].message);
	}

	private static GC_CVA_CreateOKSStage_Models.Request testRequest(Opportunity opp){
		String prelimJSON = '{' 
			+ '"CVAContractStagingToSFDC": {'
			+ '	"CVAContractInfo": ['
			+ '		{'
			+ '			"sourceId": "' + testSourceId + '",'
			+ '			"opportunityId": "0066w000007yG3mAAE",'
			+ '			"contractSignedDate": "2023-07-19 00:00:00.0",'
			+ '			"startDate": "2023-07-19 00:00:00.0",'
			+ '			"CVA": {'
			+ '				"machineSerialNumber": "ABCD1234",'
			+ '				"machineManufactureYear": "2023",'
			+ '				"machineModelNumber": "416-07",'
			+ '				"cvaFilterDiscountCode": "0.00",'
			+ '				"cvaProductId": "GHENH203945872930",'
			+ '				"cvaTermValue": "2YR",'
			+ '				"cvaNetCost": "0",'
			+ '				"cvaUnitPrice": "1035",'
			+ '				"cvaTax": "0",'
			+ '				"cvaDescription": "2 Years/1000 Hours/500 Standard Interval/Parts Kits",'
			+ '				"cvaMachineStatusCode": "Not New",'
			+ '				"cvaHours": "1000 Hours",'
			+ '				"registryId": "' + testRegistryId + '",'
			+ '				"cvaPM": "Parts Kits",'
			+ '				"cvaDigital": "Connect",'
			+ '				"dealerRegistryId": "' + testRegistryId + '",'
			+ '				"dealerSupplierNumber": "B747",'
			+ '				"cvaCitySalesTax": "0",'
			+ '				"cvaCountySalesTax": "0",'
			+ '				"cvaDistrictSalesTax": "0",'
			+ '				"cvaStateSalesTax": "0",'
			+ '				"cvaProductGroup" : "GCI",'
			+ '				"cvaBuydownPrograms": {'
			+ '					"programs": ['
			+ '						{'
			+ '							"code": "CFAS Discount",'
			+ '							"amount": "120",'
			+ '							"businessUnit": "CFAS"'
			+ '						},'
			+ '						{'
			+ '							"code": "Dealer Discount",'
			+ '							"amount": "415",'
			+ '							"businessUnit": "DEALER"'
			+ '						},'
			+ '						{'
			+ '							"code": "MBD23USCRED3",'
			+ '							"amount": "500",'
			+ '							"businessUnit": "MBD"'
			+ '						},'
			+ '						{'
			+ '							"code": "FPD Discount",'
			+ '							"amount": "1000",'
			+ '							"businessUnit": "FPD"'
			+ '						}'
			+ '					]'
			+ '				}'
			+ '			},'
			+ '			"Party": {'
			+ '				"csId": "12345678901",'
			+ '				"legalName": "TEST CUSTOMER",'
			+ '				"contacts": {'
			+ '					"contact": ['
			+ '						{'
			+ '							"contactFirstName": "FOZZIE",'
			+ '							"contactLastName": "BEAR",'
			+ '							"contactType": "MARKET",'
			+ '							"contactTitle": "MEMBR",'
			+ '							"contactMailingStreet": "421 Muppet Blvd",'
			+ '							"contactMailingCity": "Kermit",'
			+ '							"contactMailingState": "TX",'
			+ '							"contactMailingCountry": "US",'
			+ '							"contactMailingZip": "79745",'
			+ '							"contactIsPrimary": "Yes"'
			+ '						},'
			+ '						{'
			+ '							"contactFirstName": "BUNSEN",'
			+ '							"contactLastName": "HONEYDEW",'
			+ '							"contactType": "MARKET",'
			+ '							"contactTitle": "MEMBR",'
			+ '							"contactMailingStreet": "421 Muppet Blvd",'
			+ '							"contactMailingCity": "Kermit",'
			+ '							"contactMailingState": "TX",'
			+ '							"contactMailingCountry": "US",'
			+ '							"contactMailingZip": "79745",'
			+ '							"contactIsPrimary": "No"'
			+ '						},'
			+ '						{'
			+ '							"contactFirstName": "SAM",'
			+ '							"contactLastName": "EAGLE",'
			+ '							"contactType": "MARKET",'
			+ '							"contactTitle": "MEMBR",'
			+ '							"contactMobile": "4325554321",'
			+ '							"contactEmail": "testcontact3@test.com",'
			+ '							"contactMailingStreet": "421 Muppet Blvd",'
			+ '							"contactMailingCity": "Kermit",'
			+ '							"contactMailingState": "TX",'
			+ '							"contactMailingCountry": "US",'
			+ '							"contactMailingZip": "79745",'
			+ '							"contactIsPrimary": "No"'
			+ '						},'
			+ '						{'
			+ '							"contactFirstName": "FLOYD",'
			+ '							"contactLastName": "PEPPER",'
			+ '							"contactType": "MARKET",'
			+ '							"contactTitle": "MEMBR",'
			+ '							"contactPhone": "4325554321",'
			+ '							"contactMailingStreet": "421 Muppet Blvd",'
			+ '							"contactMailingCity": "Kermit",'
			+ '							"contactMailingState": "TX",'
			+ '							"contactMailingCountry": "US",'
			+ '							"contactMailingZip": "79745",'
			+ '							"contactIsPrimary": "No"'
			+ '						}'
			+ '					]'
			+ '				},'
			+ '				"partyAddresses": {'
			+ '					"partyAddress": ['
			+ '						{'
			+ '							"siteUse": "Bill To",'
			+ '							"addressLine1": "421 Muppet Blvd",'
			+ '							"city": "Kermit",'
			+ '							"state": "TX",'
			+ '							"country": "US",'
			+ '							"postalCode": "79745",'
			+ '							"county": "Winkler"'
			+ '						},'
			+ '						{'
			+ '							"siteUse": "Install At",'
			+ '							"addressLine1": "421 Muppet Blvd",'
			+ '							"city": "Kermit",'
			+ '							"state": "TX",'
			+ '							"country": "US",'
			+ '							"postalCode": "79745",'
			+ '							"county": "Winkler"'
			+ '						}'
			+ '					]'
			+ '				}'
			+ '			}'
			+ '		}'
			+ '	]'
			+ '}'
		+'}';
		GC_CVA_CreateOKSStage_Models.Request req = (GC_CVA_CreateOKSStage_Models.Request) JSON.deserialize(prelimJSON, GC_CVA_CreateOKSStage_Models.Request.class);
		if(opp!=null){
			req.CVAContractStagingToSFDC.CVAContractInfo[0].opportunityId = opp.Id;
			req.CVAContractStagingToSFDC.CVAContractInfo[0].contractSignedDate = dateToString(opp.CreatedDate);
			req.CVAContractStagingToSFDC.CVAContractInfo[0].startDate = dateToString(opp.CloseDate);
		}
		Map<String, Object> prodGroupToEquipConfigDefaults = GC_CVA_CreateStagingObjects.getProdGroupToEquipConfigDefaults();
		if(!prodGroupToEquipConfigDefaults.isEmpty()){
			for(String prodGroup : prodGroupToEquipConfigDefaults.keySet()){
				req.CVAContractStagingToSFDC.CVAContractInfo[0].CVA.cvaProductGroup = prodGroup;
				break;
			}
		}
		return req;
	}

	private static String dateToString(Object dateValue){
		String stringValue = JSON.serialize(dateValue);
		return stringValue.replaceAll('"', '');
	}
}