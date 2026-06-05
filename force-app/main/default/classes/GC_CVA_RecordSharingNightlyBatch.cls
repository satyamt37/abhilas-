global with sharing class GC_CVA_RecordSharingNightlyBatch implements Database.Batchable<SObject>, Database.Stateful {
	public String context;
	public String action;
	public Boolean abortJob = false;
	public Integer maxSize = 1;
	public GC_CVA_RelatedRecordShare__mdt relatedShareMetadata;
	public GC_CVA_AccountShare_Setting__mdt accountShareMetadata;
	public GC_CVA_RelatedRecordShareHandler.RelatedRecordModel shareModel;
	public List<String> contextOrderOfOperations;
	public Map<String, String> contextMap;
	public List<String> actionOrderOfOperations = new List<String>{
		'missing', // add shares that were missed by automated processes
		'outdated' // remove outdated shares that are no longer needed
	};
	public Map<String, Set<String>> dealerCodeMap;
	public Map<String, Id> dealerGroupIdMap;
	public String parentFieldReference;
	public String childObjectReference;
	public String joinedObjectReference;
	public GC_CVA_Feature_Active__c lastRun;
	public Date lastModified;

	private GC_CVA_Utilities.SecureSave ssv = new GC_CVA_Utilities.SecureSave(System.AccessLevel.SYSTEM_MODE);

	public GC_CVA_RecordSharingNightlyBatch() {
		this.init();
		this.getMetadataAndShareModel();
    }

    global GC_CVA_RecordSharingNightlyBatch(String cntxt, String actn) {
		this.init();
		if(this.contextOrderOfOperations.contains(cntxt)){
			this.context = cntxt;
		} else {
			throw new GC_CVA_Utilities.GC_CVA_Exception('Please provide a valid context.');
		}
		if(this.actionOrderOfOperations.contains(actn)){
			this.action = actn;
		} else {
			throw new GC_CVA_Utilities.GC_CVA_Exception('Please provide a valid action.');
		}
		this.getMetadataAndShareModel();
    }

   	global Database.QueryLocator start(Database.BatchableContext bc){
		String countryCodeString;
		String testGroupName = GC_CVA_RecordSharingNightlyBatchTest.testGroupName;
		String queryString = 'SELECT Id, DeveloperName, Countries__c, Dealer_Codes__c, Group_Name__c ' +
							' FROM GC_CVA_DealerCodeGroup__mdt ';
		String WHERE_STRING = ' WHERE ';
		if(this.contextMap.get(this.context)=='account' && this.accountShareMetadata.Account_Country__c!=null){
			countryCodeString = '%' + String.escapeSingleQuotes( this.accountShareMetadata.Account_Country__c )+ '%';
			queryString += WHERE_STRING + ' Countries__c LIKE :countryCodeString ';
			WHERE_STRING = ' AND ';
		}
		if(Test.isRunningTest()){
			if(testGroupName!=null){
				queryString += WHERE_STRING + ' Group_Name__c = :testGroupName ';
				WHERE_STRING = ' AND ';
			}
			queryString += ' LIMIT 1 ';
		}
        queryString = String.escapeSingleQuotes(queryString);// Mitigated the SOQL injection,identified as a false positive. 
		return Database.getQueryLocator(queryString);
	}

	global void execute(Database.BatchableContext BC, List<SObject> scope) {
		this.abortJob = this.abortJob || scope.size()>this.maxBatchSize();
		if(!this.abortJob){
			List<SObject> sharesToAdd = new List<SObject>();
			List<SObject> sharesToRemove = new List<SObject>();
			for(GC_CVA_DealerCodeGroup__mdt gp : (List<GC_CVA_DealerCodeGroup__mdt>) scope){
				shareClass shares = this.processSharesForDealerGroup(gp);
				sharesToAdd.addAll(shares.sharesToAdd);
				sharesToRemove.addAll(shares.sharesToRemove);
			}
			Integer shareCount = sharesToAdd.size() + sharesToRemove.size();
			Boolean requiresQueue = (shareCount>maxRecordsPerTxn() || Test.isRunningTest()) ? true : false;
			if(!sharesToAdd.isEmpty()){
				if(requiresQueue){
					System.enqueueJob(new shareQueue('insert', sharesToAdd));
				} else {
					this.ssv.doInsert(sharesToAdd);
				}
			}
			if(!sharesToRemove.isEmpty()){
				if(requiresQueue){
					System.enqueueJob(new shareQueue('delete', sharesToRemove));
				} else {
					Database.delete(sharesToRemove, false, System.AccessLevel.SYSTEM_MODE);
				}
			}
		}
	}

	global void finish(Database.BatchableContext BC){
		if(this.abortJob){
			GC_CVA_RecordSharingNightlyBatch nbatch = new GC_CVA_RecordSharingNightlyBatch(this.context, this.action);
			Database.executeBatch(nbatch, this.maxBatchSize());
		} else {
			String nextAction;
			String nextContext = this.context;
			Boolean contextFound = false;
			Boolean actionFound = false;
			for(String actn : this.actionOrderOfOperations){
				if(actn==action){
					actionFound = true;
				} else if(actionFound){
					nextAction = actn;
					break;
				}
			}
			if(nextAction==null){
				nextAction = this.actionOrderOfOperations[0];
				nextContext = null;
				for(String cntxt : this.contextOrderOfOperations){
					if(cntxt == this.context){
						contextFound = true;
					} else if(contextFound){
						nextContext = cntxt;
						break;
					}
				}
			}
			if(nextContext!=null){
				GC_CVA_RecordSharingNightlyBatch batch = new GC_CVA_RecordSharingNightlyBatch(nextContext, nextAction);
				if(Test.isRunningTest()){
					GC_CVA_RecordSharingNightlyBatchTest.nextBatch = batch;
				} else {
					Database.executeBatch(batch, this.maxBatchSize());
				}
			} else {
				this.lastRun.LastRun__c = Date.today();
				update this.lastRun;
			}
		}
	}

	public Integer maxBatchSize(){
		Integer maxBatchSize;
		String maxBatch = GC_CVA_Utilities.getSetting('MaxBatchSize', null, 'GC_CVA_RecordSharingNightlyBatch');
		if(maxBatch!=null){
			maxBatchSize = Integer.valueOf(maxBatch);
		}
		if(maxBatchSize==null){
			maxBatchSize = this.maxSize;
		}
		return maxBatchSize;
	}

	private void init(){
		this.contextMap = new Map<String, String>();
		this.contextOrderOfOperations = new List<String>();

		for(GC_CVA_RelatedRecordShare__mdt record : [
			SELECT Id, DeveloperName, Object_Name__c, Joined_Object__c
			FROM GC_CVA_RelatedRecordShare__mdt
			ORDER BY Id
		]) {
			this.contextMap.put(record.Object_Name__c, 'related');
			this.contextOrderOfOperations.add(record.Object_Name__c);
		}
		for(GC_CVA_AccountShare_Setting__mdt record : [
			SELECT Id, DeveloperName 
			FROM GC_CVA_AccountShare_Setting__mdt
			WHERE GC_CVA_AccountShare_Type__r.Run_Nightly__c = true
			ORDER BY Id
		]){
			this.contextMap.put(record.DeveloperName, 'account');
			this.contextOrderOfOperations.add(record.DeveloperName);
		}
		this.context = this.contextOrderOfOperations[0];
		this.action = this.actionOrderOfOperations[0];

		this.dealerCodeMap = GC_CVA_DealerCodeGroupController.getDealerGroupNameToDealerCodeMap();
		this.dealerGroupIdMap = new Map<String, Id>();
		for(Group g : [
			SELECT Id, DeveloperName
			FROM Group
			WHERE DeveloperName IN :dealerCodeMap.keySet()
		]){
			this.dealerGroupIdMap.put(g.DeveloperName, g.Id);
		}
		try{
			this.lastRun = [
				SELECT Id, Name, Active__c, Batch_Run__c, LastRun__c
				FROM GC_CVA_Feature_Active__c
				WHERE Name = 'GC_CVA_RecordSharingNightlyBatch'
			];
			if(this.lastRun!=null && this.lastRun.LastRun__c!=null){
				this.lastModified = this.lastRun.LastRun__c.addDays(-2); // catch any items that might have been missed by the last run
			}
		} catch(Exception e){
			GC_CVA_Feature_Active__c lastRun = new GC_CVA_Feature_Active__c(
				Name = 'GC_CVA_RecordSharingNightlyBatch',
				Active__c = true,
				Batch_Run__c = true
			);
			insert lastRun;
			this.lastRun = lastRun;			
		}
	}

	private void getMetadataAndShareModel(){
		String dataType = this.contextMap.get(this.context);
		if(dataType=='related'){
			this.relatedShareMetadata = GC_CVA_RelatedRecordShareHandler.getShareObject(this.context);
			if(this.relatedShareMetadata==null){
				throw new GC_CVA_Utilities.GC_CVA_Exception('Please provide a valid context.');
			}
			this.shareModel = GC_CVA_RelatedRecordShareHandler.buildShareModel(this.relatedShareMetadata);
			if(this.shareModel.parentObjectField.endsWith('Id')){
				this.parentFieldReference = this.shareModel.parentObjectField.removeEnd('Id');
			} else {
				this.parentFieldReference = this.shareModel.parentObjectField.replace('__c', '__r');
			}
			this.parentFieldReference += '.';
			if(this.shareModel.hasJoinedObjectField){
				// Schema.SObjectType childObj = ((SObject)Type.forName(this.shareModel.childObjectName).newInstance()).getSObjectType();
				if(this.shareModel.childObjectName.endsWith('Id')){
					this.childObjectReference = this.shareModel.childObjectName.removeEnd('Id');
				} else {
					this.childObjectReference = this.shareModel.childObjectName.replace('__c', '__r');
				}
				if(this.shareModel.joinedObjectName.endsWith('Id')){
					this.joinedObjectReference = this.shareModel.joinedObjectName.removeEnd('Id');
				} else {
					this.joinedObjectReference = this.shareModel.joinedObjectName.replace('__c', '__r');
				}
			}
		} else if(dataType=='account'){
			this.accountShareMetadata = GC_CVA_AccountShare_Setting__mdt.getInstance(this.context);
		}
	}

	public shareClass processSharesForDealerGroup(GC_CVA_DealerCodeGroup__mdt gp){
		Id dealerGroupId = this.dealerGroupIdMap.get(gp.Group_Name__c);
		shareClass shares = new shareClass();
		List<SObject> scope = new List<SObject>();
		if(dealerGroupId!=null){
			queryClass query = this.generateQuery(gp);
			System.debug('queryString ==> ' + query.queryString);
			System.debug('mappedValues ==> ' + JSON.serializePretty(query.mappedValues));
			if(query!=null && query.queryString!=null){
				scope = Database.queryWithBinds(query.queryString, query.mappedValues, System.AccessLevel.SYSTEM_MODE);
			}
			
			if(this.contextMap.get(this.context)=='related'){
			/*
					Missing: 

					SELECT Id
					FROM Asset__c
					WHERE Contract_Number__r.RecordTypeId = [RECTYPEID]
					AND Contract_Number__r.Dealer_Name__r.Dealer_Code_del__c IN :dealerCodes
					AND Id NOT IN (SELECT ParentId FROM Asset__Share WHERE RowCause = 'CVA_Contract__c' AND UserOrGroupId = :dealerGroupId)

					Outdated:

					SELECT Id, (SELECT Id FROM Shares WHERE RowCause = 'CVA_Contract__c' AND UserOrGroupId = :dealerGroupId)
					FROM Asset__c
					WHERE Contract_Number__r.RecordTypeId = [RECTYPEID]
					AND Contract_Number__r.Dealer_Name__r.Dealer_Code_del__c NOT IN :dealerCodes
					AND Id IN (SELECT ParentId FROM Asset__Share WHERE RowCause = 'CVA_Contract__c' AND UserOrGroupId = :dealerGroupId)

	
	
					Missing:

					SELECT Id
					FROM Asset__c
					WHERE Id IN (
						SELECT Asset__c FROM CaseAssets__c 
						WHERE Case__r.Type = 'Service Interval' AND Case__r.RecordTypeId = [RECTYPEID]
						AND Case__r.Dealer_Name__r.Dealer_Code_del__c IN :dealerCodes
					)
					AND Id NOT IN (SELECT ParentId FROM Asset__Share WHERE RowCause = 'CVA_Case__c' AND UserOrGroupId = :dealerGroupId)

					Outdated: 

					SELECT Id, (SELECT Id FROM Shares WHERE RowCause = 'CVA_Case__c' AND UsreOrGroupId = :dealerGroupId)
					FROM Asset__c
					WHERE Id NOT IN (
						SELECT Asset__c FROM CaseAssets__c 
						WHERE Case__r.Type = 'Service Interval' AND Case__r.RecordTypeId = [RECTYPEID]
						AND Case__r.Dealer_Name__r.Dealer_Code_del__c IN :dealerCodes
					)
					AND Id IN (SELECT ParentId FROM Asset__Share WHERE RowCause = 'CVA_Case__c' AND UserOrGroupId = :dealerGroupId)
				*/
			} else if(this.contextMap.get(this.context)=='account' && this.action=='missing'){ // skip for 'outdated' here
				/* 
					SELECT Id
					FROM Account
					WHERE RecordTypeId = [RECTYPEID]
					AND Source__c IN ('US_CFAS_OU')
					AND Id NOT IN (SELECT AccountId FROM AccountShare WHERE UserOrGroupId = :dealerGroupId)
					

				*/
			}

		}
		Map<Id, Boolean> dealerGroupIdShares = new Map<Id, Boolean>();
		for(SObject record : scope){
			if(this.contextMap.get(this.context)=='account'){
				if(this.action=='missing'){ // only run for 'missing' context on account
					shares.sharesToAdd.add(
						new AccountShare(
							AccountId = record.Id,
							AccountAccessLevel = this.accountShareMetadata.Account_Access_Level__c,
							CaseAccessLevel = this.accountShareMetadata.Case_Access_Level__c,
							OpportunityAccessLevel = this.accountShareMetadata.Opportunity_Access_Level__c,
							UserOrGroupId = dealerGroupId
						)
					);
				}
			} else if(this.shareModel.hasJoinedObjectField){
				List<SObject> junctions = (List<SObject>) record.getSObjects(this.childObjectReference);
				if(junctions!=null){
					for(SObject obj : junctions){
						String dealerCode = (String) GC_CVA_RelatedRecordShareHandler.getFieldValue(obj, this.parentFieldReference + this.shareModel.dealerCodeReference);
						Id groupId = this.getDealerGroupId(dealerCode);
						Boolean isValid = groupId!=null;
						if(isValid){
							Map<String, Object> conditions = GC_CVA_RelatedRecordShareHandler.getConditionals(this.shareModel);
							if(this.shareModel.parentObjectName=='Case'){
								conditions.put('IsClosed', false);
							}
							for(String field : conditions.keySet()){
								Object value = GC_CVA_RelatedRecordShareHandler.getFieldValue(obj, this.parentFieldReference + field);
								if(value!=conditions.get(field)){
									isValid = false;
									break;
								}
							}
						}
						if(isValid){
							dealerGroupIdShares.put(groupId, false);
						}
					}
				}
			} else {
				Id groupId;
				String dealerCode = (String) GC_CVA_RelatedRecordShareHandler.getFieldValue(record, this.parentFieldReference + this.shareModel.dealerCodeReference);
				if(dealerCode!=null){
					for(String gName : this.dealerCodeMap.keySet()){
						Set<String> codes = dealerCodeMap.get(gName);
						if(codes!=null && codes.contains(dealerCode)){
							groupId = this.dealerGroupIdMap.get(gName);
							break;
						}
					}
					if(groupId!=null){
						dealerGroupIdShares.put(groupId, false);
					}
				}
			}
			if(this.action=='outdated'){
				List<SObject> shareRecords = (List<SObject>) record.getSObjects('Shares');
				if(shareRecords!=null && !shareRecords.isEmpty()){
					for(SObject shareRecord : (List<SObject>) record.getSObjects('Shares')){
						Id gId = (Id) shareRecord.get('UserOrGroupId');
						if(gId==null || !dealerGroupIdShares.containsKey(gId)){
							shares.sharesToRemove.add(shareRecord);
						} else {
							dealerGroupIdShares.put(gId, true);
						}
					}
				}
			} else {
				for(Id groupId : dealerGroupIdShares.keySet()){
					Boolean hasRecord = dealerGroupIdShares.get(groupId);
					if(hasRecord!=true){
						shares.sharesToAdd.add(
							GC_CVA_RelatedRecordShareBatch.buildGenericShare(
								record.getSObjectType().getDescribe().getName(), 
								record.Id, 
								groupId, 
								this.shareModel.accessLevel, 
								this.shareModel.rowCause
							)
						);
					}
				}
			}
		}
		return shares;
	}

	public queryClass generateQuery(GC_CVA_DealerCodeGroup__mdt gp){
		String queryObject;
		String shareObjectName;
		String parentIdName;
		String queryString;
		String shareType = this.contextMap.get(this.context);
		Id dealerGroupId = this.dealerGroupIdMap.get(gp.Group_Name__c);
		List<String> joinedFieldsToQuery = new List<String>{'Id'};
		List<String> dealerCodes = new List<String>();
		for(String code : gp.Dealer_Codes__c.split(',')){
			code = code.trim();
			if(String.isNotBlank(code)){
				dealerCodes.add(String.escapeSingleQuotes(code));
			}
		}
		Map<String, Object> mappedValues = new Map<String, Object>();
		if(dealerGroupId!=null){
			List<String> fieldsToQuery = new List<String>{
				'Id'
			};
			List<String> conditions = new List<String>();
			List<String> joinedFieldConditions = new List<String>();
			List<String> shareFieldConditions = new List<String>();
			List<String> sourceDBs = new List<String>();
			String sourceDBField;
			if(shareType=='account'){
				queryObject = 'Account';
				shareObjectName = 'AccountShare';
				parentIdName = 'AccountId';
				if(this.accountShareMetadata!=null && this.accountShareMetadata.Source_Database__c!=null){
					sourceDBField = 'SOURCE__c';
					sourceDBs.add(this.accountShareMetadata.Source_Database__c);
				}
			}
			String rowCause = (this.shareModel!=null) ? this.shareModel.rowCause : 'Manual';
			mappedValues.put('rowCause', String.escapeSingleQuotes(rowCause));
			mappedValues.put('dealerGroupId', String.escapeSingleQuotes(dealerGroupId));
			mappedValues.put('dealerCodes', dealerCodes);
			String inString = ' IN ';
			String shareInString = ' NOT IN ';
			if(this.action=='outdated' && shareType=='related'){
				fieldsToQuery.add('(SELECT Id, UserOrGroupId FROM Shares WHERE RowCause = :rowCause AND UserOrGroupId = :dealerGroupId)');
				inString = ' NOT IN ';
				shareInString = ' IN ';
			}
			if(shareType=='related'){
				if(this.shareModel==null || !this.shareModel.isValid){
					fieldsToQuery.clear();
					mappedValues.clear();
				} else {
					queryObject = (this.shareModel.hasJoinedObjectField) ? this.shareModel.joinedObjectName : this.shareModel.childObjectName;
					
					/* get our share object and field names */
					Schema.SObjectType obj = ((SObject)Type.forName(queryObject).newInstance()).getSObjectType();
					if(obj.getDescribe().isCustom()){
						shareObjectName = queryObject.replace('__c', '__Share');
						parentIdName = 'ParentId';
					} else {
						shareObjectName = queryObject+'Share';
						parentIdName = queryObject+'Id';
					}

					Map<String, Object> modelConditionals = GC_CVA_RelatedRecordShareHandler.getConditionals(this.shareModel);
					if(this.shareModel.parentObjectName=='Case'){
						modelConditionals.put('IsClosed', false);
					}

					/* add fields to query and joined fields to query based on conditionals */

					for(String fieldName : modelConditionals.keySet()){
						if(this.shareModel.hasJoinedObjectField){
							joinedFieldsToQuery.add(this.parentFieldReference + fieldName);
						} else {
							fieldsToQuery.add(this.parentFieldReference + fieldName);
						}
					}
			
					if(this.shareModel.hasJoinedObjectField){
						joinedFieldsToQuery.add(this.shareModel.parentObjectField);
						joinedFieldsToQuery.add(this.shareModel.joinedObjectField);
						joinedFieldsToQuery.add(this.parentFieldReference + this.shareModel.dealerCodeReference);
						if(!sourceDBs.isEmpty() && sourceDBField!=null){
							joinedFieldsToQuery.add(this.parentFieldReference + sourceDBField);
						}
						// add a subquery for our junction object
						fieldsToQuery.add('(SELECT ' + String.join(joinedFieldsToQuery, ',') + ' FROM ' + this.childObjectReference + ')');
					} else {
						fieldsToQuery.add(this.parentFieldReference + this.shareModel.dealerCodeReference);
						if(!sourceDBs.isEmpty() && sourceDBField!=null){
							fieldsToQuery.add(this.parentFieldReference + sourceDBField);
						}
					}

					/* add conditions and joined field conditions based on conditionals */

					for(String fieldName : modelConditionals.keySet()){
						Object fieldValue = modelConditionals.get(fieldName);
						if(fieldValue instanceof String){
							fieldValue = String.escapeSingleQuotes((String) fieldValue);
						}
						String mappedFieldName = (this.parentFieldReference + fieldName).replace('.', '_');
						mappedValues.put(mappedFieldName, fieldValue);
						if(this.shareModel.hasJoinedObjectField){
							joinedFieldConditions.add(this.parentFieldReference + fieldName + ' = :' + mappedFieldName);
						} else {
							conditions.add(this.parentFieldReference + fieldName + ' = :' + mappedFieldName);
						}
					}

					if(this.shareModel.hasJoinedObjectField){
						joinedFieldConditions.add(this.parentFieldReference + this.shareModel.dealerCodeReference + ' IN :dealerCodes');
						// add a subquery for our junction object
						String conditionalPhrase = 'Id ' + inString + ' (SELECT ' + this.shareModel.joinedObjectField  + ' FROM ' + 
										this.shareModel.childObjectName + ' WHERE ' + String.join(joinedFieldConditions, ' AND ') + ')';
						conditions.add(conditionalPhrase);
					} else {
						conditions.add(this.parentFieldReference + this.shareModel.dealerCodeReference + inString + ' :dealerCodes');
						if(this.action=='outdated'){
							String newCondition = '( ' + this.shareModel.parentObjectField + ' = NULL OR ( ' + String.join(conditions, ' AND ') + '))';
							conditions.clear();
							conditions.add(newCondition);
						}
					}

					// add source db values from metadata
					String devName = this.relatedShareMetadata.ShareType__r.RecordTypeDeveloperName__c;
					if(devName!=null){
						String sField = 'SourceDB - ' + this.shareModel.parentObjectName;
						List<String> subTypes = new List<String>{
							devName, sField
						};
						for(GC_CVA_Setting__mdt setting : [
							SELECT Id, Type2__c, SubType__c, Value__c
							FROM GC_CVA_Setting__mdt
							WHERE Type2__c IN ('Source Database', 'Field')
							AND SubType__c IN :subTypes
							AND Value__c!=null
						]){
							if(String.isNotBlank(setting.Value__c)){
								if(setting.Type2__c=='Source Database' && setting.SubType__c==devName){
									sourceDBs.add(String.escapeSingleQuotes(setting.Value__c));
								} else if(setting.Type2__c=='Field' && setting.SubType__c==sField){
									sourceDBField = setting.Value__c;
								}
							}
						}
					}
				}
			} else if(shareType=='account'&& this.action=='missing'){// skip for outdated
				mappedValues.remove('rowCause');
				if(this.accountShareMetadata!=null && this.accountShareMetadata.Record_Type_DeveloperName__c!=null){
					mappedValues.put('recordTypeDevName', String.escapeSingleQuotes(this.accountShareMetadata.Record_Type_DeveloperName__c));
					conditions.add('RecordType.DeveloperName = :recordTypeDevName');
				}
				if(!sourceDBs.isEmpty()){
					mappedValues.put('sourceDBs', sourceDBs);
					conditions.add(sourceDBField + ' IN :sourceDBs');
				}
			} else {
				fieldsToQuery.clear();
				mappedValues.clear();
			}
			if(!fieldsToQuery.isEmpty()){
				if(this.lastModified!=null){
					String lastModifiedCondition;
					if(shareType=='related'){
						lastModifiedCondition = '(' + this.parentFieldReference + 'LastModifiedDate >= :lastModified';
						if(this.shareModel!=null && this.shareModel.hasJoinedObjectField){
							lastModifiedCondition += ' OR ' + this.joinedObjectReference + '.LastModifiedDate >= :lastModified )';
							joinedFieldConditions.add(lastModifiedCondition);
						} else {
							lastModifiedCondition += ' OR LastModifiedDate >= :lastModified )';
							conditions.add(lastModifiedCondition);
						}
					} else if(shareType=='account'&& this.action=='missing'){
						lastModifiedCondition = 'LastModifiedDate >= :lastModified';
						conditions.add(lastModifiedCondition);
					}
					mappedValues.put('lastModified', this.lastModified);
				}
				String shareSubConditional = 'SELECT ' + parentIdName + ' FROM ' + shareObjectName + ' WHERE UserOrGroupId = :dealerGroupId ';
				if(shareType=='related'){
					shareSubConditional += ' AND RowCause = :rowCause';
				}
				conditions.add('Id ' + shareInString + '(' + shareSubConditional + ')');
				queryString = 'SELECT ' + String.join(fieldsToQuery, ',') + ' FROM ' + queryObject + ' WHERE ' + String.join(conditions, ' AND ');
			}
		}
		queryClass returnObj = new queryClass();
		returnObj.queryString = queryString;
		returnObj.mappedValues = mappedValues;
		return returnObj;
	}

	private Id getDealerGroupId(String dealerCode){
		Id groupId;
		if(dealerCode!=null){
			for(String gName : this.dealerCodeMap.keySet()){
				Set<String> codes = dealerCodeMap.get(gName);
				if(codes!=null && codes.contains(dealerCode)){
					groupId = this.dealerGroupIdMap.get(gName);
					break;
				}
			}
		}
		return groupId;
	}
	
	private static Integer maxRecordsPerTxn(){
		Integer maxRecords = 9000;
		Integer maxRecordCount;
		String maxRecordString = GC_CVA_Utilities.getSetting('Setting', 'MaxRecordsPerTxn', 'GC_CVA_RecordSharingNightlyBatch');
		if(maxRecordString!=null){
			maxRecordCount = Integer.valueOf(maxRecordString);
		}
		if(maxRecordCount==null){
			maxRecordCount = maxRecords;
		}

		return maxRecordCount;
	}

	private inherited sharing class queryClass{
		public String queryString {get;set;}
		public Map<String, Object> mappedValues {get;set;}
	}

	private inherited sharing class shareClass{
		public List<SObject> sharesToAdd {get;set;}
		public List<SObject> sharesToRemove {get;set;}

		public shareClass(){
			this.sharesToAdd = new List<SObject>();
			this.sharesToRemove = new List<SObject>();
		}
	}

	private inherited sharing class shareQueue implements Queueable {
		private String operation;
		private List<SObject> records;
		private GC_CVA_Utilities.SecureSave ssv = new GC_CVA_Utilities.SecureSave(System.AccessLevel.SYSTEM_MODE);

		public shareQueue(String operationToExecute, List<SObject> recordsToProcess){
			this.operation = operationToExecute;
			this.records = recordsToProcess;
		}
		public void execute(QueueableContext context){
			if(records!=null && !records.isEmpty()){
				shareChunk chunk = new shareChunk(this.records);
				if(operation=='insert'){
					this.ssv.doInsert(chunk.records);
				} else if(operation=='delete'){
					Database.delete(chunk.records, false, System.AccessLevel.SYSTEM_MODE);
				}
				if(!chunk.remainder.isEmpty()){
					System.enqueueJob(new shareQueue(this.operation, chunk.remainder));
				}
			}
		}
	}

	private inherited sharing class shareChunk{
		public List<SObject> records {get;set;}
		public List<SObject> remainder {get;set;}

		public shareChunk(List<SObject> shares){
			this.records = new List<SObject>();
			this.remainder = new List<SObject>();
			Integer maxSize = maxRecordsPerTxn();
			if(shares.size()<= maxSize){
				maxSize = shares.size();
			}
			for(Integer i=0; i<maxSize; i++){
				this.records.add(shares.remove(0));
			}
			this.remainder = shares;
		}
	}
}