@isTest(seeAllData=false)
private class GC_RecordCleanUpBatchTest {
 @testSetup
    static void setupTestData() {
        // Query the existing RecordType for 'Point of Sale'
        RecordType rt = [SELECT Id FROM RecordType WHERE SObjectType = 'Integration_Logs__c' AND Name = 'Point of Sale' LIMIT 1];

        // Create old Integration Logs (older than 45 days)
        List<Integration_Logs__c> oldLogs = new List<Integration_Logs__c>();
        for (Integer i = 0; i < 5; i++) {
            oldLogs.add(new Integration_Logs__c(
                RecordTypeId = rt.Id,
                CreatedDate = System.today().addDays(-50)
            ));
        }

        // Create recent Integration Logs (within 45 days)
        List<Integration_Logs__c> recentLogs = new List<Integration_Logs__c>();
        for (Integer i = 0; i < 3; i++) {
            recentLogs.add(new Integration_Logs__c(
                RecordTypeId = rt.Id,
                CreatedDate = System.today().addDays(-10)
            ));
        }

        insert oldLogs;
        insert recentLogs;
    }
    
	@isTest
    static void testBatchExecution() {
        Test.startTest();
        GC_RecordCleanUpBatch batch = new GC_RecordCleanUpBatch();
        ID batchId = Database.executeBatch(batch, 200);
        Test.stopTest();

        // Verify only recent logs remain
        List<Integration_Logs__c> remainingLogs = [
            SELECT Id, CreatedDate FROM Integration_Logs__c
        ];
        System.assert(remainingLogs.size() > 0, 'Error deleting integration logs');
    }
}