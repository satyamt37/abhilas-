public class THelper_Case_ContractFlagUpdater implements TriggerAction.AfterUpdate  {
@TestVisible
    private static Q.Filter creditToCashType = Q.schemaField(Schema.Case.Type)
        .isEqualTo('Credit to Cash');

    public void afterUpdate( List<SObject> newList, List<SObject> oldList) {

            updateObjects(
                (List<Case>)newList
            );
    }

    private static Map<String, List<Schema.SObjectField>> contractFieldsByCaseType =
        new Map<String, List<Schema.SObjectField>> {
              'Contract Modification' => new List<Schema.SObjectField> {
                  Schema.Contract_c__c.Mod_Flag__c
              },
                            'Default' => new List<Schema.SObjectField> {
                                Schema.Contract_c__c.Default_Flag__c
                            },
                       'Legal Action' => new List<Schema.SObjectField> {
                           Schema.Contract_c__c.Legal_Case_Open__c
                        },
                       'Repossession' => new List<Schema.SObjectField> {
                           Schema.Contract_c__c.Repossession__c,
                           Schema.Contract_c__c.Repo_Case_Open__c
                       },
            'Unapplied Suspense Item' => new List<Schema.SObjectField> {
                Schema.Contract_c__c.Unapplied_Suspense__c
            }
        };

    public static void updateObjects(List<Case> cases) {
        List<Case> relevantCases = Q.selectFrom(cases)
            .matching(QFilters.except(creditToCashType));

        if (relevantCases.isEmpty()) {
            return;
        }

        List<Case> casesWithContractInfo = new List<Case>([
            SELECT
                ID,
                CaseNumber,
                IsClosed,
                Type,
                (
                    SELECT
                        Contract__r.ID,
                        Contract__r.Default_Flag__c,
                        Contract__r.Mod_Flag__c,
                        Contract__r.Legal_Case_Open__c,
                        Contract__r.Repossession__c,
                        Contract__r.Repo_Case_Open__c
                    FROM CaseContracts__r
                )
            FROM Case
            WHERE ID IN :relevantCases
            AND Type IN :contractFieldsByCaseType.keySet()
        ]);

        if (casesWithContractInfo.isEmpty()) {
            return;
        }

        Set<ID> contractIds = new Set<ID>();
        Map<ID, List<Contract_c__c>> contractsByCaseId = new Map<ID, List<Contract_c__c>>();

        for (Case c : casesWithContractInfo) {
            List<Contract_c__c> contracts = new List<Contract_c__c>();
            for (CaseContract__c caseContract : c.CaseContracts__r) {
                contractIds.add(caseContract.Contract__r.ID);
                contracts.add(caseContract.Contract__r);
            }

            contractsByCaseId.put(c.ID, contracts);
        }

        Map<ID, Contract_c__c> contractsByIdWithCases = new Map<ID, Contract_c__c> ([
            SELECT
                ID,
                Name,
                Default_Flag__c,
                Legal_Case_Open__c,
                Mod_Flag__c,
                Repossession__c,
                Repo_Case_Open__c,
                (
                    SELECT
                        Case__r.IsClosed,
                        Case__r.Type
                    FROM CaseContracts__r
                    WHERE Case__r.Type IN :contractFieldsByCaseType.keySet()
                )
            FROM Contract_c__c
            WHERE ID IN :contractIds
        ]);

        Map<Id, Contract_c__c> contractsToUpdateMap = new Map<Id, Contract_c__c>();
        for (Case c : casesWithContractInfo) {
            List<Contract_c__c> contracts = contractsByCaseId.get(c.ID);
            for (Contract_c__c tmp : contracts) {
                Contract_c__c currentContract = contractsByIdWithCases.get(tmp.ID);
                List<CaseContract__c> allCaseContracts = currentContract.CaseContracts__r;

                // We only care about CaseContracts with the same type
                // as the case we're currently looking at

                // If any of the contract's related cases are closed,
                // set the corresponding field to false;
                // otherwise, set it to true

                // WORKAROUND: It would be nice to use Q here,
                // but it can't check schema fields more than one level deep
                Boolean fieldValue = false;
                for (CaseContract__c caseContract : allCaseContracts) {
                    if (caseContract.Case__r.Type != c.Type) {
                        continue;
                    }

                    if (caseContract.Case__r.IsClosed == false) {
                        fieldValue = true;
                        break;
                    }
                }
                
                // We only queried for cases with types matching one of the keys in
                // contractFieldsByCaseType; thus, case.Type should always exist in
                // contractFieldsByCaseType and this variable should never be null
                for (Schema.SObjectField contractField : contractFieldsByCaseType.get(c.Type)) {
                    currentContract.put(contractField, fieldValue);
                }
                
                contractsToUpdateMap.put(currentContract.Id, currentContract);
            }
        }

        if (contractsToUpdateMap.isEmpty()) {
            return;
        }

        update contractsToUpdateMap.values();
    }
}