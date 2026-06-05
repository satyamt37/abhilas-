public with sharing class THelper_Case_DeleteUnusedKCPs implements TriggerAction.AfterUpdate{
    public void afterUpdate(List<Case> newList, List<Case> oldList) {
        List<Case> cList = new List<Case>();
        Map<Id, Case> oldMap = new Map<Id, Case>(oldList);

        for (Case c : newList) {
            if (TriggerBase.idToNumberOfTimesSeenAfterUpdate.get(c.id) != 1) {
                System.debug('THelper_Case_DeleteUnusedKCPs Recursion Record ' + c.id);
            } else if (c.IsClosed == true && oldMap.get(c.id).IsClosed == false) { // check for case that is being closed
                cList.add(c);
            }
        }
        if (cList.isEmpty()) return;
        Map<Id, Case> cMap = new Map<Id, Case>(cList);
        
        // Get KCPs
        List<KCP_Activities__c> kcpList = new List<KCP_Activities__c>([
            SELECT id, Actual_Start__c, Actual_Completion__c
            FROM KCP_Activities__c
            WHERE Case__c in :cMap.keyset()
            AND (Actual_Start__c = null OR Actual_Completion__c = null)
            WITH User_mode
        ]);
		
        // Can't run as user
        //delete kcpList;
        System.enqueueJob(new AsyncDelete(kcpList));
    }
    public class AsyncDelete implements Queueable {
        public List<KCP_Activities__c> kcplist;
        public AsyncDelete(List<KCP_Activities__c> kcplist) {
            this.kcpList = kcplist;
        }
    
        public void execute(QueueableContext context) {
            delete kcplist;
        }
    }
}