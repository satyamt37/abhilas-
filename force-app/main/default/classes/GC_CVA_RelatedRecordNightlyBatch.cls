global with sharing class GC_CVA_RelatedRecordNightlyBatch implements Database.Batchable<SObject>, Database.Stateful {
	public String context;
	public String action;
	public GC_CVA_RelatedRecordShare__mdt relatedShareMetadata;
	public GC_CVA_RelatedRecordShareHandler.RelatedRecordModel shareModel;
	public List<String> contextOrderOfOperations;
	public List<String> actionOrderOfOperations = new List<String>{
		'missing', // add shares that were missed by automated processes
		'outdated' // remove outdated shares that are no longer needed
	};
	public Map<String, Set<String>> dealerCodeMap;
	public Map<String, Id> dealerGroupIdMap;
	private GC_CVA_Utilities.SecureSave ssv = new GC_CVA_Utilities.SecureSave(System.AccessLevel.SYSTEM_MODE);
	public String parentFieldReference;
	public String childObjectReference;
	public String joinedObjectReference;
	public GC_CVA_Feature_Active__c lastRun;
	public Date lastModified;

	global GC_CVA_RelatedRecordNightlyBatch(){
		this.init();
		this.getMetadataAndShareModel();
	}

    global GC_CVA_RelatedRecordNightlyBatch(String cntxt, String actn) {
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
		Set<String> dealerCodes = new Set<String>();
		for(Set<String> codes : GC_CVA_DealerCodeGroupController.getDealerCodeMap().values()){
			dealerCodes.addAll(codes);
		}
		return Database.getQueryLocator(this.generateQuery());
	}

	global void execute(Database.BatchableContext BC, List<SObject> scope) {
        if(this.action=='missing'){
			this.handleMissingShares(scope);
		} else if(this.action=='outdated'){
			this.handleOutdatedShares(scope);
		}
	}

	global void finish(Database.BatchableContext BC){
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
			GC_CVA_RelatedRecordNightlyBatch batch = new GC_CVA_RelatedRecordNightlyBatch(nextContext, nextAction);
			if(Test.isRunningTest()){
				GC_CVA_RelatedRecordNightlyBatchTest.nextBatch = batch;
			} else {
				Database.executeBatch(batch);
			}
		} else {
			this.lastRun.LastRun__c = Date.today();
			update this.lastRun;
		}
	}
	
	private void init(){
		this.contextOrderOfOperations = new List<String>();

		for(GC_CVA_RelatedRecordShare__mdt record : [
			SELECT Id, DeveloperName, Object_Name__c, Joined_Object__c
			FROM GC_CVA_RelatedRecordShare__mdt
			ORDER BY Id
		]) {
			this.contextOrderOfOperations.add(record.Object_Name__c);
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
				WHERE Name = 'GC_CVA_RelatedRecordNightlyBatch'
			];
			if(this.lastRun!=null && this.lastRun.LastRun__c!=null){
				this.lastModified = this.lastRun.LastRun__c.addDays(-2); // catch any items that might have been missed by the last run
			}
		} catch(Exception e){
			GC_CVA_Feature_Active__c lastRun = new GC_CVA_Feature_Active__c(
				Name = 'GC_CVA_RelatedRecordNightlyBatch',
				Active__c = true,
				Batch_Run__c = true
			);
			insert lastRun;
			this.lastRun = lastRun;			
		}
	}
	
	private void getMetadataAndShareModel(){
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
	}

	public void handleMissingShares(List<SObject> scope){
		List<SObject> sharesToAdd = new List<SObject>();
		List<SObject> sharesToRemove = new List<SObject>();
		Map<Id, Boolean> dealerGroupIdShares = new Map<Id, Boolean>();
		for(SObject record : scope){
			if(this.shareModel.hasJoinedObjectField){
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
			List<SObject> shareRecords = (List<SObject>) record.getSObjects('Shares');
			if(shareRecords!=null && !shareRecords.isEmpty()){
				for(SObject shareRecord : (List<SObject>) record.getSObjects('Shares')){
					Id gId = (Id) shareRecord.get('UserOrGroupId');
					if(gId==null || !dealerGroupIdShares.containsKey(gId)){
						sharesToRemove.add(shareRecord);
					} else {
						dealerGroupIdShares.put(gId, true);
					}
				}
			}
			for(Id groupId : dealerGroupIdShares.keySet()){
				Boolean hasRecord = dealerGroupIdShares.get(groupId);
				if(hasRecord!=true){
					sharesToAdd.add(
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
		if(sharesToAdd.size()>0){
			this.ssv.doInsert(sharesToAdd);
		}
		if(sharesToRemove.size()>0){
			Database.delete(sharesToRemove, false, System.AccessLevel.SYSTEM_MODE);
		}
	}

	public void handleOutdatedShares(List<SObject> scope){
		List<SObject> shares = new List<SObject>();
		for(SObject record : scope){
			Set<Id> dealerGroups = new Set<Id>();
			Boolean canShare = false;
			if(this.shareModel.hasJoinedObjectField){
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
							dealerGroups.add(groupId);
						}
					}
				}
			} else {
				String dealerCode =(String) GC_CVA_RelatedRecordShareHandler.getFieldValue(record, this.parentFieldReference + this.shareModel.dealerCodeReference);
				Id groupId = this.getDealerGroupId(dealerCode);
				if(groupId!=null){
					dealerGroups.add(groupId);
				}
			}
			for(SObject shareRecord : (List<SObject>) record.getSObjects('Shares')){
				Id gId = (Id) shareRecord.get('UserOrGroupId');
				if(gId==null || !dealerGroups.contains(gId)){
					shares.add(shareRecord);
				}
			}
		}
		if(shares.size()>0){
			Database.delete(shares, false, System.AccessLevel.SYSTEM_MODE);
		}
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

	public String generateQuery(){
		String queryString = 'SELECT Id FROM Contact WHERE Id=null '; // query will return no results
		if(this.shareModel==null || !this.shareModel.isValid){
			return queryString;
		}
		String queryObject = (this.shareModel.hasJoinedObjectField) ? this.shareModel.joinedObjectName : this.shareModel.childObjectName;
		List<String> fieldsToQuery = new List<String>{
			'Id'
		};
		List<String> joinedFieldsToQuery = new List<String>{'Id'};
		List<String> shareFieldsToQuery = new List<String>();
		List<String> conditions = new List<String>();
		List<String> joinedFieldConditions = new List<String>();
		List<String> shareFieldConditions = new List<String>();
		List<String> sourceDBs = new List<String>();
		String sourceDBField;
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
			]){
				if(String.isNotBlank(setting.Value__c)){
					if(setting.Type2__c=='Source Database' && setting.SubType__c==devName){
						sourceDBs.add(setting.Value__c);
					} else if(setting.Type2__c=='Field' && setting.SubType__c==sField){
						sourceDBField = setting.Value__c;
					}
				}
			}
		}

		/* get our share object and field names */
		Schema.SObjectType obj = ((SObject)Type.forName(queryObject).newInstance()).getSObjectType();
		String shareObjectName;
		String parentIdName;
		if(obj.getDescribe().isCustom()){
			shareObjectName = queryObject.replace('__c', '__Share');
			parentIdName = 'ParentId';
		} else {
			shareObjectName = queryObject+'Share';
			parentIdName = queryObject+'Id';
		}
		String shareSubQuery = 'SELECT Id, ParentId, UserOrGroupId, RowCause FROM Shares WHERE RowCause = \'' + this.shareModel.rowCause + '\'';
		String shareSubConditional = 'SELECT ' + parentIdName + ' FROM ' + shareObjectName + ' WHERE RowCause = \'' + this.shareModel.rowCause + '\'';

		Map<String, Object> modelConditionals = GC_CVA_RelatedRecordShareHandler.getConditionals(this.shareModel);
		if(this.shareModel.parentObjectName=='Case'){
			modelConditionals.put('IsClosed', false);
		}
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
		if(this.lastModified!=null){
			String lastModifiedCondition = '(' + this.parentFieldReference + 'LastModifiedDate >= :lastModified';
			if(this.shareModel.hasJoinedObjectField){
				lastModifiedCondition += ' OR ' + this.joinedObjectReference + '.LastModifiedDate >= :lastModified )';
				joinedFieldConditions.add(lastModifiedCondition);
			} else {
				lastModifiedCondition += ' OR LastModifiedDate >= :lastModified )';
				conditions.add(lastModifiedCondition);
			}
		}

		switch on this.action {
			when 'missing' {
				for(String fieldName : modelConditionals.keySet()){
					Object fieldValue = modelConditionals.get(fieldName);
					String conditional;
					if(fieldValue instanceOf String){
						conditional = this.parentFieldReference + fieldName + '= \'' + String.escapeSingleQuotes((String) fieldValue) + '\'';
					}
					else {
						conditional = this.parentFieldReference + fieldName + ' = ' + JSON.serialize(fieldValue).replace('"', '');
					}
					if(this.shareModel.hasJoinedObjectField){
						joinedFieldConditions.add(conditional);
					} else {
						conditions.add(conditional);
					}
				}
				if(this.shareModel.hasJoinedObjectField){
					/**
					 * SELECT Id, (SELECT Id, Asset__c, Case__c, Case__r.Dealer_Name__r.Dealer_Code_del__c, Case__r.RecordTypeId,
					 * Case__r.Type FROM CaseAssets__r), 
					 * (SELECT Id, ParentId, UserOrGroupId, RowCause FROM Shares WHERE RowCause = 'CVA_Case__c')
					 * FROM Asset__c
					 * WHERE Id IN (SELECT Asset__c FROM CaseAssets__c WHERE Case__r.RecordTypeId = [RECTYPEID]
    				 * AND Case__r.Type = 'Service Interval' AND Case__r.Dealer_Name__r.Dealer_Code_del__c IN :dealerCodes)
					*/
					joinedFieldConditions.add(this.parentFieldReference + this.shareModel.dealerCodeReference + ' IN :dealerCodes');
					if(!sourceDBs.isEmpty() && sourceDBField!=null){
						joinedFieldConditions.add(this.parentFieldReference + sourceDBField + ' IN (\'' + String.join(sourceDBs, '\',\'') + '\')');
					}
					conditions.add('Id IN (SELECT ' + this.shareModel.joinedObjectField + ' FROM ' + 
						this.shareModel.childObjectName + ' WHERE ' + String.join(joinedFieldConditions, ' AND ') + ')');
				} else {
					/**
					 * SELECT Id, Contract_Number__r.Dealer_Name__r.Dealer_Code_del__c, 
					 * (SELECT Id, ParentId, UserOrGroupId, RowCause FROM Shares WHERE RowCause = 'CVA_Case__c')
					 * FROM Asset__c
					 * WHERE Contract_Number__r.SOURCE__c IN ('US_CFAS_OU')
					 * AND Contract_Number__r.RecordTypeId = [RECTYPEID]
					 * AND Contract_Number__r.Dealer_Name__r.Dealer_Code_del__c IN :dealerCodes
					*/
					conditions.add(this.parentFieldReference + this.shareModel.dealerCodeReference + ' IN :dealerCodes');
					if(!sourceDBs.isEmpty() && sourceDBField!=null){
						conditions.add(this.parentFieldReference + sourceDBField + ' IN (\'' + String.join(sourceDBs, '\',\'') + '\')');
					}
				}
				fieldsToQuery.add('(' + shareSubQuery + ')');
				// conditions.add('Id NOT IN (' + shareSubConditional + ')'); - removed this to account for mis-shared records
				queryString = 'SELECT ' + String.join(fieldsToQuery, ',') + ' FROM ' + queryObject + ' WHERE ' + String.join(conditions, ' AND ');
			}
			when 'outdated' {
				if(this.shareModel.hasJoinedObjectField){
					/**
					 * SELECT Id, (SELECT Id, Asset__c, Case__c, Case__r.Dealer_Name__r.Dealer_Code_del__c, Case__r.RecordTypeId,
					 * Case__r.Type FROM CaseAssets__r), 
					 * (SELECT Id, ParentId, UserOrGroupId, RowCause FROM Shares WHERE RowCause = 'CVA_Case__c')
					 * FROM Asset__c
					 * WHERE Id IN (SELECT ParentId FROM Asset__Share WHERE RowCause = 'CVA_Case__c')
					 */
				} else {
					/**
					 * SELECT Id, Contract_Number__r.Dealer_Name__r.Dealer_Code_del__c, Contract_Number__r.SOURCE__c, 
					 * Contract_Number__r.RecordTypeId, 
					 * (SELECT Id, ParentId, UserOrGroupId, RowCause FROM Shares WHERE RowCause = 'CVA_Contract__c')
					 * FROM Asset__c WHERE Id IN (SELECT ParentId FROM Asset__Share WHERE RowCause = 'CVA_Contract__c') 
					*/
				}
				fieldsToQuery.add('(' + shareSubQuery + ')');
				conditions.add('Id IN (' + shareSubConditional + ')');
				queryString = 'SELECT ' + String.join(fieldsToQuery, ',') + ' FROM ' + queryObject + ' WHERE ' + String.join(conditions, ' AND ');
			}
		}
		System.debug('queryString=' + queryString);
		return queryString;
	}
}