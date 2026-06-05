/**
	* handler class for GC_CVA_Record_Share__e platform events and related functionality
	* 
	* @Author Perficient
    * @Date 06/26/2022 
*/

public with sharing class GC_CVA_RecordShareTriggerHandler {
	public static final String ACCOUNT_SHARE_CONTEXT = 'AccountShare';
	public static final String RELATED_RECORD_CONTEXT = 'RelatedRecord';

    /**
	 * method called by the GC_CVA_Record_Share__e trigger on after insert
	 * executes a batch to handle share record creation
	*/

	public static void handleRecordShares(List<GC_CVA_Record_Share__e> newShares){
		
		// set GC_CVA_RecordShareTriggerHandlerTest.testSharesToInsert in testing context for methods that can't make the batch call 
		if(Test.isRunningTest()){
			GC_CVA_RecordShareTriggerHandlerTest.testSharesToInsert = newShares;
			if(GC_CVA_RecordShareTriggerHandlerTest.bypassShareBatch==true){
				return;
			}
		}
		
		Map<String, List<GC_CVA_Record_Share__e>> newShareMap = new Map<String, List<GC_CVA_Record_Share__e>>();
		for(GC_CVA_Record_Share__e share : newShares){
			String context = share.Context__c;
			List<GC_CVA_Record_Share__e> shares = newShareMap.get(context);
			if(shares==null){
				shares = new List<GC_CVA_Record_Share__e>();
			}
			shares.add(share);
			newShareMap.put(context, shares);
		}
		for(String context : newShareMap.keySet()){
			List<GC_CVA_Record_Share__e> shares = newShareMap.get(context);
			if(shares!=null && !shares.isEmpty()){
				switch on context {
					// add logic here whenever a new context is added
					when 'AccountShare'{
						GC_CVA_AccountShareBatch recordShareBatch = new GC_CVA_AccountShareBatch(newShares);
						Database.executeBatch(recordShareBatch, recordShareBatch.getMaxBatchSize());
					}
					when 'RelatedRecord'{
						GC_CVA_RelatedRecordShareBatch relatedRecordBatch = new GC_CVA_RelatedRecordShareBatch(newShares);
						Database.executeBatch(relatedRecordBatch, relatedRecordBatch.getMaxBatchIterationSize());
					}
					when else {
						
					}
				}
			}
		}
	}

	/** method used to validate a list of share records to:
	 * a. validate that they are indeed share records
	 * b. validate that the logged-in user has access to the records they're trying to share
	 * called by GC_CVA_RelatedRecordShareBatch and GC_CVA_AccountShareBatch before inserting and deleting shares
	 * 
	 * @param sharesToValidate - list of valid SObject records that are 'Share' type
	 * @return sharesToReturn - a validated list of shares
	*/

	public static List<SObject> validateShares(List<SObject> sharesToValidate){
		Map<String, Set<Id>> idsToValidate = new Map<String, Set<Id>>();
		Map<String, Map<Id, List<SObject>>> cleanShares = new Map<String, Map<Id, List<SObject>>>();
		List<SObject> sharesToReturn = new List<SObject>();
		Map<String, Set<String>> dealerCodeGroups = GC_CVA_DealerCodeGroupController.getDealerGroupNameToDealerCodeMap();
		Set<Id> validGroups = new Set<Id>();
		for(Group g : [SELECT Id FROM Group WHERE DeveloperName IN :dealerCodeGroups.keySet() with system_mode]){
			validGroups.add(g.Id);
		}
		for(SObject obj : sharesToValidate){
			Schema.SObjectType type = obj.getSObjectType();
			if(type.getDescribe().getAssociateEntityType() == 'Share'){
				Id gpId = (Id) obj.get('UserOrGroupId');
				String parent = type.getDescribe().getAssociateParentEntity();
				if(validGroups.contains(gpId) || (parent == 'Account' && Schema.User.SObjectType == gpId.getSobjectType())){
					Set<Id> ids = idsToValidate.get(parent);
					if(ids==null){
						ids = new Set<Id>();
					}
					Id recId;
					try {
						if(parent.endsWith('__c')){
							recId = (Id) obj.get('ParentId'); // custom object
						} else {
							recId = (Id) obj.get(parent + 'Id'); // standard object
						}
					} catch(System.SObjectException e){
						// invalid parent field
					}
					if(recId!=null){
						ids.add(recId);
						idsToValidate.put(parent, ids);
						Map<Id, List<SObject>> cleanShareMap = cleanShares.get(parent);
						if(cleanShareMap == null){
							cleanShareMap = new Map<Id, List<SObject>>();
						} 
						list<SObject> cleanList = cleanShareMap.get(recId);
						if(cleanList == null){
							cleanList = new List<SObject>();
						}
						cleanList.add(obj);
						cleanShareMap.put(recId, cleanList);
						cleanShares.put(parent, cleanShareMap);
					}
				}
			}
		}
		for(String objName : idsToValidate.keySet()){
			Map<String, Object> params = new Map<String, Object>{
				'recIds' => idsToValidate.get(objName)
			};
			Map<Id, List<SObject>> recordMap = cleanShares.get(objName);
			if(recordMap!=null){
				for(SObject rec : Database.queryWithBinds('SELECT Id FROM ' + objName + ' WHERE Id IN :recIds', params, System.AccessLevel.USER_MODE)){
					List<SObject> validShares = recordMap.get(rec.Id);
					if(validShares!=null){
						sharesToReturn.addAll(validShares);
					}
				}
			}
		}
		return sharesToReturn;
	}

	/**
	 * method used to read data from passed in InvokedRecordShare objects, validate it, and return what we need 
	 * validates that all records are of the same sObject type and that any old records have a corresponding new record
	 * then validates that the user should be able to access all of the records passed in
	 * 
	 * @param shares - a list of InvokedShareRecords passed in through our invocable method
	 * @return shareMaps - a custom MappedRecordShares object containing data needed by our handler
	*/
	public static MappedRecordShares mapSharesFromInvocable(List<InvokedRecordShare> shares){
		MappedRecordShares shareMaps = new MappedRecordShares();
		Set<String> validShareTypes = new Set<String>{RELATED_RECORD_CONTEXT, ACCOUNT_SHARE_CONTEXT};
		Set<String> validObjectNames = new Set<String>{'Account'};
		Map<String, Set<String>> validRecordTypes = new Map<String, Set<String>>();
		for(GC_CVA_AccountShare_Setting__mdt type : [
			SELECT Id, GC_CVA_AccountShare_Type__r.DeveloperName, Record_Type_DeveloperName__c
			FROM GC_CVA_AccountShare_Setting__mdt WITH USER_MODE
		]){
			validShareTypes.add(type.GC_CVA_AccountShare_Type__r.DeveloperName);
			Set<String> recTypes = validRecordTypes.get('Account');
			if(recTypes==null){
				recTypes = new Set<String>();
			}
			recTypes.add(type.Record_Type_DeveloperName__c);
			validRecordTypes.put('Account', recTypes);
		}
		for(GC_CVA_RelatedRecordShare__mdt type : [
			SELECT Id, Joined_Object__c, Object_Name__c, ShareType__r.Object__c, ShareType__r.DeveloperName, ShareType__r.RecordTypeDeveloperName__c
			FROM GC_CVA_RelatedRecordShare__mdt WITH USER_MODE
		]){
			validShareTypes.add(type.ShareType__r.DeveloperName);
			validObjectNames.add(type.ShareType__r.Object__c);
			if(type.Joined_Object__c!=null){
				validObjectNames.add(type.Joined_Object__c);
			} else {
				validObjectNames.add(type.Object_Name__c);
			}
			Set<String> recTypes = validRecordTypes.get(type.ShareType__r.Object__c);
			if(recTypes==null){
				recTypes = new Set<String>();
			}
			recTypes.add(type.ShareType__r.RecordTypeDeveloperName__c);
			validRecordTypes.put(type.ShareType__r.Object__c, recTypes);
		}
		System.debug('validRecordTypes =' + validRecordTypes);
		System.debug('validObjectNames = ' + validObjectNames);
		System.debug('validShareTypes = ' + validShareTypes);
		if(!shares.isEmpty()){
			InvokedRecordShare share = shares[0];
			String sObjectName;
			String shareType;
			if(share.Record!=null){
				sObjectName = share.Record.getSObjectType().getDescribe().getName();
				shareType = share.ShareType;
				System.debug('shareType = ' + shareType);
			} 
			if(share.RecordPrior!=null){
				if(share.RecordPrior.getSObjectType().getDescribe().getName() != sObjectName){
					sObjectName = null;
				}
			}
			if(String.isNotBlank(sObjectName) && String.isNotBlank(shareType) && validShareTypes.contains(shareType)){
				Boolean isValid = true;
				for(InvokedRecordShare sh : shares){
					if(sh.ShareType!=shareType){
						isValid = false;
						break;
					}
					if(sh.Record.getSObjectType().getDescribe().getName()!=sObjectName){
						isValid = false;
						break;
					}
					if(isValid && sh.RecordPrior!=null && sh.RecordPrior.getSObjectType().getDescribe().getName() != sObjectName){
						isValid = false;
						break;
					}
					if(isValid && sh.RecordPrior!=null && sh.RecordPrior.Id!=sh.Record.Id){
						isValid = false;
						break;
					}
				}
				if(isValid){
					shareMaps.sObjectName = sObjectName;
					shareMaps.shareType = shareType;
					shareMaps.newMap = new Map<Id, SObject>();
					shareMaps.oldMap = new Map<Id, SObject>();
					for(InvokedRecordShare sh : shares){
						shareMaps.newMap.put(sh.Record.Id, sh.Record);
						if(sh.RecordPrior!=null){
							shareMaps.oldMap.put(sh.RecordPrior.Id, sh.RecordPrior);
						}
					}
					shareMaps.isValid = !shareMaps.newMap.isEmpty();
				}
			}
			if(shareMaps.isValid){
				// return only records that the user should have access to
				Map<String, Object> paramMap = new Map<String, Object>{
					'ids' => shareMaps.newMap.keySet()
				};
				List<String> params = new List<String>{
					'Id IN :ids'
				};
				Set<String> allowedRecTypes = validRecordTypes.get(shareMaps.sObjectName);
				if(allowedRecTypes!=null && ! allowedRecTypes.isEmpty()){
					paramMap.put('allowedRecTypes', allowedRecTypes);
					params.add('RecordType.DeveloperName IN :allowedRecTypes');
				}
				String queryString = 'SELECT Id FROM ' + shareMaps.sObjectName + ' WHERE ' + String.join(params, ' AND ');
				Set<Id> validIds = new Set<Id>();
				for(SObject obj : Database.queryWithBinds(queryString, paramMap, System.AccessLevel.USER_MODE)){
					validIds.add(obj.Id);
				}
				Map<Id, SObject> newMap = new Map<Id, SObject>();
				Map<Id, SObject> oldMap = new Map<Id, SObject>();
				for(Id key : shareMaps.newMap.keySet()){
					if(validIds.contains(key)){
						newMap.put(key, shareMaps.newMap.get(key));
					}
				}
				for(Id key : shareMaps.oldMap.keySet()){
					if(validIds.contains(key)){
						oldMap.put(key, shareMaps.oldMap.get(key));
					}
				}
				shareMaps.newMap = newMap;
				shareMaps.oldMap = oldMap;
				shareMaps.isValid = !shareMaps.newMap.isEmpty();
			}
		}
		return shareMaps;
	}
	
	/**
	 * subclass used by our invocable method to collect data from various record-triggered flows
	*/
	public class InvokedRecordShare {
		@InvocableVariable(label='Updated Record' description='the $Record for this instance' required=true)
		public SObject Record;

		@InvocableVariable(label='Prior Record' description='the $Record__prior for this instance' required=false)
		public SObject RecordPrior;

		@InvocableVariable(label='Share Type' description='the type of share this flow is handling' required = true)
		public String ShareType;
	}

	/**
	 * subclass used to convert our invocable-method-collected data into a more usable format
	*/
	public class MappedRecordShares {
		public Map<Id, SObject> oldMap;
		public Map<Id, SObject> newMap;
		public String sObjectName;
		public String shareType;
		public Boolean isValid = false;
	}
}