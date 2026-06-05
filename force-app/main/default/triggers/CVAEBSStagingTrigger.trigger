trigger CVAEBSStagingTrigger on CVA_EBS_Staging__c (after insert , after update) {
    if (Trigger.isAfter) {
        if (Trigger.isInsert || Trigger.isUpdate) {
            gc_CVA_EBSStagingTriggerHandler.updateOpportunityStage(Trigger.new);
        }
    }   
}