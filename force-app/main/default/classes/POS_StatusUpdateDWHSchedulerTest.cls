@IsTest 
public with sharing class POS_StatusUpdateDWHSchedulerTest {
    private static String uname = 'posStatusUpdateSchedulerUser';
    private static String randomString = generateRandomString(16);
    private static String username = uname + '@posStatusUpdateScheduler.cat.com';
    public static Datetime testDt;
    public static Datetime testCurr;
    public static String testTargetTime;

    @TestSetup
    static void makeData(){
        User curUser = new User(Id=UserInfo.getUserId());
		Id systemAdminProfileId = [SELECT Id FROM Profile WHERE Name = 'System Administrator'].Id;
		User testUser = new User(
			Username = username,
			Email = username,
			FirstName = 'US',
			LastName = 'testUser',
			FederationIdentifier = randomString,
			Alias = 'testuUS',
			ProfileId = systemAdminProfileId,
			Country__c = 'US',
			UserRoleId = [SELECT Id FROM UserRole WHERE Name = 'Caterpillar Financial'].Id,
			Elevated_Access_Reason__c = 'Deployment',
			LocaleSidKey = 'en_US',
			LanguageLocaleKey = 'en_US',
			TimeZoneSidKey = 'America/Los_Angeles',
			EmailEncodingKey='UTF-8'
		);
		System.runAs(curUser){
			insert testUser;
		}
    }

    @IsTest
    static void testBaseScheduler(){
        User testUser = [SELECT Id FROM User WHERE Username = :username];
        String testCron = '0 0 1 * * ?';
        Map<String, String> jobNameMap = new Map<String, String>();
        for(DWHClearingFileNotification__mdt record : DWHClearingFileNotification__mdt.getAll().values()){
            jobNameMap.put('POS_StatusUpdateDWHSchedulerTest ' + record.Cycle__c, record.Cycle__c);
        }
        List<CronTrigger> cronJobs = new List<CronTrigger>();
        Set<Id> cronJobIds = new Set<Id>();
        Test.startTest();
        for(String jobName : jobNameMap.keySet()){
            POS_StatusUpdateDWHScheduler myJob = new POS_StatusUpdateDWHScheduler(jobNameMap.get(jobName));
            myJob.scheduleName = 'POS_StatusUpdateDWHSchedulerTest';
            System.schedule(jobName, testCron, myJob);
        }
        cronJobs = [SELECT Id FROM CronTrigger WHERE CronJobDetail.Name IN :jobNameMap.keySet()];
        for(CronTrigger ct : cronJobs){
            cronJobIds.add(ct.Id);
        }
        Assert.areEqual(jobNameMap.size(), cronJobs.size());
        Id mainRunId;
        System.runAs(testUser){
            POS_StatusUpdateDWHScheduler myMainJob = new POS_StatusUpdateDWHScheduler();
            myMainJob.scheduleName = 'POS_StatusUpdateDWHSchedulerTest';
            mainRunId = System.schedule('POS_SttatusUpdateWDHScheduler - Main Run Test', testCron, myMainJob);
        }
        Test.stopTest();
        cronJobs = [SELECT Id FROM CronTrigger WHERE Id = :mainRunId];
        Assert.areEqual(1, cronJobs.size(), 'the main run should be scheduled');
        cronJobs = [SELECT Id FROM CronTrigger WHERE CronJobDetail.Name IN :jobNameMap.keySet()];
        Assert.areEqual(jobNameMap.size(), cronJobs.size(), 'the earlier scheduled jobs should be replaced with new ones');
        for(CronTrigger ct : cronJobs){
            Assert.isFalse(cronJobIds.contains(ct.Id), 'these should all be new scheduled jobs');
        }
    }

    @IsTest
    static void testDeclaredScheduler(){
        User testUser = [SELECT Id FROM User WHERE Username = :username];
        Id testRunId;
        DWHClearingFileNotification__mdt testRecord = DWHClearingFileNotification__mdt.getAll().values()[0];
        String testCron = '0 0 1 * * ?';
        Test.startTest();
        System.runAs(testUser){
            POS_StatusUpdateDWHScheduler myJob = new POS_StatusUpdateDWHScheduler(testRecord.Cycle__c);
            myJob.scheduleName = 'POS_StatusUpdateDWHSchedulerTest';
            testRunId = System.schedule('POS_SttatusUpdateWDHScheduler - Main Run Test', testCron, myJob);
        }
        Test.stopTest();
        List<CronTrigger> cronJobs = [SELECT Id, TimesTriggered, State FROM CronTrigger WHERE Id = :testRunId];
        Assert.areEqual(1, cronJobs.size(), 'this job should be scheduled');
    }

    @IsTest
    static void testTimeChangeLogic(){
        User testUser = [SELECT Id FROM User WHERE Username = :username];
        Map<String, String> cronValuesMap = new Map<String, String>();
        testDt = Datetime.valueOfGmt('2026-03-05 00:00:00'); // midnight GMT on the first day of US DST
        testCurr = Datetime.valueOf('2026-03-05 06:00:00'); // midnight central time on the first day of US DST
        Test.startTest();
        System.runAs(testUser){
            for(DWHClearingFileNotification__mdt rec : DWHClearingFileNotification__mdt.getAll().values()){
                POS_StatusUpdateDWHScheduler.buildCronExpression(rec.Timezone__c, rec.Run_Time__c);
                cronValuesMap.put(rec.Run_Time__c, testTargetTime);
            }
        }
        Test.stopTest();
        Assert.areEqual(DWHClearingFileNotification__mdt.getAll().size(), cronValuesMap.size(), 'we should have a record for each record');
        for(String actual : cronValuesMap.keySet()){
            Assert.areEqual(actual, cronValuesMap.get(actual), 'the key and value should match');
        }
    }

    private static String generateRandomString(Integer len) {
		final String chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789abcdefghijklmnopqrstuvwxyz';
		String randStr = '';
		while (randStr.length() < len) {
		   Integer idx = Math.mod(Math.abs(Crypto.getRandomInteger()), chars.length());
		   randStr += chars.substring(idx, idx+1);
		}
		return randStr; 
	}
}