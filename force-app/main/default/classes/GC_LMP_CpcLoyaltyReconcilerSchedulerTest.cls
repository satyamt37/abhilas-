/*
<!--
- @author : CAT FI Perficient
- @File Name : GC_LMP_CpcLoyaltyReconcilerSchedulerTest.cls
- @date : 31 DEC 2025
-
- @log
- =======================================================================================
- Date            Developer                            Description
- =======================================================================================
- 32 DEC 2025     CAT FI Perficient (Sakshi Sayre)     Initial Creation
-->
*/
@isTest
public with sharing class GC_LMP_CpcLoyaltyReconcilerSchedulerTest {
	
    @isTest
    static void test_scheduler_executes_batch() {
        Test.startTest();
        // Schedule the job. The cron expression is arbitrary for the test.
        String cronExpression = '0 0 23 * * ?';
        String jobName = 'GC_LMP_CpcLoyaltyReconcilerScheduler';
        System.schedule(jobName, cronExpression, new GC_LMP_CpcLoyaltyReconcilerScheduler('LAST_N_DAYS:20','LAST_N_DAYS:3'));
        Test.stopTest();

        List<AsyncApexJob> queuedJobs = [
            SELECT Id, Status, ApexClass.Name
            FROM AsyncApexJob
            WHERE JobType = 'BatchApex'
            AND ApexClass.Name = 'GC_LMP_CpcLoyaltyReconcilerBatch'
        ];

        // Assert that one batch job was successfully started by the scheduler.
        System.assertEquals(1, queuedJobs.size(), 'A batch job should have been queued by the scheduler.');
    }
}