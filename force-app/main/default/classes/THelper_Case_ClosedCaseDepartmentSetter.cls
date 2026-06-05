public class THelper_Case_ClosedCaseDepartmentSetter implements TriggerAction.BeforeUpdate {
     @TestVisible
    private static final Q.Filter closedAndNullDepartment =
        QFilters.allOf(new List<Q.Filter> {
            Q.schemaField(Schema.Case.Status).isOneOf(new List<String> {
                'Closed',
                'Closed - First Call'
            }),
            Q.schemaField(Schema.Case.FPD_Department__c).isNull()
        });

    public static void setFpdDepartment(List<Case> cases) {
        List<Case> closedCasesWithoutDepartment = Q.selectFrom(cases)
            .matching(closedAndNullDepartment);
        if (closedCasesWithoutDepartment.isEmpty()) {
            return;
        }

        User user = [
            SELECT Business_Division__c
            FROM User
            WHERE ID = :UserInfo.getUserId()
            LIMIT 1
        ];

        for (Case c : closedCasesWithoutDepartment) {
            c.FPD_Department__c = getCaseDepartment(c, user);
        }
    }

    private static String getCaseDepartment(Case c, User user) {
        if (c.Type == 'Collections') {
            return 'Collections';
        }

        Set<String> specialAccountCaseTypes = new Set<String> {
            'Collections - Termination',
            'Recovery Calls – DEF',
            'Recovery Calls – Legal',
            'Recovery Calls – REPO'
        };
        
        if (specialAccountCaseTypes.contains(c.Type)) {
            return 'Special Accounts';
        }

        return user.Business_Division__c;
    }

    public void beforeUpdate( List<SObject> newList, List<SObject> oldList) {

        Map<Id,Case> oldCasesMap  =  new Map<Id,Case>();
    
          for (SObject variable : oldList) {
            oldCasesMap.put(variable.Id, (Case)variable);
          }
    
          setFpdDepartment(
            ((List<Case>)newList)
        );
    }
}