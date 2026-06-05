public class THelper_Case_CreditToCashCloseChecker  implements TriggerAction.AfterUpdate{
 @TestVisible
    private static Q.Filter changingCreditToCashCases =
        QFilters.allOf(new List<Q.Filter> {
            Q.schemaField(Schema.Case.Type).isEqualTo('Credit to Cash'),
            QFilters.anyOf(new List<Q.Filter> {
                Q.schemaField(Schema.Case.IsClosed).isChangingTo(true),
                Q.schemaField(Schema.Case.Current_Contracts__c).isChanging()
            })
        });

        public void afterUpdate( List<SObject> newList, List<SObject> oldList) {

            Map<Id,Case> oldCasesMap  =  new Map<Id,Case>();
        
              for (SObject variable : oldList) {
                oldCasesMap.put(variable.Id, (Case)variable);
              }
        
                check(
                    (List<Case>)newList,
                    oldCasesMap
                );
            }

    public static void check(List<Case> newCases, Map<ID, Case> oldCasesById) {
        List<Case> relevantCases = Q.selectFrom(newCases, oldCasesById)
            .matching(changingCreditToCashCases);
        
        if (relevantCases.isEmpty()) {
            return;
        }

        // Look for "child" cases that are still open
        // and of specific types; these would block
        // their "parent" case from being closed
        List<Case> relatedCases = [
            SELECT
                ID,
                ParentId,
                Type,
                IsClosed
            FROM Case
            WHERE ParentId IN :relevantCases
            AND IsClosed != true
            AND Type IN (
                'Credit Application',
                'Doc Prep',
                'Funding'
            )
        ];
            
        for (Case parent : relevantCases) {
            for (Case child : relatedCases) {
                // Only look for children of the current parent
                if (parent.Id != child.ParentId) {
                    continue;
                }

                parent.addError(
                    'Cannot close a Credit to Cash case that is related to ' +
                    'an open Credit Application, Doc Prep, or Funding case.');
                break;
            }
        }
    }
}