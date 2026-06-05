@isTest
public class GC_RR_ProcessAccruals_SchedulerTest {
    @isTest
    static void testSchedulerExecutes() {
        
        String cronExp = '0 0 3 * * ?'; 

        Test.startTest();
        String jobId = System.schedule('Test Scheduler Job', cronExp, new GC_RR_ProcessAccruals_Scheduler());
        Test.stopTest();

        CronTrigger ct = [SELECT Id, CronExpression, TimesTriggered, NextFireTime
                          FROM CronTrigger
                          WHERE Id = :jobId];

        System.assertNotEquals(null, ct, 'should exist a CronTrigger.');
    }

}