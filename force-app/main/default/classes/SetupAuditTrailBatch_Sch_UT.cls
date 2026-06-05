@isTest
public class SetupAuditTrailBatch_Sch_UT {
    
    static testmethod void test1(){
        
         Admin_Setting__c myCS1 = new Admin_Setting__c();
        myCS1.name = 'Dynatrace Token';
        myCS1.text_value__c = 'test';
        insert myCS1;
        
        Test.StartTest();
        Test.setMock(HttpCalloutMock.class, new SetupAuditTrailBatch_Mock());
            SetupAuditTrailBatch_Sch b = new SetupAuditTrailBatch_Sch();
        	b.execute(null);
    List<AsyncApexJob> jobs = [SELECT Id, JobType, ApexClass.Name FROM AsyncApexJob WHERE JobType = 'BatchApex'];
        System.assertEquals(1, jobs.size(), 'Expected 1 batch job to be started');
        System.assertEquals(SetupAuditTrailBatch.class.getName(), jobs[0].ApexClass.Name, 'Unexpected batchable class');
        Test.StopTest();
    }

}