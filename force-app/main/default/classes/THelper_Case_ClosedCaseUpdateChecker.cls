public class THelper_Case_ClosedCaseUpdateChecker implements TriggerAction.AfterUpdate  {
    
public static Boolean recursivecheck = true;
    @TestVisible
    private static final Q.Filter closedStatusChanging = Q.schemaField(Schema.Case.IsClosed)
        .isChanging();

    @TestVisible
    private static final Q.Filter currentContractsChanging = Q.schemaField(Schema.Case.Current_Contracts__c)
        .isChanging();

    public static void check(
        List<Case> newCases,
        Map<ID, Case> oldCasesById
    ) {
        // Administrators can always modify closed cases
        if (isSystemAdministrator()) {
            return;
        }

        for (Case c : newCases) {
            // Open cases can be modified
            if (!c.IsClosed) {
                continue;
            }

            Case oldCase = oldCasesById.get(c.ID);

            // Cases that are closing can be modified
            if (closedStatusChanging.test(c, oldCase)) {
                continue;
            }

            // If Current_Contracts__c is changing,
            // the case can be modified
            if (currentContractsChanging.test(c, oldCase)) {
                continue;
            }

            // If this is a collections case where
            // Current_Contracts__c != Total_Contracts_Added__c,
            // the case can be modified
            if (
                c.Type == 'Collections' &&
                c.Current_Contracts__c != c.Total_Contracts_Added__c
            ) {
                continue;
            }

            // Otherwise, the case can't be modified -- throw an error
            c.addError('Cannot modify a closed case. You must re-open the case.');
            
        }
    }

    private static Boolean isSystemAdministrator() {
        Profile currentUserProfile = [
            SELECT Name
            FROM Profile
            WHERE ID = :UserInfo.getProfileId()
            LIMIT 1
        ];
        
        return currentUserProfile.Name == 'System Administrator';
    }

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
    
}