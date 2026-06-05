global with sharing class POS_StatusUpdateDWHScheduler implements Schedulable{
    private String cycleName;
    @TestVisible private String scheduleName = 'POS_StatusUpdateDWHScheduler';

    public POS_StatusUpdateDWHScheduler() {
    }
    public POS_StatusUpdateDWHScheduler(String cycleName){
        this.cycleName = cycleName;
    }

    public void execute(SchedulableContext sc){
        if(String.isNotBlank(this.cycleName)){
            POS_UpdateTransactionCapturingScheduler dwhClearning = new POS_UpdateTransactionCapturingScheduler(this.cycleName);
            if(! Test.isRunningTest()) database.executeBatch(dwhClearning);
        } else {
            List<String> jobNames = new List<String>();
            for(DWHClearingFileNotification__mdt record : DWHClearingFileNotification__mdt.getAll().values()){
                jobNames.add(this.scheduleName + ' ' + record.Cycle__c);
            }
            for(CronTrigger ct : [ SELECT Id FROM CronTrigger WHERE CronJobDetail.Name IN :jobNames WITH USER_MODE]){
                System.abortJob(ct.Id);
            }
            for(DWHClearingFileNotification__mdt record : DWHClearingFileNotification__mdt.getAll().values()){
                String jobName = this.scheduleName + ' ' + record.Cycle__c;
                String cronExpression = buildCronExpression(record.Timezone__c, record.Run_Time__c);
                POS_StatusUpdateDWHScheduler myJob = new POS_StatusUpdateDWHScheduler(record.Cycle__c);
                System.schedule(jobName, cronExpression, myJob);
            }
        }
    }
    @TestVisible
    private static String buildCronExpression(String tzName, String runTime){
		Datetime dt = Date.today();
		Datetime curr = Datetime.now();
        if(Test.isRunningTest() && POS_StatusUpdateDWHSchedulerTest.testDt != null){
            dt = POS_StatusUpdateDWHSchedulerTest.testDt;
        }
        if(Test.isRunningTest() && POS_StatusUpdateDWHSchedulerTest.testCurr != null){
            curr = POS_StatusUpdateDWHSchedulerTest.testCurr;
        }
		String dtString = dt.format('yyyy-MM-dd') + 'T' + runTime + 'Z';
		dt = (DateTime) JSON.deserialize('"' + dtString + '"', Datetime.class);
		TimeZone target = TimeZone.getTimeZone(tzName);
		Integer offsetAtUTC = target.getOffset(dt);
		Datetime targetDatetime = dt.addSeconds(-offsetAtUTC / 1000);
        while(curr > targetDatetime){ // check to make sure we're scheduling this for the future
            targetDatetime = targetDatetime.addDays(1);
        }
		Integer offsetAtLocal = target.getOffset(targetDatetime);
        if(offsetAtUTC != offsetAtLocal){ // account for DST beginning/end dates that differ from GMT
            Datetime adjustedDatetime = targetDatetime.addSeconds((offsetAtUTC - offsetAtLocal) / 1000);
            Integer offsetAtAdjusted = target.getOffset(adjustedDatetime);
            if (offsetAtAdjusted == offsetAtLocal ||
                    adjustedDatetime > targetDatetime) {
                targetDatetime = adjustedDatetime;
            }
        }
        if(Test.isRunningTest()) POS_StatusUpdateDWHSchedulerTest.testTargetTime = targetDatetime.format('HH:mm:ss', target.getId());
        String cronExpression = targetDatetime.format('s m H d M ? yyyy', UserInfo.getTimeZone().getId());
        return cronExpression;
    }
}