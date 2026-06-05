/*
    Class added during Contract trigger modernization.
    Replaces Old AccountSyndicationUpdater class.
    Logic is unchanged, but is fit into the new framework
    -Thomas McCoy 
*/

public with sharing class THelper_CNTR_AccountSyndicationUpdater implements TriggerAction.AfterUpdate {
    //changes are added by medar. to check the syndicated check box on account if it has any syndicated contracts.
   
    public void afterUpdate(List<Contract_c__c> newList, List<Contract_c__c> oldList) 
    {
        System.debug('Contract Trigger Modernization -- THelper_CNTR_AccountSyndicationUpdater');

        if(!Schema.SObjectType.Contract_c__c.fields.Syndicated__c.isAccessible()) return;
        if(!Schema.SObjectType.Account.fields.Syndicated__c.isUpdateable()) return;

        // List for non recursion records to still run for trigger. 
        List<Contract_c__c> nonRecList = new List<Contract_c__c>();

        // Recursion prevention (a little inefficient, but consistent between classes)
        for (Contract_c__c c : newList) {
            if(TriggerBase.idToNumberOfTimesSeenAfterUpdate.get(c.id) != 1) {
                System.debug('THelper_CNTR_AccountSyndicationUpdater Recursion Record ' + c.id);
            } else {
                nonRecList.add(c);
            }
        }

        if(nonRecList.isEmpty()) return;

        List<Contract_c__c> newContracts = THelper_CNTR_Utilities.ignoreNewCvaContracts(nonRecList);

        updateAccounts(newContracts);
    }

    @TestVisible
    private static void updateAccounts(List<Contract_c__c> contracts) {
        List<Contract_c__c> syndicatedContracts = [
            SELECT ID, Account__r.Syndicated__c, Syndicated__c
            FROM Contract_c__c
            WHERE ID IN :contracts
            AND Syndicated__c = TRUE
            WITH User_mode
        ];

        Set<Id> accountIds = new Set<Id>();
        for (Contract_c__c contract : syndicatedContracts) {
            accountIds.add(contract.Account__c);
        }
        
        List<Account> syndicatedAccounts = [
            SELECT ID, Syndicated__c
            FROM Account
            WHERE Id IN :accountIds
            WITH User_mode
        ];
        
        for (Account account : syndicatedAccounts) {
            account.Syndicated__c = true;
        }

        update as user syndicatedAccounts;
    }
}