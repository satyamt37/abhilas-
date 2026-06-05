trigger kcpActivityTrigger on KCP_Activities__c (before insert,before update,after insert,after update) {

    if(Trigger.isBefore && Trigger.isUpdate){
        List<KCP_Activities__c> kcplstupdate = new List<KCP_Activities__c>();
        List<id> caseIds = new List<id>();
        KCP_TriggerHandler handler = new KCP_TriggerHandler();
        list<KCP_Activities__c> kcpToUpdate = new list<KCP_Activities__c>();
        
        for(KCP_Activities__c newKcp:Trigger.new){
            caseIds.add(newKCP.Case__c);
            KCP_Activities__c oldKcp = Trigger.oldmap.get(newKcp.Id);
            if (oldKCP != null && oldKCP.Actual_Completion__c != newKcp.Actual_Completion__c && newKcp.KCP_Activity_Name__c == 'Update/Book Contract')
            {
                kcpToUpdate.add(newKcp);
            }
            if (oldKCP != null && oldKCP.Actual_Completion__c != newKcp.Actual_Completion__c &&
                     newKcp.KCP_Activity_Name__c == 'Enforcement Transmittal to OC --- Enforcement Application')
                {
                    kcplstupdate .add(newKcp);
                }  
            /*
             *  If the Actual Competion Date was populated during this update, set the owner to the Last Modified By
             */
               /* if(oldKcp.Actual_Completion__c == null && newKcp.Actual_Completion__c != null){
                newKcp.Owner__c = newKcp.LastModifiedById;
            }*/
            
        }        
        handler.updateLFMdate(kcpToUpdate);
        handler.CreateEnforcementRec(kcplstupdate);
        
        List<Case> cases = new List<Case>([SELECT id, IsClosed From Case Where id IN :caseIds]);
        Map<id,Boolean> caseMap = new Map<id,Boolean>();
        for(Case c:cases){
            caseMap.put(c.id, c.IsClosed);
        }
        for(KCP_Activities__c newKcp:Trigger.new){
            if(caseMap.get(newKCP.Case__c)==TRUE){
                newKcp.addError('Cannot Edit: Case is Closed');
            }
        }
    }
  //ALM 2462
    if(Trigger.isAfter && Trigger.isInsert){
       List<id> caseIds = new List<id>();
        KCP_TriggerHandler handler = new KCP_TriggerHandler();
        list<KCP_Activities__c> kcplstupdate= new list<KCP_Activities__c>();
            for(KCP_Activities__c newKcp:Trigger.new){
               
                   if (newKcp!= null &&  newKcp.Actual_Completion__c != null &&
                     newKcp.KCP_Activity_Name__c == 'Enforcement Transmittal to OC --- Enforcement Application')
                    {
                        kcplstupdate.add(newKcp);
                    }
            } 
         handler.CreateEnforcementRec(kcplstupdate);
     }   
 }