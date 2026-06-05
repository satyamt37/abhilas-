trigger AccountTrigger on Account (Before Insert,Before Update,After Insert,
After Update,Before Delete,After Undelete) {
    if(Trigger.isAfter && Trigger.isInsert){
        AccountTriggerHelper.afterInsert(Trigger.New);
    }
    if(Trigger.isAfter && Trigger.isupdate){
        AccountTriggerHelper.afterUpdate(Trigger.NewMap,Trigger.OldMap);
    }
    //Prepaid Credit Trigger Contexts
    if(UtilityCRMService.isTriggerEnabled(AccountTriggerHelper_PrepaidCredit.ACCOUNT_TRIGGER))
    {
        System.debug('trigger disabled--');
        return;
    }
    
    
    if(!System.isBatch() && !System.isFuture()) {
        System.debug('trigger enabled11--');
        if (Trigger.isBefore && Trigger.isDelete ) {
            AccountTriggerHelper_PrepaidCredit.ACCOUNT_SET_IDS.addAll(trigger.oldMap.keySet());// Adding Id set check instead of flag to handle bulk Api Scenario by Santoshi April 2022
            AccountTriggerHelper_PrepaidCredit.UpdateRewardsFieldsOnDelete(Trigger.Old);
        } else if (Trigger.isAfter) {
            if ( (Trigger.isInsert || Trigger.isUndelete) ) {
                AccountTriggerHelper_PrepaidCredit.ACCOUNT_SET_IDS.addAll(trigger.newMap.keySet()); // Adding Id set check instead of flag to handle bulk Api Scenario by Santoshi April 2022
                AccountTriggerHelper_PrepaidCredit.UpdateRewardsFieldsOnCreateOrUndelete(Trigger.New);
            } else if (Trigger.isUpdate && !AccountTriggerHelper_PrepaidCredit.ACCOUNT_SET_IDS.containsAll(trigger.newMap.keySet())) {
                AccountTriggerHelper_PrepaidCredit.ACCOUNT_SET_IDS.addAll(trigger.newMap.keySet()); // Adding Id set check instead of flag to handle bulk Api Scenario by Santoshi
                System.debug('check static set size-'+AccountTriggerHelper_PrepaidCredit.ACCOUNT_SET_IDS.size());
                AccountTriggerHelper_PrepaidCredit.UpdateRewardsFieldsOnUpdate(Trigger.oldMap, Trigger.New);
            }
        }
    }
}