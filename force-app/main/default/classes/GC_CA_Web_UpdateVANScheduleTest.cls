@isTest
private class GC_CA_Web_UpdateVANScheduleTest {

    @IsTest
    public static void testBatchSchedule(){
        Test.startTest();
        String CRON_EXP = '0 20 * * * ?';
        Id jobId = System.schedule('GC_CA_Web_UpdateVANSchedule', CRON_EXP, new GC_CA_Web_UpdateVANSchedule());
        Test.stopTest();
        CronTrigger ct = [SELECT Id, CronExpression, TimesTriggered, NextFireTime FROM CronTrigger WHERE id = :jobId];
        Assert.areEqual(CRON_EXP, ct.CronExpression);
    }
}