public class THelper_Case_PastDueContractUpdater implements TriggerAction.afterInsert{
    private static final ID collectionCaseContractRecordTypeId =
        UtilityCRMService.getRecordTypeBySobjAndDevNameBtn(
            'CaseContract__c',
            'Collection_Contracts'
        );

    @TestVisible
    private static Q.Filter openCollections = QFilters.allOf(new List<Q.Filter> {
        Q.schemaField(Schema.Case.Status).isEqualTo('Open'),
        Q.schemaField(Schema.Case.Type).isEqualTo('Collections')
    });

    public static void updateObjects(List<Case> cases) {
        List<Case> openCollectionsCases = Q.selectFrom(cases)
            .matching(openCollections);
        if (openCollectionsCases.isEmpty()) {
            return;
        }

        Map<ID, List<Case>> casesByAccountId = new Map<ID, List<Case>>();
        for (Case c : openCollectionsCases) {
            if (!casesByAccountId.containsKey(c.AccountId)) {
                casesByAccountId.put(c.AccountId, new List<Case>());
            }

            casesByAccountId.get(c.AccountId).add(c);
        }

        Set<ID> accountIds = new Set<ID>(casesByAccountId.keySet());
        List<Account> collectionAccounts = [
            SELECT
                ID,
                Name,
                (
                    SELECT
                        ID,
                        Reportable_Collection_Status__c,
                        Active_Assets__c,
                        Next_Due_Date__c,
                        Balance_Remaining__c,
                        Past_Due_Total__c,
                        Collection_Case_Open__c
                    FROM Contracts__r
                    WHERE Reportable_Collection_Status__c = 'Past Due'
                    AND Active_Assets__c > 0
                )
            FROM Account
            WHERE ID IN :accountIds
        ];

        List<CaseContract__c> caseContractsToCreate = new List<CaseContract__c>();
        List<Contract_c__c> contractsToUpdate = new List<Contract_c__c>();
        for (Account a : collectionAccounts) {
            List<Case> accountCollectionCases = casesByAccountId.get(a.ID);
            if (accountCollectionCases == null) {
                continue;
            }

            List<Contract_c__c> pastDueContracts = a.Contracts__r;

            for (Case c : accountCollectionCases) {
                for (Contract_c__c contract : pastDueContracts) {
                    if (!contract.Collection_Case_Open__c) {
                        contract.Collection_Case_Open__c = true;
                        contractsToUpdate.add(contract);
                    }

                    caseContractsToCreate.add(new CaseContract__c(
                                Active_Assets__c = contract.Active_Assets__c,
                            Balance_Remaining__c = contract.Balance_Remaining__c,
                                         Case__c = c.Id,
                                     Contract__c = contract.Id,
                                Next_Due_Date__c = contract.Next_Due_Date__c,
                                    RecordTypeId = collectionCaseContractRecordTypeId,
                        Total_Past_Due_Amount__c = contract.Past_Due_Total__c,
                                Unique_Number__c = String.valueOf(contract.ID) +
                                                   String.valueOf(c.ID)
                    ));
                }
            }
        }

        if (!caseContractsToCreate.isEmpty()) {
            insert caseContractsToCreate;
        }

        if (!contractsToUpdate.isEmpty()) {
            update contractsToUpdate;
        }

    
    }
public void afterInsert (List<SObject> newList){
    updateObjects((List<Case>)newList);
    }
}