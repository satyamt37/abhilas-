/*
    Class added during Contract trigger modernization.
    Was oringinally isolated code inside the CNTR handler. ( ALM 3483 )
    Logic is unchanged, but is fit into the new framework
    -Thomas McCoy 
*/
public with sharing class THelper_CNTR_AppliedAmountUpdater implements TriggerAction.BeforeUpdate {    
    public void beforeUpdate(List<Contract_c__c> newList, List<Contract_c__c> oldList) 
    {
        System.debug('Contract Trigger Modernization -- THelper_CNTR_AppliedAmountUpdater');

        List<Contract_c__c> nonRecList = new List<Contract_c__c>();

        // Recursion prevention (a little inefficient, but consistent between classes)
        for (Contract_c__c c : newList) {
            if(TriggerBase.idToNumberOfTimesSeenBeforeUpdate.get(c.id) != 1) {
                System.debug('THelper_CNTR_AppliedAmountUpdater Recursion Record ' + c.id);
            } else {
                nonRecList.add(c);
            }
        }

        if(nonRecList.isEmpty()) return;

        Map<ID, Contract_c__c> mapOfContractOld = new Map<ID, Contract_c__c>(oldList);
        for(Contract_c__c c : nonRecList) {
            if(c.Sum_Of_Applied_Negative_Amount__c != mapOfContractOld.get(c.Id).Sum_Of_Applied_Negative_Amount__c || 
               c.Account__c != mapOfContractOld.get(c.Id).Account__c ) {
                   c.Updated_Applied_Amount__c = true;
            }
        }
    }
}