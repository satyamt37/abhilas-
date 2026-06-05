@isTest
private class GeocodeInstallAtBatchSchedule_Test {
    
    @isTest
    static void testExecute() {

        Test.startTest();
        
        GeocodeInstallAtBatchSchedule schedulable = new GeocodeInstallAtBatchSchedule();    
        schedulable.execute(null);
        
        List<AsyncApexJob> jobs = [SELECT Id, JobType, ApexClass.Name FROM AsyncApexJob WHERE JobType = 'BatchApex'];
        System.assertEquals(1, jobs.size(), 'Expected 1 batch job to be started');
        System.assertEquals(GeocodeInstallAtBatch.class.getName(), jobs[0].ApexClass.Name, 'Unexpected batchable class');
        
        Test.stopTest();
    }
}