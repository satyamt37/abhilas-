trigger KCPActivityPlanTrigger on KCP_Activity_Plan__c (before insert, before update) {
    KCPActivityPlanTriggerHandler handler = new KCPActivityPlanTriggerHandler();
    
    if(Trigger.isBefore){
        List<KCP_Activity_Plan__c> newKCPPlans = new List<KCP_Activity_Plan__c>();
        if(Trigger.isInsert){
            for(KCP_Activity_Plan__c newPlan:Trigger.new){
                    newKCPPLans.add(newPlan);
            }
        }
        if(Trigger.isUpdate){
            for(KCP_Activity_Plan__c newPlan:Trigger.new){
                KCP_Activity_Plan__c oldPlan = Trigger.oldMap.get(newPlan.id);
                if(newPlan.Case_Type__c != oldPlan.Case_Type__c){
                    newKCPPLans.add(newPlan);
                }
            }
        }
        handler.checkDupCaseType(newKCPPlans);
    }   

}