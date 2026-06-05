public class THelper_Case_AccountCollxnStatusUpdater implements  TriggerAction.AfterInsert {
 @TestVisible
    private static final ID collectionsCaseRecordTypeId =
        UtilityCRMService.getRecordTypeBySobjAndDevNameBtn(
            'Case',
            'Collections'
        );
    
    @TestVisible
    private static Q.Filter isCollections = Q.schemaField(Schema.Case.Type)
        .isEqualTo('Collections');

    public void afterInsert(List<SObject> newList){
        updateObjects((List<Case>)newList);
    }

    public static void updateObjects(List<Case> cases) {
        List<Case> collectionsCases = Q.selectFrom(cases)
            .matching(isCollections);
        
        Set<ID> accountIds = new Set<ID>();
        for (Case c : collectionsCases) {
            if (String.isBlank(c.AccountId)) {
                continue;
            }
            
            accountIds.add(c.AccountId);
        }

        if (accountIds.isEmpty()) {
            return;
        }

        List<Account> accounts = [
            SELECT
                ID,
                Is_Collection_Case_Open__c,
                (
                    SELECT ID
                    FROM Cases
                    WHERE RecordTypeId = :collectionsCaseRecordTypeId
                    AND Status = 'Open'
                )
            FROM Account
            WHERE ID IN :accountIds
        ];

        for (Account account : accounts) {
            account.Is_Collection_Case_Open__c = !account.Cases.isEmpty();
        }

        update accounts;
    }
}