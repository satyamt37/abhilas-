/*
<!--
- @author : CAT FI Perficient
- @File Name : GC_LMP_AutoSweepDecCreditsSchedulerTest.cls
- @date : 18 NOV 2025
-
- @log
- =======================================================================================
- Date            Developer                            Description
- =======================================================================================
- 18 NOV 2025     CAT FI Perficient (Sakshi Sayre)     Initial Creation
-->
*/

@isTest
public with sharing class GC_LMP_AutoSweepDecCreditsSchedulerTest {

    @isTest
    static void test_scheduler_executes_batch() {
        // Query an existing metadata record - read‑only
        GC_RR_Countries_Config__mdt config = [SELECT Loyalty_Source_Value__c, AutoSweep_Intl_Cycle__c 
            FROM GC_RR_Countries_Config__mdt 
            WHERE Loyalty_Source_Value__c != null 
              AND IsIntlCountry__c = false AND AutoSweep_Intl_Cycle__c != null
              AND CVR_2_0_Enabled__c = true LIMIT 1];

        // Use the cycle name from metadata
        String cycleName = config.AutoSweep_Intl_Cycle__c;
        
        Test.startTest();
        // Schedule the job. The cron expression is arbitrary for the test.
        String cronExpression = '0 0 23 * * ?';
        String jobName = 'Test_AutoSweepDecCreditsScheduler';
        System.schedule(jobName, cronExpression, new GC_LMP_AutoSweepDecCreditsScheduler(cycleName));
        Test.stopTest();

        List<AsyncApexJob> queuedJobs = [
            SELECT Id, Status, ApexClass.Name
            FROM AsyncApexJob
            WHERE JobType = 'BatchApex'
            AND ApexClass.Name = 'GC_LMP_AutoSweepDecCreditsBalBatch'
        ];

        // Assert that one batch job was successfully started by the scheduler.
        System.assertEquals(1, queuedJobs.size(), 'A batch job should have been queued by the scheduler.');
    }
}