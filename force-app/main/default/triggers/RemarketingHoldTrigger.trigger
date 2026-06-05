trigger RemarketingHoldTrigger on Remarketing_Hold__c (before insert, after insert, after update) {
    if(UtilityCRMService.isTriggerEnabled('RemarketingHoldTrigger')){
      return;
    }
    
   /* if(Trigger.isBefore){
        if(Trigger.isInsert){
            for(Remarketing_Hold__c rh: trigger.new)
              rh.Requested_By__c = UserInfo.getUserId();
        }
    }*/

    if(Trigger.IsAfter){
        if(Trigger.isInsert){
            RemarketingHoldHandler rmkClsObj=new RemarketingHoldHandler();
            rmkClsObj.createCasesInsert(Trigger.new);
        }

        if(Trigger.isUpdate){
            RemarketingHoldHandler rmkClsObj=new RemarketingHoldHandler();
            rmkClsObj.createCasesUpdate(Trigger.new);           
        }
    }
}