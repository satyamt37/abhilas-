@isTest(seeAllData = false)
public class CVA_ServiceIntervalCaseExpTest {
    
    @testSetup
    public static void createCaseData() {
		String sourceDB = getCvaServiceIntervalExpirationConditional('Source_Database__c');
		String status = getCvaServiceIntervalExpirationConditional('Status');
		String caseType = getCvaServiceIntervalExpirationConditional('Type');
        Account testAccount = new Account (Name = 'Test Account');
        testAccount.CurrencyIsoCode = 'USD';
        testAccount.SOURCE__c = sourceDB;
        insert testAccount;
        
        Case newCase = new Case(AccountId = testAccount.Id);
        newCase.Type = caseType;
		newCase.Status = status;
        insert newCase;
		Test.setCreatedDate(newCase.Id, DateTime.now().addDays(-2));
		newCase.CVA_Interval_Expiration_Date__c = Date.today().addDays(-1);
		update newCase;
    }
    
    @isTest
    public static void testCasesHavingExpiredIntervalDate() {
        Test.startTest();
        CVA_ServiceIntervalCaseExpirationBatch obj = new CVA_ServiceIntervalCaseExpirationBatch();
        Database.executeBatch(obj, obj.maxBatchSize);
        String CRON_EXP = '0 6 * * * ?';
        Id jobId = System.schedule('CVA_ServiceIntervalCaseExpirationBatch', CRON_EXP, new CVA_ServiceIntervalCaseExpScheduler());
        Test.stopTest();
        Case caseRecord = [SELECT Id, Status, CVA_Interval__c FROM Case LIMIT 1];
        System.assertEquals('Cancelled', caseRecord.Status);
		System.assertEquals('Unfulfilled', caseRecord.CVA_Interval__c);
        
        //Testing the scheduler
        CronTrigger ct = [SELECT Id, CronExpression, TimesTriggered, 
                          NextFireTime
                          FROM CronTrigger WHERE id = :jobId];
        
        // Verify the expressions are the same
        System.assertEquals(CRON_EXP, 
                            ct.CronExpression);
    }

	
    @isTest
    public static void testCasesNotHavingExpiredIntervalDate() {
		Case caseRecord = [SELECT Id, Status, CVA_Interval__c FROM Case LIMIT 1];
		String testStatus = caseRecord.Status;
		caseRecord.CVA_Interval_Expiration_Date__c = Date.today().addDays(2);
		Test.setCreatedDate(caseRecord.Id, DateTime.now().addDays(-2));
		update caseRecord;
        Test.startTest();
        CVA_ServiceIntervalCaseExpirationBatch obj = new CVA_ServiceIntervalCaseExpirationBatch();
        Database.executeBatch(obj, obj.maxBatchSize);
        String CRON_EXP = '0 6 * * * ?';
        Id jobId = System.schedule('CVA_ServiceIntervalCaseExpirationBatch', CRON_EXP, new CVA_ServiceIntervalCaseExpScheduler());
        Test.stopTest();
        caseRecord = [SELECT Id, Status, CVA_Interval__c FROM Case WHERE Id = :caseRecord.Id];
        System.assertEquals(testStatus, caseRecord.Status);
        
        //Testing the scheduler
        CronTrigger ct = [SELECT Id, CronExpression, TimesTriggered, 
                          NextFireTime
                          FROM CronTrigger WHERE id = :jobId];
        
        // Verify the expressions are the same
        System.assertEquals(CRON_EXP, 
                            ct.CronExpression);
    }
	
    @isTest
    public static void testCasesWithStatusThatShouldntGetUpdated() {
		Case caseRecord = [SELECT Id, Status, CVA_Interval__c FROM Case LIMIT 1];
		caseRecord.Status = 'On Hold';
		update caseRecord;
        Test.startTest();
        CVA_ServiceIntervalCaseExpirationBatch obj = new CVA_ServiceIntervalCaseExpirationBatch();
        Database.executeBatch(obj);
        String CRON_EXP = '0 6 * * * ?';
        Id jobId = System.schedule('CVA_ServiceIntervalCaseExpirationBatch', CRON_EXP, new CVA_ServiceIntervalCaseExpScheduler());
        Test.stopTest();
        caseRecord = [SELECT Id, Status, CVA_Interval__c FROM Case WHERE Id = :caseRecord.Id];
        System.assertEquals('On Hold', caseRecord.Status);
        
        //Testing the scheduler
        CronTrigger ct = [SELECT Id, CronExpression, TimesTriggered, 
                          NextFireTime
                          FROM CronTrigger WHERE id = :jobId];
        
        // Verify the expressions are the same
        System.assertEquals(CRON_EXP, 
                            ct.CronExpression);
    }

	private static String getCvaServiceIntervalExpirationConditional(String field){
		String value;
		for(CVA_ServiceIntervalCaseExpirationSetting__mdt rec : CVA_ServiceIntervalCaseExpirationSetting__mdt.getAll().values()){
			if(rec.Type__c=='Conditional' && rec.Field__c==field && rec.Value__c!=null){
				return rec.Value__c;
			}
		}
		return value;
	}
}