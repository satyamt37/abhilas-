/**
* @File Name : GC_LMP_AutoSweepSchedulerTest.cls
* @Description :
* @Author :
* @Last Modified By :
* @Last Modified On : October 1, 2025
* @Modification Log :
*==============================================================================
* Ver | Date | Author | Modification
*==============================================================================
* 1.0 | October 1, 2025 |   | Initial Version
**/

@isTest
public with sharing class GC_LMP_AutoSweepSchedulerTest {

    @isTest
    static void test_scheduler_executes_batch() {
        Test.startTest();
        // Schedule the job. The cron expression is arbitrary for the test.
        String cronExpression = '0 0 23 * * ?';
        String jobName = 'Test_AutoSweepScheduler';
        System.schedule(jobName, cronExpression, new GC_LMP_AutoSweepScheduler());
        Test.stopTest();

        List<AsyncApexJob> queuedJobs = [
            SELECT Id, Status, ApexClass.Name
            FROM AsyncApexJob
            WHERE JobType = 'BatchApex'
            AND ApexClass.Name = 'GC_LMP_AutoSweepBatch'
        ];

        // Assert that one batch job was successfully started by the scheduler.
        System.assertEquals(1, queuedJobs.size(), 'A batch job should have been queued by the scheduler.');
    }
}