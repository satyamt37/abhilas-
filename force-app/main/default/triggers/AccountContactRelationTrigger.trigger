trigger AccountContactRelationTrigger on AccountContactRelation (after insert ,before delete,after delete) {
   
    Enable_Triggers__c setting = ENABLE_TRIGGERS__c.getInstance('AccountContactRelationTrigger');
     //Check if the trigger is enabled 
    if (setting != null && !setting.Disable__c) {
    if (Trigger.isAfter) {
        if (Trigger.isInsert){
            AccountContact_Trigger_Utilty.AccountShare(Trigger.new);
            AccountContact_Trigger_Utilty.EnableOAMOnInsert(Trigger.new);
        }
        if (Trigger.isDelete){
            Set<Id> accIds = new Set<Id>();
            for(AccountContactRelation acr : Trigger.old){
                accIds.add(acr.AccountId);
            }
            if (!accIds.isEmpty()) {
                AccountContact_Trigger_Utilty.DisableOAMOnDelete(accIds);
            }
        }
    }
    if(Trigger.isDelete){
        if(Trigger.isBefore){
             AccountContact_Trigger_Utilty.RevokeAccountShare(Trigger.old);
        }
    }
    }}