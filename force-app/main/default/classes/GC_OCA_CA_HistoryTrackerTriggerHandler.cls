public with sharing class GC_OCA_CA_HistoryTrackerTriggerHandler {
    public static Boolean EXECUTE_CALLOUT_ONCE = false;
    public static void getHistoryTrackerList(List < OCA_Call_History_Tracker__c > callHistoryTrackerList, Map < Id, OCA_Call_History_Tracker__c > triggerOldMap) {
        if(callHistoryTrackerList.size()>1 || EXECUTE_CALLOUT_ONCE == true) { // Adding flag to stop recursion
            return; 
        }
        system.debug('triggerOldMap abc' + triggerOldMap);
        try {
            Set<Id> ocaIdSet = new Set<Id> ();
      //      List<ID> ocaIds = new List<ID>();
    //Scroll through new owner records
    for (OCA_Call_History_Tracker__c historyTrackerObj : callHistoryTrackerList) {

      //check for actual change in Owner Signed we don't need if the value hasn't changed
            if (!String.isblank(historyTrackerObj.Status__c)){
      //if (historyTrackerObj.Status__c && !triggerOldMap.get(historyTrackerObj.Id).Status__c)
            ocaIdSet.add(historyTrackerObj.Online_Credit_Application__c);
          system.debug('ocaIdSet in history'+ocaIdSet);
    }
    }
    List<OCA_Call_History_Tracker__c> callHistoryTracker = [Select Id,Status__c ,Online_Credit_Application__c From OCA_Call_History_Tracker__c where Online_Credit_Application__c =: ocaIdSet and Online_Credit_Application__r.Callouts_Incomplete__c = true WITH SECURITY_ENFORCED];
    // List<OCA_Call_History_Tracker__c> callHistoryTracker = [Select Id,Status__c ,Online_Credit_Application__c From OCA_Call_History_Tracker__c where Online_Credit_Application__c =: ocaIdSet];
   Map<Id, OCA_Call_History_Tracker__c> mapCallHistory = new Map<Id, OCA_Call_History_Tracker__c>(callHistoryTracker);
    // system.debug('callHistoryTrackerList size==' + callHistoryTrackerList.size());
   // system.debug('callHistoryTrackerList==' + callHistoryTrackerList);
    for (OCA_Call_History_Tracker__c historyTrackerObj : callHistoryTrackerList) {
        Sobject oldTrackerObj = triggerOldMap.get(historyTrackerObj.Id);
        system.debug('old value of status 1' + triggerOldMap.get(historyTrackerObj.Id));
     //   system.debug('old value of status 1' + triggerOldMap.get(historyTrackerObj.Id).Status__c);
        if(mapCallHistory.containsKey(oldTrackerObj.Id))   {
      //  system.debug('In for loop');
        system.debug('new value of status' + historyTrackerObj.Id);

        if(historyTrackerObj.Status__c != null && triggerOldMap.get(historyTrackerObj.Id).Status__c != null && 
         historyTrackerObj.Status__c != triggerOldMap.get(historyTrackerObj.Id).Status__c && historyTrackerObj.Status__c == 'Completed' ){
           // EXECUTE_CALLOUT_ONCE = true;
          // GC_OCA_Utils.performCatCardCalloutAsync(historyTrackerObj.Online_Credit_Application__c);

        List<OCA_Call_History_Tracker__c> trackerList = GC_OCA_Utils.getOcaTrackerList(historyTrackerObj.Online_Credit_Application__c);
        if(trackerList.size() == 0){
           
                 system.debug('in if trackerList new');
                 EXECUTE_CALLOUT_ONCE = true;
                 System.enqueueJob(new GC_OCA_ScheduleSubmitCallout(historyTrackerObj.Online_Credit_Application__c)); 
            
            }  
            
          
        }
    }
        
    }
}
    catch (Exception e){
        system.debug('Error at '+e.getMessage()+' at line '+e.getStackTraceString());
    }
}
    }