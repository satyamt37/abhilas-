@IsTest 
public with sharing class GC_CVA_AssetSharingTest {
	private static Id contractRecordTypeId = Contract_c__c.getSObjectType().getDescribe().getRecordTypeInfosByDeveloperName().get('Aftermarket_Contract_Record_Type').getRecordTypeId();
    private static List<String> ccans = new List<String>{
		'12345679',
		'98765431',
		'91827364'
	};
	
	@TestSetup
	static void makeData(){
		User currentUser = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];
		List<User> dealers = GC_CVA_TestUtilities.generateUnisonDealers(1);
		List<Account> customers = new List<Account>();
		Integer i = 0;
		for(i=0; i<ccans.size(); i++){
			Account customer1 = GC_TestUtil.createAccount('testAccount' + String.valueOf(i), FPD_RecordTypeConstants.UNISON_CUSTOMER_ACCOUNT_TYPE);
			Account customer2 = GC_TestUtil.createAccount('testAccount' + String.valueOf(i), FPD_RecordTypeConstants.UNISON_CUSTOMER_ACCOUNT_TYPE);
			customer1.CCAN__c = ccans[i];
			customer2.CCAN__c = ccans[i];
			customer1.SOURCE__c = 'US_CFSC_OU';
			customer2.SOURCE__c = GC_CVA_TestUtilities.testSource;
			customers.add(customer1);
			customers.add(customer2);
		}
		insert customers;

		User customerUser = GC_TestUtil.createUser(customers[0]);
		System.runAs(currentUser){
			customerUser.Portal_Country__c = GC_CVA_TestUtilities.testCountry;
			customerUser.Country__c = GC_CVA_TestUtilities.testCountry;
			update customerUser;
		}
		List<Contract_c__c> contracts = new List<Contract_c__c>();
		for(i = 0; i<2; i++){
			for(Account acc : customers){
				if(acc.SOURCE__c==GC_CVA_TestUtilities.testSource){
					contracts.add(
						new Contract_c__c(
							Name = 'CON-000' + String.valueOf(i+1) + acc.CCAN__c, 
							Account__c=acc.Id, 
							Active_Assets__c=1,
							RecordTypeId = contractRecordTypeId,
							SOURCE__c = GC_CVA_TestUtilities.testSource,
							Dealer_Name__c = dealers[0].AccountId
						)
					);
				}
			}
		}
		insert contracts; // 2 contracts per CFAS account for testing
		List<Asset__c> assets = new List<Asset__c>();
		String snBase = 'ASSET-0';
		for(Contract_c__c cn : contracts){
			assets.add(
				new Asset__c(
					Contract_Number__c = cn.Id, 
					Account__c = cn.Account__c,
					CVA_Status__c = 'Active',
					Agreement_Type__c = 'Used Asset',
					SerialNumber__c = snBase + String.valueOf(i)
				)
			);
			i+=1;
		}
		insert assets; // add assets for each contract
	}

	@IsTest
	static void createCvaAssetSharesTest1(){
		String ccan1 = ccans[1];
		List<Account> accts = [
			SELECT Id
			FROM Account 
			WHERE SOURCE__c = :GC_CVA_TestUtilities.testSource
			AND CCAN__c = :ccan1
		];
		Id acctIdToShare = accts[0].Id;
		List<Asset__c> assets = [
			SELECT Id, Account__c, Account__r.CCAN__c, Contract_Number__c
			FROM Asset__c
			WHERE Account__r.CCAN__c IN :ccans
			AND Contract_Number__r.RecordTypeId = :contractRecordTypeId
			AND Contract_Number__r.SOURCE__c = :GC_CVA_TestUtilities.testSource
		];
		Map<String, List<Id>> contractMap = new Map<String, List<Id>>();
		Map<String, List<Id>> assetMap = new Map<String, List<Id>>();
		List<Id> contractIds = new List<Id>();
		List<Id> assetIds = new List<Id>();
		for(String ccan : ccans){
			assetMap.put(ccan, new List<Id>());
			contractMap.put(ccan, new List<Id>());
		}
		for(Asset__c asst : assets){
			List<Id> asstIds = assetMap.get(asst.Account__r.CCAN__c);
			List<Id> contIds = contractMap.get(asst.Account__r.CCAN__c);
			asstIds.add(asst.Id);
			contIds.add(asst.Contract_Number__c);
			assetMap.put(asst.Account__r.CCAN__c, asstIds);
			contractMap.put(asst.Account__r.CCAN__c, contIds);
			assetIds.add(asst.Id);
			contractIds.add(asst.Contract_Number__c);
		}
		User testUser = [SELECT Id FROM User WHERE Account.CCAN__c = :ccans[0] AND Account.SOURCE__c = 'US_CFSC_OU'];
		insert new AccountShare(
			AccountId = acctIdToShare,
			AccountAccessLevel = 'Read',
			RowCause = 'Manual',
			OpportunityAccessLevel = 'None',
			UserOrGroupId = testUser.Id
		);
		List<Contract_c__Share> contractShares = [
			SELECT Id, ParentId
			FROM Contract_c__Share
			WHERE UserOrGroupId = :testUser.Id
			AND ParentId IN :contractIds
		];
		Assert.areEqual(0, contractShares.size());
		List<Asset__Share> assetShares = [
			SELECT Id, ParentId
			FROM Asset__Share
			WHERE UserOrGroupId = :testUser.Id
			AND ParentId IN :assetIds
		];
		Assert.areEqual(0, assetShares.size());
		Test.startTest();
		System.runAs(testUser){
			GC_CVA_AssetSharing.createCvaAssetShares();
		}
		Test.stopTest();
		List<AccountShare> accountShares = [
			SELECT Id, AccountId
			FROM AccountShare
			WHERE UserOrGroupId = :testUser.Id
			AND RowCause = 'Manual'
			AND AccountId = :acctIdToShare
		];
		Assert.areEqual(0, accountShares.size());
		contractShares = [
			SELECT Id, ParentId
			FROM Contract_c__Share
			WHERE UserOrGroupId = :testUser.Id
			AND ParentId IN :contractIds
		];
		List<Id> sharedContractIds = contractMap.get(ccans[0]);
		Assert.isNotNull(sharedContractIds);
		Assert.areNotEqual(0, sharedContractIds.size());
		Assert.areEqual(sharedContractIds.size(), contractShares.size());
		for(Contract_c__Share cshare : contractShares){
			Assert.isTrue(sharedContractIds.contains(cshare.ParentId));
		}
		assetShares = [
			SELECT Id, ParentId
			FROM Asset__Share
			WHERE UserOrGroupId = :testUser.Id
			AND ParentId IN :assetIds
		];
		Assert.areEqual(contractShares.size(), assetShares.size());
	}

	@IsTest
	static void createCvaAssetSharesTest2(){
		String ccan1 = ccans[1];
		List<Account> accts = [
			SELECT Id, SOURCE__c
			FROM Account
			WHERE CCAN__c = :ccan1
		];
		Id acctIdToShare;
		Id cfasAcctId;
		for(Account acc : accts){
			if(acc.SOURCE__c==GC_CVA_TestUtilities.testSource){
				cfasAcctId = acc.Id;
			}
			if(acc.SOURCE__c=='US_CFSC_OU'){
				acctIdToShare = acc.Id;
			}
		}
		List<Asset__c> assets = [
			SELECT Id, Account__c, Account__r.CCAN__c, Contract_Number__c
			FROM Asset__c
			WHERE Account__r.CCAN__c IN :ccans
			AND Contract_Number__r.RecordTypeId = :contractRecordTypeId
			AND Contract_Number__r.SOURCE__c = :GC_CVA_TestUtilities.testSource
		];
		Map<String, List<Id>> contractMap = new Map<String, List<Id>>();
		Map<String, List<Id>> assetMap = new Map<String, List<Id>>();
		List<Id> contractIds = new List<Id>();
		List<Id> assetIds = new List<Id>();
		for(String ccan : ccans){
			assetMap.put(ccan, new List<Id>());
			contractMap.put(ccan, new List<Id>());
		}
		for(Asset__c asst : assets){
			List<Id> asstIds = assetMap.get(asst.Account__r.CCAN__c);
			List<Id> contIds = contractMap.get(asst.Account__r.CCAN__c);
			asstIds.add(asst.Id);
			contIds.add(asst.Contract_Number__c);
			assetMap.put(asst.Account__r.CCAN__c, asstIds);
			contractMap.put(asst.Account__r.CCAN__c, contIds);
			assetIds.add(asst.Id);
			contractIds.add(asst.Contract_Number__c);
		}
		User testUser = [SELECT Id, ContactId FROM User WHERE Account.CCAN__c = :ccans[0] AND Account.SOURCE__c = 'US_CFSC_OU'];
		List<AccountShare> accountShares = [
			SELECT Id, AccountId
			FROM AccountShare
			WHERE UserOrGroupId = :testUser.Id
			AND AccountId = :cfasAcctId
			AND RowCause = 'Manual'
		];
		Assert.areEqual(0, accountShares.size());
		List<Contract_c__Share> contractShares = [
			SELECT Id, ParentId
			FROM Contract_c__Share
			WHERE UserOrGroupId = :testUser.Id
			AND ParentId IN :contractIds
		];
		Assert.areEqual(0, contractShares.size());
		List<Asset__Share> assetShares = [
			SELECT Id, ParentId
			FROM Asset__Share
			WHERE UserOrGroupId = :testUser.Id
			AND ParentId IN :assetIds
		];
		Assert.areEqual(0, assetShares.size());
		AccountContactRelation acr = new AccountContactRelation(
			AccountId = acctIdToShare,
			ContactId = testUser.ContactId
		);
		insert acr;
		Test.startTest();
		System.runAs(testUser){
			GC_CVA_AssetSharing.createCvaAssetShares();
		}
		Test.stopTest();
		accountShares = [
			SELECT Id, AccountId
			FROM AccountShare
			WHERE UserOrGroupId = :testUser.Id
			AND AccountId = :cfasAcctId
			AND RowCause = 'Manual'
		];
		Assert.areEqual(1, accountShares.size());
		contractShares = [
			SELECT Id, ParentId
			FROM Contract_c__Share
			WHERE UserOrGroupId = :testUser.Id
			AND ParentId IN :contractIds
		];
		List<Id> sharedContractIds = contractMap.get(ccans[0]);
		Assert.isNotNull(sharedContractIds);
		sharedContractIds.addAll(contractMap.get(ccan1));
		Assert.areNotEqual(0, sharedContractIds.size());
		Assert.areEqual(sharedContractIds.size(), contractShares.size());
		for(Contract_c__Share cshare : contractShares){
			Assert.isTrue(sharedContractIds.contains(cshare.ParentId));
		}
		assetShares = [
			SELECT Id, ParentId
			FROM Asset__Share
			WHERE UserOrGroupId = :testUser.Id
			AND ParentId IN :assetIds
		];
		Assert.areEqual(contractShares.size(), assetShares.size());
	}

	@IsTest
	static void requiresAssetSharesTestInternalUser(){
		User testUser = GC_CVA_TestUtilities.generateTestUserForCountry(GC_CVA_TestUtilities.testCountry);
		Boolean requireShares = true;
		System.runAs(testUser){
			requireShares = GC_CVA_AssetSharing.requiresAssetShares();
		}
		Assert.isFalse(requireShares);
	}

	@IsTest
	static void requiresAssetSharesTestDealerInGroup(){
		List<String> dealerCodeList = new List<String>();
		for(String dealerCode : GC_CVA_DealerCodeGroupController.getDealerCodeMap().keySet()){
			dealerCodeList.add(dealerCode);
			break;
		}
		GC_CVA_TestUtilities.customDealerCode = dealerCodeList;
		List<User> dealers = GC_CVA_TestUtilities.generateUnisonDealers(1);
		GC_CVA_TestUtilities.assignMcfCvaOperatorPermissionSet(dealers[0].Id);
		Boolean requireShares = true;
		System.runAs(dealers[0]){
			requireShares = GC_CVA_AssetSharing.requiresAssetShares();
		}
		Assert.isFalse(requireShares);
	}
}