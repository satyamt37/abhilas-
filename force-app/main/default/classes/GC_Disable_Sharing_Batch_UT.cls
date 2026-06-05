@isTest
public class GC_Disable_Sharing_Batch_UT {
    @TestSetup
    private static void setup(){
        Database.DMLOptions dml = new Database.DMLOptions();
        dml.DuplicateRuleHeader.AllowSave = true;
        Account existingAcct = GC_TestUtil.createCustomerAccount('Existing Account');
        Account newAcct = GC_TestUtil.createCustomerAccount('New Account');
        Contract_c__c testContract =  GC_TestUtil.createContract(existingAcct);
        user existingUser = [SELECT id FROM user WHERE Contact.AccountId =: existingAcct.Id];
        insert new Contract_c__Share (ParentId = testContract.Id, UserOrGroupId = existingUser.Id, AccessLevel = 'Read');
        testContract.is_account_changed__c = true;
        testContract.old_account_Id__c = existingAcct.Id;
        testContract.Account__c = newAcct.Id;
        testContract.Source__c = 'US';
        testContract.Branch__c = '11 Nashville';
        update testContract;        
        CP_TestData.addCountrySettingsForTests();        
    }
    @isTest 
    static void testBatch(){
        Account existingAcct = [SELECT id FROM Account WHERE Name = 'Existing Account'];
        user existingUser = [SELECT id FROM user WHERE Contact.AccountId =: existingAcct.Id];
        contract_c__c  testContract = [SELECT id FROM contract_c__c WHERE Source__c = 'US'];
        Test.startTest();
        GC_Disable_Sharing_Batch tb = new GC_Disable_Sharing_Batch();
        Database.executeBatch(tb,100); 
        Test.setMock(WebServiceMock.class, new CP_WU_Speedpay_ServiceMock ('noError'));
        Test.stopTest();
        integer shareCount = [SELECT count() FROM Contract_c__Share WHERE ParentId =: testContract.Id and UserOrGroupId =: existingUser.Id];
        system.assertEquals(0, shareCount);

    }
    @isTest 
    static void testBatchFailure(){
        Account existingAcct = [SELECT id FROM Account WHERE Name = 'Existing Account'];
        user existingUser = [SELECT id FROM user WHERE Contact.AccountId =: existingAcct.Id];
        contract_c__c  testContract = [SELECT id FROM contract_c__c WHERE Source__c = 'US'];
        Test.startTest();
        GC_Disable_Sharing_Batch tb = new GC_Disable_Sharing_Batch();
        Database.executeBatch(tb,100); 
        Test.setMock(WebServiceMock.class, new CP_WU_Speedpay_ServiceMock ('Error'));
        Test.stopTest();
        integer shareCount = [SELECT count() FROM Contract_c__Share WHERE ParentId =: testContract.Id and UserOrGroupId =: existingUser.Id];
        system.assertEquals(0, shareCount);

    }
    @isTest 
    public static void schedulerTest() {
        Test.startTest();
        GC_Disable_Sharing_Batch scheduler = new GC_Disable_Sharing_Batch();
        String sch = '0 48 * * * ?';
        String jobid =  System.schedule('Update Sharing',sch,scheduler);
        CronTrigger ct = [select id,CronExpression from CronTrigger where id =:jobid];
        System.assertEquals(sch,ct.CronExpression);
        Test.stopTest();

    }

}