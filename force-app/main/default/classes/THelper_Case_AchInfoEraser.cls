public class THelper_Case_AchInfoEraser implements TriggerAction.beforeUpdate{
    @TestVisible
    private static Q.Filter isClosing = Q.schemaField(Schema.Case.Status)
        .isChangingTo('Closed');

    // For cases that are closing:
    // - Clear the value of the ACH_Details__c field
    // - Mask the Bank_Account_Number__c field so that only
    //   the last four digits are displayed
    public static void erase(List<Case> newCases, Map<ID, Case> oldCasesById) {
        List<Case> closingCases = Q.selectFrom(newCases, oldCasesById)
            .matching(isClosing);

        for (Case c : closingCases) {
            c.ACH_Details__c = '';

            if (String.isBlank(c.Bank_Account_Number__c)) {
                continue;
            }

            Integer accountLength = c.Bank_Account_Number__c.length();
            if (accountLength <= 4) {
                c.Bank_Account_Number__c = 'X'.repeat(accountLength);
            } else {
                c.Bank_Account_Number__c =
                    'X'.repeat(accountLength - 4) +
                    String.valueOf(c.Bank_Account_Number__c).right(4);
            }
        }
    }
    public void beforeUpdate( List<SObject> newList, List<SObject> oldList) {
        Map<Id,Case> oldCasesMap  =  new Map<Id,Case>();
		for (SObject variable : oldList) {
            oldCasesMap.put(variable.Id, (Case)variable);
          }
    
          erase((List<Case>)newList,
                oldCasesMap
            );
        }
}