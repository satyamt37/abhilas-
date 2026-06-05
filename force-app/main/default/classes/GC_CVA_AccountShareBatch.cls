/**
	* batch class for handling GC_CVA_Record_Share__e records with a 'AccountShare' context 
	* used to share out account records based on criteria established in GC_CVA_AccountShare_Setting__mdt custom metadata records
	* 
	* @Author Perficient
    * @Date 06/26/2022 
*/
global with sharing class GC_CVA_AccountShareBatch implements Database.Batchable<sObject>, Database.Stateful {
	public List<GC_CVA_Record_Share__e> shares;
	public Integer maxBatchSize = 200;

	global GC_CVA_AccountShareBatch(List<GC_CVA_Record_Share__e> shareRecords){
		this.shares = shareRecords;
	}
	global System.Iterable<SObject> start(Database.BatchableContext bc){
		return this.shares;
	}
	global void execute(Database.BatchableContext BC, List<SObject> scope) {
		if(scope.size() <= this.getMaxBatchSize()){
			
			Map<Id, Map<Id, AccountShareObject>> recordShareMap = new Map<Id, Map<Id, AccountShareObject>>();
			Map<Id, Map<Id, AccountShareObject>> recordShareRemoveMap = new Map<Id, Map<Id, AccountShareObject>>();
			List<AccountShare> sharesToAdd = new List<AccountShare>();
			List<AccountShare> sharesToRemove = new List<AccountShare>();

			for(GC_CVA_Record_Share__e share : (List<GC_CVA_Record_Share__e>) scope){
				AccountShareResult result = processAccountShare(share);
				if(!result.recordShareMap.isEmpty()){
					for(Id accId : result.recordShareMap.keySet()){
						Map<Id, AccountShareObject> users = result.recordShareMap.get(accId);
						if(users!=null && !users.isEmpty()){
							Map<Id, AccountShareObject> baseUsers = recordShareMap.get(accId);
							if(baseUsers==null || baseUsers.isEmpty()){
								recordShareMap.put(accId, users);
							} else {
								for(Id uId : users.keySet()){
									AccountShareObject uObj = users.get(uId);
									if(uObj!=null){
										AccountShareObject baseUserObj = baseUsers.get(uId);
										if(baseUserObj==null){
											baseUsers.put(uId, uObj);
										} else {
											baseUserObj.AccountAccessLevel = getMaxAccessLevel(baseUserObj.AccountAccessLevel, uObj.AccountAccessLevel);
											baseUserObj.CaseAccessLevel = getMaxAccessLevel(baseUserObj.CaseAccessLevel, uObj.CaseAccessLevel);
											baseUserObj.OpportunityAccessLevel = getMaxAccessLevel(baseUserObj.OpportunityAccessLevel, uObj.OpportunityAccessLevel);
											baseUsers.put(uId, baseUserObj);
										}
									}
								}
								recordShareMap.put(accId, baseUsers);
							}
						}
					}
				}
				if(!result.recordShareRemoveMap.isEmpty()){
					for(Id accId : result.recordShareRemoveMap.keySet()){
						Map<Id, AccountShareObject> users = result.recordShareRemoveMap.get(accId);
						if(users!=null && !users.isEmpty()){
							Map<Id, AccountShareObject> baseUsers = recordShareRemoveMap.get(accId);
							if(baseUsers==null || baseUsers.isEmpty()){
								recordShareRemoveMap.put(accId, users);
							} else {
								for(Id uId : users.keySet()){
									AccountShareObject uObj = users.get(uId);
									if(uObj!=null){
										baseUsers.put(uId, uObj);
									}
								}
								recordShareRemoveMap.put(accId, baseUsers);
							}
						}
					}
				}
			}

			// handle share removals
			Set<Id> acctIdsToRemove = new Set<Id>();
			Set<Id> userIdsToRemove = new Set<Id>();
			for(Id acctId : recordShareRemoveMap.keySet()){
				Map<Id, AccountShareObject> recordSharesToRemove = recordShareRemoveMap.get(acctId);
				if(recordSharesToRemove!=null && ! recordSharesToRemove.keySet().isEmpty()){
					acctIdsToRemove.add(acctId);
					userIdsToRemove.addAll(recordSharesToRemove.keySet());
				}
			}
			if(!acctIdsToRemove.isEmpty() && !userIdsToRemove.isEmpty()){
				for(AccountShare accShare : [
					SELECT Id, AccountId, UserOrGroupId, AccountAccessLevel, CaseAccessLevel, OpportunityAccessLevel
					FROM AccountShare
					WHERE AccountId IN :acctIdsToRemove AND UserOrGroupId IN :userIdsToRemove AND RowCause = 'Manual'
				]){
					Map<Id, AccountShareObject> recordSharesToRemove = recordShareRemoveMap.get(accShare.AccountId);
					if(recordSharesToRemove!=null && recordSharesToRemove.containsKey(accShare.UserOrGroupId)){
						AccountShareObject recToRemove = recordSharesToRemove.get(accShare.UserOrGroupId);
						if(recToRemove!=null){
							sharesToRemove.add(accShare);
						}
					}
				}
			}
			// running DML operations below in system mode after first validating that the user has permission to view the records being shared
			// why system mode? "Only users with “Modify All Data” permission can add or change Apex managed sharing on a record."
			// see https://developer.salesforce.com/docs/atlas.en-us.apexcode.meta/apexcode/apex_bulk_sharing_creating_with_apex.htm
			if(!sharesToRemove.isEmpty()){
				sharesToRemove = GC_CVA_RecordShareTriggerHandler.validateShares(sharesToRemove);
				Database.delete(sharesToRemove, false, System.AccessLevel.SYSTEM_MODE);
			}

			// handle share additions
			Set<Id> acctIdsToAdd = new Set<Id>();
			Set<Id> userIdsToAdd = new Set<Id>();
			Map<Id, Map<Id, AccountShare>> existingShareRecords = new Map<Id, Map<Id, AccountShare>>();
			for(Id acctId : recordShareMap.keySet()){
				Map<Id, AccountShareObject> recordSharesToAdd = recordShareMap.get(acctId);
				if(recordSharesToAdd!=null && ! recordSharesToAdd.keySet().isEmpty()){
					acctIdsToAdd.add(acctId);
					userIdsToAdd.addAll(recordSharesToAdd.keySet());
				}
			}
			if(!acctIdsToAdd.isEmpty() && !userIdsToAdd.isEmpty()){
				for(AccountShare accShare : [
					SELECT Id, AccountId, UserOrGroupId, AccountAccessLevel, CaseAccessLevel, OpportunityAccessLevel
					FROM AccountShare
					WHERE AccountId IN :acctIdsToAdd AND UserOrGroupId IN :userIdsToAdd
				]){
					Map<Id, AccountShare> existingShares = existingShareRecords.get(accShare.AccountId);
					if(existingShares==null){
						existingShares = new Map<Id, AccountShare>();
					}
					existingShares.put(accShare.UserOrGroupId, accShare);
					existingShareRecords.put(accShare.AccountId, existingShares);
				}
				for(Id acctId : recordShareMap.keySet()){
					Map<Id, AccountShareObject> recordSharesToAdd = recordShareMap.get(acctId);
					if(recordSharesToAdd!=null && ! recordSharesToAdd.keySet().isEmpty()){
						for(Id userId : recordSharesToAdd.keySet()){
							AccountShareObject recordShare = recordSharesToAdd.get(userId);
							if(recordShare!=null){
								AccountShare shareToAdd = new AccountShare(
									AccountId = recordShare.RecordId,
									AccountAccessLevel = recordShare.AccountAccessLevel,
									CaseAccessLevel = recordShare.CaseAccessLevel,
									OpportunityAccessLevel = recordShare.OpportunityAccessLevel,
									RowCause = 'Manual',
									UserOrGroupId = recordShare.UserOrGroupId
								);
								if(existingShareRecords.containsKey(recordShare.RecordId)){
									Map<Id, AccountShare> existingShares = existingShareRecords.get(recordShare.RecordId);
									if(existingShares!=null && existingShares.containsKey(recordShare.UserOrGroupId)){
										AccountShare existingShare = existingShares.get(recordShare.UserOrGroupId);
										if(existingShare!=null){
											shareToAdd.AccountAccessLevel = getMaxAccessLevel(existingShare.AccountAccessLevel, recordShare.AccountAccessLevel);
											shareToAdd.CaseAccessLevel = getMaxAccessLevel(existingShare.CaseAccessLevel, recordShare.CaseAccessLevel);
											shareToAdd.OpportunityAccessLevel = getMaxAccessLevel(existingShare.OpportunityAccessLevel, recordShare.OpportunityAccessLevel);
										}
									}
								}
								sharesToAdd.add(shareToAdd);
							}
						}
					}
				}
			}
			if(!sharesToAdd.isEmpty()){
				sharesToAdd = GC_CVA_RecordShareTriggerHandler.validateShares(sharesToAdd);
				Database.insert(sharesToAdd, false, System.AccessLevel.SYSTEM_MODE);
			}
		}
	}
	global void finish(Database.BatchableContext BC){
		
	}

	public Integer getMaxBatchSize(){
		Integer maxBatchSize = 1;
		String maxBatchSizeString = GC_CVA_Utilities.getSetting('MaxBatchSize', null, 'GC_CVA_RelatedRecordShareBatch');
		if(String.isNotBlank(maxBatchSizeString)){
			try{
				maxBatchSize = Integer.valueOf(maxBatchSizeString);
			} catch(Exception e){
				maxBatchSize = maxBatchSize;
			}
		}
		if(Test.isRunningTest() && GC_CVA_AccountShareHandlerTest.testBatchSize!=null){
			maxBatchSize = GC_CVA_AccountShareHandlerTest.testBatchSize;
		}
		return maxBatchSize;
	}

	private static AccountShareResult processAccountShare(GC_CVA_Record_Share__e shareRecord){
		AccountShareResult result = new AccountShareResult();
		GC_CVA_AccountShareHandler.AccountShareDataMap dataMap;
		GC_CVA_AccountShareHandler.AccountShareIteration share = (GC_CVA_AccountShareHandler.AccountShareIteration) JSON.deserialize(shareRecord.Parameters__c, GC_CVA_AccountShareHandler.AccountShareIteration.class);
		GC_CVA_AccountShare_Type__mdt shareTypeRec = GC_CVA_AccountShareHandler.getShareType(share.ShareType);
		String shareType;
		if(shareTypeRec!=null){
			shareType = shareTypeRec.Criteria__c;
			dataMap = GC_CVA_AccountShareHandler.getAccountShareDataMap(shareTypeRec.Id);
		}
		if(share.RecordId!=null && shareType!=null && dataMap!=null && dataMap.hasData()){
			switch on shareType {
				when 'Account_Country_and_Source_Database' {
					result = processForCountryAndSourceDatabase(share, dataMap);
				}
				when 'CreatedById_Field' {
					result = processForCreatedByIdField(share, dataMap);
				}
				when else {
					// add functionality here when adding new account share types
				}
			}
		}
		return result;
	}

	private static AccountShareResult processForCountryAndSourceDatabase(GC_CVA_AccountShareHandler.AccountShareIteration share, GC_CVA_AccountShareHandler.AccountShareDataMap dataMap){
		AccountShareResult result = new AccountShareResult();

		if(dataMap.hasData() && dataMap.hasSourceDatabases()){

			// generate a query string based on the passed in object name and related data
			String queryString;
			Map<String, Set<String>> validCountryMap = new Map<String, Set<String>>();
			if(share.ObjectName=='Account' && share.RecordTypeId!=null){
				// handle 'Account' record updates that might affect sharing (including new account cration)
				Id recordTypeId = share.RecordTypeId;
				if(dataMap.hasSourceDatabases()){ 
					Map<String, Set<String>> sourceMap = dataMap.recordTypeIdToSourceDatabaseMap.get(recordTypeId);
					Set<String> countries = new Set<String>();
					Set<String> groupNames = new Set<String>();
					if(share.RecordSource!=null){
						if(sourceMap!=null && sourceMap.containsKey(share.RecordSource)){
							Set<String> sourceCountries = sourceMap.get(share.RecordSource);
							if(sourceCountries!=null && !sourceCountries.isEmpty()){
								countries.addAll(sourceCountries);
							}
						}
					}
					if(share.RecordSourcePrior!=null && share.RecordSourcePrior!=share.RecordSource){
						if(sourceMap!=null && sourceMap.containsKey(share.RecordSourcePrior)){
							Set<String> sourcePriorCountries = sourceMap.get(share.RecordSourcePrior);
							if(sourcePriorCountries!=null && !sourcePriorCountries.isEmpty()){
								countries.addAll(sourcePriorCountries);
							}
						}
					}
					if(!countries.isEmpty()){
						for(String country : countries){
							for(String groupName : GC_CVA_DealerCodeGroupController.getDealerGroupsByCountryCode(country)){
								Set<String> validCountries = validCountryMap.get(groupName);
								if(validCountries==null){
									validCountries = new Set<String>();
								}
								validCountries.add(country);
								validCountryMap.put(groupName, validCountries);
								groupNames.add(groupName);
							}
						}
						if(!groupNames.isEmpty()){
							queryString = 'SELECT Id, DeveloperName FROM Group WHERE DeveloperName IN :groupNames';
						}
					}
				}
			}

			// run our query if one was generated
			if(queryString!=null){
				// handle user records affected by 'Account' updates or additions
				Map<Id, AccountShareObject> recordSharesToAdd = result.recordShareMap.get(share.RecordId);
				Map<Id, AccountShareObject> recordSharesToRemove = result.recordShareRemoveMap.get(share.RecordId);
				if(recordSharesToAdd==null){
					if(Test.isRunningTest() && GC_CVA_AccountShareHandlerTest.testRecordShareMap!=null){
						recordSharesToAdd = GC_CVA_AccountShareHandlerTest.testRecordShareMap.get(share.RecordId);
					}
				}
				if(recordSharesToAdd==null){
					recordSharesToAdd = new Map<Id, AccountShareObject>();
				}
				if(recordSharesToRemove==null){
					recordSharesToRemove = new Map<Id, AccountShareObject>();
				}
				for(Group g : (List<Group>) Database.query(String.escapeSingleQuotes(queryString))){
					Set<String> validCountries = validCountryMap.get(g.DeveloperName);
					if(validCountries!=null && !validCountries.isEmpty()){
						for(GC_CVA_AccountShare_Setting__mdt record : dataMap.records){
							if(validCountries.contains(record.Account_Country__c)){
								if(share.RecordSource!=share.RecordSourcePrior){
									if(share.RecordSource==record.Source_Database__c){
										AccountShareObject shareToAdd = recordSharesToAdd.get(g.Id);
										if(shareToAdd!=null){
											shareToAdd.AccountAccessLevel = getMaxAccessLevel(shareToAdd.AccountAccessLevel, record.Account_Access_Level__c);
											shareToAdd.OpportunityAccessLevel = getMaxAccessLevel(shareToAdd.OpportunityAccessLevel, record.Opportunity_Access_Level__c);
											shareToAdd.CaseAccessLevel = getMaxAccessLevel(shareToAdd.CaseAccessLevel, record.Case_Access_Level__c);
										} else {
											shareToAdd = new AccountShareObject(
												share.RecordId, 
												record.Account_Access_Level__c, 
												record.Case_Access_Level__c,
												record.Opportunity_Access_Level__c,
												g.Id,
												'Add'
											);
										}
										recordSharesToAdd.put(g.Id, shareToAdd);
										result.recordShareMap.put(share.RecordId, recordSharesToAdd);
									} else if(share.RecordSourcePrior==record.Source_Database__c){
										recordSharesToRemove.put(g.Id, 
											new AccountShareObject(
												share.RecordId, 
												record.Account_Access_Level__c, 
												record.Case_Access_Level__c,
												record.Opportunity_Access_Level__c,
												g.Id,
												'Remove'
											)
										);
										result.recordShareRemoveMap.put(share.RecordId, recordSharesToRemove);
									}
								}
							}
						}
					}
				}
			}
		}
		return result;
	}

	private static AccountShareResult processForCreatedByIdField(GC_CVA_AccountShareHandler.AccountShareIteration share, GC_CVA_AccountShareHandler.AccountShareDataMap dataMap){
		AccountShareResult result = new AccountShareResult();
		
		// generate a query string based on the passed in object name and related data
		String queryString;
		if(share.ObjectName=='Account' && share.RecordTypeId!=null){
			// handle 'Account' record updates that might affect sharing
			Id recordTypeId = share.RecordTypeId;
			Set<Id> profileIds = dataMap.recordTypeIdToProfileIdMap.get(recordTypeId);
			if(profileIds!=null && !profileIds.isEmpty()){
				Id createdById = share.CreatedById;
				queryString = ' SELECT Id, ProfileId FROM User WHERE ProfileId IN :profileIds AND Id = :createdById ';
			}
		}

		// run our query if one was generated
		if(queryString!=null){

			if(share.ObjectName=='Account'){
				// handle user records affected by 'Account' updates or additions
				Map<Id, AccountShareObject> recordSharesToAdd = result.recordShareMap.get(share.RecordId);
				Map<Id, AccountShareObject> recordSharesToRemove = result.recordShareRemoveMap.get(share.RecordId);
				if(recordSharesToAdd==null){
					if(Test.isRunningTest() && GC_CVA_AccountShareHandlerTest.testRecordShareMap!=null){
						recordSharesToAdd = GC_CVA_AccountShareHandlerTest.testRecordShareMap.get(share.RecordId);
					}
				}
				if(recordSharesToAdd==null){
					recordSharesToAdd = new Map<Id, AccountShareObject>();
				}
				if(recordSharesToRemove==null){
					recordSharesToRemove = new Map<Id, AccountShareObject>();
				}
				for(User u : (List<User>) Database.query(String.escapeSingleQuotes(queryString))){
					for(GC_CVA_AccountShare_Setting__mdt record : dataMap.records){
						if(share.RecordTypeId==dataMap.recordTypeMap.get(record.Record_Type_DeveloperName__c)){
							if(u.ProfileId==dataMap.profileMap.get(record.Profile_Name__c)){
								if(u.Id==share.CreatedById){
									if(share.OwnerId!=share.CreatedById && (share.OwnerIdPrior==null || share.OwnerIdPrior==share.CreatedById)){
										AccountShareObject shareToAdd = recordSharesToAdd.get(u.Id);
										if(shareToAdd!=null){
											shareToAdd.AccountAccessLevel = getMaxAccessLevel(shareToAdd.AccountAccessLevel, record.Account_Access_Level__c);
											shareToAdd.OpportunityAccessLevel = getMaxAccessLevel(shareToAdd.OpportunityAccessLevel, record.Opportunity_Access_Level__c);
											shareToAdd.CaseAccessLevel = getMaxAccessLevel(shareToAdd.CaseAccessLevel, record.Case_Access_Level__c);
										} else {
											shareToAdd = new AccountShareObject(
												share.RecordId, 
												record.Account_Access_Level__c, 
												record.Case_Access_Level__c,
												record.Opportunity_Access_Level__c,
												u.Id,
												'Add'
											);
										}
										recordSharesToAdd.put(u.Id, shareToAdd);
										result.recordShareMap.put(share.RecordId, recordSharesToAdd);
									} else if(share.OwnerId==share.CreatedById && share.OwnerIdPrior!=null && share.OwnerIdPrior!=share.OwnerId){
										recordSharesToRemove.put(u.Id, 
											new AccountShareObject(
												share.RecordId, 
												record.Account_Access_Level__c, 
												record.Case_Access_Level__c,
												record.Opportunity_Access_Level__c,
												u.Id,
												'Remove'
											)
										);
										result.recordShareRemoveMap.put(share.RecordId, recordSharesToRemove);
									}
								}
							}
						}
					}
				}
			}
		}
		return result;
	}
	
	private static String getMaxAccessLevel(String accessLevel1, String accessLevel2){
		if(accessLevel1=='Edit'||accessLevel2=='Edit'){
			return 'Edit';
		} else if(accessLevel1=='Read'||accessLevel2=='Read'){
			return 'Read';
		}
		return 'None';
	}

	/**
	 * subclass used to gather the input parameters needed by our CVA_Record_Share_Flow
	*/

	public class AccountShareObject {
		public String RecordId;
		public String AccountAccessLevel;
		public String CaseAccessLevel;
		public String OpportunityAccessLevel;
		public String UserOrGroupId;
		public String Context;
		public AccountShareObject(String recId, String accLevel, String caseLevel, String oppLevel, String userId, String context){
			this.RecordId = recId;
			this.AccountAccessLevel = accLevel;
			this.CaseAccessLevel = caseLevel;
			this.OpportunityAccessLevel = oppLevel;
			this.UserOrGroupId = userId;
			this.Context = context;
		}
	}

	public class AccountShareResult {
		public Map<Id, Map<Id, AccountShareObject>> recordShareMap;
		public Map<Id, Map<Id, AccountShareObject>> recordShareRemoveMap;

		public AccountShareResult() {
			this.recordShareMap = new Map<Id, Map<Id, AccountShareObject>>();
			this.recordShareRemoveMap = new Map<Id, Map<Id, AccountShareObject>>();
		}
	}
}