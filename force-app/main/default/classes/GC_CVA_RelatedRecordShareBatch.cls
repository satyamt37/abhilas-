global with sharing class GC_CVA_RelatedRecordShareBatch implements Database.Batchable<sObject>, Database.Stateful{
	public List<GC_CVA_Record_Share__e> recordShares;
	public Map<String, Set<String>> dealerGroupNameToDealerCodeMap;
	public Map<String, Set<String>> dealerCodeToGroupNameMap;
	Map<String, IdMap> deletionMap;
	Map<String, String> rowCauseMap;

    global GC_CVA_RelatedRecordShareBatch(List<GC_CVA_Record_Share__e> recordShares) {
		this.rowCauseMap = new Map<String, String>();
		for(GC_CVA_RelatedRecordShare__mdt relatedShareRecord : GC_CVA_RelatedRecordShare__mdt.getAll().values()){
			String rowCause = relatedShareRecord.RowCause__c;
			if(String.isBlank(rowCause)){
				rowCause = 'Manual';
			}
			this.rowCauseMap.put(relatedShareRecord.Object_Name__c, rowCause);
		}
		this.recordShares = recordShares;
		this.deletionMap = new Map<String, IdMap>();
	}
	global Iterable<SObject> start(Database.BatchableContext bc){
		this.dealerGroupNameToDealerCodeMap = GC_CVA_DealerCodeGroupController.getDealerGroupNameToDealerCodeMap();
		this.dealerCodeToGroupNameMap = GC_CVA_DealerCodeGroupController.getDealerCodeToGroupNameMap();
		return this.recordShares;
	}
	global void execute(Database.BatchableContext BC, List<SObject> recordShares) {
		if(recordShares.size() <= this.getMaxBatchIterationSize()){
			for(GC_CVA_Record_Share__e recordShare : (List<GC_CVA_Record_Share__e>) recordShares){
				IdMap shareDeletionMap = processShareRecord(recordShare, this.dealerCodeToGroupNameMap, this.dealerGroupNameToDealerCodeMap);
				if(shareDeletionMap!=null && (!shareDeletionMap.joinIds.isEmpty() || !shareDeletionMap.recordIds.isEmpty())){
					GC_CVA_RelatedRecordShareHandler.RelatedRecordShare share = (GC_CVA_RelatedRecordShareHandler.RelatedRecordShare) JSON.deserialize(recordShare.Parameters__c, GC_CVA_RelatedRecordShareHandler.RelatedRecordShare.class);
					IdMap shareTypeDeletionMap = this.deletionMap.get(share.model.childObjectName);
					if(shareTypeDeletionMap==null){
						shareTypeDeletionMap = new IdMap();
					}
					shareTypeDeletionMap.joinIds.addAll(shareDeletionMap.joinIds);
					shareTypeDeletionMap.recordIds.addAll(shareDeletionMap.recordIds);
					this.deletionMap.put(share.model.childObjectName, shareTypeDeletionMap);
				}
			}
		}
	}
	global void finish(Database.BatchableContext BC){
		List<GC_CVA_RelatedRecordShare__mdt> relatedShareRecords = GC_CVA_RelatedRecordShare__mdt.getAll().values();
		Map<String, GC_CVA_RelatedRecordShare__mdt> recordShareMap = new Map<String, GC_CVA_RelatedRecordShare__mdt>();
		for(GC_CVA_RelatedRecordShare__mdt rec : relatedShareRecords){
			recordShareMap.put(rec.Object_Name__c, rec);
		}
		for(String objName : this.deletionMap.keySet()){
			GC_CVA_RelatedRecordShare__mdt relatedShareRecord = recordShareMap.get(objName);
			IdMap ObjDeletionMap = this.deletionMap.get(objName);
			if(ObjDeletionMap!=null && (!ObjDeletionMap.joinIds.isEmpty() || !ObjDeletionMap.recordIds.isEmpty())){
				// run cleanup batch to re-generate any shares that should still exist
				 GC_CVA_RelatedRecordCleanupBatch cleanupBatch = new GC_CVA_RelatedRecordCleanupBatch(objName, ObjDeletionMap.recordIds, ObjDeletionMap.joinIds);
				if(Test.isRunningTest()){
					Database.executeBatch(cleanupBatch);
				}
				for(GC_CVA_RelatedRecordShare__mdt rec : relatedShareRecords){
                    
					if(relatedShareRecord != null && rec.Id != relatedShareRecord.Id && rec.RowCause__c==ObjDeletionMap.rowCause){
						GC_CVA_RelatedRecordCleanupBatch joinedObjCleanupBatch;
						if(rec.Joined_Object__c==objName){
							joinedObjCleanupBatch = new GC_CVA_RelatedRecordCleanupBatch(rec.Object_Name__c, null, ObjDeletionMap.recordIds);
						} else if(rec.Object_Name__c==relatedShareRecord.Joined_Object__c){
							joinedObjCleanupBatch = new GC_CVA_RelatedRecordCleanupBatch(rec.Object_Name__c, ObjDeletionMap.joinIds, null);
						} else if(rec.Joined_Object__c!=null && rec.Joined_Object__c==relatedShareRecord.Joined_Object__c){
							joinedObjCleanupBatch = new GC_CVA_RelatedRecordCleanupBatch(rec.Object_Name__c, null, ObjDeletionMap.joinIds);
						}
						if(joinedObjCleanupBatch!=null && !Test.isRunningTest()){
							Database.executeBatch(joinedObjCleanupBatch);
						}
					}
				}
			}
		}
	}

	public Integer getMaxBatchIterationSize(){
		Integer maxBatchSize = 1;
		String maxBatchSizeString = GC_CVA_Utilities.getSetting('MaxBatchSize', null, 'GC_CVA_RelatedRecordShareBatch');
		if(String.isNotBlank(maxBatchSizeString)){
			try{
				maxBatchSize = Integer.valueOf(maxBatchSizeString);
			} catch(Exception e){
				maxBatchSize = maxBatchSize;
			}
		}
		if(Test.isRunningTest() && GC_CVA_RelatedRecordShareHandlerTest.testBatchSize!=null){
			maxBatchSize = GC_CVA_RelatedRecordShareHandlerTest.testBatchSize;
		}
		return maxBatchSize;
	}

	public static IdMap processShareRecord(GC_CVA_Record_Share__e shareRecord, Map<String, Set<String>> dealerCodeToGroupNameMap, Map<String, Set<String>> dealerGroupNameToDealerCodeMap){
		IdMap deletionMap = new IdMap();
		GC_CVA_RelatedRecordShareHandler.RelatedRecordShare recordShare = (GC_CVA_RelatedRecordShareHandler.RelatedRecordShare) JSON.deserialize(shareRecord.Parameters__c, GC_CVA_RelatedRecordShareHandler.RelatedRecordShare.class);
		
		// variables to store old and new child ids
		Id oldChildId;
		Id newChildId;

		// variables used during setup
		Boolean hasOldGroups;
		Boolean hasNewGroups;
		Map<String, Id> groupMap = new Map<String, Id>();
		
		// variables used during record processing
		List<GC_CVA_RelatedRecordShareHandler.RelatedRecordShare> recordSharesToProcess = new List<GC_CVA_RelatedRecordShareHandler.RelatedRecordShare>();
		GC_CVA_RelatedRecordShareHandler.RelatedRecordShare iteration;
		
		String queryString = 'SELECT Id FROM Contact WHERE Id=null '; // query will return no results
        
        //System.debug('LOG::' + dealerGroupNameToDealerCodeMap);

		if(recordShare!=null && recordShare.model!=null && recordShare.model.isValid==true && recordShare.ParentId!=null){
			Id parentId = recordShare.ParentId;
			String typeField = recordShare.model.typeField;
			String typeValue = recordShare.model.typeValue;
			List<String> conditionals = new List<String>();
			/* build conditions to pass into our query */
			Map<String, Object> modelConditionals = GC_CVA_RelatedRecordShareHandler.getConditionals(recordShare.model);
			if(String.isNotBlank(typeField) && String.isNotBlank(typeValue)&& modelConditionals.containsKey(typeField)){
				conditionals.add(typeField + ' = :typeValue');
			}
			if(recordShare.context=='UpdateDealerGroups'){
				hasOldGroups = recordShare.oldGroups!=null && !recordShare.oldGroups.isEmpty();
				hasNewGroups = recordShare.newGroups!=null && !recordShare.newGroups.isEmpty();
				if(hasOldGroups){
					for(String groupName : recordShare.oldGroups){
						Set<String> dealerCodes = dealerGroupNameToDealerCodeMap.get(groupName);
						if(dealerCodes!=null && !dealerCodes.isEmpty()){
							groupMap.put(groupName, null);
						} else {
							recordShare.oldGroups.remove(groupName);
							hasOldGroups = !recordShare.oldGroups.isEmpty();
						}
					}
				}
				if(hasNewGroups){
					for(String groupName : recordShare.newGroups){
						Set<String> dealerCodes = dealerGroupNameToDealerCodeMap.get(groupName);
						if(dealerCodes!=null && !dealerCodes.isEmpty()){
							groupMap.put(groupName, null);
						} else {
							recordShare.newGroups.remove(groupName);
							hasNewGroups = !recordShare.newGroups.isEmpty();
						}
					}
				}
				if(!groupMap.isEmpty()){
					for(Group g : [
						SELECT Id, DeveloperName
						FROM Group
						WHERE DeveloperName IN :groupMap.keySet() 
					]){
						groupMap.put(g.DeveloperName, g.Id);
					}
				}
				if(hasOldGroups){
					for(String groupName : recordShare.oldGroups){
						Id groupId = groupMap.get(groupName);
						if(groupId==null){
							recordShare.oldGroups.remove(groupName);
							hasOldGroups = ! recordShare.oldGroups.isEmpty();
						}
					}
				}
				if(hasNewGroups){
					for(String groupName : recordShare.newGroups){
						Id groupId = groupMap.get(groupName);
						if(groupId==null){
							recordShare.newGroups.remove(groupName);
							hasNewGroups = ! recordShare.newGroups.isEmpty();
						}
					}
				}
				if(hasOldGroups || hasNewGroups){
					List<String> queryFields = new List<String>{
						'Id'
					};
					if(recordShare.model.hasJoinedObjectField){
						queryFields.add(recordShare.model.joinedObjectField);
					}
					queryString = 'SELECT ' + String.join(queryFields, ', ') + ' FROM ' + recordShare.model.childObjectName;
					queryString += ' WHERE ' + recordShare.model.parentObjectField + ' = :parentId ';
				}
			} else {
				conditionals.add(' Id = :parentId');
				List<String> queryFields = new List<String>{
					'Id', 
					recordShare.model.dealerCodeField
				};
				queryString = 'SELECT ' + String.join(queryFields, ',') + ' FROM ' + recordShare.model.parentObjectName;
				queryString += ' WHERE ' + String.join(conditionals, ' AND ');
			}
            //System.debug('LOG::' + queryString);
			List<SObject> scope = Database.query(String.escapeSingleQuotes(queryString));
			if(!scope.isEmpty()){
				if(recordShare.context=='UpdateDealerGroups'){
					if(hasOldGroups){
						for(SObject obj : scope){
							iteration = new GC_CVA_RelatedRecordShareHandler.RelatedRecordShare();
							iteration.context = 'RemoveRecordShares';
							iteration.ParentId = recordShare.ParentId;
							iteration.model = recordShare.model;
							iteration.RecordId = obj.Id;
							if(iteration.model.hasJoinedObjectField){
								iteration.JoinedId = (Id) obj.get(iteration.model.joinedObjectField);
							}
							iteration.oldGroups = recordShare.oldGroups;
							recordSharesToProcess.add(iteration);
							if(iteration.JoinedId!=null){
								iteration = new GC_CVA_RelatedRecordShareHandler.RelatedRecordShare();
								iteration.context = 'RemoveJoinedRecordShares';
								iteration.ParentId = recordShare.ParentId;
								iteration.model = recordShare.model;
								iteration.RecordId = obj.Id;
								iteration.JoinedId = (Id) obj.get(iteration.model.joinedObjectField);
								iteration.oldGroups = recordShare.oldGroups;
								recordSharesToProcess.add(iteration);
							}
						}
					}
					if(hasNewGroups){
						for(SObject obj : scope){
							iteration = new GC_CVA_RelatedRecordShareHandler.RelatedRecordShare();
							iteration.context = 'AddRecordShares';
							iteration.ParentId = recordShare.ParentId;
							iteration.model = recordShare.model;
							iteration.RecordId = obj.Id;
							iteration.newGroups = recordShare.newGroups;
							if(iteration.model.hasJoinedObjectField){
								iteration.JoinedId = (Id) obj.get(iteration.model.joinedObjectField);
							}
							recordSharesToProcess.add(iteration);
							if(iteration.JoinedId!=null){
								iteration = new GC_CVA_RelatedRecordShareHandler.RelatedRecordShare();
								iteration.context = 'AddJoinedRecordShares';
								iteration.ParentId = recordShare.ParentId;
								iteration.model = recordShare.model;
								iteration.RecordId = obj.Id;
								iteration.newGroups = recordShare.newGroups;
								iteration.JoinedId = (Id) obj.get(iteration.model.joinedObjectField);
								recordSharesToProcess.add(iteration);
							}
						}
					}
				} else {
					Map<Id, SObject> validRecords = new Map<Id, SObject>();
					Set<String> groupNames = new Set<String>();
					for(SObject obj : scope){
						String dealerCode = (String) GC_CVA_RelatedRecordShareHandler.getFieldValue(obj, recordShare.model.dealerCodeField);
						if(String.isNotBlank(dealerCode) && dealerCodeToGroupNameMap.containsKey(dealerCode)){
							Set<String> groups = dealerCodeToGroupNameMap.get(dealerCode);
							if(groups!=null && !groups.isEmpty()){
								groupNames.addAll(groups);
								validRecords.put(obj.Id, obj);
							}
						}
					}
					if(!groupNames.isEmpty()){
						Set<String> newGroups = new Set<String>();
						for(String groupName : groupNames){
							if(!groupMap.containsKey(groupName) || groupMap.get(groupName)==null){
								newGroups.add(groupName);
							}
						}
						if(!newGroups.isEmpty()){
							for(Group g : [
								SELECT Id, DeveloperName
								FROM Group
								WHERE DeveloperName IN :newGroups 
							]){
								groupMap.put(g.DeveloperName, g.Id);
							}
						}
						if(validRecords.containsKey(recordShare.ParentId)){
							SObject parentRecord = validRecords.get(recordShare.ParentId);
							if(parentRecord!=null){
								String dealerCode = (String) GC_CVA_RelatedRecordShareHandler.getFieldValue(parentRecord, recordShare.model.dealerCodeField);
								Set<String> groups = dealerCodeToGroupNameMap.get(dealerCode);
								if(groups!=null && !groups.isEmpty()){
									for(String groupName : groups){
										Id groupId = groupMap.get(groupName);
										if(groupId!=null){
											if(recordShare.context=='RemoveJoinedRecordShares'){
												recordShare.oldGroups = new Set<String>();
												recordShare.oldGroups.add(groupName);
												recordSharesToProcess.add(recordShare);
											} else {
												recordShare.newGroups = new Set<String>();
												recordShare.newGroups.add(groupName);
												recordSharesToProcess.add(recordShare);
											}
										}
									}
								}
							}
						}
					}
				}
			}
		}
		if(!recordSharesToProcess.isEmpty()){
			deletionMap = processValidatedShares(recordSharesToProcess, recordShare.model, groupMap);
		}
		return deletionMap;
	}
	

	/**
	 * private method for processing recordShares that have been validated through the batch
	 * private to ensure that all passed in recordShares have been properly validated and have a common model
	 * recordShares are created or removed based on the context of the records passed in
	 * 
	 * @param recordShares - list of validated GC_CVA_RelatedRecordShareHandler.RelatedRecordShare objects
	 * @param model - the GC_CVA_RelatedRecordShareHandler.RelatedRecordModel associated with the recordShares
	 * @param groupMap - a map of Group.DeveloperName => Group.Id pairs
	 * 
	 */
	private static IdMap processValidatedShares(List<GC_CVA_RelatedRecordShareHandler.RelatedRecordShare> recordShares, 
							GC_CVA_RelatedRecordShareHandler.RelatedRecordModel model, Map<String, Id> groupMap){
		IdMap deletionMap = new IdMap();
		String queryString;
		List<String> fieldsToQuery;
		if(model.isValid && !recordShares.isEmpty()){
			deletionMap.rowCause = model.rowCause;
			List<SObject> sharesToAdd = new List<SObject>();
			List<SObject> sharesToRemove = new List<SObject>();
			Map<Id, GC_CVA_RelatedRecordShareHandler.RelatedRecordShare> recordShareMap = new Map<Id, GC_CVA_RelatedRecordShareHandler.RelatedRecordShare>();

			Map<String, Set<String>> dealerCodeToDealerGroupsMap = GC_CVA_DealerCodeGroupController.getDealerCodeToGroupNameMap();

			// maps and lists related to 'RemoveJoinedRecordShares' context
			Map<Id, Set<Id>> joinedIdToParentIdMap = new Map<Id, Set<Id>>();
			Map<Id, Set<String>> joinedIdToDealerGroupMap = new Map<Id, Set<String>>();
			List<GC_CVA_RelatedRecordShareHandler.RelatedRecordShare> joinedRecordSharesToRemove;
			joinedRecordSharesToRemove = new List<GC_CVA_RelatedRecordShareHandler.RelatedRecordShare>();

			// maps and sets related to 'RemoveRecordShares' context
			Map<Id, Set<Id>> recordIdToDealerGroupIdMap = new Map<Id, Set<Id>>();
			Map<Id, Set<Id>> recordIdToParentIdMap = new Map<Id, Set<Id>>();
			Set<Id> dealerGroupsToRemove = new Set<Id>();

			for(GC_CVA_RelatedRecordShareHandler.RelatedRecordShare recordShare : recordShares){
				switch on recordShare.context {

					when 'RemoveJoinedRecordShares' {
						if(model.hasJoinedObjectField && model.hasJoinedObjectShare){
							if(recordShare.JoinedId!=null){
								joinedIdToParentIdMap.put(recordShare.JoinedId, new Set<Id>());
								joinedIdToDealerGroupMap.put(recordShare.JoinedId, new Set<String>());
								joinedRecordSharesToRemove.add(recordShare);
							}
						}
					}

					when 'RemoveRecordShares' {
						Set<Id> groups = recordIdToDealerGroupIdMap.get(recordShare.RecordId);
						if(groups==null){
							groups = new Set<Id>();
						}
						for(String groupName : recordShare.oldGroups){
							Id groupId = groupMap.get(groupName);
							if(groupId!=null){
								groups.add(groupId);
							}
						}
						if(!groups.isEmpty()){
							recordIdToDealerGroupIdMap.put(recordShare.RecordId, groups);
							dealerGroupsToRemove.addAll(groups);
							recordShareMap.put(recordShare.RecordId, recordShare);
						}
					}

					when 'AddRecordShares' {
						String objectName = model.childObjectName;
						Id recordId = recordShare.RecordId;
						String accessLevel = model.accessLevel;
						String rowCause = model.rowCause;
						for(String groupName : recordShare.newGroups){
							Id groupId = groupMap.get(groupName);
							if(groupId!=null && model.hasChildObjectShare){
								sharesToAdd.add(buildGenericShare(objectName, recordId, groupId, accessLevel, rowCause));
							}
						}
					}

					when 'AddJoinedRecordShares' {
						if(model.hasJoinedObjectField && model.hasJoinedObjectShare && recordShare.JoinedId!=null){
							String objectName = model.joinedObjectName;
							Id recordId = recordShare.JoinedId;
							String accessLevel = model.accessLevel;
							String rowCause = model.rowCause;
							for(String groupName : recordShare.newGroups){
								Id groupId = groupMap.get(groupName);
								if(groupId!=null){
									sharesToAdd.add(buildGenericShare(objectName, recordId, groupId, accessLevel, rowCause));
								}
							}
						}
					}
				}
			}

			// RemoveRecordShares handling

			if(!recordIdToDealerGroupIdMap.isEmpty() && !dealerGroupsToRemove.isEmpty()){
				Set<Id> recordIds = recordIdToDealerGroupIdMap.keySet();
				Map<Id, Set<Boolean>> recordMatch = new Map<Id, Set<Boolean>>();
				for(Id recId : recordIds){
					recordMatch.put(recId, new Set<Boolean>());
				}

				Schema.SObjectType obj = ((SObject)Type.forName(model.childObjectName).newInstance()).getSObjectType();
				String shareObjectName;
				String parentIdName;
				String accessLevelName;
				if(obj.getDescribe().isCustom()){
					shareObjectName = model.childObjectName.replace('__c', '__Share');
					parentIdName = 'ParentId';
					accessLevelName = 'AccessLevel';
				} else {
					shareObjectName = model.childObjectName+'Share';
					parentIdName = model.childObjectName+'Id';
					accessLevelName = model.childObjectName+'AccessLevel';
				}
				String accessLevelValue = model.accessLevel;
				String rowCause = model.rowCause;
				queryString = ' SELECT Id, ' + parentIdName + ', UserOrGroupId FROM ' + shareObjectName;
				queryString += ' WHERE ' + accessLevelName + ' = :accessLevelValue ';
				queryString += ' AND ' + parentIdName + ' IN :recordIds ';
				queryString += ' AND RowCause = :rowCause';
				queryString += ' AND UserOrGroupId IN :dealerGroupsToRemove';
                
                
                //System.debug('LOG:: Query:: ' + queryString);
                //System.debug('LOG:: rowCause:: ' + rowCause);
                //System.debug('LOG:: dealerGroupsToRemove:: ' + dealerGroupsToRemove);
                //System.debug('LOG:: Query:: ' + accessLevelValue + '---' + shareObjectName);
				if(model.hasChildObjectShare){
					for(SObject record : Database.query(String.escapeSingleQuotes(queryString))){
						Id recordId = (Id) record.get(parentIdName);
						Id groupId = (Id) record.get('UserOrGroupId');
						if(recordIdToDealerGroupIdMap.get(recordId).contains(groupId)){
							Set<Boolean> match = recordMatch.get(recordId);
							if(match==null||!match.contains(true)){
								sharesToRemove.add(record);
							}
							deletionMap.recordIds.add(recordId);
						}
					}
				}
			}

			// 'RemoveJoinedRecordShares' handling

			if(!joinedIdToParentIdMap.isEmpty()){
				Map<Id, Set<Id>> joinedIdToDealerGroupId = new Map<Id, Set<Id>>();
				dealerGroupsToRemove = new Set<Id>();
				Map<Id, SObject> parentIdsToQuery = new Map<Id, SObject>();
				Set<Id> joinedIds = joinedIdToParentIdMap.keySet();
				fieldsToQuery = new List<String>{
					'Id',
					model.parentObjectField,
					model.joinedObjectField
				};
				queryString = 'SELECT ' + String.join(fieldsToQuery, ',') + ' FROM ' + model.childObjectName;
				queryString += ' WHERE ' + model.joinedObjectField + ' IN :joinedIds ';
				for(SObject child : Database.query(String.escapeSingleQuotes(queryString))){
					Id joinedId = (Id) child.get(model.joinedObjectField);
					Id parentId = (Id) child.get(model.parentObjectField);
					if(parentId!=null){
						Boolean includeThis = true;
						for(GC_CVA_RelatedRecordShareHandler.RelatedRecordShare recordShare : joinedRecordSharesToRemove){
							if(recordShare.ParentId==parentId && recordShare.JoinedId==joinedId){
								includeThis = false;
								break;
							}
						}
						if(includeThis){
							joinedIdToParentIdMap.get(joinedId).add(parentId);
							parentIdsToQuery.put(parentId, null);
						}
					}
				}
				if(!parentIdsToQuery.isEmpty()){
					List<String> conditionals = new List<String>();
					Set<String> dealerCodes = dealerCodeToDealerGroupsMap.keySet();
					Set<Id> parentIdKeys = parentIdsToQuery.keySet();
					Map<String, Object> modelConditionals = GC_CVA_RelatedRecordShareHandler.getConditionals(model);
					String typeField = model.typeField;
					String typeValue = model.typeValue;
                    
                    //System.debug('LOG::' + typeField);
                    //System.debug('LOG::' + typeValue);
                    //System.debug('LOG::' + modelConditionals);
                   // System.debug('LOG::' + model.recordTypeId);
					if(String.isNotBlank(typeField) && String.isNotBlank(typeValue)&& modelConditionals.containsKey(typeField)){
						conditionals.add(typeField + ' = :typeValue');
					}
					queryString = 'SELECT Id, ' + model.dealerCodeField + ' FROM ' + model.parentObjectName;
					queryString += ' WHERE ' + String.join(conditionals, ' AND ');
					queryString += ' AND Id IN :parentIdKeys ';
					queryString += ' AND ' + model.dealerCodeField + ' IN :dealerCodes ';
                    
                    //System.debug('LOG::' + queryString);
                    //System.debug('LOG::' + parentIdKeys);
                    //System.debug('LOG::' + dealerCodes);
					if(model.parentObjectName=='Case'){
						queryString += 'AND IsClosed = false';
					}
					for(SObject parent : Database.query(String.escapeSingleQuotes(queryString))){
						Id recId = parent.Id;
						String dealerCode = (String) GC_CVA_RelatedRecordShareHandler.getFieldValue(parent, model.dealerCodeField);
						for(Id joinedId : joinedIdToParentIdMap.keySet()){
							Set<Id> parentIds = joinedIdToParentIdMap.get(joinedId);
							if(parentIds.contains(recId)){
								joinedIdToDealerGroupMap.get(joinedId).addAll(dealerCodeToDealerGroupsMap.get(dealerCode));
							}
						}
					}
				}
				for(GC_CVA_RelatedRecordShareHandler.RelatedRecordShare recordShare : joinedRecordSharesToRemove){
					Set<String> dealerGroups = joinedIdToDealerGroupMap.get(recordShare.JoinedId);
					Boolean removeShare = true;
					if(dealerGroups!=null && !dealerGroups.isEmpty()){
						for(String dealerGroup : recordShare.oldGroups){
							if(dealerGroups.contains(dealerGroup)){
								removeShare = false;
								break;
							}
						}
					}
					if(removeShare){
						Set<Id> groupIds = joinedIdToDealerGroupId.get(recordShare.JoinedId);
						if(groupIds==null){
							groupIds = new Set<Id>();
						}
						Set<Id> shareGroupIds = new Set<Id>();
						for(String groupName : recordShare.oldGroups){
							Id groupId = groupMap.get(groupName);
							if(groupId!=null){
								shareGroupIds.add(groupId);
							}
						}
						if(!shareGroupIds.isEmpty()){
							dealerGroupsToRemove.addAll(shareGroupIds);
							groupIds.addAll(shareGroupIds);
							joinedIdToDealerGroupId.put(recordShare.JoinedId, groupIds);
						}
					}
				}
				if(!joinedIdToDealerGroupId.isEmpty() && !dealerGroupsToRemove.isEmpty()){
					Schema.SObjectType obj = ((SObject)Type.forName(model.joinedObjectName).newInstance()).getSObjectType();
					String shareObjectName;
					String parentIdName;
					String accessLevelName;
					Set<Id> joinedIdKeys = joinedIdToDealerGroupId.keySet();
					if(obj.getDescribe().isCustom()){
						shareObjectName = model.joinedObjectName.replace('__c', '__Share');
						parentIdName = 'ParentId';
						accessLevelName = 'AccessLevel';
					} else {
						shareObjectName = model.joinedObjectName+'Share';
						parentIdName = model.joinedObjectName+'Id';
						accessLevelName = model.joinedObjectName+'AccessLevel';
					}
					String accessLevelValue = model.accessLevel;
					String rowCause = model.rowCause;
					queryString = ' SELECT Id, ' + parentIdName + ', UserOrGroupId FROM ' + shareObjectName;
					queryString += ' WHERE ' + accessLevelName + ' = :accessLevelValue ';
					queryString += ' AND RowCause = :rowCause ';
					queryString += ' AND ' + parentIdName + ' IN :joinedIdKeys ';
					queryString += ' AND UserOrGroupId IN :dealerGroupsToRemove';
					for(SObject record : Database.query(String.escapeSingleQuotes(queryString))){
						Id joinedId = (Id) record.get(parentIdName);
						Id groupId = (Id) record.get('UserOrGroupId');
						if(joinedIdToDealerGroupId.get(joinedId).contains(groupId)){
							sharesToRemove.add(record);
							deletionMap.joinIds.add(joinedId);
						}
					}
				}
			}
			// running DML operations below in system mode after first validating that the user has permission to view the records being shared
			// why system mode? "Only users with “Modify All Data” permission can add or change Apex managed sharing on a record."
			// see https://developer.salesforce.com/docs/atlas.en-us.apexcode.meta/apexcode/apex_bulk_sharing_creating_with_apex.htm
			if(!sharesToAdd.isEmpty()){
				sharesToAdd = GC_CVA_RecordShareTriggerHandler.validateShares(sharesToAdd);
				Database.insert(sharesToAdd, false, System.AccessLevel.SYSTEM_MODE);
			}
			if(!sharesToRemove.isEmpty()){
				sharesToRemove = GC_CVA_RecordShareTriggerHandler.validateShares(sharesToRemove);
				Database.delete(sharesToRemove, false, System.AccessLevel.SYSTEM_MODE);
			}
		}
		return deletionMap;
	}

	public static SObject buildGenericShare(String objectName, Id recordId, Id userOrGroupId, String accessLevel, String rowCause){
		SObject shareRecord;
		Schema.SObjectType obj = ((SObject)Type.forName(objectName).newInstance()).getSObjectType();
		if(obj!=null){
			String shareObjectName;
			String parentIdName;
			String accessLevelName;
			if(obj.getDescribe().isCustom()){
				shareObjectName = objectName.replace('__c', '__Share');
				parentIdName = 'ParentId';
				accessLevelName = 'AccessLevel';
			} else {
				shareObjectName = objectName+'Share';
				parentIdName = objectName+'Id';
				accessLevelName = objectName+'AccessLevel';
			}
			System.Type shareType = Type.forName(shareObjectName);
			if(shareType!=null) {
				shareRecord = (SObject)shareType.newInstance();
				if(shareRecord!=null){
                    //System.debug('LOG::' + parentIdName);
                    //System.debug('LOG::' + recordId);
					shareRecord.put(parentIdName, recordId);
					shareRecord.put('UserOrGroupId', userOrGroupId);
					shareRecord.put('RowCause', rowCause);
					shareRecord.put(accessLevelName, accessLevel);
				}
				if(shareObjectName=='AccountShare'){
					shareRecord.put('CaseAccessLevel', 'None');
					shareRecord.put('OpportunityAccessLevel', 'None');
				}
			}
		}
		return shareRecord;
	}

	private class IdMap{
		public Set<Id> recordIds = new Set<Id>();
		public Set<Id> joinIds = new Set<Id>();
		public String rowCause = 'Manual';
	}
}