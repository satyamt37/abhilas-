@isTest
public class POS_StatusUpdateDWHSchedulerCycle2Test {
    @isTest
    static void testCycle2SchedulerExecution() {
        Test.startTest();
        String cronExp = '0 0 4 * * ?'; // Every day at 4 AM
        String jobId = System.schedule('Test Scheduler - Cycle 2', cronExp, new POS_StatusUpdateDWHSchedulerCycle2());
        Test.stopTest(); 
        System.assertNotEquals(null, jobId, 'Scheduled job ID should not be null.');
    }
    
}