public class THelper_Case_RepoLegalFlagUpdater implements TriggerAction.beforeUpdate{
    @TestVisible
    private static Q.Filter closingOrCancelling = QFilters.allOf(new List<Q.Filter> {
        Q.schemaField(Schema.Case.Status).isChanging(),
        Q.schemaField(Schema.Case.AccountID).isNotNull(),
        Q.schemaField(Schema.Case.Status).isOneOf(new List<String> {
            'Closed',
            'Closed - First Call',
            'Cancelled'
        })
    });

    @TestVisible
    private static Q.Filter repossessionType = QFilters.allOf(new List<Q.Filter> {
        closingOrCancelling,
        Q.schemaField(Schema.Case.Type).isEqualTo('Repossession')
    });
    
    @TestVisible
    private static Q.Filter legalType = QFilters.allOf(new List<Q.Filter> {
        closingOrCancelling,
        Q.schemaField(Schema.Case.Type).isEqualTo('Legal')
    });

    public static void updateObjects(
        List<Case> newCases,
        Map<ID, Case> oldCasesById
    ) {
        List<Contract_c__c> contractsToUpdate = new List<Contract_c__c>();
        List<Asset__c> assetsToUpdate = new List<Asset__c>();
        List<Account> accountsToUpdate = new List<Account>();

        // Update items on repossession cases
        List<Case> repossessionCases = Q.selectFrom(newCases, oldCasesById)
            .matching(repossessionType);
        contractsToUpdate.addAll(
            unsetContractRepoFlag(repossessionCases)
        );
        assetsToUpdate.addAll(
            unsetAssetRepoFlag(repossessionCases)
        );
        accountsToUpdate.addAll(
            unsetAccountRepoFlag(repossessionCases)
        );
        
        // Update items on legal cases
        List<Case> legalCases = Q.selectFrom(newCases, oldCasesById)
            .matching(legalType);
        contractsToUpdate.addAll(
            unsetContractLegalFlag(legalCases)
        );
        assetsToUpdate.addAll(
            unsetAssetLegalFlag(legalCases)
        );
        accountsToUpdate.addAll(
            unsetAccountLegalFlag(legalCases)
        );

        // Commit changes, if any
        if (!contractsToUpdate.isEmpty()) {
            update contractsToUpdate;
        }

        if (!assetsToUpdate.isEmpty()) {
            update assetsToUpdate;
        }

        if (!accountsToUpdate.isEmpty()) {
            update accountsToUpdate;
        }
    }

    private static List<Contract_c__c> unsetContractRepoFlag(List<Case> cases) {
        List<Contract_c__c> contracts = getContracts(cases);
        for (Contract_c__c c : contracts) {
            c.Repossession__c = false;
        }

        return contracts;
    }

    private static List<Asset__c> unsetAssetRepoFlag(List<Case> cases) {
        List<Asset__c> assets = getAssets(cases);
        for (Asset__c a : assets) {
            a.Repo_Case_Open__c = false;
            a.Repossession__c = false;
        }

        return assets;
    }

    private static List<Account> unsetAccountRepoFlag(List<Case> cases) {
        List<Account> accounts = getAccounts(cases);
        for (Account a : accounts) {
            a.Repossession__c = false;
        }

        return accounts;
    }

    private static List<Contract_c__c> unsetContractLegalFlag(List<Case> cases) {
        List<Contract_c__c> contracts = getContracts(cases);
        for (Contract_c__c c : contracts) {
            c.Legal__c = false;
        }

        return contracts;
    }

    private static List<Asset__c> unsetAssetLegalFlag(List<Case> cases) {
        List<Asset__c> assets = getAssets(cases);
        for (Asset__c a : assets) {
            a.Legal_Flag__c = false;
        }

        return assets;
    }

    private static List<Account> unsetAccountLegalFlag(List<Case> cases) {
        List<Account> accounts = getAccounts(cases);
        for (Account a : accounts) {
            a.Legal__c = false;
        }

        return accounts;
    }

    private static List<Contract_c__c> getContracts(List<Case> cases) {
        Set<ID> caseIds = new Map<ID, Case>(cases).keySet();

        Set<ID> contractIds = new Set<ID>();
        List<CaseContract__c> caseContracts = [
            SELECT Contract__c
            FROM CaseContract__c
            WHERE Case__c IN :caseIds
        ];

        for (CaseContract__c c : caseContracts) {
            contractIds.add(c.Contract__c);
        }

        return new List<Contract_c__c>([
            SELECT ID, Repossession__c, Legal__c
            FROM Contract_c__c
            WHERE ID IN :contractIds
        ]);
    }

    private static List<Asset__c> getAssets(List<Case> cases) {
        Set<ID> caseIds = new Map<ID, Case>(cases).keySet();
        List<CaseAssets__c> caseAssets = [
            SELECT Asset__c
            FROM CaseAssets__c
            WHERE Case__c IN :caseIds
        ];
        
        Set<ID> assetIds = new Set<ID>();
        for (CaseAssets__c ca : caseAssets) {
            assetIds.add(ca.Asset__c);
        }

        return new List<Asset__c>([
            SELECT ID, Repossession__c, Repo_Case_Open__c, Legal_Flag__c
            FROM Asset__c
            WHERE ID IN :assetIds
        ]);
    }

    private static List<Account> getAccounts(List<Case> cases) {
        Set<ID> accountIds = new Set<ID>();
        for (Case c : cases) {
            accountIds.add(c.AccountId);
        }

        return new List<Account>([
            SELECT ID, Repossession__c, Legal__c
            FROM Account
            WHERE ID IN :accountIds
        ]);
    }
    public void beforeUpdate( List<SObject> newList, List<SObject> oldList) {
        Map<Id,Case> oldCasesMap  =  new Map<Id,Case>();
		for (SObject variable : oldList) {
            oldCasesMap.put(variable.Id, (Case)variable);
          }
    
          updateObjects((List<Case>)newList,
                oldCasesMap
            );
        }
}