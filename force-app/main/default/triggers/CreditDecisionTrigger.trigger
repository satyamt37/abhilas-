trigger CreditDecisionTrigger on Credit_Decision__c (before insert,before update,after insert,after update) {
    if(UtilityCRMService.isTriggerEnabled('CreditDecisionTrigger')){
      return;
    }

    // Added by Santoshi (Perficient) to return if the below exceution is set disabled.  
    if(trigger.isAfter){
      if((trigger.isInsert)||(trigger.isUpdate)){
        if(!System.isBatch() && !System.isFuture()) {
          GC_OCA_CA_CreditDecisionTriggerHelper.getCreditdecisionList(trigger.new,trigger.oldMap);
        }
          
      }
  }
    if(UtilityCRMService.isTriggerEnabled('CreditDecisionTriggerForUpdate')){
      System.debug('in decision disabled');
      return;
    }
    if(CreditDecisionHandler.runOnce()){
        if(trigger.isInsert)
            CreditDecisionHandler.updateApprovalLevel(Trigger.New,'insert');
        if(trigger.isUpdate)
            CreditDecisionHandler.updateApprovalLevel(Trigger.New,'update');
    }
 }