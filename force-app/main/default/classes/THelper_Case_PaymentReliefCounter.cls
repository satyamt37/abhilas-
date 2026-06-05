public class THelper_Case_PaymentReliefCounter implements TriggerAction.afterUpdate{
@TestVisible
    private static Q.Filter subStatusChanging = Q.schemaField(Schema.Case.Sub_Status__c)
        .isChanging();
    
    public static void count(List<Case> newCases, Map<ID, Case> oldCasesById) {
        List<Case> relevantCases = Q.selectFrom(newCases, oldCasesById)
            .matching(subStatusChanging);

        List<Account> accountsToUpdate = getAccounts(relevantCases);
        for (Account account : accountsToUpdate) {
            account.Count_of_Payment_Relief_Mods__c = account.Cases.size();
        }

        update accountsToUpdate;
    }

    private static List<Account> getAccounts(List<Case> cases) {
        Set<ID> accountIds = new Set<ID>();
        for (Case c : cases) {
            accountIds.add(c.AccountId);
        }

        return [
            SELECT
                ID,
                Count_of_Payment_Relief_Mods__c,
                (
                    SELECT ID
                    FROM Cases
                    WHERE Sub_Type__c = 'Payment Relief'
                    AND Sub_Status__c = 'Booked'
                )
            FROM Account
            WHERE ID IN :accountIds
        ];
    }
    public void afterUpdate( List<SObject> newList, List<SObject> oldList) {
        Map<Id,Case> oldCasesMap  =  new Map<Id,Case>();
		for (SObject variable : oldList) {
            oldCasesMap.put(variable.Id, (Case)variable);
          }
    
          count((List<Case>)newList,
                oldCasesMap
            );
        }
}