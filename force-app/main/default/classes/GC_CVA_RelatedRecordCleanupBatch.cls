global with sharing class GC_CVA_RelatedRecordCleanupBatch implements Database.Batchable<SObject>, Database.Stateful{
	GC_CVA_RelatedRecordShare__mdt shareObject;
	GC_CVA_RelatedRecordShareHandler.RelatedRecordModel shareModel;
	Set<Id> recordIds;
	Set<Id> joinIds;

    global GC_CVA_RelatedRecordCleanupBatch(String objectName) {
		this.shareObject = GC_CVA_RelatedRecordShareHandler.getShareObject(objectName);
		if(this.shareObject!=null){
			this.shareModel = GC_CVA_RelatedRecordShareHandler.buildShareModel(shareObject);
		}
    }

	global GC_CVA_RelatedRecordCleanupBatch(String objectName, Set<Id> recordIds, Set<Id> joinIds){
		this(objectName);
		this.recordIds = recordIds;
		this.joinIds = joinIds;
	}
    global Database.QueryLocator start(Database.BatchableContext bc){
		return Database.getQueryLocator(generateQuery(this));
	}
	global void execute(Database.BatchableContext BC, List<SObject> scope) {
        cleanUpRecords(scope, this);
	}
	global void finish(Database.BatchableContext BC){}

	@TestVisible private static String generateQuery(GC_CVA_RelatedRecordCleanupBatch bc){
		String queryString = 'SELECT Id FROM Contact WHERE Id=null '; // query will return no results
		if(bc.shareModel!=null && bc.shareModel.isValid==true){
			String parentFieldReference;
			Set<Id> recordIds = new Set<Id>();
			Set<Id> joinIds = new Set<Id>();
			if(bc.shareModel.parentObjectField.endsWith('Id')){
				parentFieldReference = bc.shareModel.parentObjectField.removeEnd('Id');
			} else {
				parentFieldReference = bc.shareModel.parentObjectField.replace('__c', '__r');
			}
			parentFieldReference += '.';
			if(bc.recordIds!=null && !bc.recordIds.isEmpty()){
				recordIds = bc.recordIds;
			}
			if(bc.joinIds!=null && !bc.joinIds.isEmpty() && bc.shareModel.hasJoinedObjectField){
				joinIds = bc.joinIds;
			}
			List<String> queryFields = new List<String>{
				'Id'
			};
			queryFields.add(bc.shareModel.parentObjectField);
			if(bc.shareModel.hasJoinedObjectField){
				queryFields.add(bc.shareModel.joinedObjectField);
			}
			List<String> conditionals = new List<String>{
				parentFieldReference + 'RecordTypeId = \'' + bc.shareModel.recordTypeId + '\''
			};
			Map<String, Object> modelConditionals = GC_CVA_RelatedRecordShareHandler.getConditionals(bc.shareModel);
			for(String fieldName : modelConditionals.keySet()){
				Object fieldValue = modelConditionals.get(fieldName);
				String conditional;
				if(fieldValue instanceOf String){
					conditional = parentFieldReference + fieldName + '= \'' + String.escapeSingleQuotes((String) fieldValue) + '\'';
				}
				else {
					conditional = parentFieldReference + fieldName + ' = ' + JSON.serialize(fieldValue).replace('"', '');
				}
				conditionals.add(conditional);
			}
			if(!recordIds.isEmpty() || !joinIds.isEmpty()){
				String cond = '';
				if(!recordIds.isEmpty()){
					cond = '(Id IN :recordIds' + ((!joinIds.isEmpty()) ? ' OR ' + bc.shareModel.joinedObjectField + ' IN :joinIds)' : ')');
				} else {
					cond = bc.shareModel.joinedObjectField + ' IN :joinIds';
				}
				conditionals.add(cond);
			}
			String fromObject = bc.shareModel.childObjectName;
			queryString = 'SELECT ' + String.join(queryFields, ', ') + ' FROM ' + fromObject;
			queryString += ' WHERE ' + String.join(conditionals, ' AND ');
		}
		return queryString;
	}
    
    private static void cleanUpRecords(List<SObject> scope, GC_CVA_RelatedRecordCleanupBatch bc){
        if(bc.shareModel!=null && bc.shareModel.isValid==true){
			GC_CVA_RelatedRecordShareHandler.processRelatedRecordShares(new Map<Id, SObject>(scope), null, bc.shareModel);
		}
    }
}