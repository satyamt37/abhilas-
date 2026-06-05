@isTest
public class POS_StatusUpdateDWHSchedulerCycle1Test {
    @isTest
    static void testSchedulerExecutesBatchJob() {
        Test.startTest();
        String cronExp = '0 0 16 * * ?'; // Daily at 4 PM (CST implied in the org timezone)
        String jobId = System.schedule('Test Scheduler - Cycle 1', cronExp, new POS_StatusUpdateDWHSchedulerCycle1());
        
        Test.stopTest();
        System.assertNotEquals(null, jobId, 'Scheduled job should return a valid job ID.');
    }
    
}