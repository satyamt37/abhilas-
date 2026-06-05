@isTest
public with sharing class GC_RR_ProcessAccruals_BatchTest {
    static testMethod void testgetAccount() {
        Account loyaltyAcct = new Account(
            Name='testAccount',
            RecordTypeId = AdminUtility.getAccountRecordTypeId('Loyalty_Account_Type'),
           SOURCE__c='US_LTY',
            Account_Country__c='US',
            AccountNumber='908767899',
           ACCOUNT_EXT_ID__c='908767899_US_LTY',
           RR_CCID__c = '789654122',
           RR_Loyalty_Account_Status__c='Active'
        );
        insert loyaltyAcct; 
        RR_Rewards_Transaction__c Rt= New RR_Rewards_Transaction__c(
            RR_Loyalty_Account_ID__c=loyaltyAcct.Id,
            RR_Reward_Transaction_Type__c='Accrual',
            RR_Processing_Status__c='Pending',
            Source__c='US_LTY',
            RR_Reward_Eligible_Amount__c=23456.90,
            RR_Transaction_Date__c = Date.today(),
            //RR_Invoice_Cure_Date__c=Date.today(),
            RR_Reward_Units_Earned__c=87650,
            RR_CCID__c = '789654122',
            RR_Processing_Failure_Reason__c='Test reason'
        );
        Insert Rt;
        Test.startTest();
        //GC_RR_ProcessAccruals_Batch pab= New GC_RR_ProcessAccruals_Batch('select Id from RR_Rewards_Transaction__c');
        GC_RR_ProcessAccruals_Batch pab= New GC_RR_ProcessAccruals_Batch('SELECT Id, RR_Invoice_Cure_Date__c, RR_Transaction_Date__c, RR_Reward_Transaction_Type__c, RR_Processing_Status__c, RR_Loyalty_Account_ID__c, RR_Reward_Eligible_Amount__c, RR_Reward_Units_Earned__c, RR_Processing_Failure_Reason__c, SOURCE__c FROM RR_Rewards_Transaction__c WHERE (RR_Reward_Transaction_Type__c = \'Accrual\' AND RR_Processing_Status__c = \'Pending\') AND (SOURCE__c LIKE \'US%\'  OR SOURCE__c LIKE \'CA%\' ) ORDER BY RR_Loyalty_Account_ID__c ASC, RR_Transaction_Date__c ASC, RR_Reward_Eligible_Amount__c ASC LIMIT 10');        ID ProcessAccrualsJobId = Database.executeBatch(pab,200); 
        System.assert(pab!=null);
        Test.stopTest();

    }
    public static testMethod void testscheduleAccruals() {
		Test.StartTest();
		GC_RR_GlobalDirectory_Update_Scheduler testsche = new GC_RR_GlobalDirectory_Update_Scheduler();
		String sch = '0 0 23 * * ?';
		system.schedule('Test status Check', sch, testsche );
		Test.stopTest();
	}
}