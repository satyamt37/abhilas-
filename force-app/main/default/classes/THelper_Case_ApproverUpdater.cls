public class THelper_Case_ApproverUpdater implements TriggerAction.afterUpdate{
    @TestVisible
    private static Q.Filter changingToPended = QFilters.allOf(new List<Q.Filter> {
        Q.schemaField(Schema.Case.Approval_Status__c).isEqualTo('Pended'),
        Q.schemaField(Schema.Case.Approval_Status__c).isChanging()
    });

    public static void updateObjects(List<Case> newCases, Map<ID, Case> oldCasesById) {
        // Can't call future methods while we're already calling another future method,
        // so exit if we're running in a future context
        // SP ALM3085
        if (System.isFuture() || System.isBatch()) {
            return;
        }
        
        List<Case> pendingCases = Q.selectFrom(newCases, oldCasesById)
            .matching(changingToPended);

        Set<ID> caseIds = new Map<ID, Case>(pendingCases).keySet();
        updateApprovers(caseIds);
    }

    @Future
    private static void updateApprovers(Set<ID> caseIds) {
        List<ProcessInstanceWorkItem> workItems = [
            SELECT
                ActorId,
                OriginalActorId,
                ProcessInstance.TargetObjectId
            FROM ProcessInstanceWorkItem
            WHERE ProcessInstance.TargetObjectId IN :caseIds
        ];

        Map<ID, String> emailsByUserId = getEmailsByUserId(workItems);

        Map<ID, Case> casesById = new Map<ID, Case> ([
            SELECT
                ID,
                Case_Approver__c,
                Case_Approver_Email__c
            FROM Case
            WHERE ID IN :caseIds
        ]);
        for (ProcessInstanceWorkItem p : workItems) {
            Case c = casesById.get(p.ProcessInstance.TargetObjectId);
            c.Case_Approver__c = p.OriginalActorId;
            c.Case_Approver_Email__c = emailsByUserId.get(p.OriginalActorId);
        }

        update casesById.values();
    }

    private static Map<ID, String> getEmailsByUserId(
        List<ProcessInstanceWorkItem> workItems
    ) {
        Set<ID> userIds = new Set<ID>();
        for (ProcessInstanceWorkItem item : workItems) {
            userIds.add(item.ActorId);
        }

        List<User> users = [
            SELECT ID, Email
            FROM User
            WHERE ID IN :userIds
        ];

        Map<ID, String> emailsByUserId = new Map<ID, String>();
        for (User user : users) {
            emailsByUserId.put(user.ID, user.Email);
        }

        return emailsByUserId;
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