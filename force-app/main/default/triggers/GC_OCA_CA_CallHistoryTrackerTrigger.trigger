trigger GC_OCA_CA_CallHistoryTrackerTrigger on OCA_Call_History_Tracker__c (after update) {
    if(Trigger.isAfter && Trigger.isUpdate) {
   
        System.debug('in trigger.update: calling - GC_OCA_CA_HistoryTrackerTriggerHandler.getHistoryTrackerList');
        GC_OCA_CA_HistoryTrackerTriggerHandler.getHistoryTrackerList(Trigger.new, Trigger.oldMap);
   
  }
}