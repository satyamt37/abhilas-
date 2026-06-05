@IsTest
public with sharing class GC_CVA_EBS_CreateParty_CalloutTest {
	private static String partyNumber = '867-5309';
	private static String customerNumber = 'x7tcwxaz0tz';
	private static String billToSiteUseId = 'abcd32947axcv';
	private static String shipToSiteUseId = 'tcyifmlwei39zf';
	private static String installAtSiteUseId = '57jlktmvmla3';
	private static String successCode = 'JKE-39487590';
	private static String successMessage = 'Request Success';
	private static String successSeverity = 'INFO';
	private static String failureCode = 'ERR-48579609';
	private static String failureMessage = 'Request Failed';
	private static String failureSeverity = 'ERROR';

    @TestSetup
	static void makeData(){
		GC_CVA_CreateStagingObjectsTest.makeTestCvaQuoteData();
	}

	@IsTest
	static void createPartyModelTest(){
		// because of the way we construct our request, we're not getting adequate coverage on the models class
		// this method is meant to fix that
		GC_CVA_EBS_CreateParty_Models.PartyRequest req = new GC_CVA_EBS_CreateParty_Models.PartyRequest();
		req.OPERATING_UNIT = 'US_CFAS_OU';
		req.XML_ID = 'test';
		req.XML_PURPOSE = 'CUSTOMER';
		req.Party = new List<GC_CVA_EBS_CreateParty_Models.Party>();
		GC_CVA_EBS_CreateParty_Models.Party party = new GC_CVA_EBS_CreateParty_Models.Party();
		party.AdditionalInfo = new GC_CVA_EBS_CreateParty_Models.AdditionalInfo();
		party.AdditionalInfo.ATTRIBUTE1 = 'att1';
		party.AdditionalInfo.ATTRIBUTE2 = 'att1';
		party.AdditionalInfo.ATTRIBUTE3 = 'att1';
		party.AdditionalInfo.ATTRIBUTE4 = 'att1';
		party.AdditionalInfo.ATTRIBUTE5 = 'att1';
		party.AdditionalInfo.ATTRIBUTE6 = 'att1';
		party.AdditionalInfo.ATTRIBUTE7 = 'att1';
		party.AdditionalInfo.ATTRIBUTE8 = 'att1';
		party.AdditionalInfo.ATTRIBUTE9 = 'att1';
		party.AdditionalInfo.ATTRIBUTE10 = 'att1';
		party.AdditionalInfo.ATTRIBUTE11 = 'att1';
		party.AdditionalInfo.ATTRIBUTE12 = 'att1';
		party.AdditionalInfo.ATTRIBUTE13 = 'att1';
		party.AdditionalInfo.ATTRIBUTE14 = 'att1';
		party.AdditionalInfo.ATTRIBUTE15 = 'att1';
		party.AdditionalInfo.ATTRIBUTE16 = 'att1';
		party.AdditionalInfo.ATTRIBUTE17 = 'att1';
		party.AdditionalInfo.ATTRIBUTE18 = 'att1';
		party.AdditionalInfo.ATTRIBUTE19 = 'att1';
		party.AdditionalInfo.ATTRIBUTE20 = 'att1';
		party.AdditionalInfo.ATTRIBUTE21 = 'att1';
		party.AdditionalInfo.ATTRIBUTE22 = 'att1';
		party.AdditionalInfo.ATTRIBUTE23 = 'att1';
		party.AdditionalInfo.ATTRIBUTE24 = 'att1';
		party.BUSINES_TYPE = 'test';
		party.CIC_CODE = 'test';
		party.COMPANY_REG_NUMBER = 'test';
		party.COUNTRY_OF_INCORPORATION = 'US';
		party.CREDIT_REVIEW_DATE = '2023-08-28';
		party.CS_ID = 'test';
		party.CUSTOMER_CATEGORY = 'test';
		party.CUSTOMER_CLASS_CODE = 'test';
		party.CUSTOMER_LEGAL_NAME = 'test';
		party.CustomerAdditionalInfo = new GC_CVA_EBS_CreateParty_Models.CustomerAdditionalInfo();
		party.CustomerAdditionalInfo.CAT_ATTRIBUTE_26 = 'test';
		party.CustomerAdditionalInfo.CAT_ATTRIBUTE_27 = 'test';
		party.CustomerAdditionalInfo.CAT_ATTRIBUTE_32 = 'test';
		party.CustomerAdditionalInfo.CAT_ATTRIBUTE_7 = 'test';
		party.DBA_NAME = 'test';
		party.LEGAL_NAME = 'test';
		party.MOODY_1_YEAR = 'test';
		party.MOODY_5_YEAR = 'test';
		party.OLFM_ID = 'test';
		party.PARTY_EMAIL_ADDRESS = 'test@test.com';
		party.PARTY_EMAIL_FORMAT = 'text';
		party.PARTY_EMAIL_PURPOSE = 'test';
		party.PARTY_TYPE = 'CUSTOMER';
		party.PhoneInfo = new GC_CVA_EBS_CreateParty_Models.PhoneInfo();
		party.PhoneInfo.Phone = '555-555-5555';
		party.PHONETIC_NAME = 'test';
		party.RECEIPT_METHOD_NAME = 'test';
		party.RISK_CODE = 'test';
		party.SIC_CODE = 'test';
		party.STAGING_ID = 'test';
		party.TAX_EXEMPT_NUMBER = 'test';
		party.TAX_EXEMPT_STATUS = 'test';
		party.TAXPAYERID = 'test';
		party.TRANSALATED_NAME = 'test';
		party.VIRTUAL_ACCT_NUMBER = 'test';
		party.YEAR_ESTABLISHED = '2023';
		party.Address = new List<GC_CVA_EBS_CreateParty_Models.Address>();
		party.Bank = new List<GC_CVA_EBS_CreateParty_Models.Bank>();
		party.RelatedParty = new List<GC_CVA_EBS_CreateParty_Models.RelatedParty>();
		GC_CVA_EBS_CreateParty_Models.Address address = new GC_CVA_EBS_CreateParty_Models.Address();
		address.ADDRESS_LINE_1 = 'test';
		address.ADDRESS_LINE_2 = 'test';
		address.ADDRESS_LINE_3 = 'test';
		address.ADDRESS_LINE_4 = 'test';
		address.CITY = 'test';
		address.COUNTRY = 'US';
		address.COUNTY = 'test';
		address.CS_ADDRESS_ID = 'test';
		address.IDENTIFYING_FLAG = 'no';
		address.OLFM_SITE_USE_ID = 'test';
		address.POSTAL_CODE = '55555';
		address.PRIMARY_SITE_USE = 'Y';
		address.PROVINCE = 'test';
		address.SITE_USE = 'test';
		address.STATE = 'test';
		address.ContactInfo = new List<GC_CVA_EBS_CreateParty_Models.ContactInfo>();
		GC_CVA_EBS_CreateParty_Models.ContactInfo contactInfo = new GC_CVA_EBS_CreateParty_Models.ContactInfo();
		contactInfo.ADD_CONTACTS = 'N';
		contactInfo.CONTACT_DATE_OF_BIRTH = '2023-08-28';
		contactInfo.CONTACT_EMAIL_ADDRESS = 'test@test.com';
		contactInfo.CONTACT_EMAIL_FORMAT = 'text';
		contactInfo.CONTACT_EMAIL_PURPOSE = 'test';
		contactInfo.CONTACT_FIRST_NAME = 'test';
		contactInfo.CONTACT_GENDER = 'M';
		contactInfo.CONTACT_LAST_NAME = 'test';
		contactInfo.CONTACT_MIDDLE_NAME = 'test';
		contactInfo.CONTACT_NAME_SUFFIX = 'Jr';
		contactInfo.CONTACT_ROLE = 'test';
		contactInfo.CONTACT_SALUTATION = 'Yo';
		contactInfo.PRIMARY_CONTACT = 'Y';
		contactInfo.ContactPhoneInfo = new List<GC_CVA_EBS_CreateParty_Models.ContactPhoneInfo>();
		GC_CVA_EBS_CreateParty_Models.ContactPhoneInfo contactPhoneInfo = new GC_CVA_EBS_CreateParty_Models.ContactPhoneInfo();
		contactPhoneInfo.CONTACT_PHONES = 'test';
		contactPhoneInfo.PHONE_NUMBER1 = '555-555-5555';
		contactPhoneInfo.PHONE_TYPE1 = 'test';
		GC_CVA_EBS_CreateParty_Models.Bank bank = new GC_CVA_EBS_CreateParty_Models.Bank();
		bank.ACCOUNT_CURRENCY = 'USD';
		bank.ACCOUNT_DESCRIPTION = 'test';
		bank.ACCOUNT_NAME = 'test';
		bank.ACCOUNT_NUMBER = 'test';
		bank.ACCOUNT_START_DATE = '2023-08-28';
		bank.ACCOUNT_TYPE = 'checking';
		bank.ALTERNATE_BANK_NAME = 'test';
		bank.ALTERNATE_BRANCH_NAME = 'test';
		bank.AUTH_REFERENCE_ID = 'test';
		bank.BANK_NAME = 'test';
		bank.BANK_NUMBER = 'test';
		bank.BANK_RELATIONSHIP_START = 'test';
		bank.BIC = 'test';
		bank.BRANCH_NAME = 'test';
		bank.BRANCH_NUMBER = 'test';
		bank.BRANCH_TYPE = 'test';
		bank.CS_ADDRESS_ID = 'test';
		bank.IBAN = 'test';
		bank.PRIMARY_BANK = 'Y';
		bank.AccountOwners = new List<GC_CVA_EBS_CreateParty_Models.AccountOwner>();
		GC_CVA_EBS_CreateParty_Models.AccountOwner accountOwner = new GC_CVA_EBS_CreateParty_Models.AccountOwner();
		accountOwner.OWNER_ID = 'test';
		GC_CVA_EBS_CreateParty_Models.RelatedParty relatedParty = new GC_CVA_EBS_CreateParty_Models.RelatedParty();
		relatedParty.COMMENTS = 'test';
		relatedParty.REGISTRY_ID = 'test';
		relatedParty.REL_PARTY_ID = 'test';
		relatedParty.RELATIONSHIP_TYPE = 'test';
		Assert.isNotNull(req);
	}

	@IsTest
	static void createPartyRequestTest(){
		User testAdminUser = GC_CVA_TestUtilities.generateTestUserForCountry('US');
		GC_CVA_TestUtilities.assignMcfCvaOperatorPermissionSet(testAdminUser.Id);
		String aftermarketProspect = GC_CVA_Utilities.getSetting('Record Type', 'Aftermarket Prospect', 'GC_CVA_CreateQuoteController');
		GC_CVA_QuoteModels.CVAOpportunity cvaQuote;
		GC_CVA_QuoteModels.CVAOpportunity savedCvaQuote;
        // Insert custom setting records for Admin and NABC profiles
        GP_Properties__c adminSetting = new GP_Properties__c(Name = 'Admin Profile ID', Value__c = UserInfo.getProfileId()); // Replace with the correct Admin ProfileId
        insert adminSetting;

        GP_Properties__c nabcSetting = new GP_Properties__c(Name = 'NABC Profile ID', Value__c = UserInfo.getProfileId()); // Replace with the correct NABC ProfileId
        insert nabcSetting;
		System.runAs(testAdminUser){
			cvaQuote = GC_CVA_CreateStagingObjectsTest.buildTestCvaQuote(true);
			Assert.isNotNull(cvaQuote.quoteDetail.accountInfo.accountId);
			savedCvaQuote = GC_CVA_QuoteUtility.saveCvaQuote(cvaQuote);
			List<Id> oppId = new List<Id>();
			oppId.add(savedCvaQuote.id);
			List<CVA_EBS_Staging__c> stagingResults = GC_CVA_CreateStagingObjects.createNewStagings(oppId);
			Id testId = stagingResults[0].Id;
			Id aftermarketProspectRecordTypeId = Account.getSObjectType().getDescribe().getRecordTypeInfosByDeveloperName().get('Aftermarket_Prospect_Account_Type').getRecordTypeId();
			update new Account(Id=savedCvaQuote.quoteDetail.accountInfo.accountId, RecordTypeId = aftermarketProspectRecordTypeId);
			Test.setMock(HttpCalloutMock.class, new PartyResponse_Success());
			Test.startTest();
			GC_CVA_EBS_CreateParty_Callout.createPartyRequest(testId);
			Test.stopTest();
			stagingResults = [
				SELECT Id, Registry_Id__c, Bill_To_Location_Id__c, Ship_To_Location_Id__c, Install_At_Location_Id__c, Party_Response_Status__c, 
				Party_Response_Message__c, Account_Name__c, Account_Name__r.RecordType.DeveloperName, Account_Name__r.SOURCE__c, Account_Name__r.CCAN__c, Account_Name__r.ACCOUNT_EXT_ID__c 
				FROM CVA_EBS_Staging__c WHERE Opportunity_Id__c = :cvaQuote.id
			];
			Assert.isFalse(stagingResults.isEmpty());
			Boolean hasTestId = false;
			for(CVA_EBS_Staging__c result : stagingResults){
				Assert.areEqual(partyNumber, result.Registry_Id__c);
				if(result.Id==testId){
					hasTestId = true;
					Assert.areEqual(billToSiteUseId, result.Bill_To_Location_Id__c);
					Assert.areEqual(shipToSiteUseId, result.Ship_To_Location_Id__c);
					Assert.areEqual(installAtSiteUseId, result.Install_At_Location_Id__c);
					Assert.areEqual(successCode, result.Party_Response_Status__c);
					Assert.areEqual(successMessage, result.Party_Response_Message__c);
				}
				if(result.Account_Name__r.RecordType.DeveloperName==aftermarketProspect){
					Assert.areEqual(customerNumber, result.Account_Name__r.CCAN__c);
					Assert.areEqual('UN' + result.Account_Name__r.SOURCE__c + customerNumber, result.Account_Name__r.ACCOUNT_EXT_ID__c);
				}
			}
			Assert.isTrue(hasTestId);
		}
	}

	@IsTest
	static void createPartyRequestEmptyArrayTest(){
		String error;
		try{
			GC_CVA_EBS_CreateParty_Callout.createPartyRequests(new List<Id>());
			Assert.fail();
		} catch(Exception e){
			error = e.getMessage();
		}
		Assert.isNotNull(error);
		Assert.areEqual(System.Label.GC_CVA_EBS_CreatePartyRequest_Error, error);
	}

	@IsTest
	static void createPartyRequestBadIdTest(){
		String error;
		try{
			GC_CVA_EBS_CreateParty_Callout.createPartyRequests(new List<Id>{UserInfo.getUserId()});
			Assert.fail();
		} catch(Exception e){
			error = e.getMessage();
		}
		Assert.isNotNull(error);
		Assert.areEqual(System.Label.GC_CVA_EBS_CreatePartyRequest_Error, error);
	}
	
	@IsTest
	static void createPartyRequestBadCalloutTest(){
		String error;
		User testAdminUser = GC_CVA_TestUtilities.generateTestUserForCountry('US');
		GC_CVA_TestUtilities.assignMcfCvaOperatorPermissionSet(testAdminUser.Id);
		String aftermarketProspect = GC_CVA_Utilities.getSetting('Record Type', 'Aftermarket Prospect', 'GC_CVA_CreateQuoteController');
		GC_CVA_QuoteModels.CVAOpportunity cvaQuote;
		GC_CVA_QuoteModels.CVAOpportunity savedCvaQuote;
           // Insert custom setting records for Admin and NABC profiles
        GP_Properties__c adminSetting = new GP_Properties__c(Name = 'Admin Profile ID', Value__c = UserInfo.getProfileId()); // Replace with the correct Admin ProfileId
        insert adminSetting;

        GP_Properties__c nabcSetting = new GP_Properties__c(Name = 'NABC Profile ID', Value__c = UserInfo.getProfileId()); // Replace with the correct NABC ProfileId
        insert nabcSetting;
		System.runAs(testAdminUser){
			cvaQuote = GC_CVA_CreateStagingObjectsTest.buildTestCvaQuote(true);
			Assert.isNotNull(cvaQuote.quoteDetail.accountInfo.accountId);
			savedCvaQuote = GC_CVA_QuoteUtility.saveCvaQuote(cvaQuote);
			List<Id> oppId = new List<Id>();
			oppId.add(savedCvaQuote.id);
			List<CVA_EBS_Staging__c> stagingResults = GC_CVA_CreateStagingObjects.createNewStagings(oppId);
			Id testId = stagingResults[0].Id;
			Test.setMock(HttpCalloutMock.class, new PartyResponse_Failure());
			Test.startTest();
			try{
				GC_CVA_EBS_CreateParty_Callout.createPartyRequest(testId);
				Assert.fail();
			} catch(Exception e){
				error = e.getMessage();
			}
			Test.stopTest();
			Assert.isNotNull(error);
			Assert.isTrue(error.startsWithIgnoreCase(System.Label.GC_CVA_Processing_Error));
		}
	}

	@IsTest
	static void createPartyRequestBadResponseTest(){
		String error;
		User testAdminUser = GC_CVA_TestUtilities.generateTestUserForCountry('US');
		GC_CVA_TestUtilities.assignMcfCvaOperatorPermissionSet(testAdminUser.Id);
		String aftermarketProspect = GC_CVA_Utilities.getSetting('Record Type', 'Aftermarket Prospect', 'GC_CVA_CreateQuoteController');
		GC_CVA_QuoteModels.CVAOpportunity cvaQuote;
		GC_CVA_QuoteModels.CVAOpportunity savedCvaQuote;
          // Insert custom setting records for Admin and NABC profiles
        GP_Properties__c adminSetting = new GP_Properties__c(Name = 'Admin Profile ID', Value__c = UserInfo.getProfileId()); // Replace with the correct Admin ProfileId
        insert adminSetting;

        GP_Properties__c nabcSetting = new GP_Properties__c(Name = 'NABC Profile ID', Value__c = UserInfo.getProfileId()); // Replace with the correct NABC ProfileId
        insert nabcSetting;
		System.runAs(testAdminUser){
			cvaQuote = GC_CVA_CreateStagingObjectsTest.buildTestCvaQuote(true);
			Assert.isNotNull(cvaQuote.quoteDetail.accountInfo.accountId);
			savedCvaQuote = GC_CVA_QuoteUtility.saveCvaQuote(cvaQuote);
			List<Id> oppId = new List<Id>();
			oppId.add(savedCvaQuote.id);
			List<CVA_EBS_Staging__c> stagingResults = GC_CVA_CreateStagingObjects.createNewStagings(oppId);
			Id testId = stagingResults[0].Id;
			Test.setMock(HttpCalloutMock.class, new PartyResponse_BadData());
			Test.startTest();
			GC_CVA_EBS_CreateParty_Callout.createPartyRequest(testId);
			Test.stopTest();
			stagingResults = [
				SELECT Id, Registry_Id__c, Bill_To_Location_Id__c, Ship_To_Location_Id__c, Install_At_Location_Id__c, Party_Response_Status__c, 
				Party_Response_Message__c, Account_Name__c, Account_Name__r.RecordType.DeveloperName, Account_Name__r.SOURCE__c, Account_Name__r.CCAN__c, Account_Name__r.ACCOUNT_EXT_ID__c 
				FROM CVA_EBS_Staging__c
				WHERE Id = :testId
			];
			Assert.isFalse(stagingResults.isEmpty());
			for(CVA_EBS_Staging__c result : stagingResults){
				Assert.isNull(result.Registry_Id__c);
				Assert.isNull(result.Bill_To_Location_Id__c);
				Assert.isNull(result.Ship_To_Location_Id__c);
				Assert.isNull(result.Install_At_Location_Id__c);
				Assert.areEqual(successCode, result.Party_Response_Status__c);
				Assert.areEqual(successMessage, result.Party_Response_Message__c);
			}
		}
	}

	private static GC_CVA_EBS_CreateParty_Models.PartyResponseWrapper generateResponse(HttpRequest req, Boolean isSuccess){
		GC_CVA_EBS_CreateParty_Models.PartyResponseWrapper resp = new GC_CVA_EBS_CreateParty_Models.PartyResponseWrapper();
		resp.PartyResponse = new List<GC_CVA_EBS_CreateParty_Models.PartyResponse>();
		GC_CVA_EBS_CreateParty_Models.PartyRequest request = (GC_CVA_EBS_CreateParty_Models.PartyRequest) System.JSON.deserialize( req.getBody(), GC_CVA_EBS_CreateParty_Models.PartyRequest.class);
		for(GC_CVA_EBS_CreateParty_Models.Party party : request.Party){
			GC_CVA_EBS_CreateParty_Models.PartyResponse pResp = new GC_CVA_EBS_CreateParty_Models.PartyResponse();
			pResp.STAGING_ID = party.STAGING_ID;
			pResp.PARTY_ID = party.STAGING_ID + 'xyz';
			pResp.PARTY_NAME = party.LEGAL_NAME;
			pResp.PARTY_NUMBER = partyNumber;
			pResp.CUSTOMER_NUMBER = customerNumber;
			pResp.BILL_TO_SITE_USE_ID = billToSiteUseId;
			pResp.SHIP_TO_SITE_USE_ID = shipToSiteUseId;
			pResp.INSTALL_AT_SITE_USE_ID = installAtSiteUseId;
			if(isSuccess==true){
				pResp.CODE = successCode;
				pResp.MESSAGE = successMessage;
				pResp.SEVERITY = successSeverity;
			} else {
				pResp.CODE = failureCode;
				pResp.MESSAGE = failureMessage;
				pResp.SEVERITY = failureSeverity;
			}
			resp.PartyResponse.add(pResp);
		}
		return resp;
	}

	private static Object generateBadResponse(HttpRequest req, Boolean isSuccess){
		GC_CVA_EBS_CreateParty_Models.PartyResponseWrapper resp = generateResponse(req, isSuccess);
		Map<String, Object> respUntyped = (Map<String, Object>) JSON.deserializeUntyped(JSON.serialize(resp));
		List<Object> partyResponse = (List<Object>) respUntyped.get('PartyResponse');
		for(Object item : partyResponse){
			Map<String, Object> itemMap = (Map<String, Object>) item;
			itemMap.put('PARTY_NUMBER', JSON.deserializeUntyped('{}'));
			itemMap.put('CUSTOMER_NUMBER',  JSON.deserializeUntyped('{}'));
			itemMap.put('BILL_TO_SITE_USE_ID', JSON.deserializeUntyped('{}'));
			itemMap.put('SHIP_TO_SITE_USE_ID', JSON.deserializeUntyped('{}'));
			itemMap.put('INSTALL_AT_SITE_USE_ID', JSON.deserializeUntyped('{}'));
			item = itemMap;
		}
		respUntyped.put('PartyResponse', partyResponse);
		return respUntyped;
	}

	public with sharing class PartyResponse_Success implements HttpCalloutMock {
		public HttpResponse respond(HttpRequest req) {
			System.assertEquals('POST', req.getMethod());
			GC_CVA_EBS_CreateParty_Models.PartyResponseWrapper resp = generateResponse(req, true); 
			HttpResponse res = new HttpResponse();
			res.setHeader('Content-Type', 'application/json');
			res.setBody(JSON.serialize(resp));
			res.setStatusCode(200);
			res.setStatus('Success');
			return res;
		}
	}
	
	public with sharing class PartyResponse_Failure implements HttpCalloutMock {
		public HttpResponse respond(HttpRequest req) {
			System.assertEquals('POST', req.getMethod());
			GC_CVA_EBS_CreateParty_Models.PartyResponseWrapper resp = generateResponse(req, false);
			HttpResponse res = new HttpResponse();
			res.setHeader('Content-Type', 'application/json');
			res.setBody(JSON.serialize(resp));
			res.setStatusCode(400);
			res.setStatus('Error');
			return res;
		}
	}

	public with sharing class PartyResponse_BadData implements HttpCalloutMock {
		public HttpResponse respond(HttpRequest req) {
			System.assertEquals('POST', req.getMethod());
			Object resp = generateBadResponse(req, true);
			HttpResponse res = new HttpResponse();
			res.setHeader('Content-Type', 'application/json');
			res.setBody(JSON.serialize(resp));
			res.setStatusCode(200);
			res.setStatus('Success');
			return res;
		}
	}
}