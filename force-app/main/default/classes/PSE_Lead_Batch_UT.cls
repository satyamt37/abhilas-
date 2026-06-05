@isTest
public with sharing class PSE_Lead_Batch_UT {
    static testmethod void testInactiveScheduler() {
        List <sObject> ls = Test.loadData(Lead.sObjectType, 'LeadTestData');
        lead l = (lead) ls[0]; 
        DateTime lDate = l.LastModifiedDate; 
        system.debug(lDate);
        test.starttest();
            PSE_Inactivate_Lead_Schedule inactivate = new PSE_Inactivate_Lead_Schedule();
            String cronExpr = '0 0 0 15 * ? *';   
            String jobId = System.schedule('testJob', cronExpr, inactivate);
            inactivate.execute(null);       
        test.stoptest();
        Integer executedJobs = [
            SELECT count() FROM AsyncApexJob
            WHERE JobType = 'BatchApex'
            AND ApexClass.Name = 'PSE_Inactivate_Lead_Batch'
        ];
        system.debug('executed job = ' + executedJobs);
        system.assertequals (executedJobs, 0);
    }
    static testmethod void testDeleteScheduler() {
        List <sObject> ls = Test.loadData(Lead.sObjectType, 'LeadTestData');
        lead l = (lead) ls[0]; 
        DateTime lDate = l.LastModifiedDate; 
        system.debug(lDate);
        test.starttest();
            PSE_Lead_Delete_Schedule deletejob = new PSE_Lead_Delete_Schedule();
            String cronExpr = '0 0 0 15 * ? *';   
            String jobId = System.schedule('testJob', cronExpr, deletejob);
            deletejob.execute(null);       
        test.stoptest();
        Integer executedJobs = [
            SELECT count() FROM AsyncApexJob
            WHERE JobType = 'BatchApex'
            AND ApexClass.Name = 'PSE_Delete_Lead_Batch'
        ];
        system.debug('executed job = ' + executedJobs);
        system.assertequals (executedJobs, 0);
    }
    static testmethod void testInactiveBatch() {
        List <sObject> ls = Test.loadData(Lead.sObjectType, 'LeadTestData');
        lead l = (lead) ls[0]; 
        DateTime lDate = l.LastModifiedDate; 
        system.debug(lDate);
        test.starttest();
            PSE_Inactivate_Lead_Batch inactivate = new PSE_Inactivate_Lead_Batch(ls);
            database.executebatch(inactivate, 25);
        test.stoptest();
        lead updatedLead = [select id, inactive__c from lead where lastname = 'testInactive'];
        system.assertequals(true, updatedLead.inactive__c);
    }
    static testmethod void testDeleteBatch() {
        List <sObject> ls = Test.loadData(Lead.sObjectType, 'LeadTestData');
        lead l = (lead) ls[0]; 
        DateTime lDate = l.LastModifiedDate; 
        system.debug(lDate);
        test.starttest();
            PSE_Delete_Lead_Batch deleteBatch = new PSE_Delete_Lead_Batch(ls);
            database.executebatch(deleteBatch, 25);
        test.stoptest();
        integer isdeleted = [select count() from lead where lastname = 'TestDelete'];
        system.assertequals(0, isdeleted);
    }
}