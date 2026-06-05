trigger OnlineCreditApplicationOwnerTrigger on Online_Credit_Application_Owner__c (before update,after update) {
    if (Trigger.isBefore) {
        if (Trigger.isUpdate) {
            OCAOwnerTriggerHelper.checkIDVerificationCount(Trigger.new, trigger.oldMap); //added by ankita 
        }
    }
    if(Trigger.isAfter) {
        if(Trigger.isUpdate) {
            OCAOwnerTriggerHelper.CheckSignedUsersForSubmit(Trigger.newMap, Trigger.oldMap);
            
        }
    }
}