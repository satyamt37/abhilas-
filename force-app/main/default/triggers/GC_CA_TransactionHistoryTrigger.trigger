/*
<!--
- @author  Perficient
- @date    02 July 2021
- @group 
-
- @description
- This trigger written in Transaction History Object
- @log
- =======================================================================================
- Date            Developer                               Description       
- =======================================================================================
- 02 July 2021    Perficient Assignment (Amit Behere, Amol Gawali)          Initial Creation 
-->
*/
trigger GC_CA_TransactionHistoryTrigger on Transaction_History__c(Before Insert,Before Update,After Insert, After Update,Before Delete,After Undelete){
    public static Final  String TRANSACTION_HISTORY = 'GC_CA_TransactionHistoryTrigger';
    //Prepaid Credit Trigger Contexts
    if(UtilityCRMService.isTriggerEnabled(TRANSACTION_HISTORY))
    {
        System.debug('--Trigger Disabled--');
        return;
    }
    if(trigger.isAfter){
        if(!System.isBatch() && !System.isFuture()) {
            if(trigger.isInsert){
                GC_CA_TransactionHistoryTriggerHelper.afterInsert(Trigger.New);
            }
            else if(trigger.isUpdate){
                GC_CA_TransactionHistoryTriggerHelper.afterUpdate(Trigger.OldMap , Trigger.New);
            }
            
            else if(trigger.isDelete){
                
            }
        }
        
    }
}