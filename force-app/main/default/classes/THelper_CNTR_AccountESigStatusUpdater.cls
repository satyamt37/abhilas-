/*
    Class added during Contract trigger modernization.
    Replaces Old AccountESigStatusUpdater class.
    Logic is unchanged, but is fit into the new framework
    -Thomas McCoy 
*/

// If a contract's E-Signature status is changed,
// update the E-Signature status of its parent
// Account object if necessary, to reflect whether
// the Account has E-Signature contracts or not.
//
// Case 1: Contract.E_Signature__c = true
// Behavior: Account.E_Signature__c is updated to true if not true already
//
// Case 2: Contract.E_Signature__c = false
// Behavior: Check Account to see how many E-Signature contracts it has;
//           if none, Account.E_Signature__c is updated to false
//           if not false already
public with sharing class THelper_CNTR_AccountESigStatusUpdater implements TriggerAction.AfterUpdate {
    private static Logger logger = new Logger(THelper_CNTR_AccountESigStatusUpdater.class);

    public void afterUpdate(List<Contract_c__c> newList, List<Contract_c__c> oldList) 
    {
        System.debug('Contract Trigger Modernization -- THelper_CNTR_AccountESigStatusUpdater');

        // List for non recursion records to still run for trigger. 
        List<Contract_c__c> nonRecList = new List<Contract_c__c>();

        // Recursion prevention (a little inefficient, but consistent between classes)
        for (Contract_c__c c : newList) {
            if(TriggerBase.idToNumberOfTimesSeenAfterUpdate.get(c.id) != 1) {
                System.debug('THelper_CNTR_AccountESigStatusUpdater Recursion Record ' + c.id);
                return;
            } else {
                nonRecList.add(c);
            }
        }

        if(nonRecList.isEmpty()) return;

        List<Contract_c__c> newContracts = THelper_CNTR_Utilities.ignoreNewCvaContracts(nonRecList);

        Map<ID, Contract_c__c> oldMap = new Map<ID, Contract_c__c>(oldList);
        Map<ID, Contract_c__c> oldContractsById = THelper_CNTR_Utilities.ignoreOldCvaContracts(oldMap);

        updateStatuses(newContracts, oldContractsById);
    }

    @TestVisible
    private static void updateStatuses(
        List<Contract_c__c> newContracts,
        Map<ID, Contract_c__c> oldContractsById
    ) {
        List<Contract_c__c> changingESignatureStatuses =
            getChangingESignatureStatuses(newContracts, oldContractsById);
        if (changingESignatureStatuses.isEmpty()) {
            logger.info(
                'No changes to E_Signature__c on any of ' +
                newContracts.size() + ' account(s). Exiting ...'
            );
            return;
        }

        List<Account> contractAccounts = getParentAccounts(changingESignatureStatuses);

        List<Account> accountsToUpdate = new List<Account>();
        for (Account a : contractAccounts) {
            if (
                a.E_Signature__c == true &&
                !hasESignatureContracts(a)
            ) {
                a.E_Signature__c = false;
                accountsToUpdate.add(a);
            } else if (
                a.E_Signature__c == false &&
                hasESignatureContracts(a)
            ) {
                a.E_Signature__c = true;
                accountsToUpdate.add(a);
            }
        }

        if (accountsToUpdate.isEmpty()) {
            logger.info(
                'All ' + contractAccounts.size() + ' account(s) already have ' +
                'correct E_Signature__c values.'
            );
        } else {
            logger.info(
                'Updating E_Signature__c value for ' + accountsToUpdate.size() +
                ' out of ' + contractAccounts.size() + ' account(s) ...'
            );
			if(Schema.SObjectType.Account.isUpdateable()){
                SObjectAccessDecision securityDecision = Security.stripInaccessible(AccessType.UPDATABLE, accountsToUpdate);
                update securityDecision.getRecords();
            }
        }
    }

    private static List<Contract_c__c> getChangingESignatureStatuses(
        List<Contract_c__c> newContracts,
        Map<ID, Contract_c__c> oldContractsById
    ) {
        List<Contract_c__c> results = new List<Contract_c__c>();
        for (Contract_c__c newContract : newContracts) {
            Contract_c__c oldContract = oldContractsById.get(newContract.ID);

            if (newContract.E_Signature__c != oldContract.E_Signature__c) {
                results.add(newContract);
            }
        }

        logger.debug(
            'Found ' + results.size() + ' out of ' + newContracts.size() +
            ' contract(s) with changing E_Signature__c values.'
        );

        return results;
    }

    private static List<Account> getParentAccounts(List<Contract_c__c> contracts) {
        Set<ID> accountIds = new Set<ID>();
        for (Contract_c__c contract : contracts) {
            // Assumption: contracts are guaranteed
            // to have a valid, non-null account ID
            accountIds.add(contract.Account__c);
        }

        return [
            SELECT
                ID,
                E_Signature__c,
                (
                    SELECT ID, E_Signature__c
                    FROM Contracts__r
                )
            FROM Account
            WHERE ID IN :accountIds
            WITH User_mode
        ];
    }

    private static Boolean hasESignatureContracts(Account a) {
        Boolean result = false;
        for (Contract_c__c contract : a.Contracts__r) {
            if (contract.E_Signature__c == true) {
                result = true;
                break;
            }
        }

        return result;
    }
}