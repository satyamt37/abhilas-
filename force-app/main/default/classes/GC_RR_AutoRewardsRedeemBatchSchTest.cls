@isTest
public class GC_RR_AutoRewardsRedeemBatchSchTest {
    @isTest
    static void testAutoRewardsRedeemBatch_Schedule() {
        String cycleNumber = 'Cycle_1';
        Boolean isTestRun = true;
        Integer limitSize = 100;
        String originationName = 'Test Origination';

        GC_RR_AutoRewardsRedeemBatch_Schedule scheduleJob = new GC_RR_AutoRewardsRedeemBatch_Schedule(
            cycleNumber,
            isTestRun,
            limitSize,
            originationName
        );

        System.assertEquals('Cycle_1', scheduleJob.cycleNumber);
        System.assertEquals(true, scheduleJob.isTestRun);
        System.assertEquals(100, scheduleJob.limitSize);
        System.assertEquals('Test Origination', scheduleJob.originationName);

        Test.startTest();
        scheduleJob.execute(null); 
        Test.stopTest();

        List<AsyncApexJob> jobList = [SELECT Status FROM AsyncApexJob WHERE JobType = 'BatchApex' LIMIT 1];
        System.assertEquals(1, jobList.size(), 'the batch should be executed');
    }
}