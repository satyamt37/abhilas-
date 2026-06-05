@isTest
private class GC_UpdateOAMFieldOnAccountTest {

    @isTest
    static void testEnqueueJob() {
        List<Account> testAccounts = new List<Account>();
        for (Integer i = 0; i < 2; i++) {
            testAccounts.add(new Account(
                Name = 'Test Account ' + i,
                My_Account__c = true
            ));
        }
        insert testAccounts;
        List<Id> accountIds = new List<Id>();
        for (Account acc : testAccounts) {
            accountIds.add(acc.Id);
        }
        List<List<Id>> wrapper = new List<List<Id>> { accountIds };

        Test.startTest();
        GC_UpdateOAMFieldOnAccount.enqueueJob(wrapper);
        Test.stopTest(); 
        List<Account> updatedAccounts = [
            SELECT Id, My_Account__c FROM Account WHERE Id IN :accountIds
        ];
        for (Account acc : updatedAccounts) {
            System.assertEquals(false, acc.My_Account__c, 'Account field should be updated to false');
        }
    }
}