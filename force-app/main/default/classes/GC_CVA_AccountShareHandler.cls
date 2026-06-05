/**
	* handler class for 'AccountShare' GC_CVA_Record_Share__e platform events and related functionality
	* 
	* @Author Perficient
    * @Date 06/26/2022 
*/

public with sharing class GC_CVA_AccountShareHandler {

	/**
	 * invocable method used to pass records and other data in from record-triggered flows to generate shares
	 * used to bypass the need for invoking trigger handlers
	 * 
	 * @param shares - a list of custom GC_CVA_RecordShareTriggerHandler.InvokedRecordShare objects
	*/
	@InvocableMethod(label='GC_CVA_AccountShare' description='method used to handle CVA-related account record sharing via flows')
	public static void invokeRecordShares(List<GC_CVA_RecordShareTriggerHandler.InvokedRecordShare> shares){
		if(!shares.isEmpty() && holdForTesting()==false){
			GC_CVA_RecordShareTriggerHandler.MappedRecordShares shareMap = GC_CVA_RecordShareTriggerHandler.mapSharesFromInvocable(shares);
			if(shareMap.isValid==true){
				GC_CVA_AccountShare_Type__mdt accountShareType = getShareType(shareMap.shareType);
				if(accountShareType!=null){
					switch on shareMap.sObjectName {
						when 'Account' {
							prepareAccountsForShares(shareMap.newMap, shareMap.oldMap, accountShareType);
						}
					}
				}
			}
		}
	}

	/**
	 * method used to prepare new or updated account records for sharing based on GC_CVA_AccountShare_Setting metadata
	 * 
	 * @param newRecords - Trigger.newMap
	 * @param oldRecords - Trigger.oldMap
	 * @param share - GC_CVA_AccountShare_Type__mdt record with data for handling the share
	*/
	private static void prepareAccountsForShares(Map<Id, SObject> newRecords, Map<Id, SObject> oldRecords, GC_CVA_AccountShare_Type__mdt share){
		if(share!=null && holdForTesting()==false){
			List<GC_CVA_Record_Share__e> recordShares = new List<GC_CVA_Record_Share__e>();
			if(oldRecords==null){
				oldRecords = new Map<Id, SObject>();
			}
			AccountShareDataMap dataMap = getAccountShareDataMap(share.Id);
			if(dataMap.hasData()){
				switch on share.Criteria__c {
					when 'Account_Country_and_Source_Database' { // handle sharing based on Dealer Group's Country and Account Record's Source Database
						if(dataMap.hasSourceDatabases()){ 
							for(String recId : newRecords.keySet()){
								Account newRecord = (Account) newRecords.get(recId);
								Account oldRecord = (Account) oldRecords.get(recId);
								AccountShareIteration iteration;
								if(dataMap.recordTypeIdToSourceDatabaseMap.containsKey(newRecord.RecordTypeId)){
									Map<String, Set<String>> sourceDatabases = dataMap.recordTypeIdToSourceDatabaseMap.get(newRecord.RecordTypeId);
									if(sourceDatabases==null || sourceDatabases.isEmpty()){
										continue; // skip this iteration if there are no source databases for this account
									}
									Boolean canIterate = false;
									if(newRecord.SOURCE__c!=null && sourceDatabases.containsKey(newRecord.SOURCE__c)){
										if(oldRecord==null || oldRecord.SOURCE__c!=newRecord.SOURCE__c){
											canIterate = true;
										}
									} else if(oldRecord!=null && oldRecord.SOURCE__c!=null && sourceDatabases.containsKey(oldRecord.SOURCE__c)){
										if(oldRecord.SOURCE__c!=newRecord.SOURCE__c){
											canIterate = true;
										}
									}
									if(canIterate){
										iteration = new AccountShareIteration();
										iteration.ObjectName = 'Account';
										iteration.RecordId = newRecord.Id;
										iteration.RecordTypeId = newRecord.RecordTypeId;
										iteration.RecordSource = newRecord.SOURCE__c;
										if(oldRecord!=null){
											iteration.RecordSourcePrior = oldRecord.SOURCE__c;
										}
										iteration.ShareType = share.DeveloperName;
									}
								}
								
								if(iteration!=null){
									recordShares.add(new GC_CVA_Record_Share__e(
										Context__c = GC_CVA_RecordShareTriggerHandler.ACCOUNT_SHARE_CONTEXT,
										Parameters__c = JSON.serialize(iteration, true)
									));
								}
							}
						}
					}
					when 'CreatedById_Field' { // handle sharing based on Account Record's CreatedById Field 
						for(String recId : newRecords.keySet()){
							Account newRecord = (Account) newRecords.get(recId);
							Account oldRecord = (Account) oldRecords.get(recId);
							if(dataMap.recordTypeMap.values().contains(newRecord.RecordTypeId)){
								Boolean canIterate = false;
								if(oldRecord==null && newRecord.OwnerId != newRecord.CreatedById){
									canIterate = true;
								} else if(oldRecord!=null && oldRecord.OwnerId != newRecord.OwnerId){
									if(oldRecord.OwnerId==newRecord.CreatedById){
										canIterate = true;
									} else if(newRecord.OwnerId==newRecord.CreatedById){
										canIterate = true;
									}
								}
								if(canIterate){
									AccountShareIteration iteration = new AccountShareIteration();
									iteration.ObjectName = 'Account';
									iteration.RecordId = newRecord.Id;
									iteration.RecordTypeId = newRecord.RecordTypeId;
									iteration.CreatedById = newRecord.CreatedById;
									iteration.OwnerId = newRecord.OwnerId;
									if(oldRecord!=null){
										iteration.OwnerIdPrior = oldRecord.OwnerId;
									}
									iteration.ShareType = share.DeveloperName;
									recordShares.add(new GC_CVA_Record_Share__e(
										Context__c = GC_CVA_RecordShareTriggerHandler.ACCOUNT_SHARE_CONTEXT,
										Parameters__c = JSON.serialize(iteration, true)
									));
								}
							}
						}
					}
				}
				if(!recordShares.isEmpty()){
					EventBus.publish(recordShares);
				}
			}
		}
	}

	/**
	 * prevent a build up of unwanted platform events in the queue from creating and prepping test data
	 */
	private static Boolean holdForTesting(){
		return Test.isRunningTest() && GC_CVA_AccountShareHandlerTest.holdForTesting==true;
	}

	public static GC_CVA_AccountShare_Type__mdt getShareType(String developerName){
		try {
			return GC_CVA_AccountShare_Type__mdt.getInstance(developerName);
		} catch(Exception e){
			return null;
		}
	}

	public static AccountShareDataMap getAccountShareDataMap(Id shareTypeId){
		AccountShareDataMap returnMap = new AccountShareDataMap();
		Map<String, Id> recordTypeMap = new Map<String, Id>();
		Map<String, Id> profileMap = new Map<String, Id>();
		Map<Id, Map<String, Set<String>>> recordTypeIdToSourceDatabaseMap = new Map<Id, Map<String, Set<String>>>();
		Map<Id, Map<String, Set<String>>> recordTypeIdToCountryMap = new Map<Id, Map<String, Set<String>>>();
		Map<Id, Set<Id>> recordTypeIdToProfileIdMap = new Map<Id, Set<Id>>();
		Map<Id, Map<String, Set<String>>> profileIdToCountryMap = new Map<Id, Map<String, Set<String>>>();
		Map<Id, Map<String, Set<String>>> profileIdToSourceDatabaseMap = new Map<Id, Map<String, Set<String>>>();
		Map<Id, Set<Id>> profileIdToRecordTypeIdMap = new Map<Id, Set<Id>>();
		Map<Id, Set<String>> recordTypeIdToProfileNameMap = new Map<Id, Set<String>>();
		Map<String, Map<String, Set<String>>> profileNameToCountryMap = new Map<String, Map<String, Set<String>>>();
		Map<String, Map<String, Set<String>>> profileNameToSourceDatabaseMap = new Map<String, Map<String, Set<String>>>();
		Map<String, Set<Id>> profileNameToRecordTypeIdMap = new Map<String, Set<Id>>();
		Set<String> profileNames = new Set<String>();
		Map<String, Schema.RecordTypeInfo> recordTypeInfoMap = Account.getSObjectType().getDescribe().getRecordTypeInfosByDeveloperName();
		GC_CVA_AccountShare_Type__mdt accountShareType = GC_CVA_AccountShare_Type__mdt.getInstance(shareTypeId);
		List<GC_CVA_AccountShare_Setting__mdt> accountShareSettings = GC_CVA_AccountShare_Setting__mdt.getAll().values();
		returnMap.limitByProfile = accountShareType.Limit_By_Profile__c;
		for(GC_CVA_AccountShare_Setting__mdt acctShareSetting : accountShareSettings){
			if(acctShareSetting.GC_CVA_AccountShare_Type__c==shareTypeId){
				Schema.RecordTypeInfo rt = recordTypeInfoMap.get(acctShareSetting.Record_Type_DeveloperName__c);
				recordTypeMap.put(rt.getDeveloperName(), rt.getRecordTypeId());
				Map<String, Set<String>> sourceDatabaseMap;
				Map<String, Set<String>> countryMap;
				Set<String> sourceDatabases;
				Set<String> countries;
				// handle record type maps
				Id rtId = rt.getRecordTypeId();
				sourceDatabaseMap = recordTypeIdToSourceDatabaseMap.get(rtId);
				countryMap = recordTypeIdToCountryMap.get(rtId);
				Set<String> profiles = recordTypeIdToProfileNameMap.get(rtId); 
				if(sourceDatabaseMap==null){
					sourceDatabaseMap = new Map<String, Set<String>>();
				}
				if(countryMap==null){
					countryMap = new Map<String, Set<String>>();
				}
				if(profiles==null){
					profiles = new Set<String>();
				}
				sourceDatabases = sourceDatabaseMap.get(acctShareSetting.Account_Country__c);
				countries = countryMap.get(acctShareSetting.Source_Database__c);
				if(sourceDatabases==null){
					sourceDatabases = new Set<String>();
				}
				if(countries==null){
					countries = new Set<String>();
				}
				if(String.isNotBlank(acctShareSetting.Source_Database__c) && String.isNotBlank(acctShareSetting.Account_Country__c)){
					sourceDatabases.add(acctShareSetting.Source_Database__c);
					sourceDatabaseMap.put(acctShareSetting.Source_Database__c, countries);
					countries.add(acctShareSetting.Account_Country__c);
					countryMap.put(acctShareSetting.Account_Country__c, sourceDatabases);
					recordTypeIdToSourceDatabaseMap.put(rtId, sourceDatabaseMap);
					recordTypeIdToCountryMap.put(rtId, countryMap);
				}
				if(returnMap.limitByProfile){
					String profileName = acctShareSetting.Profile_Name__c;
					profileNames.add(profileName);
					profiles.add(acctShareSetting.Profile_Name__c);
					recordTypeIdToProfileNameMap.put(rtId, profiles);
					
					// handle profile maps
					sourceDatabaseMap = profileNameToSourceDatabaseMap.get(profileName);
					countryMap = profileNameToCountryMap.get(profileName);
					Set<Id> recordTypeIds = profileNameToRecordTypeIdMap.get(profileName);
					if(sourceDatabaseMap==null){
						sourceDatabaseMap = new Map<String, Set<String>>();
					}
					if(countryMap==null){
						countryMap = new Map<String, Set<String>>();
					}
					if(recordTypeIds==null){
						recordTypeIds = new Set<Id>();
					}
					sourceDatabases = sourceDatabaseMap.get(acctShareSetting.Account_Country__c);
					countries = countryMap.get(acctShareSetting.Source_Database__c);
					if(sourceDatabases==null){
						sourceDatabases = new Set<String>();
					}
					if(countries==null){
						countries = new Set<String>();
					}
					if(String.isNotBlank(acctShareSetting.Source_Database__c) && String.isNotBlank(acctShareSetting.Account_Country__c)){
						sourceDatabases.add(acctShareSetting.Source_Database__c);
						countries.add(acctShareSetting.Account_Country__c);
						sourceDatabaseMap.put(acctShareSetting.Source_Database__c, countries);
						countryMap.put(acctShareSetting.Account_Country__c, sourceDatabases);
						profileNameToSourceDatabaseMap.put(profileName, sourceDatabaseMap);
						profileNameToCountryMap.put(profileName, countryMap);
					}
					recordTypeIds.add(rtId);
					profileNameToRecordTypeIdMap.put(profileName, recordTypeIds);
				}
			}
		}
		if(!profileNames.isEmpty()){
			for(Profile p : [SELECT Id, Name FROM Profile WHERE Name IN :profileNames with SYSTEM_MODE]){
				profileMap.put(p.Name, p.Id);
				profileIdToCountryMap.put(p.Id, profileNameToCountryMap.get(p.Name));
				profileIdToSourceDatabaseMap.put(p.Id, profileNameToSourceDatabaseMap.get(p.Name));
				profileIdToRecordTypeIdMap.put(p.Id, profileNameToRecordTypeIdMap.get(p.Name));
				for(Id rtId : recordTypeIdToProfileNameMap.keySet()){
					Set<String> profiles = recordTypeIdToProfileNameMap.get(rtId);
					if(profiles!=null && profiles.contains(p.Name)){
						Set<Id> profileIds = recordTypeIdToProfileIdMap.get(rtId);
						if(profileIds==null){
							profileIds = new Set<Id>();
						}
						profileIds.add(p.Id);
						recordTypeIdToProfileIdMap.put(rtId, profileIds);
					}
				}
			}
		}
		returnMap.profileMap = profileMap;
		returnMap.profileIdToSourceDatabaseMap = profileIdToSourceDatabaseMap;
		returnMap.profileIdToCountryMap = profileIdToCountryMap;
		returnMap.profileIdToRecordTypeIdMap = profileIdToRecordTypeIdMap;
		returnMap.recordTypeMap = recordTypeMap;
		returnMap.recordTypeIdToSourceDatabaseMap = recordTypeIdToSourceDatabaseMap;
		returnMap.recordTypeIdToCountryMap = recordTypeIdToCountryMap;
		returnMap.recordTypeIdToProfileIdMap = recordTypeIdToProfileIdMap;
		returnMap.records = accountShareSettings;
		return returnMap;
	}

	/**
	 * subclass used for working with data from GC_CVA_AccountShare_Setting__mdt records
	*/
	public class AccountShareDataMap{
		public Map<String, Id> recordTypeMap;
		public Map<Id, Map<String, Set<String>>> recordTypeIdToSourceDatabaseMap;
		public Map<Id, Map<String, Set<String>>> recordTypeIdToCountryMap;
		public Map<Id, Set<Id>> recordTypeIdToProfileIdMap;
		public Map<String, Id> profileMap;
		public Map<Id, Map<String, Set<String>>> profileIdToSourceDatabaseMap;
		public Map<Id, Map<String, Set<String>>> profileIdToCountryMap;
		public Map<Id, Set<Id>> profileIdToRecordTypeIdMap;
		public Boolean limitByProfile = true;
		public List<GC_CVA_AccountShare_Setting__mdt> records;

		public Boolean hasData(){
			return  this.recordTypeMap!=null && !this.recordTypeMap.isEmpty()
					&& ( 
						( this.profileMap!=null && !this.profileMap.isEmpty() ) || 
						( ! this.limitByProfile )
					);
		}

		public Boolean hasSourceDatabases(){
			return 	( 
						( this.profileIdToCountryMap!=null && ! this.profileIdToCountryMap.isEmpty() 
							&& this.profileIdToSourceDatabaseMap!=null && ! this.profileIdToSourceDatabaseMap.isEmpty()
							&& this.profileIdToRecordTypeIdMap!=null && ! this.profileIdToRecordTypeIdMap.isEmpty()
							&& this.recordTypeIdToProfileIdMap!=null && ! this.recordTypeIdToProfileIdMap.isEmpty()
						) || ( ! this.limitByProfile )
					)

					&& this.recordTypeIdToSourceDatabaseMap!=null && ! this.recordTypeIdToSourceDatabaseMap.isEmpty()
					&& this.recordTypeIdToCountryMap!=null && ! this.recordTypeIdToCountryMap.isEmpty();
		}
	}


	/**
	 * subclass used to gather the input parameters needed to determine what AccountShare records to create/remove 
	*/
	public class AccountShareIteration {
		public String ObjectName;
		public Id RecordId;
		public Id RecordTypeId;
		public Id CreatedById;
		public Id OwnerId;
		public Id OwnerIdPrior;
		public Id UserProfileId;
		public String UserCountry;
		public String UserCountryPrior;
		public String RecordSource;
		public String RecordSourcePrior;
		public Boolean UserIsActive;
		public Boolean UserIsActivePrior;
		public String ShareType;
	}
}