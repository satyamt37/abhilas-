public class THelper_Case_AccountFlagUpdater implements TriggerAction.AfterUpdate, TriggerAction.AfterInsert {
 @TestVisible
    private static Map<Schema.SObjectField, Q.Filter> caseCountersByField =
        new Map<Schema.SObjectField, Q.Filter> {
            Schema.Account.Bankruptcy_Case_Open__c => QFilters.allOf(new List<Q.Filter> {
                Q.schemaField(Schema.Case.Sub_Status__c).isNotEqualTo('Dismissed'),
                Q.schemaField(Schema.Case.Sub_Type__c).isOneOf(new List<String> {
                    'Bankruptcy',
                    'Bankruptcy Discharge'
                })
            }),
            Schema.Account.Default_Flag__c => QFilters.allOf(new List<Q.Filter> {
                Q.schemaField(Schema.Case.IsClosed).isEqualTo(false),
                Q.schemaField(Schema.Case.Type).isEqualTo('Default')
            }),
            Schema.Account.Legal_Action_Case_Open__c => QFilters.allOf(new List<Q.Filter> {
                Q.schemaField(Schema.Case.IsClosed).isEqualTo(false),
                Q.schemaField(Schema.Case.Type).isEqualTo('Legal Action')
            }),
            Schema.Account.Mod_Flag__c => QFilters.allOf(new List<Q.Filter> {
                Q.schemaField(Schema.Case.IsClosed).isEqualTo(false),
                Q.schemaField(Schema.Case.Type).isEqualTo('Contract Modification')
            }),
            Schema.Account.Repossession__c => QFilters.allOf(new List<Q.Filter> {
                Q.schemaField(Schema.Case.IsClosed).isEqualTo(false),
                Q.schemaField(Schema.Case.Type).isEqualTo('Repossession')
            }),
            Schema.Account.Unapplied_Suspense__c => QFilters.allOf(new List<Q.Filter> {
                Q.schemaField(Schema.Case.Status).isEqualTo('Open'),
                Q.schemaField(Schema.Case.Type).isEqualTo('Unapplied Suspense Item')
            })
        };

        public void afterInsert(List<SObject> newList){
            updateObjects((List<Case>)newList);
        }

        public void afterUpdate( List<SObject> newList, List<SObject> oldList) {

            Map<Id,Case> oldCasesMap  =  new Map<Id,Case>();
        
              for (SObject variable : oldList) {
                oldCasesMap.put(variable.Id, (Case)variable);
              }
        
              updateObjects(
                    (List<Case>)newList
                );
            }

    public static void updateObjects(List<Case> cases) {
        Set<ID> accountIds = new Set<ID>();
        for (Case c : cases) {
            accountIds.add(c.AccountId);
        }

        if (accountIds.isEmpty()) {
            return;
        }

        List<Account> accounts = [
            SELECT
                ID,
                Bankruptcy_Case_Open__c,
                Default_Flag__c,
                Legal_Action_Case_Open__c,
                Mod_Flag__c,
                Repossession__c,
                Unapplied_Suspense__c,
                (
                    SELECT
                        ID,
                        IsClosed,
                        Type,
                        Sub_Type__c,
                        Status,
                        Sub_Status__c
                    FROM Cases
                )
            FROM Account
            WHERE ID in :accountIds
        ];

        Set<Schema.SObjectField> fields = caseCountersByField.keySet();
        for (Account a : accounts) {
            for (Schema.SObjectField field : fields) {
                Q.Filter caseCounter = caseCountersByField.get(field);
                Boolean hasMatchingCases = Q.selectFrom(a.Cases)
                    .anyMatch(caseCounter);
                a.put(field, hasMatchingCases);
            }
        }

        update accounts;
    }
}