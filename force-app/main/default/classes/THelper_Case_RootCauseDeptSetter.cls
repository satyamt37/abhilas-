public class THelper_Case_RootCauseDeptSetter implements TriggerAction.beforeUpdate{
    public static void set(List<Case> cases) {
        Set<String> rootCauseOwners = new Set<String>();
        for (Case c : cases) {
            if (c.Root_Cause_Owner__c == null) {
                continue;
            }

            rootCauseOwners.add(c.Root_Cause_Owner__c);
        }

        if (rootCauseOwners.isEmpty()) {
            return;
        }

        Map<ID, User> usersById = new Map<ID, User>([
            SELECT ID, Business_Division__c
            FROM User
            WHERE ID IN :rootCauseOwners
        ]);

        for (Case c : cases) {
            User rootCauseOwner = usersById.get(c.Root_Cause_Owner__c);
            if (rootCauseOwner == null) {
                continue;
            }

            if (rootCauseOwner.Business_Division__c == null) {
                continue;
            }

            c.Root_Cause_Owner_Department__c = rootCauseOwner.Business_Division__c;
        }
    }
    public void beforeUpdate( List<SObject> newList, List<SObject> oldList) {
        Map<Id,Case> oldCasesMap  =  new Map<Id,Case>();
		for (SObject variable : oldList) {
            oldCasesMap.put(variable.Id, (Case)variable);
          }
    
            set((List<Case>)newList);
        } 
}