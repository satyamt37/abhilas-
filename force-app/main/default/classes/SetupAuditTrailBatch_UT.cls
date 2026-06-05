@isTest
public class SetupAuditTrailBatch_UT {
    static testMethod void testMethod5(){ 
        
        Admin_Setting__c myCS1 = new Admin_Setting__c();
        myCS1.name = 'Dynatrace Token';
        myCS1.text_value__c = 'test';
        insert myCS1;
   
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new SetupAuditTrailBatch_Mock());
        SetupAuditTrailBatch c = new SetupAuditTrailBatch();
        //Database.QueryLocator ql = c.start(null);
        Database.executeBatch(c);
        //c.finish(null);
        Test.stopTest();
        
    }
}