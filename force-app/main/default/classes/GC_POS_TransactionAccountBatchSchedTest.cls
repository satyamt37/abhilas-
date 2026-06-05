@isTest
private class GC_POS_TransactionAccountBatchSchedTest {

    @isTest
    static void scheduleTest() {
        Test.startTest();
        String CRON_EXP = '0 20 * * * ?';
        Id jobId = System.schedule('GC_POS_TransactionAccountBatchScheduled', CRON_EXP, new GC_POS_TransactionAccountBatchScheduled());
        Test.stopTest();
        CronTrigger ct = [SELECT Id, CronExpression, TimesTriggered, NextFireTime FROM CronTrigger WHERE id = :jobId];
        Assert.areEqual(CRON_EXP, ct.CronExpression);
    }
}