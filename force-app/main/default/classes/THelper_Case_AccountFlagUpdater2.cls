public class THelper_Case_AccountFlagUpdater2 implements  TriggerAction.AfterInsert {
 private static Map<String, Schema.SObjectField> accountFieldsByCaseType =
        new Map<String, Schema.SObjectField> {
                   'Legal' => Schema.Account.Legal__c,
            'Repossession' => Schema.Account.Repossession__c
        };

    @TestVisible
    private static Q.Filter hasAccountId = Q.schemaField(Schema.Case.AccountId)
        .isNotNull();

    @TestVisible
    private static Q.Filter legalOrRepo = Q.schemaField(Schema.Case.Type)
        .isOneOf(new List<String>(accountFieldsByCaseType.keySet()));

    public void afterInsert(List<SObject> newList){
        updateObjects((List<Case>)newList);
    }

    public static void updateObjects(List<Case> cases) {
        List<Case> relevantCases = Q.selectFrom(cases)
            .matching(QFilters.allOf(new List<Q.Filter> {
                hasAccountId,
                legalOrRepo
            }));

        Map<Account, List<Case>> casesByAccount = getCasesByAccount(relevantCases);
        for (Account account : casesByAccount.keySet()) {
            List<Case> accountCases = casesByAccount.get(account);
            for (Case c : accountCases) {
                account.Last_Created_Case_Type__c = c.Type;

                Boolean isNotClosed = (
                    c.Status != 'Closed' &&
                    c.Status != 'Closed - First Call'
                );

                Schema.SObjectField fieldToUpdate = accountFieldsByCaseType.get(c.Type);
                account.put(fieldToUpdate, isNotClosed);
            }
        }

        update new List<Account>(casesByAccount.keySet());
    }

    private static Map<Account, List<Case>> getCasesByAccount(List<Case> cases) {
        Set<ID> accountIds = new Set<ID>();
        for (Case c : cases) {
            accountIds.add(c.AccountId);
        }

        Map<ID, Account> accountsById = new Map<ID, Account>([
            SELECT
                ID,
                Legal__c,
                Repossession__c,
                Last_Created_Case_Type__c
            FROM Account
            WHERE ID IN :accountIds
        ]);

        Map<Account, List<Case>> casesByAccount = new Map<Account, List<Case>>();
        for (Case c : cases) {
            Account account = accountsById.get(c.AccountId);
            if (!casesByAccount.containsKey(account)) {
                casesByAccount.put(account, new List<Case>());
            }

            casesByAccount.get(account).add(c);
        }

        return casesByAccount;
    }
}