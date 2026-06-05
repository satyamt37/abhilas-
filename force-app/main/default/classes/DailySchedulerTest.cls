@isTest
private class DailySchedulerTest {

    static testMethod void testDailySchedule() {
    	CP_TestData.addPortalManagerOverageIDForTests();
    	User user = CP_TestData.createTestCAUser();
    	Account acct = [select id, name, CA_Invoices_Available__c from Account 
    		where recordtypeid = :CP_Utility.getCARecordType()];
    	
    	Contact cont = [select id, AccountId from contact where id = :user.ContactId];
    	cont.CA_Invoice_Notifications__c = true;
    	update cont;
    	
    	system.assertEquals(false, acct.CA_Invoices_Available__c);
    	acct.CA_Invoices_Available__c = true;
    	update acct;
    	
        Test.StartTest();
        DailyScheduler.start();
        Test.stopTest();
        
        acct = [select CA_Invoices_Available__c from account where id = :acct.Id];
        
        //system.assertEquals(false, acct.CA_Invoices_Available__c);//kjhb 08/2018 commerical acocunt removal project
        //  DailyschedulerTest and Dailyscheduler needs to be removed completly. kjhb 08/2018
    }
}