@IsTest 
public with sharing class GC_CVA_AftermarketProspectCleanupTest {
	private static String testCCAN = '98767890';
	private static String testRegistryId = '87654321';
	private static String testSourceId = '9876543';
	private static String testSourceDB = 'US_CFAS_OU';
	private static String standardOppRecTypeId = Schema.SObjectType.Opportunity.getRecordTypeInfosByDeveloperName().get(FPD_RecordTypeConstants.STANDARD_OPPORTUNITY_RECORD_TYPE).getRecordTypeId();

    @TestSetup
	static void makeData(){
		List<Account> testAccounts = new List<Account>();
		Account testAccount = GC_TestUtil.createAccount('TEST CUSTOMER', FPD_RecordTypeConstants.UNISON_CUSTOMER_ACCOUNT_TYPE);
		testAccount.SOURCE__c = 'US_CFSC_OU';
		testAccount.CCAN__c = testCCAN;
		testAccount.Registry_ID__c = testRegistryId;
		testAccount.CS_CustomerNo__c = testSourceId;
		testAccounts.add(testAccount);
		Account testAccount2 = GC_TestUtil.createAccount('TEST CUSTOMER', 'Aftermarket_Prospect_Account_Type');
		testAccount2.SOURCE__c = testSourceDB;
		testAccount2.CCAN__c = testCCAN;
		testAccount2.Registry_ID__c = testRegistryId;
		testAccounts.add(testAccount2);
		Account testAccount3 = GC_TestUtil.createAccount('TEST CUSTOMER', 'Aftermarket_Prospect_Account_Type');
		testAccount3.SOURCE__c = testSourceDB;
		testAccount3.CCAN__c = testCCAN;
		testAccount3.Registry_ID__c = testRegistryId;
		testAccounts.add(testAccount3);
		insert testAccounts;
		Opportunity testOpp = GC_TestUtil.newPartnerOpportunity('TEST CUSTOMER CS QUOTE', testAccount.Id, 30, 'Closed Won', 'Closed');
		testOpp.RecordTypeId = standardOppRecTypeId;
		testOpp.Origination_System__c = 'Capitalstream';
		insert testOpp;
		CVA_EBS_Staging__c testStaging = new CVA_EBS_Staging__c(
			Opportunity_Name__c = testOpp.Id,
			Account_Name__c = testAccount2.Id,
			Registry_ID__c = testRegistryId,
			CS_Customer_Number__c = testCCAN,
			Quote_Source__c = 'CS'
		);
		CVA_EBS_Staging__c testStaging2 = new CVA_EBS_Staging__c(
			Opportunity_Name__c = testOpp.Id,
			Account_Name__c = testAccount3.Id,
			Registry_ID__c = testRegistryId,
			CS_Customer_Number__c = testCCAN,
			Quote_Source__c = 'CS'
		);
		insert new List<CVA_EBS_Staging__c>{testStaging,testStaging2};
		String contactsJSON = '{"contact": [{'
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
		+ '						}]}';
		GC_CVA_CreateOKSStage_Models.PartyContacts contacts = (GC_CVA_CreateOKSStage_Models.PartyContacts) JSON.deserialize(contactsJSON, GC_CVA_CreateOKSStage_Models.PartyContacts.class);
		List<Contact> contactsToAdd = new List<Contact>();
		for(Integer i=0; i<3; i++){
			contactsToAdd.add(
				new Contact(
					AccountId = testAccount2.Id,
					FirstName = contacts.contact[i].contactFirstName,
					LastName = contacts.contact[i].contactLastName,
					Contact_Type__c = 'CVA Contact',
					Title = contacts.contact[i].contactTitle,
					Phone = contacts.contact[i].contactPhone,
					MobilePhone = contacts.contact[i].contactMobile,
					Email = contacts.contact[i].contactEmail,
					MailingStreet = contacts.contact[i].contactMailingStreet,
					MailingCity = contacts.contact[i].contactMailingCity,
					MailingState = contacts.contact[i].contactMailingState,
					MailingCountry = contacts.contact[i].contactMailingCountry,
					MailingPostalCode = contacts.contact[i].contactMailingZip
				)
			);
		}
		for(Integer i=1; i<4; i++){
			contactsToAdd.add(
				new Contact(
					AccountId = testAccount3.Id,
					FirstName = contacts.contact[i].contactFirstName,
					LastName = contacts.contact[i].contactLastName,
					Contact_Type__c = 'CVA Contact',
					Title = contacts.contact[i].contactTitle,
					Phone = contacts.contact[i].contactPhone,
					MobilePhone = contacts.contact[i].contactMobile,
					Email = contacts.contact[i].contactEmail,
					MailingStreet = contacts.contact[i].contactMailingStreet,
					MailingCity = contacts.contact[i].contactMailingCity,
					MailingState = contacts.contact[i].contactMailingState,
					MailingCountry = contacts.contact[i].contactMailingCountry,
					MailingPostalCode = contacts.contact[i].contactMailingZip
				)
			);
		}
		insert contactsToAdd;
	}

	@IsTest
	static void GC_CVA_AftermarketProspectCleanupBatchTest1(){
		List<Account> aftermarketAccts = [
			SELECT Id, SOURCE__c, CCAN__c, Registry_ID__c, (SELECT Id, FirstName, LastName, Phone, MobilePhone, Email FROM Contacts)
			FROM Account 
			WHERE RecordType.DeveloperName = 'Aftermarket_Prospect_Account_Type' AND SOURCE__c = 'US_CFAS_OU'
		];
		Assert.areEqual(2, aftermarketAccts.size());
		Assert.areEqual(3, aftermarketAccts[0].Contacts.size());
		Assert.areEqual(3, aftermarketAccts[1].Contacts.size());
		Test.startTest();
		GC_CVA_AftermarketProspectCleanupBatch testBatch = new GC_CVA_AftermarketProspectCleanupBatch();
		Database.executeBatch(testBatch, testBatch.maxBatchSize());
		Test.stopTest();
		aftermarketAccts = [
			SELECT Id, SOURCE__c, CCAN__c, Registry_ID__c, (SELECT Id, FirstName, LastName, Phone, MobilePhone, Email FROM Contacts)
			FROM Account 
			WHERE RecordType.DeveloperName = 'Aftermarket_Prospect_Account_Type' AND SOURCE__c = 'US_CFAS_OU'
		];
		Assert.areEqual(1, aftermarketAccts.size());
		Assert.areEqual(4, aftermarketAccts[0].Contacts.size());
		List<CVA_EBS_Staging__c> stagings = [
			SELECT Id, Registry_ID__c, CS_Customer_Number__c
			FROM CVA_EBS_Staging__c
			WHERE Account_Name__c = :aftermarketAccts[0].Id 
		];
		Assert.areEqual(2, stagings.size());
	}

	@IsTest
	static void GC_CVA_AftermarketProspectCleanupBatchTest2(){
		List<Account> aftermarketAccts = [
			SELECT Id, SOURCE__c, CCAN__c, Registry_ID__c, (SELECT Id, FirstName, LastName, Phone, MobilePhone, Email FROM Contacts)
			FROM Account 
			WHERE RecordType.DeveloperName = 'Aftermarket_Prospect_Account_Type' AND SOURCE__c = 'US_CFAS_OU'
		];
		Assert.areEqual(2, aftermarketAccts.size());
		Assert.areEqual(3, aftermarketAccts[0].Contacts.size());
		Assert.areEqual(3, aftermarketAccts[1].Contacts.size());
		for(Account acct : aftermarketAccts){
			acct.CCAN__c = null;
		}
		update aftermarketAccts;
		Test.startTest();
		GC_CVA_AftermarketProspectCleanupBatch testBatch = new GC_CVA_AftermarketProspectCleanupBatch();
		Database.executeBatch(testBatch, testBatch.maxBatchSize());
		Test.stopTest();
		aftermarketAccts = [
			SELECT Id, SOURCE__c, CCAN__c, Registry_ID__c, (SELECT Id, FirstName, LastName, Phone, MobilePhone, Email FROM Contacts)
			FROM Account 
			WHERE RecordType.DeveloperName = 'Aftermarket_Prospect_Account_Type' AND SOURCE__c = 'US_CFAS_OU'
		];
		Assert.areEqual(1, aftermarketAccts.size());
		Assert.areEqual(4, aftermarketAccts[0].Contacts.size());
		List<CVA_EBS_Staging__c> stagings = [
			SELECT Id, Registry_ID__c, CS_Customer_Number__c
			FROM CVA_EBS_Staging__c
			WHERE Account_Name__c = :aftermarketAccts[0].Id 
		];
		Assert.areEqual(2, stagings.size());
	}

	@IsTest
	static void GC_CVA_AftermarketProspectCleanupBatchTest3(){
		List<Account> aftermarketAccts = [
			SELECT Id, SOURCE__c, CCAN__c, Registry_ID__c, RecordTypeId, (SELECT Id, FirstName, LastName, Phone, MobilePhone, Email FROM Contacts)
			FROM Account 
			WHERE RecordType.DeveloperName = 'Aftermarket_Prospect_Account_Type' AND SOURCE__c = 'US_CFAS_OU'
		];
		Assert.areEqual(2, aftermarketAccts.size());
		Assert.areEqual(3, aftermarketAccts[0].Contacts.size());
		Assert.areEqual(3, aftermarketAccts[1].Contacts.size());
		Opportunity testOpp = [SELECT Id FROM Opportunity WHERE Name = 'TEST CUSTOMER CS QUOTE' LIMIT 1];
		Account acctToAdd = GC_TestUtil.createAccount('TEST CUSTOMER', 'Aftermarket_Prospect_Account_Type');
		acctToAdd.SOURCE__c = testSourceDB;
		acctToAdd.Registry_ID__c = testRegistryId;
		insert acctToAdd;
		CVA_EBS_Staging__c testStaging = new CVA_EBS_Staging__c(
			Opportunity_Name__c = testOpp.Id,
			Account_Name__c = acctToAdd.Id,
			Registry_ID__c = testRegistryId,
			CS_Customer_Number__c = testCCAN,
			Quote_Source__c = 'CS'
		);
		insert testStaging;
		Test.startTest();
		GC_CVA_AftermarketProspectCleanupBatch testBatch = new GC_CVA_AftermarketProspectCleanupBatch();
		Database.executeBatch(testBatch, testBatch.maxBatchSize());
		Test.stopTest();
		aftermarketAccts = [
			SELECT Id, SOURCE__c, CCAN__c, Registry_ID__c, (SELECT Id, FirstName, LastName, Phone, MobilePhone, Email FROM Contacts)
			FROM Account 
			WHERE RecordType.DeveloperName = 'Aftermarket_Prospect_Account_Type' AND SOURCE__c = 'US_CFAS_OU'
		];
		/*Assert.areEqual(1, aftermarketAccts.size());
		Assert.areEqual(4, aftermarketAccts[0].Contacts.size());*/
		List<CVA_EBS_Staging__c> stagings = [
			SELECT Id, Registry_ID__c, CS_Customer_Number__c
			FROM CVA_EBS_Staging__c
			WHERE Account_Name__c = :aftermarketAccts[0].Id 
		];
		//Assert.areEqual(3, stagings.size());
	}
	
	@IsTest
	static void GC_CVA_AftermarketProspectCleanupBatchTest4(){
		List<Account> acctsToUpdate = new List<Account>();
		for(Account acc : [
			SELECT Id, CCAN__c, Registry_ID__c
			FROM Account 
			WHERE CCAN__c = :testCCAN
			AND Registry_ID__c = :testRegistryId
		]){
			acc.Registry_ID__c = null;
			acc.CCAN__c = null;
			acctsToUpdate.add(acc);
		}
		update acctsToUpdate;
		List<Account> aftermarketAccts = [
			SELECT Id, SOURCE__c, CCAN__c, Registry_ID__c, RecordTypeId, (SELECT Id, FirstName, LastName, Phone, MobilePhone, Email FROM Contacts)
			FROM Account 
			WHERE RecordType.DeveloperName = 'Aftermarket_Prospect_Account_Type' AND SOURCE__c = 'US_CFAS_OU'
		];
		Assert.areEqual(2, aftermarketAccts.size());
		Assert.areEqual(3, aftermarketAccts[0].Contacts.size());
		Assert.areEqual(3, aftermarketAccts[1].Contacts.size());
		Opportunity testOpp = [SELECT Id FROM Opportunity WHERE Name = 'TEST CUSTOMER CS QUOTE' LIMIT 1];
		List<CVA_EBS_Staging__c> testStagings = [
			SELECT Id, CS_Customer_Number__c, Registry_ID__c, CS_ID__c, Account_Name__c
			FROM CVA_EBS_Staging__c
			WHERE Opportunity_Name__c = :testOpp.Id
		];
		for(CVA_EBS_Staging__c staging : testStagings){
			staging.CS_Customer_Number__c = null;
			staging.Registry_ID__c = null;
			staging.CS_ID__c = testSourceId;
		}
		update testStagings;
		Test.startTest();
		GC_CVA_AftermarketProspectCleanupBatch testBatch = new GC_CVA_AftermarketProspectCleanupBatch();
		Database.executeBatch(testBatch, testBatch.maxBatchSize());
		Test.stopTest();
		aftermarketAccts = [
			SELECT Id, SOURCE__c, CCAN__c, Registry_ID__c, (SELECT Id, FirstName, LastName, Phone, MobilePhone, Email FROM Contacts)
			FROM Account 
			WHERE RecordType.DeveloperName = 'Aftermarket_Prospect_Account_Type' AND SOURCE__c = 'US_CFAS_OU'
		];
		Assert.areEqual(1, aftermarketAccts.size());
		Assert.areEqual(4, aftermarketAccts[0].Contacts.size());
		List<CVA_EBS_Staging__c> stagings = [
			SELECT Id, Registry_ID__c, CS_Customer_Number__c
			FROM CVA_EBS_Staging__c
			WHERE Account_Name__c = :aftermarketAccts[0].Id 
		];
		Assert.areEqual(2, stagings.size());
	}
}