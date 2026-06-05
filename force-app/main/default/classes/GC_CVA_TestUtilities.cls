/**
 * class containing methods for generating test data for various CVA-related test classes
 * 
 * @author Perficient
 * @date 7/19/2022
 */

@IsTest 
public with sharing class GC_CVA_TestUtilities {
	static public String testSource = 'US_CFAS_OU';
	static public String testCountry = 'US';
	static public List<String> customDealerCode;

    public static TestCVAData generateServiceIntervalTestData(){
		TestCVAData returnMap = new TestCVAData();
		Integer dealerCount = 1;
		Integer accountsPerDealer = 1;
		List<User> dealers = generateUnisonDealers(dealerCount);
		List<Account> customers = generateUnisonCustomers(dealers, accountsPerDealer);
		List<Case> cases = generateServiceIntervals(dealers, customers);
		returnMap.dealers = dealers;
		returnMap.customers = customers;
		returnMap.cases = cases;
		return returnMap;
	}

	public static TestCVAData generateCvaQuoteTestData(){
		TestCVAData returnMap = new TestCVAData();
		Integer dealerCount = 1;
		Integer accountsPerDealer = 1;
		List<User> dealers = generateUnisonDealers(dealerCount);
		List<Account> customers = generateUnisonCustomers(dealers, accountsPerDealer);
		List<Opportunity> opportunities = generateCvaQuotes(dealers, customers);
		returnMap.dealers = dealers;
		returnMap.customers = customers;
		returnMap.opportunities = opportunities;
		return returnMap;
	}

	public static List<Case> generateServiceIntervals(List<User> dealers, List<Account> customers){
		List<Case> cases = new List<Case>();
		String UPFRONT = GC_CVA_Utilities.getSetting('Field', 'Case - CVA Interval - Upfront', null);
		Double accountsPerDealerDouble = customers.size()/dealers.size();
		Integer accountsPerDealer = accountsPerDealerDouble.intValue();
		Integer curCustCnt = 0;
		Id recordTypeId = Case.getSObjectType().getDescribe().getRecordTypeInfosByDeveloperName().get(FPD_RecordTypeConstants.CUSTOMER_SERVICES).getRecordTypeId();
		Id contractRecordTypeId = Contract_c__c.getSObjectType().getDescribe().getRecordTypeInfosByDeveloperName().get('Aftermarket_Contract_Record_Type').getRecordTypeId();
		dealers = [SELECT Id, AccountId FROM User WHERE Id IN :dealers];
		List<Contract_c__c> contracts = new List<Contract_c__c>();
		List<Asset__c> assets = new List<Asset__c>();
		List<CaseContract__c> caseContracts = new List<CaseContract__c>();
		List<CaseAssets__c> caseAssets = new List<CaseAssets__c>();
		List<Preventative_Maintenance__c> pmList = new List<Preventative_Maintenance__c>();
		User u = new User(Id=UserInfo.getUserId());
		for(User dealer : dealers){
			for(Integer i=0; i<accountsPerDealer; i++){
				if(customers.size()>curCustCnt){
					Account customer = customers[curCustCnt];
					Id dealerId = dealer.AccountId;
					Id accountId = customer.Id;
					contracts.add(
						new Contract_c__c(
							Name = 'CON-000' + String.valueOf(curCustCnt+1), 
							Account__c=accountId, 
							Active_Assets__c=2,
							RecordTypeId = contractRecordTypeId,
							SOURCE__c = testSource,
							Dealer_Name__c = dealerId
						)
					);
				}
				curCustCnt+=1;
			}
		}
		// insert cases;
		insert contracts;
		System.runAs(u){
			String snBase = 'ASSET-0';
			String pmBase = 'Used Pm';
			Integer i = 0;
			for(Contract_c__c c : contracts){
				assets.add(
					new Asset__c(
						Contract_Number__c = c.Id, 
						Account__c=c.Account__c,
						CVA_Status__c = 'Active',
						Agreement_Type__c = 'Used Asset',
						SerialNumber__c = snBase + String.valueOf(i)
					)
				);
				i+=1;
			}
            
            // One Agreement Asset with Hours = 1000, Years = '24'
            Asset__c newAsset = new Asset__c(
                Contract_Number__c = contracts[0].Id,
                Account__c = contracts[0].Account__c,
                CVA_Status__c = 'Active',
                Agreement_Type__c = 'Used Asset',
                CVA_Hours__c = 1000,
                CVA_Years__c = '24',
                SerialNumber__c = 'USED-ASSET-001'
            );
            assets.add(newAsset);
            
            // Asset with invalid non-numeric Years
            Asset__c nonNumericAsset = new Asset__c(
                Contract_Number__c = contracts[0].Id,
                Account__c = contracts[0].Account__c,
                CVA_Status__c = 'Active',
                Agreement_Type__c = 'Used Agreement',
                CVA_Hours__c = 2000,
                CVA_Years__c = 'invalid', 
                SerialNumber__c = 'Used-ASSET-002'
            );
            assets.add(nonNumericAsset);
            
			insert assets;
			Map<Id, Contract_c__c> AssetToContract = new Map<Id, Contract_c__c>();
			Map<Id, Asset__c> AssetMap = new Map<Id, Asset__c>();
			for(Asset__c asst : assets){
				AssetMap.put(asst.Id, asst);
				for(Contract_c__c c : contracts){
					if(c.Id == asst.Contract_Number__c){
						AssetToContract.put(asst.Id, c);
						break;
					}
				}
			}
			i = 0;
			for(Asset__c a : assets){
				pmList.add(
					new Preventative_Maintenance__c(
						Asset__c = a.Id,
						Completed__c = 'NO',
						Interval_Name__c = pmBase + String.valueOf(i),
						Interval_Sequence__c = 8
					)
				);
				i+=1;
			}
            
            //  PM for PM2 logic — triggers (1000 hrs)
            pmList.add(new Preventative_Maintenance__c(
                Asset__c = newAsset.Id,
                Completed__c = 'NO',
                Interval_Name__c = 'Used PM2',
                Interval_Sequence__c = 1000
            ));
            
            // One PM with Interval_Sequence__c = 1500 and Interval_Name__c = "Used PM 2"
            Preventative_Maintenance__c pmPM2 = new Preventative_Maintenance__c(
                Asset__c = newAsset.Id,
                Completed__c = 'NO',
                Interval_Name__c = 'Used PM2',
                Interval_Sequence__c = 1500
            );
            pmList.add(pmPM2);
            
			insert pmList;
			
			for(Preventative_Maintenance__c pm : pmList){
				Contract_c__c c = AssetToContract.get(pm.Asset__c);
				Asset__c asst = AssetMap.get(pm.Asset__c);
				cases.add(new Case(
					AccountId = c.Account__c,
					Dealer_Name__c = c.Dealer_Name__c,
					RecordTypeId = recordTypeId,
					Status = 'Open',
					Origin = 'Internal',
					Type = 'Service Interval',
					CurrencyIsoCode = 'USD',
					Preventative_Maintenance__c = pm.Id,
					FPD_Division__c = 'CFAS',
					FPD_Office__c = 'Americas',
					Source__c = 'US_CFAS_OU',
					CS_Transaction_ID__c = 'TEST-' + pm.Id,
					Source_System__c = 'ADM',
					Sub_Type__c = 'Used',
					Subject = asst.SerialNumber__c, 
					Sub_Type_1__c = pm.Interval_Name__c.replace('Used ', ''),
					CVA_Interval__c = UPFRONT
				));
			}
			insert cases;
			for(Case c : cases){
				for(Contract_c__c con : contracts){
					if(con.Account__c==c.AccountId){
						caseContracts.add(
							new CaseContract__c(
								Contract__c = con.Id,
								Case__c = c.Id
							)
						);
					}
				}
				for(Asset__c a : assets){
					if(a.Account__c==c.AccountId){
						caseAssets.add(
							new CaseAssets__c(
								Asset__c = a.Id,
								Case__c = c.Id
							)
						);
					}
				}
			}
			insert caseContracts;
			insert caseAssets;
		}
		return cases;
	}

	public static List<Opportunity> generateCvaQuotes(List<User> dealers, List<Account> customers){
		List<Opportunity> opportunities = new List<Opportunity>();
		Double accountsPerDealerDouble = customers.size()/dealers.size();
		Integer accountsPerDealer = accountsPerDealerDouble.intValue();
		Integer curCustCnt = 0;
		Id recordTypeId =  Opportunity.getSObjectType().getDescribe().getRecordTypeInfosByDeveloperName().get('Aftermarket_Opportunity_Record_Type').getRecordTypeId();
		dealers = [SELECT Id, AccountId FROM User WHERE Id IN :dealers];
		for(User dealer : dealers){
			for(Integer i=0; i<accountsPerDealer; i++){
				if(customers.size()>curCustCnt){
					Account customer = customers[curCustCnt];
					Id dealerId = dealer.AccountId;
					Id accountId = customer.Id;
					opportunities.add(new Opportunity(
						Name = 'Test Dealer Quote - ' + dealerId + ' - ' + accountId,
						AccountId = accountId,
						CloseDate = System.today()+10,
						StageName = 'Dealer Quote',
						Dealer__c = dealerId,
						Down_Payment__c = 'Paid',
						Expiration_Date__c = System.date.newinstance(2000,10,10),
						RecordTypeId = recordTypeId,
						CurrencyIsoCode = 'USD'
					));
				}
				curCustCnt+=1;
			}
		}
		insert opportunities;
		return opportunities;
	}

	public static List<User> generateUnisonDealers(Integer count){
		List<Account> accounts = new List<Account>();
		List<Contact> contacts = new List<Contact>();
		List<Dealer_Preference_Profile__c> dpp = new List<Dealer_Preference_Profile__c>();
		List<User> users = new List<User>();
		Id FPDDealerPartnerProfileId = [SELECT Id FROM Profile WHERE Name = 'FPD-Dealer Partner'].Id;
		Id unisonDealerAccountTypeId = Account.getSObjectType().getDescribe().getRecordTypeInfosByDeveloperName().get(FPD_RecordTypeConstants.UNISON_DEALER_ACCOUNT_TYPE).getRecordTypeId();
		for(Integer i=0;i<count;i++){
			String dealerCode = (customDealerCode!=null && customDealerCode.size()>i) ? customDealerCode[i] : 'TD0' + String.valueOf(i);
			accounts.add(new Account(
				Name='Test Dealer' + i,
				CurrencyIsoCode = 'USD', 
				RecordTypeId = unisonDealerAccountTypeId,
				Dealer_Code_del__c = dealerCode,
				Account_Country__c = testCountry,
				SOURCE__c = testSource,
				GC_Record_Type__c = FPD_RecordTypeConstants.UNISON_DEALER_ACCOUNT_TYPE
			));	
		}
		insert accounts;
		
		for(Account acc : accounts) {
			dpp.add(
				new Dealer_Preference_Profile__c(
					CVA_Participant__c = true, 
					Machine_Status_New__c = true, 
					Machine_Status_Used__c = true, 
					Machine_Status_Rental_Conversion__c = true, 
					BCP_Core__c = true, 
					CCE__c = true, 
					GCI__c = true, 
                	With_Labor_Offer__c = true, 
					With_EPP_Offers__c = true, 
					With_Labor_And_TTM__c = false,
					Dealer__c = acc.Id
				)
			);
		}
		insert dpp;
		
		List<Dealer_Location__c> locations = new List<Dealer_Location__c>();
		Integer dNo = 0;
		for(Account acc : accounts){
			locations.add(new Dealer_Location__c(
				Name = acc.Dealer_Code_del__c,
				Dealer_Location_Name__c = acc.Name,
				Dealer_Name__c = acc.Name,
				Dealer_Code__c = acc.Dealer_Code_del__c
			));
		}
		insert locations;

		Map<Id, Id> accToLocationMap = new Map<Id,Id>();
		for(Account acc : accounts){
			for(Dealer_Location__c loc : locations){
				if(loc.Dealer_Code__c==acc.Dealer_Code_del__c){
					accToLocationMap.put(acc.Id, loc.Id);
					break;
				}
			}
		}


		dNo = 0;
		for(Account acc : accounts){
			contacts.add(new Contact(
				AccountId = acc.Id,
				FirstName = 'Test',
				LastName = 'Dealer' + dNo,
				Email = 'test.dealer' + dNo + '@test.com',
				Contact_Type__c = 'Dealer',
				Role__c = 'Other',
				Dealer_Location__c = accToLocationMap.get(acc.Id)
			));
			dNo+=1;
		}
		insert contacts;
		dNo = 0;
		for(Contact cont : contacts){
			String randomString = generateRandomString(32);
			String username = 'testDealer' + randomString + '@fpd.cat.com';
			users.add(new User(
				ContactId = cont.Id,
				Username = username,
				Email = username,
				FederationIdentifier = randomString,
				FirstName = 'Test',
				LastName = 'Dealer' + dNo,
				Alias = 'testd' + dNo,
				CommunityNickname = randomString,
				ProfileId = FPDDealerPartnerProfileId,
				Portal_Country__c = testCountry,
				PortalRole = 'Manager',
				LocaleSidKey = 'en_US',
				LanguageLocaleKey = 'en_US',
				TimeZoneSidKey = 'America/Los_Angeles',
				EmailEncodingKey='UTF-8'
			));
			dNo+=1;
		}
		insert users;
		return users;
	}

	public static List<Account> generateUnisonCustomers(List<User> dealers, Integer acctsPerDealer){
		List<Account> accounts = new List<Account>();
		List<Contact> contacts = new List<Contact>();
		Id unisonCustomerAccountTypeId = Account.getSObjectType().getDescribe().getRecordTypeInfosByDeveloperName().get(FPD_RecordTypeConstants.UNISON_CUSTOMER_ACCOUNT_TYPE).getRecordTypeId();
		for(User dealer : dealers){
			for(Integer i=0; i<acctsPerDealer; i++){
				accounts.add(new Account(
					Name='Test Customer' + i,
					CurrencyIsoCode = 'USD',
					RecordTypeId = unisonCustomerAccountTypeId,
					Account_Country__c = testCountry,
					SOURCE__c = testSource
				));	
			}
		}
		insert accounts;
		Integer custNo = 0;
		for(Account acc : accounts){
			contacts.add(new Contact(
				AccountId = acc.Id,
				FirstName = 'Test',
				LastName = 'Customer' + custNo,
				Email = 'test.customer' + custNo + '@test.com',
				Contact_Type__c = 'CVA Contact',
				Role__c = 'Other'
			));
			custNo+=1;
		}
		insert contacts;
		return accounts;
	}

	public static void prepareQueueForCaseAssignmentTest(User testUser){
		User thisUser = [ select Id from User where Id = :UserInfo.getUserId() ];
		Group gp;
		gp = GC_CVA_UtilitiesTest.insertnewGroup();
        GC_CVA_UtilitiesTest.insertnewTACountry();
		//GP_TestData.createCountrySettingsForChina();
        
        
		Ta_Country__c cn = [SELECT Id FROM Ta_Country__c WHERE Country_Code__c = 'US'];
		cn.GC_CVA_Quotes_Queue__c = 'TEST-TEST';
		cn.GC_CVA_Fulfillment_Queue__c = 'TEST-TEST';
		System.runAs ( thisUser ) {
			update cn;
			testUser.Country = 'US';
			testUser.Portal_Country__c = 'US';
			update testUser;
            
            QueueSobject qs = new QueueSobject ();
            qs.QueueId = gp.id;
            qs.SobjectType='Case';
            insert qs;
              
		}
	}

	public static User generateTestUserForCountry(String countryCode){
		User curUser = new User(Id=UserInfo.getUserId());
		Id systemAdminProfileId = [SELECT Id FROM Profile WHERE Name = 'System Administrator'].Id;
		String randomString = generateRandomString(32);
		String username = 'testUser' + countryCode + '.' + randomString + '@fpd.cat.com';
		User testUser = new User(
			Username = username,
			Email = username,
			FirstName = countryCode,
			LastName = 'testUser',
			FederationIdentifier = randomString,
			Alias = 'testu' + countryCode,
			ProfileId = systemAdminProfileId,
			Country__c = countryCode,
			UserRoleId = [SELECT Id FROM UserRole WHERE Name = 'Caterpillar Financial'].Id,
			Elevated_Access_Reason__c = 'Deployment',
			LocaleSidKey = 'en_US',
			LanguageLocaleKey = 'en_US',
			TimeZoneSidKey = 'America/Los_Angeles',
			EmailEncodingKey='UTF-8'
		);
		System.runAs(curUser){
			insert testUser;
		}
		return testUser;
	}

	public static String alterId(String idValue){
		List<String> letters = 'A,B,C,D,E,F,G,H,I,J,K,L,M,N,O,P,Q,R,S,T,U,V,W,X,Y,Z'.split(',');
		String lastChar = idValue.right(1);
		Integer inx = letters.indexOf(lastChar) + 1;
		if(inx==letters.size()){
			inx = 0;
		}
		return idValue.substringBeforeLast(lastChar) + letters[inx];
	}


	public inherited sharing class TestCVAData {
		public List<User> dealers;
		public List<Account> customers;
		public List<Opportunity> opportunities;
		public List<Case> cases;
	}

	private static String generateRandomString(Integer len) {
		final String chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789abcdefghijklmnopqrstuvwxyz';
		String randStr = '';
		while (randStr.length() < len) {
		   Integer idx = Math.mod(Math.abs(Crypto.getRandomInteger()), chars.length());
		   randStr += chars.substring(idx, idx+1);
		}
		return randStr; 
	}
	
	@TestVisible
	private static void assignMcfCvaOperatorPermissionSet(Id userId){
		System.runAs(new User(Id=UserInfo.getUserId())){
			try{
				PermissionSet ps = [
					SELECT Id FROM PermissionSet
					WHERE Name = :GC_CVA_Utilities.MCF_CVA_OPERATOR LIMIT 1
				];
				Database.insert(new PermissionSetAssignment(PermissionSetId=ps.Id, AssigneeId = userId));
			} catch(Exception e){
				// no permission set to assign
			}
		}
	}
	
	@TestVisible
	private static CVA_EBS_Address__c generateTestEbsAddress(Id acctId, String type, String country){
		String SHIP_TO = GC_CVA_Utilities.getSetting('Field', 'Site Use - Ship', null);
		String BILL_TO = GC_CVA_Utilities.getSetting('Field', 'Site Use - Bill', null);
		String INSTALL_AT = GC_CVA_Utilities.getSetting('Field', 'Site Use - Install', null);
		if(country==null){
			country = GC_CVA_TestUtilities.testCountry;
		}
		List<String> validSoureDBs = GC_CVA_Utilities.getSettingList('Source Database', 'CVA EBS Address', null, country);
		String SOURCE = (validSoureDBs!=null && !validSoureDBs.isEmpty()) ? validSoureDBs[0] : null;
		CVA_EBS_Address__c result = new CVA_EBS_Address__c();
		if(type==SHIP_TO){
			result = new CVA_EBS_Address__c(
				Address_Line_1__c = '1234 Main Ave E', 
				Address_Line_2__c = 'Suite 222', 
				City__c = 'West Fargo', 
				State__c = 'ND', 
				Zip_Postal_Code__c = '58078', 
				Site_Use__c = SHIP_TO, 
				Location_ID__c = 'xhe3gyujf',
				Location_Ext_ID__c = 'ghier8rta',
				Account__c = acctId,
				Primary__c = true,
				Source_Database__c= SOURCE
			);
		}
		if(type==BILL_TO){
			result = new CVA_EBS_Address__c(
				Address_Line_1__c = '5678 Main Ave E', 
				Address_Line_2__c = 'Suite 333', 
				City__c = 'West Fargo', 
				State__c = 'ND', 
				Zip_Postal_Code__c = '58078', 
				Site_Use__c = BILL_TO, 
				Location_ID__c = 'jfdsafalfdjladf',
				Location_Ext_ID__c = 'ioewquroero',
				Account__c = acctId,
				Primary__c = true,
				Source_Database__c= SOURCE
			);
		}
		if(type==INSTALL_AT){
			result = new CVA_EBS_Address__c(
				Address_Line_1__c = '91011 Main Ave E', 
				Address_Line_2__c = 'Suite 444', 
				City__c = 'West Fargo', 
				State__c = 'ND', 
				Zip_Postal_Code__c = '58078', 
				Site_Use__c = INSTALL_AT, 
				Location_ID__c = 'vieslhglkanflka',
				Location_Ext_ID__c = 'nvcxcvnlknd',
				Account__c = acctId,
				Primary__c = true,
				Source_Database__c= SOURCE
			);
		}
		return result;
	}
    
}