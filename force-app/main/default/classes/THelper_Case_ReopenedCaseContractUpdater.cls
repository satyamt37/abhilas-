public class THelper_Case_ReopenedCaseContractUpdater implements TriggerAction.afterUpdate{
    
    public static Boolean recursivecheck = true;
    private static final Map<String, Schema.SObjectField> contractFieldsByCaseType =
        new Map<String, Schema.SObjectField> {
              'Contract Modification' => Schema.Contract_c__c.Mod_Flag__c,
                       'Repossession' => Schema.Contract_c__c.Repossession__c,
                       'Legal Action' => Schema.Contract_c__c.Legal_Case_Open__c,
                            'Default' => Schema.Contract_c__c.Default_Flag__c,
            'Unapplied Suspense Item' => Schema.Contract_c__c.Unapplied_Suspense__c
        };

    @TestVisible
    private static Q.Filter reopening = QFilters.allOf(new List<Q.Filter> {
        Q.schemaField(Schema.Case.IsClosed).isChanging(),
        Q.schemaField(Schema.Case.IsClosed).isEqualTo(false),
        Q.schemaField(Schema.Case.Type).isOneOf(new List<String> {
            'Contract Modification',
            'Repossession',
            'Legal Action',
            'Default'
        })
    });

    public static void updateObjects(List<Case> newCases, Map<ID, Case> oldCasesById) {
        List<Case> reopeningCases = Q.selectFrom(newCases, oldCasesById)
            .matching(reopening);
        if (reopeningCases.isEmpty()) {
            return;
        }

        Map<ID, List<Contract_c__c>> contractsByCaseId =
            getContractsByCaseId(reopeningCases);
        
        List<Contract_c__c> contractsToUpdate = new List<Contract_c__c>(); 
        for (Case c : reopeningCases) {
            Schema.SObjectField fieldToSet = contractFieldsByCaseType.get(c.Type);
            if (fieldToSet == null) {
                continue;
            }

            List<Contract_c__c> caseContracts = contractsByCaseId.get(c.ID);
            for (Contract_c__c contract : caseContracts) {
                contract.put(fieldToSet, true);
                contractsToUpdate.add(contract);
            }
        }

        if (contractsToUpdate.isEmpty()) {
            return;
        }

        update contractsToUpdate;
    }

    private static Map<ID, List<Contract_c__c>> getContractsByCaseId(List<Case> cases) {
        List<Case> casesWithContracts = [
            SELECT
                ID,
                (
                    SELECT
                        Contract__r.ID,
                        Contract__r.Mod_Flag__c,
                        Contract__r.Default_Flag__c,
                        Contract__r.Unapplied_Suspense__c,
                        Contract__r.Repossession__c,
                        Contract__r.Legal__c,
                        Contract__r.Legal_Case_Open__c
                    FROM CaseContracts__r
                )
            FROM Case
            WHERE ID IN :cases
        ];

        Map<ID, List<Contract_c__c>> contractsByCaseId =
            new Map<ID, List<Contract_c__c>>();
        for (Case c : casesWithContracts) {
            if (!contractsByCaseId.containsKey(c.ID)) {
                contractsByCaseId.put(c.ID, new List<Contract_c__c>());
            }

            for (CaseContract__c caseContract : c.CaseContracts__r) {
                contractsByCaseId.get(c.ID).add(caseContract.Contract__r);
            }
        }

        return contractsByCaseId;
    }
    public void afterUpdate( List<SObject> newList, List<SObject> oldList) {
        Map<Id,Case> oldCasesMap  =  new Map<Id,Case>();
		for (SObject variable : oldList) {
            oldCasesMap.put(variable.Id, (Case)variable);
          }
    
          updateObjects((List<Case>)newList,
                oldCasesMap
            );
        }
}