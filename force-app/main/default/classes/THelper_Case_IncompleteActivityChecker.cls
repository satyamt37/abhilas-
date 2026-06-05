public class THelper_Case_IncompleteActivityChecker implements TriggerAction.AfterUpdate {
 @TestVisible
    private static Q.Filter closingNonCreditToCash = QFilters.allOf(new List<Q.Filter> {
        Q.schemaField(Schema.Case.Type).isNotEqualTo('Credit to Cash'),
        Q.schemaField(Schema.Case.IsClosed).isEqualTo(true),
        Q.schemaField(Schema.Case.Status).isNotEqualTo('Cancelled')
    });


    public void afterUpdate( List<SObject> newList, List<SObject> oldList) {

        Map<Id,Case> oldCasesMap  =  new Map<Id,Case>();
    
          for (SObject variable : oldList) {
            oldCasesMap.put(variable.Id, (Case)variable);
          }
    
            check(
                (List<Case>)newList
            );
        }
    public static void check(List<Case> cases) {
        List<Case> closingCases = Q.selectFrom(cases)
            .matching(closingNonCreditToCash);
        if (closingCases.isEmpty()) {
            return;
        }

        List<Case> incompleteActivityCases = getCasesWithIncompleteActivities(closingCases);
        for (Case c : incompleteActivityCases) {
            c.addError(
                'Cannot close case: There are KCP activities with start times ' +
                'that do not have completion times.'
            );
        }
    }

    private static List<Case> getCasesWithIncompleteActivities(List<Case> cases) {
        // We define "incomplete" as an activity with a defined start time
        // but no defined end time
        List<KCP_Activities__c> incompleteActivities = [
            SELECT ID, Case__c
            FROM KCP_Activities__c
            WHERE Case__c IN :cases
            AND Actual_Start__c != null
            AND Actual_Completion__c = null
        ];

        Set<ID> caseIds = new Set<ID>();
        for (KCP_Activities__c activity : incompleteActivities) {
            caseIds.add(activity.Case__c);
        }

        return Q.selectFrom(cases)
            .matching(Q.schemaField(Schema.Case.ID)
                .isOneOf(new List<ID>(caseIds))
            );
    }
}