trigger CatCreditProgramTrigger on CPC_Prepaid_Program__c (before insert,before update) {
	public static Final String CAT_CREDIT_TRIGGER = 'CatCreditProgramTrigger';
    if(UtilityCRMService.isTriggerEnabled(CAT_CREDIT_TRIGGER)) {
        System.debug('--Trigger Disabled--');
        return;
    }
    if(trigger.isBefore && trigger.isInsert){
        CatCreditProgramTriggerHandler.beforeInsertHandler(trigger.new);
    }
    if(trigger.isbefore && trigger.isupdate){
          CatCreditProgramTriggerHandler.beforeUpdateHandler(trigger.New, Trigger.oldMap);
    }
}