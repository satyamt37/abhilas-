/*
    @Author Thomas McCoy
    Security Breakfix for MCF team. 
    Runs after updates, checks if the lookup account has changed.
    If yes, delete the sharing rules. 
*/
public with sharing class THelper_CNTR_SharingUpdater implements TriggerAction.AfterUpdate{
    public void afterUpdate(List<Contract_c__c> newList, List<Contract_c__c> oldList) 
    {
        System.debug('Contract Trigger Modernization -- THelper_CNTR_SharingUpdater');

        // List for non recursion records to still run for trigger. 
        List<Contract_c__c> nonRecList = new List<Contract_c__c>();
        Map<Id, Contract_c__c> oldMap = new Map<Id,Contract_c__c>(oldList);
        List<Contract_c__Share> shareList = new List<Contract_c__Share>();

        // Recursion prevention (a little inefficient, but consistent between classes)
        for (Contract_c__c c : newList) {
            if(TriggerBase.idToNumberOfTimesSeenAfterUpdate.get(c.id) != 1) {
                System.debug('THelper_CNTR_SharingUpdater Recursion Record ' + c.id);
            } else {
                if (c.Account__c != oldMap.get(c.id).Account__c) nonRecList.add(c); // verify account lookup has changed. 
            }
        }

        if(nonRecList.isEmpty()) return;

        List<Id> ids = new List<Id>();

        for (Contract_c__c c : nonRecList) {
            ids.add(c.id);
        }
        
        shareList.addAll([SELECT id FROM Contract_c__Share WHERE ParentId in :ids and RowCause = 'Manual' WITH User_mode]);
        
        if (shareList.isEmpty()) return;
        delete as user shareList;
    }
}