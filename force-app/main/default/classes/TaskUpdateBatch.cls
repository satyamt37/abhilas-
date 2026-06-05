global without sharing class TaskUpdateBatch implements Database.Batchable<SObject>{
    
    global TaskUpdateBatch(){}
    
    global Database.queryLocator start(Database.BatchableContext ctx){
        return Database.getQueryLocator([select id, Account_ID__c, WhatId from Task where IsRecurrence = false]);
    }

    global void execute(Database.BatchableContext ctx, List<Task> newTasks){
        
        if(!newTasks.isEmpty() && newTasks.size()>0){
            List<Id> caseLst = new List<Id>();
            for(Task task:newTasks){
                if(task.WhatId != null)
                {
                    if(task.WhatId.getSObjectType() == Account.sObjectType){
                        task.Account_ID__c = task.WhatId;
                    }
                    else if (task.WhatId.getSObjectType() == Case.sObjectType){
                        caseLst.add(task.WhatId);
                    }
                }
            }
            if(!caseLst.isEmpty() && caseLst.size()>0)
            {
                Map<Id,String> accDtlsMap = new Map<Id, String>();    
                for (Case cs : [select id, AccountId from Case where id in :caseLst and AccountId != null]) {
                    accDtlsMap.put(cs.Id, cs.AccountId);
                }
                for(Task newTsk:newTasks){
                    if(accDtlsMap.containsKey(newTsk.WhatId)){
                        newTsk.Account_ID__c = accDtlsMap.get(newTsk.WhatId);
                    }
                }
            }
    
            if(!newTasks.isEmpty() && newTasks.size()>0)
            {
                update newTasks;
            }
        }
    
    }
    
    global void finish(Database.BatchableContext ctx){}

}