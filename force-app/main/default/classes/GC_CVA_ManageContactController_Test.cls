@IsTest 
public with sharing class GC_CVA_ManageContactController_Test {
    @TestSetup
	static void makeData(){
        Id aftermarketRecordTypeId = Asset__c.getSObjectType().getDescribe().getRecordTypeInfosByDeveloperName().get('Aftermarket').getRecordTypeId();
        Id contractRecordTypeId = Contract_c__c.getSObjectType().getDescribe().getRecordTypeInfosByDeveloperName().get('Aftermarket_Contract_Record_Type').getRecordTypeId();

        Account acc = GC_TestUtil.createTestAccount('Unison_Customer_Account_Type');
		// Account dealer = GC_TestUtil.createTestAccount('Unison_Dealer_Account_Type');
		Id unisonDealerAccountTypeId = Account.getSObjectType().getDescribe().getRecordTypeInfosByDeveloperName().get(FPD_RecordTypeConstants.UNISON_DEALER_ACCOUNT_TYPE).getRecordTypeId();
        Account dealer = new Account(
			Name='Test Dealer',
			CurrencyIsoCode = 'USD', 
			RecordTypeId = unisonDealerAccountTypeId,
			Dealer_Code_del__c = '12345',
			Account_Country__c = 'US',
			SOURCE__c = 'US_CFAS_OU',
			GC_Record_Type__c = FPD_RecordTypeConstants.UNISON_DEALER_ACCOUNT_TYPE
		);
		insert dealer;
        User user = GC_TestUtil.createUser(acc);

        List<Contact> contacts = new List<Contact>();
		for(Integer i=0; i<6; i++){
			contacts.add(
				new Contact(
					AccountId = acc.Id,
					FirstName = 'Test',
					LastName = 'Contact' + String.valueOf(i),
					Email = 'test.contact' + ((i==1) ? '0' : String.valueOf(i)) + '@test.com',
					Phone = (i==0) ? '' : '701-555-4321',
					MobilePhone = (i==0) ? '' : '701-555-6789',
					Contact_Type__c = 'CVA Contact',
					Role__c = 'Other'
				)
			);
		}
		insert contacts;
        
        Contract_c__c contract = new Contract_c__c(Name = 'CON-000' , 
                                                    Active_Assets__c=2,
                                                    RecordTypeId = contractRecordTypeId,
                                                    Account__c = acc.Id,
													Dealer_Name__c = dealer.Id,
                                                    CVA_Status__c = 'Active');
        Insert contract;
		Asset__c asset = new Asset__c(Name = 'test asset', 
                                        RecordtypeId = aftermarketRecordTypeId,
                                        Contract_Number__c = contract.Id,
                                        CVA_Status__c = 'Active',
                                        Agreement_Type__c = 'Used Asset',
                                        SerialNumber__c = '12345',
                                        Equipment_Configuration__c = 'test',
                                        Preventative_Maintenance__c = 'test',
                                        Model__c = 'test', 
                                        Product_Family__c = 'test', 
                                        Description__c = 'test', 
                                        Generation__c = 'test'
                                    );
        insert asset;
		Contract_c__Share conshr = new Contract_c__Share(ParentId = contract.Id, UserOrGroupId = user.Id, AccessLevel = 'Read');
		Asset__Share astshr = new Asset__Share(ParentId = asset.Id, UserOrGroupId = user.Id, AccessLevel = 'Read');
		AccountShare accshr = new AccountShare(AccountId = dealer.Id, UserOrGroupId = user.Id, OpportunityAccessLevel = 'none',AccountAccessLevel = 'Read');
        insert conshr;
		insert astshr;
		insert accshr;
    }

    @isTest
    static void testGetAsset(){
        Asset__c asset = [select id from Asset__c where Name = 'test asset' limit 1];
        GC_CVA_ManageContact_Controller.AssetWrapper testWrapper = GC_CVA_ManageContact_Controller.getAsset(Asset.Id);
        system.assertNotEquals(0, testWrapper.conList.size());
    }
   
    	@isTest
    static void testCreateCaseForAddContact(){
		Contract_c__c con = [SELECT Id, Dealer_Name__c, Account__c FROM Contract_c__c LIMIT 1];
        User curUser = new User(Id=UserInfo.getUserId());
		User testUser = [SELECT Id FROM User WHERE AccountId = :con.Account__c];
        System.debug('testUser: '+ testUser);
		System.runAs(curUser){
			testUser.LocaleSidKey = 'en_US';
			testUser.LanguageLocaleKey = 'en_US';
			testUser.Portal_Country__c = 'US';
			testUser.Country__c = 'US';
			testUser.Portal_Locale__c = 'en_US';
			update testUser;
		}
        GC_CVA_TestUtilities.prepareQueueForCaseAssignmentTest(testUser);
        String caseRecord = 'Contact Additon Name : Test';
		Ta_Country__c country;
		
		try{
			country = [SELECT Id FROM TA_Country__c WHERE Country_Code__c = 'US'];
		} catch(Exception e) {
			country = new Ta_Country__c(Country_Code__c = 'US');
		}
		country.GC_CVA_Fulfillment_Queue__c = 'Test-Test';
        upsert country;
        
		System.runAs(testUser){
            Test.startTest();
            String response;
            response = GC_CVA_ContractDetailsController.createCaseForAddressChangeRequest(caseRecord, con.Id);
            Test.stopTest();
            Assert.areEqual('success', response.toLowerCase());
            GC_CVA_ManageContact_Controller.createCaseForAddContact('Testing',con.Id);
        }
    }

    
}