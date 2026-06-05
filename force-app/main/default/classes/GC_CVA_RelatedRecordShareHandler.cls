public with sharing class GC_CVA_RelatedRecordShareHandler {
    private static Map<String, Schema.SObjectType> sObjectMap = Schema.getGlobalDescribe();
    private static Map<String, Set<String>> dealerCodeToGroupMap = GC_CVA_DealerCodeGroupController.getDealerCodeToGroupNameMap();
    private static List<String> alreadyRun = new List<String>();

    @InvocableMethod(label='GC_CVA_RelatedRecordShare' description='method used to handle CVA-related record sharing to dealer groups via flows')
    public static void invokeRecordShares(List<GC_CVA_RecordShareTriggerHandler.InvokedRecordShare> shares){
        if(!shares.isEmpty() && !skipShareForTesting()){
            GC_CVA_RecordShareTriggerHandler.MappedRecordShares shareMap = GC_CVA_RecordShareTriggerHandler.mapSharesFromInvocable(shares);
            if(shareMap.isValid==true && !alreadyRun.contains(shareMap.sObjectName + '::' + shareMap.shareType)){
                alreadyRun.add(shareMap.sObjectName + '::' + shareMap.shareType);
                GC_CVA_RelatedRecordShare__mdt shareObj = getShareObject(shareMap.sObjectName);
                Boolean hasNewMap = shareMap.newMap!=null && !shareMap.newMap.isEmpty();
                Boolean hasOldMap = shareMap.oldMap!=null && !shareMap.oldMap.isEmpty();
                if(shareMap.shareType=='RelatedRecordDeleted' && hasNewMap && !hasOldMap){
                    shareMap.oldMap = shareMap.newMap;
                    shareMap.newMap = new Map<Id, SObject>();
                    hasNewMap = false;
                    hasOldMap = true;
                }
                if(shareObj!=null){
                    RelatedRecordModel shareModel = buildShareModel(shareObj);
                    if(shareModel.isValid){
                        if(hasNewMap || hasOldMap){
                            processRelatedRecordShares(shareMap.newMap, shareMap.oldMap, shareModel);
                        }
                    }
                } else {
                    for(GC_CVA_RelatedRecordShare__mdt record : [
                        SELECT Id, DeveloperName, Object_Name__c, Related_Object_Field__c, Joined_Object__c, Joined_Object_Field__c, Access_Level__c,
                        RowCause__c, ShareType__r.Object__c, ShareType__r.RecordTypeDeveloperName__c, ShareType__r.Additional_Conditionals__c, 
                        ShareType__r.Type_Field__c, ShareType__r.Type_Value__c, ShareType__r.Dealer_Code_Field__c, ShareType__r.Dealer_Code_Reference__c
                        FROM GC_CVA_RelatedRecordShare__mdt WHERE ShareType__r.Object__c = :shareMap.sObjectName WITH USER_MODE
                    ]){
                        if(hasNewMap) {
                            processForUpdatedDealerCode(shareMap.newMap, shareMap.oldMap, record);
                        }
                    }
                }
            }
        }
    }

    public static void processRelatedRecordShares(Map<Id, SObject> newMap, Map<Id, SObject> oldMap, RelatedRecordModel shareModel){
        List<GC_CVA_Record_Share__e> recordShares = new List<GC_CVA_Record_Share__e>();
        Map<Id, SObject> useMap = (newMap!=null && !newMap.isEmpty()) ? newMap : (oldMap!=null && !oldMap.isEmpty()) ? oldMap : null;
        RelatedRecordShare share;
        List<RelatedRecordShare> shares = new List<RelatedRecordShare>();
        if(useMap!=null && !skipShareForTesting()){
            if(newMap==null){
                newMap = new Map<Id, SObject>();
            }
            if(oldMap==null){
                oldMap = new Map<Id, SObject>();
            }
            // Map<Id, List<RelatedRecordChild>> childMap = new Map<Id, List<RelatedRecordChild>>();
            for(Id recId : useMap.keySet()){
                SObject newRecord = newMap.get(recId);
                SObject oldRecord = oldMap.get(recId);
                if(oldRecord==null){
                    share = new RelatedRecordShare();
                    share.RecordId = newRecord.Id;
                    share.ParentId = (Id) newRecord.get(shareModel.parentObjectField);
                    share.model = shareModel;
                    share.context = 'AddRecordShares';
                    shares.add(share);
                    if(shareModel.hasJoinedObjectField){
                        Id newJoinedId = (Id) newRecord.get(shareModel.joinedObjectField);
                        if(newJoinedId!=null){
                            share = new RelatedRecordShare();
                            share.RecordId = newRecord.Id;
                            share.ParentId = (Id) newRecord.get(shareModel.parentObjectField);
                            share.JoinedId = newJoinedId;
                            share.model = shareModel;
                            share.context = 'AddJoinedRecordShares';
                            shares.add(share);
                        }
                    }
                    // childMap.put(newRecord.Id, new List<RelatedRecordChild>());
                } else {
                    if(shareModel.hasJoinedObjectField){
                        Id oldJoinedId = (Id) oldRecord.get(shareModel.joinedObjectField);
                        Id newJoinedId = (newRecord!=null) ? (Id) newRecord.get(shareModel.joinedObjectField) : null;
                        if(oldJoinedId!=newJoinedId){
                            if(oldJoinedId!=null){
                                share = new RelatedRecordShare();
                                share.RecordId = oldRecord.Id;
                                share.ParentId = (Id) oldRecord.get(shareModel.parentObjectField);
                                share.JoinedId = oldJoinedId;
                                share.model = shareModel;
                                share.context = 'RemoveJoinedRecordShares';
                                shares.add(share);
                            }
                            if(newJoinedId!=null){
                                share = new RelatedRecordShare();
                                share.RecordId = newRecord.Id;
                                share.ParentId = (Id) newRecord.get(shareModel.parentObjectField);
                                share.JoinedId = newJoinedId;
                                share.model = shareModel;
                                share.context = 'AddJoinedRecordShares';
                                shares.add(share);
                            }
                        }
                    }
                }
            }
        }
        for(RelatedRecordShare sh : shares){
            recordShares.add(new GC_CVA_Record_Share__e(
                Context__c = GC_CVA_RecordShareTriggerHandler.RELATED_RECORD_CONTEXT,
                Parameters__c = JSON.serialize(sh, true)
            ));
        }
        if(!recordShares.isEmpty()){
            EventBus.publish(recordShares);
        }
    }

    public static void processForUpdatedDealerCode(Map<Id, SObject> newMap, Map<Id, SObject> oldMap, GC_CVA_RelatedRecordShare__mdt shareObj){
        List<GC_CVA_Record_Share__e> recordShares = new List<GC_CVA_Record_Share__e>();
        List<RelatedRecordShare> shares = new List<RelatedRecordShare>();
        RelatedRecordModel shareModel = buildShareModel(shareObj);
        if(shareModel.isValid){
            Boolean validToRun = newMap!=null && !newMap.isEmpty();
            if(validToRun && !skipShareForTesting()){
                Map<Id, SObject> oMap = new Map<Id, SObject>();
                Map<Id, SObject> nMap = new Map<Id, SObject>();
                SObject oldRecord;
                SObject newRecord;
                for(Id recId : newMap.keySet()){
                    newRecord = newMap.get(recId);
                    if(oldMap!=null && !oldMap.isEmpty()){
                        oldRecord = oldMap.get(recId);
                        if(oldRecord==null){
                            // continue;
                        }
                    }
                    Boolean conditionsMet = true;
                    Map<String, Object> conditionals = getConditionals(shareModel);
                    for(String fieldName : conditionals.keySet()){
                        Object fieldValue = conditionals.get(fieldName);
                        if(fieldValue!=null && newRecord.get(fieldName)!=fieldValue){
                            conditionsMet = false;
                            break;
                        }
                    }
                    if(conditionsMet){
                        nMap.put(recId, newRecord);
                        if(oldRecord!=null){
                            oMap.put(recId, oldRecord);
                        }
                    }
                }
                if(!nMap.isEmpty()/*  && !oMap.isEmpty() */){
                    for(Id recId : nMap.keySet()){
                        newRecord = nMap.get(recId);
                        oldRecord = oMap.get(recId);
                        /* if(oldRecord!=null){ */
                            RelatedRecordShare share = handleDealerGroupUpdateShare(oldRecord, newRecord, shareModel);
                            if(share!=null){
                                shares.add(share);
                            }
                        /* } */
                    }
                }
            }
        }
        for(RelatedRecordShare sh : shares){
            recordShares.add(new GC_CVA_Record_Share__e(
                Context__c = GC_CVA_RecordShareTriggerHandler.RELATED_RECORD_CONTEXT,
                Parameters__c = JSON.serialize(sh, true)
            ));
        }
        if(!recordShares.isEmpty()){
            EventBus.publish(recordShares);
        }
    }

    private static RelatedRecordShare handleDealerGroupUpdateShare(SObject oldRecord, SObject newRecord, RelatedRecordModel shareModel){
        RelatedRecordShare share;
        Boolean hasOldRecord = oldRecord!=null;
        Boolean validToRun = newRecord!=null && ((hasOldRecord && oldRecord.Id==newRecord.Id) || !hasOldRecord);
        if(validToRun){
            String oldDealerCode = (hasOldRecord) ? (String) getFieldValue(oldRecord, shareModel.dealerCodeField) : null;
            if(oldDealerCode==null){
                oldDealerCode = 'INVALID';
            }
            String newDealerCode = (String) getFieldValue(newRecord, shareModel.dealerCodeField);
            if(newRecord.getSObjectType().getDescribe().getName()=='Case'){
                if(hasOldRecord && (Boolean) oldRecord.get('IsClosed')==true){
                    oldDealerCode = 'INVALID';
                }
                if((Boolean) newRecord.get('IsClosed')==true){
                    newDealerCode = null;
                }
            }
            if(oldDealerCode!=newDealerCode){
                Set<String> oldGroups = dealerCodeToGroupMap.get(oldDealerCode);
                Set<String> newGroups = dealerCodeToGroupMap.get(newDealerCode);
                if(oldGroups!=null || newGroups!=null){
                    Boolean changed = oldGroups==null || newGroups==null;
                    if(!changed){
                        for(String g : oldGroups){
                            if(newGroups.contains(g)){
                                oldGroups.remove(g);
                            }
                        }
                        for(String g : newGroups){
                            if(oldGroups.contains(g)){
                                newGroups.remove(g);
                            }
                        }
                        changed = !oldGroups.isEmpty() || !newGroups.isEmpty();
                    }
                    if(changed){
                        share = new RelatedRecordShare();
                        share.ParentId = newRecord.Id;
                        share.model = shareModel;
                        share.oldGroups = oldGroups;
                        share.newGroups = newGroups;
                        share.context = 'UpdateDealerGroups';
                    }
                }
            }
        }
        return share;
    }

    public static void deleteRelatedRecordShares(List<SObject> oldRecords){
        if(!oldRecords.isEmpty() && !skipShareForTesting()){
            Boolean proceed = true;
            Schema.SObjectType objType = oldRecords[0].getSObjectType();
            for(SObject rec : oldRecords){
                if(rec.getSObjectType()!=objType){
                    proceed = false;
                    break;
                }
            }
            if(proceed){
                GC_CVA_RelatedRecordShare__mdt recordShareObj = getShareObject(objType.getDescribe().getName());
                if(recordShareObj!=null){
                    RelatedRecordModel shareModel = buildShareModel(recordShareObj);
                    if(shareModel.isValid && shareModel.hasJoinedObjectField){
                        processRelatedRecordShares(null, new Map<Id, SObject>(oldRecords), shareModel);
                    }
                }
            }
        }
    }
    
    /**
     * prevent a build up of unwanted platform events in the queue during testing
     */
    private static Boolean skipShareForTesting(){
        return Test.isRunningTest() && GC_CVA_RelatedRecordShareHandlerTest.holdForTesting==true;
    }

    public static GC_CVA_RelatedRecordShare__mdt getShareObject(String sObjectName){
        try{
            return [
                SELECT Id, DeveloperName, Object_Name__c, Related_Object_Field__c, Joined_Object__c, Joined_Object_Field__c, Access_Level__c,
                        RowCause__c, ShareType__r.Object__c, ShareType__r.RecordTypeDeveloperName__c, ShareType__r.Additional_Conditionals__c,
                        ShareType__r.Type_Field__c, ShareType__r.Type_Value__c, ShareType__r.Dealer_Code_Field__c, ShareType__r.Dealer_Code_Reference__c
                FROM GC_CVA_RelatedRecordShare__mdt WHERE Object_Name__c = :sObjectName WITH USER_MODE
            ];
        } catch(Exception e){
            return null;
        }
    }

    public static Map<String, Object> getConditionals(RelatedRecordModel model){
        Map<String, Object> conditionals = new Map<String, Object>();
        if(model.isValid){
            Schema.SObjectType parentObject = ((SObject)Type.forName(model.parentObjectName).newInstance()).getSObjectType();
            Map<String, Schema.SObjectField> parentFields = parentObject.getDescribe().fields.getMap();
            conditionals.put('RecordTypeId', model.recordTypeId);
            if(String.isNotBlank(model.conditionals) && model.conditionals.contains('=>')){
                for(String conditional : model.conditionals.split(';')){
                    if(conditional.contains('=>')){
                        String field = conditional.substringBefore('=>').trim();
                        String value = conditional.substringAfter('=>').trim();
                        if(parentFields.containsKey(field.toLowerCase()) && String.isNotBlank(value)){
                            String fieldType = parentFields.get(field.toLowerCase()).getDescribe().getType().name().toLowerCase();
                            Object fieldValue = GC_CVA_Utilities.getSfdcValue(fieldType, value);
                            if(fieldValue!=null){
                                conditionals.put(field, fieldValue);
                            }
                        }
                    }
                }
            }
            if(String.isNotBlank(model.typeField) && String.isNotBlank(model.typeValue)){
                if(parentFields.containsKey(model.typeField.toLowerCase())){
                    conditionals.put(model.typeField, model.typeValue);
                }
            }
        }
        return conditionals;
    }

    public static RelatedRecordModel buildShareModel(GC_CVA_RelatedRecordShare__mdt shareObj){
        RelatedRecordModel shareModel = new RelatedRecordModel();
        Schema.SObjectType parentObject; 
        Schema.SObjectType childObject; 
        Schema.SObjectType joinedObject; 
        parentObject = sObjectMap.get(shareObj.ShareType__r.Object__c);
        childObject = sObjectMap.get(shareObj.Object_Name__c);
        shareModel.dealerCodeField = 'CVA_Dealer_Code__c'; // default value
        if(shareObj.Joined_Object__c!=null && shareObj.Joined_Object_Field__c!=null){
            joinedObject = sObjectMap.get(shareObj.Joined_Object__c);
        }
        if(parentObject!=null && childObject!=null){
            String childShareObjectName;
            if(childObject.getDescribe().isCustom()){
                childShareObjectName = childObject.getDescribe().getName().replace('__c', '__Share');
            } else {
                childShareObjectName = childObject.getDescribe().getName() + 'Share';
            }
            shareModel.hasChildObjectShare = sObjectMap.get(childShareObjectName)!=null;
            shareModel.isValid = true;
            shareModel.parentObjectName = parentObject.getDescribe().getName();
            shareModel.childObjectName = childObject.getDescribe().getName();
            Map<String, Schema.SObjectField> parentFields = parentObject.getDescribe().fields.getMap();
            Map<String, Schema.SObjectField> childFields = childObject.getDescribe().fields.getMap();
            Schema.SObjectField parentField = childFields.get(shareObj.Related_Object_Field__c.toLowerCase());
            Schema.SObjectField childField = parentFields.get(shareObj.Related_Object_Field__c.toLowerCase());
            shareModel.hasParentObjectField = parentField!=null;
            if(shareModel.hasParentObjectField){
                shareModel.parentObjectField = parentField.getDescribe().getName();
            } else {
                shareModel.isValid = false;
            }
            if(shareObj.ShareType__r.Dealer_Code_Field__c!=null){
                shareModel.dealerCodeField = getDealerCodeField(shareObj.ShareType__r.Dealer_Code_Field__c, parentFields);
            }
            if(shareObj.ShareType__r.Dealer_Code_Reference__c!=null){
                shareModel.dealerCodeReference = getDealerCodeField(shareObj.ShareType__r.Dealer_Code_Reference__c, parentFields);
            }
            if(joinedObject!=null){
                shareModel.joinedObjectName = joinedObject.getDescribe().getName();
                String joinedShareObjectName;
                if(joinedObject.getDescribe().isCustom()){
                    joinedShareObjectName = shareModel.joinedObjectName.replace('__c', '__Share');
                } else {
                    joinedShareObjectName = shareModel.joinedObjectName + 'Share';
                }
                shareModel.hasJoinedObjectShare = sObjectMap.get(joinedShareObjectName)!=null;
                Schema.SObjectField joinedField = childFields.get(shareObj.Joined_Object_Field__c.toLowerCase());
                shareModel.hasJoinedObjectField = joinedField!=null;
                if(shareModel.hasJoinedObjectField){
                    shareModel.joinedObjectField = joinedField.getDescribe().getName();
                } else {
                    shareModel.isValid = false;
                }
            }
            Id recordTypeId = parentObject.getDescribe().getRecordTypeInfosByDeveloperName().get(shareObj.ShareType__r.RecordTypeDeveloperName__c).getRecordTypeId();
            if(recordTypeId==null){
                shareModel.isValid = false;
            }
            if(shareModel.isValid){
                shareModel.recordTypeId = recordTypeId;
                shareModel.conditionals = shareObj.ShareType__r.Additional_Conditionals__c;
                shareModel.accessLevel = shareObj.Access_Level__c;
                shareModel.typeField = shareObj.ShareType__r.Type_Field__c;
                shareModel.typeValue = shareObj.ShareType__r.Type_Value__c;
                if(String.isNotBlank(shareObj.RowCause__c)){
                    shareModel.rowCause = shareObj.RowCause__c;
                }
            }
        }
        return shareModel;
    }

    private static String getDealerCodeField(String fieldReference, Map<String, Schema.SObjectField> parentFields){
        String dealerCodeField = 'CVA_Dealer_Code__c';
        Schema.SObjectField dealerCodeFieldObj;
        String dealerCodeFieldName = fieldReference;
        if(dealerCodeFieldName.contains('.')){
            String fieldNameToQuery = dealerCodeFieldName.substringAfter('.');
            dealerCodeFieldName = dealerCodeFieldName.substringBefore('.');
            dealerCodeFieldName = (dealerCodeFieldName.endsWith('__r')) ? dealerCodeFieldName.replace('__r', '__c') : dealerCodeFieldName + 'Id';
            Schema.SObjectField field = parentFields.get(dealerCodeFieldName);
            if(field!=null){
                try {
                    Schema.SObjectType objTypeToQuery = field.getDescribe().getReferenceTo()[0];
                    if(objTypeToQuery!=null){
                        dealerCodeFieldObj = objTypeToQuery.getDescribe().fields.getMap().get(fieldNameToQuery);
                    }
                } catch(Exception e){
                    System.debug('not valid');
                }
            }
        } else {
            dealerCodeFieldObj = parentFields.get(dealerCodeFieldName.toLowerCase());
        }
        if(dealerCodeFieldObj!=null){
            dealerCodeField = fieldReference;
        }
        return dealerCodeField;
    }

    public static Object getFieldValue(SObject record, String fieldReference){
        Object fieldValue;
        String objRef;
        String objRefFieldName;
        Schema.SObjectField objRefField;
        SObject rec = record;
        String fieldName = fieldReference;
        while(fieldName.contains('.')){
            objRef = fieldName.substringBefore('.');
            fieldName = fieldName.substringAfter('.');
            objRefFieldName = (objRef.endsWith('__r')) ? objRef.replace('__r', '__c') : objRef + 'Id';
            try{
                objRefField = rec.getSObjectType().getDescribe().fields.getMap().get(objRefFieldName);
                rec = rec.getSobject(objRefField);
            } catch(Exception e){
                fieldName = '';
            }
        }
        if(String.isNotBlank(fieldName)){
            try{
                fieldValue = rec.get(fieldName);
            } catch(Exception e){
                fieldValue = null;
            }
        }
        return fieldValue;
    }

    /**
     * subclass used to gather the input parameters needed to determine what related record share records to create/remove 
    */
    public class RelatedRecordShare {
        public Id RecordId;
        public Id ParentId;
        public Id JoinedId;
        public Id oldChildId;
        public Id newChildId;
        public RelatedRecordModel model;
        public Set<String> oldGroups;
        public Set<String> newGroups;
        public String context;
    }

    public class RelatedRecordModel {
        public String parentObjectName;
        public String childObjectName;
        public String joinedObjectName;
        public String parentObjectField;
        public String childObjectField;
        public String joinedObjectField;
        public String dealerCodeField;
        public String dealerCodeReference;
        public Id recordTypeId;
        public String typeField;
        public String typeValue;
        public String conditionals;
        public String accessLevel;
        public String rowCause = 'Manual';
        public Boolean hasParentObjectField = false;
        public Boolean hasJoinedObjectField = false;
        public Boolean hasChildObjectShare = false;
        public Boolean hasJoinedObjectShare = false;
        public Boolean isValid = false;
        public Boolean parentRecordDeleted = false;
    }
}