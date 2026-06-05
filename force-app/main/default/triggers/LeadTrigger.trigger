trigger LeadTrigger on Lead (after insert, before insert, before update, after update) {
    if (Trigger.isBefore){
        if (Trigger.isInsert){
            Lead_Trigger_Utility.assignPSEDealer(Trigger.new);
        }
        if (Trigger.isUpdate){
            Lead_Trigger_Utility.assignPSELead(Trigger.newMap, Trigger.oldMap);
        }
    }
    if (Trigger.isAfter) {
        if (Trigger.isInsert){
            Lead_Trigger_Utility.callDnB(Trigger.newMap);
        }
    }
}