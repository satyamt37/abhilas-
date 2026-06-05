trigger GC_CPC_MasterOrderCertificateTrigger on cpc_Order_Temp__c (before insert, after update,before update) {
    public static Final String CERTIFICATE_UPDATE = 'GC_CPC_MasterOrderCertificateTrigger';
    //Prepaid Credit Trigger Contexts
    if(UtilityCRMService.isTriggerEnabled(CERTIFICATE_UPDATE)) {
        System.debug('--Trigger Disabled--');
        return;
    }
    if(trigger.isBefore && trigger.isInsert){
        GC_CPC_MasterOrderCertificateHandler.beforeInsertHandler(trigger.new);
    }
    if(trigger.isbefore && trigger.isupdate){
      	  GC_CPC_MasterOrderCertificateHandler.beforeUpdateHandler(trigger.New, Trigger.oldMap);
    }
    if(trigger.isAfter) {
        if(trigger.isUpdate){
            GC_CPC_MasterOrderCertificateHandler.afterInsertAfterUpdate(trigger.New, Trigger.oldMap);
        }
    }
}