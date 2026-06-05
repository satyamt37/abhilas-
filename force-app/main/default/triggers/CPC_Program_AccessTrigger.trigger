trigger CPC_Program_AccessTrigger on CPC_Program_Access__c (before insert,after insert, before update, before delete) {
    public static Final String CERTIFICATE_UPDATE = 'CPC_Program_AccessTrigger';
    //Prepaid Credit Trigger Contexts
    if(UtilityCRMService.isTriggerEnabled(CERTIFICATE_UPDATE)) {
        System.debug('--Trigger Disabled--');
        return;
    }
    //Before Context
    if(trigger.isBefore){
        if(trigger.isInsert){
            System.debug('--Before Insert Trigger--');
            System.debug('--Checks for potential duplicate records--');
            CPC_Program_AccessTriggerHandler.beforeInsertHandler(trigger.new);
        }
        if(trigger.isDelete){
            System.debug('--Before Delete Trigger--');
            System.debug('--Deletes both AccountContactRelationship record as well as CPC_Program_Access__Share records--');
            CPC_Program_AccessTriggerHandler.beforeDeleteHandler(trigger.old, Trigger.oldMap);
        }
        //Delete Sharing Record
        if(trigger.isUpdate){
            System.debug('--Before Update Trigger--');
            System.debug('--Updates both AccountContactRelationship record as well as CPC_Program_Access__Share records--');
            CPC_Program_AccessTriggerHandler.beforeUpdateHandler(trigger.new, trigger.old, Trigger.oldMap, Trigger.newMap);
        }
    }
    //After Context
    if(trigger.isAfter){
        //Create New Sharing Record
        if(trigger.isInsert){
            System.debug('--After Insert Trigger--');
            System.debug('--Inserts both AccountContactRelationship record as well as CPC_Program_Access__Share records--');
            CPC_Program_AccessTriggerHandler.afterInsertHandler(trigger.new, Trigger.newMap);
        }
    }
}