/**=================================================================
* @name: TaskTrigger
* @author: Rajendiran Karuppaiah
* @date: 12th September 2014
* @description: A trigger for the Task SObject. 
*
* Date  Modified   Modified By            Description of the update
  17 Mar 2025      Toluwani Aina-Badejo   US-61442
  06 Jun 2025      Toluwani Aina-Badejo   US-65998
====================================================================*/

trigger TaskTrigger on Task (before insert, after insert, before update,after update, before delete) {
    if(UtilityCRMService.isTriggerEnabled('TaskTrigger')){
        return;
    }
    TaskTriggerHandler handler = new TaskTriggerHandler();
    
    
    if(system.trigger.isinsert){     //not to execute in case of insert and its internal updates
        system.debug('*********making true in insert');
        TaskTriggerHandler.setExecuteOnce();
    }
    
    // Start Changes US-61442 & US-65998
    private static final Id STANDARD_TASK_RECORD_TYPE_ID = INS_Utils.getRecordTypeId('Task', 'Standard_Task_Record_Type'); 
    private static final Id EPP_CLAIM_TASK_RECORD_TYPE_ID = INS_Utils.getRecordTypeId(
        'Task',
        INS_Application_Defaults__mdt.getInstance('INS_EPP_CLM_Task_Rec_Type_Dev_Name')?.INS_Short_Text_Value__c?.trim()
    );
    private static final Id CE_CLAIM_TASK_RECORD_TYPE_ID = INS_Utils.getRecordTypeId(
        'Task', 
        INS_Application_Defaults__mdt.getInstance('INS_CE_CLM_Task_Rec_Type_Dev_Name')?.INS_Short_Text_Value__c?.trim()
    );
    
    // Set of record types to exclude
    private static final Set<Id> PUBLIC_NOTE_EXCLUDED_RECORD_TYPE_IDS = new Set<Id>{
        EPP_CLAIM_TASK_RECORD_TYPE_ID, 
        CE_CLAIM_TASK_RECORD_TYPE_ID
        // Add more record type IDs here as needed
    };
    private static final Set<Id> AUTO_COMPLETE_EXCLUDED_RECORD_TYPE_IDS = new Set<Id>{
        EPP_CLAIM_TASK_RECORD_TYPE_ID, 
        CE_CLAIM_TASK_RECORD_TYPE_ID
        // Add more record type IDs here as needed
    }; 
    // End Changes US-61442 & US-65998
    
    if(System.Trigger.isBefore){
        
        Profile p1 = [select name from Profile where id = :userinfo.getProfileId()];
        boolean isDeligatedAdmin;
        
        if(p1.Name == 'Delegated Admin (BT)'){
            isDeligatedAdmin = true;
        }
        else
        {
            isDeligatedAdmin = false;
        }
        
        
        system.debug('*******p1.Name: '+p1.Name + '********System.Trigger.isUpdate: '+System.Trigger.isUpdate);
        system.debug('******TaskTriggerHandler.getExecuteOnce(): '+TaskTriggerHandler.getExecuteOnce());
        
        if(System.Trigger.isUpdate && !TaskTriggerHandler.getExecuteOnce()){     
            system.debug('********making it true');
            TaskTriggerHandler.setExecuteOnce();
            /*  if(p1.Name != 'System Administrator' && p1.Name != 'FPD-Integration User'){    //not for sys admins and fpd-integration user
for(Task taskObj : Trigger.new){
system.debug('********trigger.oldMap.get(taskObj.id).status: '+trigger.oldMap.get(taskObj.id).status + '******taskObj.Type: '+taskObj.Type);
if(taskObj.Type != 'Email' && trigger.oldMap.get(taskObj.id).status == 'Completed' && taskObj.RecordTypeId != standardTask.Id){     //not allow to edit once status is completed except Email type and standard tasks
boolean isError = handler.checkError(taskObj,trigger.oldMap.get(taskObj.id));
if(isError){
taskObj.addError('Details cannot be modified when Task is set to Completed.');
return;
}    
}    
}  
} */     
        }
        
        system.debug('**********Executing further');
        
        if(Trigger.isDelete){
            if(!(AdminUtility.isAdminUser()) && !(isDeligatedAdmin))
            {
                // Start Changes US-61442 & US-65998
                for (Task t : Trigger.old) {
                    // Prevent deletion of notes if the Task does not have the 'Standard Task' record type or if the Task is already completed
                    if (t.RecordTypeId != STANDARD_TASK_RECORD_TYPE_ID || t.Status == 'Completed') {
                        t.addError('Cannot Delete Existing Notes');
                    }
                }
                // End Changes US-61442 & US-65998 
            }
        }
        else{
            
            if(Trigger.IsInsert || Trigger.IsBefore ){
                handler.updateAccountDetails(Trigger.new);
            }
            
            // Start Changes US-61442 & US-65998
            for (Task t:Trigger.new) {
                if (Trigger.IsInsert && t.RecordTypeId != STANDARD_TASK_RECORD_TYPE_ID && !AUTO_COMPLETE_EXCLUDED_RECORD_TYPE_IDS.contains(t.RecordTypeId) && t.Subject != 'ACS Note') {
                    t.status = 'Completed';
                }
                // End Changes US-61442 & US-65998 
            }
        }
    }
    
    // Start Changes US-61442 & US-65998
    if (Trigger.isAfter && Trigger.isUpdate) {
        List<Task> publicNoteTasks = new List<Task>();
        Set<Id> publicNoteTaskIds = new Set<Id>();
        
        // Loop through newly updated Task record(s)
        for (Task t: Trigger.new) {
            
            System.debug(
                LoggingLevel.INFO, 
                '*****t.RecordTypeId: '+ t.RecordTypeId +'******t.Description: '+ t.Description + ' *****trigger.oldMap.get(t.id).Description: '+ trigger.oldMap.get(t.id).Description
            );
            
            // Create Public Note if comment of standard task is edited and the current task's record type is not in the excluded set
            if ((trigger.oldMap.get(t.id).status != 'Completed' && !PUBLIC_NOTE_EXCLUDED_RECORD_TYPE_IDS.contains(t.RecordTypeId))
                || (t.RecordTypeId == STANDARD_TASK_RECORD_TYPE_ID && t.Description != trigger.oldMap.get(t.id).Description)) {  // Code to avoid duplicate Public Notes
                    publicNoteTasks.add(t);
                }
            
            // Add the task ID to the publicNoteTaskIds set if the current task's record type is not in the excluded set
            if (!PUBLIC_NOTE_EXCLUDED_RECORD_TYPE_IDS.contains(t.RecordTypeId)) {
                publicNoteTaskIds.add(t.Id);
            }
        }
        
        // If not running in a Future or Batch context and there are publicNoteTaskIds to process,
        // call the method to add public notes using those IDs
        if (!System.isFuture() && !System.isBatch() && !INS_Utils.isEmpty(publicNoteTaskIds)) {
            PublicNoteControler.addPublicNote(new List<Id>(publicNoteTaskIds));
            
          // Otherwise, if the publicNoteTasks list is not empty, call the method to add public notes using the updated tasks
        } else if (!INS_Utils.isEmpty(publicNoteTasks)) {
            PublicNoteControler pbcon = new PublicNoteControler();       
            pbcon.addPublicNote(publicNoteTasks);
        }
        // End Changes US-61442 & US-65998
    }
    
    // Start Changes US-61442 & US-65998
    if (Trigger.isAfter && Trigger.isInsert) {
        List<Task> rollUpCallWrapUpTasks = new List<Task>();
        Set<Id> publicNoteTaskIds = new Set<Id>();
        List<Task> publicNoteTasks = new List<Task>();
        Id collRTId = INS_Utils.getRecordTypeId('Task', 'Collections_Call_Wrap_Up');
        
        // Loop through newly inserted Task record(s)
        for (Task t : Trigger.new) {
            // Add the task ID to the publicNoteTaskIds set if the current task's record type is not in the excluded set
            if (!PUBLIC_NOTE_EXCLUDED_RECORD_TYPE_IDS.contains(t.RecordTypeId)) {
                publicNoteTaskIds.add(t.Id);
                publicNoteTasks.add(t);
            }
            
            // Check if the Task has the 'Collections Call Wrap Up' record type
            if (t.RecordTypeId == collRTId) {
                rollUpCallWrapUpTasks.add(t);
            }
        }
        
        // Check if rollUpCallWrapUpTasks list is not empty
        if(!INS_Utils.isEmpty(rollUpCallWrapUpTasks)){
            handler.rollUpCallWrapUp(rollUpCallWrapUpTasks, 'Insert');
        }
        
        // If not running in a Future or Batch context and there are publicNoteTaskIds to process,
        // call the method to add public notes using those IDs
        if (!System.isFuture() && !System.isBatch() && !INS_Utils.isEmpty(publicNoteTaskIds)) {
            PublicNoteControler.addPublicNote(new List<Id>(publicNoteTaskIds));
            
            // Otherwise, if the publicNoteTasks list is not empty, call the method to add public notes using the updated tasks
        } else if (!INS_Utils.isEmpty(publicNoteTasks)) {
            PublicNoteControler pbcon = new PublicNoteControler();       
            pbcon.addPublicNote(publicNoteTasks);
        }
        // End Changes US-61442 & US-65998
    }
}