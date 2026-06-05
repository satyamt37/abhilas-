@isTest
private class CS_CS2SF_Create_UT { 
	static CS_CS2SF_Create.CSOpps testRequest = new CS_CS2SF_Create.CSOpps();
	
	static testMethod void runCreateTest() {
		CS_CS2SF_Create.Response_Status testExistingCUstomerResponse = new CS_CS2SF_Create.Response_Status();
		CS_CS2SF_Create.Response_Status testNewCUstomerResponse = new CS_CS2SF_Create.Response_Status();
		CreateTestData();
		Test.starttest();
		testExistingCUstomerResponse = CS_CS2SF_Create.createOpportunity(testRequest);
		testRequest.CustomerType = 'New Customer';
		testRequest.exposureCurrencyCode = 'USD';
		testRequest.dealerSupplierNumber = '54321';
		testRequest.registryId = '54321';
		testNewCUstomerResponse = CS_CS2SF_Create.createOpportunity(testRequest);
		Test.stopTest();
		system.assertEquals('SFDC10000', testExistingCUstomerResponse.Response_Code);
		system.assertEquals('SFDC10000', testNewCUstomerResponse.Response_Code);
		Opportunity newOpp1 = [select Id, Account.Name, Dealer__r.Name from Opportunity where id =:testExistingCUstomerResponse.Opp_ID];
		Opportunity newOpp2 = [select Id, Account.Name, Dealer__r.Name from Opportunity where id =:testNewCUstomerResponse.Opp_ID];
		system.assertEquals('test account', newOpp1.Account.Name);
		//system.assertEquals('first last', newOpp2.Account.Name);
		system.assertEquals('test dealer w/o supplier no', newOpp1.Dealer__r.Name);
		//system.assertEquals('test dealer w/ supplier no', newOpp2.Dealer__r.Name);
	}
	
	static testMethod void runCreateWithExistingOpp() {
		CS_CS2SF_Create.Response_Status testExistingOppResponse = new CS_CS2SF_Create.Response_Status();
		CreateTestData();
		
		RecordType oppRecType = [select id from RecordType where name like '%standard Opportunity%' limit 1];
		Account acct = [select id from Account where name = 'test existing customer'];
		Account dealer = [select id from Account where name = 'test dealer w/ supplier no' limit 1];
		Opportunity existingOpp = new Opportunity (Name = 'test opp',
													AccountId = acct.Id,
													Amount = 10000,
													currencyIsoCode = 'USD',
													CloseDate = system.today(),
													NextStep = 'next',
													StageName	 = 'Oppertunity',
													ForecastCategoryName = 'Pipeline',
													recordtypeId = oppRecType.Id,
													Dealer__c = dealer.Id);
		insert existingOpp;
		Test.starttest();
		testRequest.sfdcTempOpportunityID = existingOpp.Id;
		testExistingOppResponse = CS_CS2SF_Create.createOpportunity(testRequest);
		Test.stopTest();
		system.assertEquals('SFDC10000', testExistingOppResponse.Response_Code);
		Opportunity newOpp1 = [select Id, Account.Name, Dealer__r.Name from Opportunity where id =:testExistingOppResponse.Opp_ID];
		system.assertEquals('test existing customer', newOpp1.Account.Name);
		
	}

	static void CreateTestData(){
		testRequest.vCSContacts = new CS_CS2SF_Create.CSContacts();
		testRequest.vCSContacts.vCSContact = new list<CS_CS2SF_Create.CSContact>();
		testRequest.vRelatedParties =  new CS_CS2SF_Create.relatedParties();
		testRequest.vRelatedParties.vRelatedParty = new list<CS_CS2SF_Create.relatedParty>();
		testRequest.vCSOppProducts = new CS_CS2SF_Create.CSOppProducts();
		testRequest.vCSOppProducts.vCSOppProduct = new list<CS_CS2SF_Create.CSOppProduct>();
		
		RecordType dealerType = [select Id from RecordType where DeveloperName = 'Unison_Dealer_Account_Type'];
		insert new Account (Name = 'test existing customer',
							source__c = 'UK_CFUL_OU',
							Registry_ID__c = '1234');
		insert new Account (Name = 'test dealer w/ supplier no',
							Source__c = 'UK_CFUL_OU',
							Supplier_Number__c = '1234',
							RecordtypeId = dealerType.Id);
		insert new Account (Name = 'test dealer w/o supplier no',
							ACCOUNT_EXT_ID__c = 'UNUK_CFUL_OU_DL1234',
							RecordtypeId = dealerType.Id);
		Product2 newProduct = new Product2 (name = 'test',
											VMT_Asset_Id__c = '12345',
											isActive = true);
		Pricebook2 newPB2 = new Pricebook2(Id = Test.getStandardPricebookId(),IsActive = true);
		update newPB2;
		insert newProduct;
		
		testRequest.sourceSystem = 'Capital Stream';
		testRequest.transactionNo = '12345';
		testRequest.transactionCreationDate = '2018-07-12 10:29:10.0';
		testRequest.transactionCountryCode = 'UK';
		testRequest.transactionStatus = 'Pending';
		testRequest.isLOC = 'yes';
		testRequest.isTakeDown = 'No';
		testRequest.locTransactionId = '';
		testRequest.locOpportunityId = '';
		testRequest.financialProduct = '';
		testRequest.termInMonths = '36';
		testRequest.totalRequestedAmount = '12345';
		testRequest.currencyCode = 'GBP';
		testRequest.dealerCode = '1234';
		testRequest.dealerName = 'test dealer';
		testRequest.registryId = '1234';
		testRequest.entityType = '0';
		testRequest.customerCategory = 'Customer';
		testRequest.firstName = 'first';
		testRequest.lastName = 'name';
		testRequest.companyName = 'test account';
		testRequest.industryType = 'FY';
		testRequest.billingAddressName = 'bill to';
		testRequest.billingAddressLine1 = 'address';
		testRequest.billingAddressLine2 = '';
		testRequest.billingAddressLine3 = '';
		testRequest.billingAddressLine4 = '';
		testRequest.billingAddressCity = 'test city';
		testRequest.billingAddressCountry = 'test country';
		testRequest.phone = '1234567';
		testRequest.mobile = '1234567';
		testRequest.fax = '1234567';
		testRequest.email = 'test@test.com';
		testRequest.catAssetId = '';
		testRequest.cicCode = 'FY';
		testRequest.subCicCode = 'FY10';
		testRequest.prospectStatus = '';
		testRequest.financialProduct = '';
		testRequest.oppCurrencyCode = 'GBP';
		testRequest.isExternalDeal = '';
		testRequest.customerType = '';
		testRequest.dealerRegistryId = '12345';
		testRequest.operatingUnit = 'UK-CFUL';
		testRequest.customerNo = '11721';
		testRequest.totalPotentialExposure = '12345';
		testRequest.exposureCurrencyCode = 'GBP';
		testRequest.profitCenter = '560';
		testRequest.dealerSupplierNumber = '1234';
		testRequest.billingAddressRegionCode = 'US-CA';
        testRequest.isDirectLending = '1';
		
		CS_CS2SF_Create.CSOppProduct newOppProd = new CS_CS2SF_Create.CSOppProduct();
		newOppProd.modelId = '12345';
		newOppProd.catAssetId = '12345';
		newOppProd.AssetTypeCode = '';
		newOppProd.modelName = 'test';
		newOppProd.modelManufacturer = 'test';
		newOppProd.modelYear = '2018';
		newOppProd.productFamily = 'test';
		newOppProd.quantity = 1;
		newOppProd.unitPrice = 100;
		newOppProd.usedStatusCode = 'NEW';
		newOppProd.AssetIdentifier = '';
		newOppProd.GCSSCode = '';
		newOppProd.ProgramCode = '';
		newOppProd.ProgramType = '';
		newOppProd.UsedPct = 1.0;
		newOppProd.UsedAmt = 100;
		newOppProd.totalCashDown = 20;
		newOppProd.totalNetTrade = 20;
		newOppProd.totalRental = 20;
		testRequest.vCSOppProducts.vCSOppProduct.add(newOppProd);
		
		CS_CS2SF_Create.CSContact newContact = new CS_CS2SF_Create.CSContact();
		newContact.firstName = 'first name';
		newContact.lastName = 'last name';
		newContact.email = 'email';
		newContact.mailingStreet = 'street';
		newContact.mailingCity = 'city';
		newContact.mailingState = 'state';
		newContact.mailingCountry = 'country';
		newContact.mailingZip = 'zip';
		newContact.userId = 'id';
		newContact.isPrimary = 'yes';
		newContact.contactType = 'type';
		newContact.contactPhone = 'phone';
		newContact.contactMobile = 'mobile';
		testRequest.vCSContacts.vCSContact.add(newContact);
		
		CS_CS2SF_Create.relatedParty newRP = new CS_CS2SF_Create.relatedparty();
		newRP.relatedPartyCSNum= 'csnum';
		newRP.relatedPartyOEBSID = 'OEBSID';
		newRP.relationshipTypeCode = 'typeCode';
		newRP.ownershipPerc = 'ownership';
		newRP.isThisSignerrelatedParty = 'Yes';
		testRequest.vRelatedParties.vRelatedParty.add(newRP);
	}
}