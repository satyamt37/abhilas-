/*<!--
- @author  CAT FI PERFICIENT
- @date    20 MAY 2025
- @group 
-
- @description
- This class is used in the GC_UpdateOnlineAccountManagement flow to set the OAM Field in Account object to false, 
  when the account doesn't have any active user.
- @log
- =======================================================================================
- Date            Developer                         Description       
- =======================================================================================
- 20 MAY 2025     CAT FI PERFICIENT         Initial Creation
-->*/public class GC_UpdateOAMFieldOnAccount implements Queueable {

    private List<Id> accountIds;

    public GC_UpdateOAMFieldOnAccount(List<Id> accountIds) {
        this.accountIds = accountIds;
    }

    public void execute(QueueableContext context) {
        List<Account> accountsToUpdate = [SELECT Id, My_Account__c FROM Account WHERE Id IN :accountIds];
        for (Account acc : accountsToUpdate) {
            acc.My_Account__c = false;
        }
        update accountsToUpdate;
        System.debug('accountsToUpdate: ' + accountsToUpdate);
    }

    @InvocableMethod(label='Enqueue OAM Update')
    public static void enqueueJob(List<List<Id>> inputLists) {
        for (List<Id> ids : inputLists) {
            if (!ids.isEmpty()) {
                System.enqueueJob(new GC_UpdateOAMFieldOnAccount(ids));
            }
        }
    }
}