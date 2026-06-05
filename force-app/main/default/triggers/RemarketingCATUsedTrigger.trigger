trigger RemarketingCATUsedTrigger on Remarketing_CAT_Used__c (before insert) {
     if(UtilityCRMService.isTriggerEnabled('RemarketingCATUsedTrigger')){
      return;
    }
    
    if(Trigger.isBefore){
        if(Trigger.isInsert){
            for(Remarketing_CAT_Used__c rec : Trigger.new){
                if(rec.entered_by__c == NULL)
                    rec.entered_by__c = UserInfo.getUserId();
            }
        }
    }
}