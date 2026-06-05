/*
    @Author Thomas McCoy
 */
@isTest
private class THelper_CNTR_SharingUpdater_UT {
    @TestSetup
    private static void setup(){
        Account existingAcct = GC_TestUtil.createCustomerAccount('Existing Account');
        Account newAcct = GC_TestUtil.createCustomerAccount('New Account');
        Contract_c__c testContract =  GC_TestUtil.createContract(existingAcct);
        user existingUser = [SELECT id FROM user WHERE Contact.AccountId =: existingAcct.Id];
        insert new Contract_c__Share (ParentId = testContract.Id, UserOrGroupId = existingUser.Id, AccessLevel = 'Read');
        testContract.Account__c = existingAcct.Id;
        update testContract;
    }

    @isTest 
    static void testDeleteSharing(){
        Account existingAcct = [SELECT id FROM Account WHERE Name = 'Existing Account'];
        user existingUser = [SELECT id FROM user WHERE Contact.AccountId =: existingAcct.Id];
        contract_c__c  testContract = [SELECT id FROM contract_c__c WHERE Source__c = 'CN_CFLS_OU'];
        Account newAcct = [SELECT id FROM Account WHERE Name = 'New Account'];

        Test.startTest();
        testContract.Account__c = newAcct.id;
        update testContract;
        Test.stopTest();

        integer shareCount = [SELECT count() FROM Contract_c__Share WHERE ParentId =: testContract.Id and UserOrGroupId =: existingUser.Id];
        system.assertEquals(0, shareCount);
    }
}