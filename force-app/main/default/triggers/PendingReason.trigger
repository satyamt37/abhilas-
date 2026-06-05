trigger PendingReason  on CS_Pending_Reason__c (before insert,after insert,before update,after update) {

if (trigger.isAfter || trigger.isbefore ){
        if( trigger.isInsert || trigger.isUpdate) 
        {
          
          PendingReasonTriggerclass.UpdatePendingCases();     
    }   

}

}