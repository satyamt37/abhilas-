public class THelper_Case_ContractCollxnStatusUpdater implements TriggerAction.AfterUpdate {


    public void afterUpdate( List<SObject> newList, List<SObject> oldList) {

        Map<Id,Case> oldCasesMap  =  new Map<Id,Case>();
    
          for (SObject variable : oldList) {
            oldCasesMap.put(variable.Id, (Case)variable);
          }
    
          updateObjects(
                (List<Case>)newList,
                oldCasesMap
            );
        }


    public static Boolean recursivecheck = true;
    private static final ID collectionCaseRecordTypeId =
        UtilityCRMService.getRecordTypeBySobjAndDevNameBtn(
            'Case',
            'Collections'
        );

    private static final Q.Filter isCollectionType = QFilters.allOf(new List<Q.Filter> {
        Q.schemaField(Schema.Case.RecordTypeId).isEqualTo(collectionCaseRecordTypeId),
        Q.schemaField(Schema.Case.Type).isEqualTo('Collections')
    });
    
    @TestVisible
    private static Q.Filter isOpenUnappliedSuspense = QFilters.allOf(new List<Q.Filter> {
        Q.schemaField(Schema.Case.Type).isEqualTo('Unapplied Suspense Item'),
        Q.schemaField(Schema.Case.IsClosed).isEqualTo(false)
    });

    @TestVisible
    private static Q.Filter isClosingCollections = QFilters.allOf(new List<Q.Filter> {
        isCollectionType,
        Q.schemaField(Schema.Case.IsClosed).isChangingTo(true)
    });

    @TestVisible
    private static Q.Filter isReopeningCollections = QFilters.allOf(new List<Q.Filter> {
        isCollectionType,
        Q.schemaField(Schema.Case.IsClosed).isChangingTo(false)
    });

    public static void updateObjects(List<Case> newCases, Map<ID, Case> oldCasesById) {
        List<Contract_c__c> contractsToUpdate = new List<Contract_c__c>();

        // For collections cases that are closing,
        // check Collection_Case_Open__c on their related contracts;
        // set the field's value to false (if not set to false already)
        List<Case> closing = Q.selectFrom(newCases, oldCasesById)
            .matching(isClosingCollections);
        contractsToUpdate.addAll(
            setCollectionFlagOnContracts(closing, false)
        );

        // For collections cases that are re-opening,
        // check Collection_Case_Open__c on their related contracts;
        // set the field's value to true (if not set to true already)
        List<Case> reopening = Q.selectFrom(newCases, oldCasesById)
            .matching(isReopeningCollections);
        contractsToUpdate.addAll(
            setCollectionFlagOnContracts(reopening, true)
        );

        // For open unapplied suspense cases,
        // check Unapplied_Suspense__c on their related contracts;
        // set the field's value to true (if not set to true already)
        List<Case> unappliedSuspense = Q.selectFrom(newCases)
            .matching(isOpenUnappliedSuspense);
        contractsToUpdate.addAll(
            setUnappliedSuspenseFlagOnContracts(unappliedSuspense)
        );

        if (contractsToUpdate.isEmpty()) {
            return;
        }

        update contractsToUpdate;

        // For collection cases that are closing,
        // set related Contract_c__c.Collection_Case_Open__c = true if not already;
        // for cases that are re-opening, set it to false if not already

        // For unapplied suspense cases that are open,
        // set related Contract_c__c.Unapplied_Suspense__c = false if not already
    }

    private static List<Contract_c__c> setCollectionFlagOnContracts(
        List<Case> cases,
        Boolean flagValue
    ) {
        List<Contract_c__c> contracts = getContracts(cases);

        List<Contract_c__c> toUpdate = new List<Contract_c__c>();
        for (Contract_c__c contract : contracts) {
            if (contract.Collection_Case_Open__c == flagValue) {
                continue;
            }

            contract.Collection_Case_Open__c = flagValue;
            toUpdate.add(contract);
        }

        return toUpdate;
    }

    private static List<Contract_c__c> setUnappliedSuspenseFlagOnContracts(
        List<Case> cases
    ) {
        List<Contract_c__c> contracts = getContracts(cases);

        List<Contract_c__c> toUpdate = new List<Contract_c__c>();
        for (Contract_c__c contract : contracts) {
            if (contract.Unapplied_Suspense__c == true) {
                continue;
            }

            contract.Unapplied_Suspense__c = true;
            toUpdate.add(contract);
        }

        return toUpdate;
    }

    private static List<Contract_c__c> getContracts(List<Case> cases) {
        List<CaseContract__c> caseContracts = [
            SELECT Contract__c
            FROM CaseContract__c
            WHERE Case__c IN :cases
        ];
        Set<ID> contractIds = new Set<ID>();
        for (CaseContract__c caseContract : caseContracts) {
            contractIds.add(caseContract.Contract__c);
        }

        return new List<Contract_c__c>([
            SELECT
                ID,
                Collection_Case_Open__c,
                Unapplied_Suspense__c
            FROM Contract_c__c
            WHERE ID IN :contractIds
        ]);
    }
}