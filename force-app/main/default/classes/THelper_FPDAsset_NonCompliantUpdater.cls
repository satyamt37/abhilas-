/*
    @Author Thomas McCoy

    Part of the FPDAsset Trigger Modernization
    Class runs in two contexts, after inserts and after updates.
    Updates check for recursion on a record.
    Class checks the non compliant field on an asset.
    Then updates the connected account and contract accordingly. 
*/
public with sharing class THelper_FPDAsset_NonCompliantUpdater implements TriggerAction.AfterInsert, TriggerAction.AfterUpdate {
    public void afterInsert(List<Asset__c> newList) {
        System.debug('Asset Trigger Modernization -- THelper_FPDAsset_NonCompliantUpdater -- After Insert');
        updateNonCompliant(newList, null);
    }

    public void afterUpdate(List<Asset__c> newList, List<Asset__c> oldList) {
        System.debug('Asset Trigger Modernization -- THelper_FPDAsset_NonCompliantUpdater -- After Update');
        List<Asset__c> nonRecList = new List<Asset__c>();
        for (Asset__c a : newList) {
            if(TriggerBase.idToNumberOfTimesSeenAfterUpdate.get(a.id) != 1) {
                System.debug('THelper_FPDAsset_NonCompliantUpdater Recursion Record ' + a.id);
            } else {
                nonRecList.add(a);
            }
        }
        updateNonCompliant(nonRecList, oldList);
    }

    public void updateNonCompliant(List<Asset__c> newList, List<Asset__c> oldList) {
        List<Account> accList = new List<Account>();
        List<Contract_c__c> conList = new List<Contract_c__c>();
        List<Id> accIds = new List<Id>();
        List<Id> conIds = new List<Id>();
        Map<ID, Asset__c> oldMap = new Map<ID, Asset__c>();
        if(Trigger.isUpdate) oldMap = new Map<ID, Asset__c>(oldList);

        for (Asset__c a : newList) {
            if (a.Non_Compliant__c == false) continue;
            if (Trigger.isUpdate) { // Need to filter out inserts for this check. 
                if (oldMap.get(a.id).Non_Compliant__c == true) continue;
            }

            conIds.add(a.Contract_Number__c);
            accIds.add(a.Account__c);
        }

        for(Contract_c__c c : [SELECT id, Non_Compliant__c FROM Contract_c__c WHERE id in :conIds]) {
            c.Non_Compliant__c = true;
            conList.add(c);
        }

        for(Account a : [SELECT id, Non_Compliant__c FROM Account WHERE id in :accIds]) {
            a.Non_Compliant__c = true; 
            acclist.add(a);
        }

        update as user conList;
        update as user accList;
    }
}