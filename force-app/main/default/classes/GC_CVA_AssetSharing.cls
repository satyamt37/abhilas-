/*****************************************************************
* Created Date : 10/03/2023 
* Created By : Perficient
* Class Name : GC_CVA_AssetSharing.cls
* Version : v1.0
* Description : This class is used to share aftermarket (CVA) contracts
				and their associated assets to unison customers based 
				on common Customer Number (CCAN) values across unison customer
				accounts. CVA contracts are associated with a different 
				account (US_CFAS_OU) than non-CVA contracts (US_CFSC_OU) but 
				with a common CCAN__c value. This class enables sharing
				of those CVA contracts based on CCAN value for viewing in MCF.
      
******************************************************************/

public with sharing class GC_CVA_AssetSharing {
    public static void createCvaAssetShares() {
		createCvaAssetShares(new User(Id=UserInfo.getUserId()));
	}
	public static void createCvaAssetShares(User user){
		if(user.Id==UserInfo.getUserId()){
			String AFTERMARKET_CONTRACT_RECORD_TYPE = GC_CVA_Utilities.getSetting('Record Type', 'Contract', null);
			Id aftermarketContractRecTypeId = Schema.SObjectType.Contract_c__c.getRecordTypeInfosByDeveloperName().get(AFTERMARKET_CONTRACT_RECORD_TYPE).getRecordTypeId();
			if(requiresAssetShares()){
				SecureAssetShare sas = new SecureAssetShare();
				// create shares on aftermarket contracts from unison customer accounts with the same customer number
				sas.createAftermarketContractShares(user.Id); 
				// grab all aftermarket contracts shared to the current user
				List<Contract_c__c> contracts = [
					SELECT Id, Account__c, Account__r.UserRecordAccess.HasReadAccess FROM Contract_c__c
					WHERE RecordTypeId = :aftermarketContractRecTypeId
					WITH USER_MODE
				];
				// share the assets associated with those contracts with the user
				sas.createAssetShares(contracts, user.Id);
			}
		}
    }

	public static Boolean requiresAssetShares(){
		Boolean requiresShares = true;
		GC_CVA_Utilities.GC_CVA_UserInfo cvaUserInfo = GC_CVA_Utilities.getUserInfo();
		if(cvaUserInfo.isInternal){
			requiresShares = false;
		}
		if(cvaUserInfo.isDealer && String.isNotBlank(cvaUserInfo.dealerCode)){
			Map<String, Set<String>> dealerCodeMap = GC_CVA_DealerCodeGroupController.getDealerCodeMap();
			requiresShares = ! dealerCodeMap.containsKey(cvaUserInfo.dealerCode); // exclude dealers where asset shares are handled by dealer group
		}
		return requiresShares;
	}

	private without sharing class SecureAssetShare{
		// run all SOQL queries and perform all dml operations in system mode, as many of the records we're querying are not visible to the user
		private GC_CVA_Utilities.SecureSave ssv = new GC_CVA_Utilities.SecureSave(System.AccessLevel.SYSTEM_MODE);

		private void createCfasAccountShares(Set<Id> acctIds, Id userId){
			List<AccountShare> newShares = new List<AccountShare>();
			for(Id AccountId : acctIds){
				newShares.add(
					new AccountShare(
						AccountId = AccountId,
						AccountAccessLevel = 'Read',
						OpportunityAccessLevel = 'None',
						RowCause = 'Manual',
						UserOrGroupId = userId
					)
				);
			}
			if(!newShares.isEmpty()){
				ssv.doInsert(newShares);
			}
		}

		private void createAftermarketContractShares(Id userId){
			Set<String> ccans = new Set<String>();
			User contractUser = [SELECT Id, AccountId, ContactId, Account.CCAN__c FROM User WHERE Id = :userId];
			String countryCode = GC_CVA_Utilities.getUserCountry(userId);
			List<String> sourceDBs = GC_CVA_Utilities.getSettingList('Source Database', 'CVA Accounts and Contracts', 'GC_CVA_AssetSharing', countryCode);
			if(contractUser.AccountId!=null){
				Set<Id> siblings = new Set<Id>();
				if(contractUser.Account.CCAN__c!=null){
					ccans.add(contractUser.Account.CCAN__c);
				} 
				for(AccountContactRelation acr : [
					SELECT AccountId, ContactId, Account.CCAN__c FROM AccountContactRelation
					WHERE ContactId = :contractUser.ContactId AND Account.CCAN__c!=null
				]){
					ccans.add(acr.Account.CCAN__c);
				}
				Id unisonCustomerRecTypeId = Schema.Account.getSObjectType().getDescribe().getRecordTypeInfosByDeveloperName().get(FPD_RecordTypeConstants.UNISON_CUSTOMER_ACCOUNT_TYPE).getRecordTypeId();
				String AFTERMARKET_CONTRACT_RECORD_TYPE = GC_CVA_Utilities.getSetting('Record Type', 'Contract', null);
				Id aftermarketContractRecTypeId = Schema.SObjectType.Contract_c__c.getRecordTypeInfosByDeveloperName().get(AFTERMARKET_CONTRACT_RECORD_TYPE).getRecordTypeId();
				
				// grab a list of cfas-related unison customer accounts sharing common CCAN__c values 
				for(Account sibling : [
					SELECT Id FROM Account WHERE CCAN__c IN :ccans AND RecordTypeId = :unisonCustomerRecTypeId AND SOURCE__c IN :sourceDBs
				]){
					siblings.add(sibling.Id);
				}
				// remove account shares for cfas accounts not currently shared
				List<AccountShare> oldShares = [
					SELECT Id, AccountId
					FROM AccountShare WHERE Account.RecordTypeId = :unisonCustomerRecTypeId AND Account.SOURCE__c IN :sourceDBs
					AND AccountAccessLevel = 'Read' AND RowCause = 'Manual' AND UserOrGroupId = :userId AND AccountId NOT IN :siblings
				];
				if(!oldShares.isEmpty()){
					Database.delete(oldShares, false, System.AccessLevel.SYSTEM_MODE);
				}
				// add very minimal account shares for current cfas sibling accounts
				if(!siblings.isEmpty()){
					createCfasAccountShares(siblings, userId);
				}
				siblings.add(contractUser.AccountId);

				// share cva contracts from cfas sibling accounts
				List<Contract_c__Share> contractShares = new List<Contract_c__Share>();
				List<Contract_Document__Share> contractDocumentShares = new List<Contract_Document__Share>();
				List<Contract_c__c> siblingContracts = new List<Contract_c__c>();
				siblingContracts = [
					SELECT Id FROM Contract_c__c WHERE Account__c IN :siblings AND RecordTypeId = :aftermarketContractRecTypeId 
					AND Source__c IN :sourceDBs
				];
				for(Contract_c__c c : siblingContracts){
					contractShares.add(
						new Contract_c__Share(
							ParentId = c.Id,
							AccessLevel = 'Read',
							RowCause = 'Manual',
							UserOrGroupId = userId
						)
					);
				}
				for(Contract_Document__c cd : [
					SELECT Id FROM Contract_Document__c WHERE Contract__c IN :siblingContracts  
					AND isExternal__c = TRUE
				]){
					contractDocumentShares.add(
						new Contract_Document__Share(
							ParentId = cd.Id,
							AccessLevel = 'Read',
							RowCause = 'Manual',
							UserOrGroupId = userId
						)
					);
				}
				if(!contractShares.isEmpty()){
					ssv.doInsert(contractShares);
				}
				if(!contractDocumentShares.isEmpty()){
					ssv.doInsert(contractDocumentShares);
				}
			}
		}
				
		private void createAssetShares(List<Contract_c__c> contracts, Id userId){
			Set<Id> acctIdsToShare = new Set<Id>();
			for(Contract_c__c cont : contracts){
				if(!cont.Account__r.UserRecordAccess.HasReadAccess){
					acctIdsToShare.add(cont.Account__c);
				}
			}
			if(!acctIdsToShare.isEmpty()){
				createCfasAccountShares(acctIdsToShare, userId);
			}
			List<Asset__Share> sharesToAdd = new List<Asset__Share>();
			for(Asset__c asst : [
				SELECT Id FROM Asset__c WHERE Contract_Number__c IN :contracts
			]){
				sharesToAdd.add(
					new Asset__Share(
						ParentId = asst.Id,
						UserOrGroupId = userId,
						AccessLevel = 'Read'
					)
				);
			}
			if(!sharesToAdd.isEmpty()){
				GC_CVA_Utilities.SecureSave ssv = new GC_CVA_Utilities.SecureSave(System.AccessLevel.SYSTEM_MODE); 
				ssv.doInsert(sharesToAdd);
			}

		}
	}
}