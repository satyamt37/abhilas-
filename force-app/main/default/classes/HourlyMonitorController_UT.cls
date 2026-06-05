@isTest
private class HourlyMonitorController_UT{

    static testMethod void testHourlyMonitorNotRunning(){
        Test.startTest();
        
        //Initiate page
        PageReference pageRef = Page.hourlyMonitor;
        Test.setCurrentPage(pageRef);
        HourlyMonitorController monController = new HourlyMonitorController();
        
        //Kill any existing job
        Savepoint sp = Database.setSavepoint();
        for (crontrigger cron : AdminUtility.getHourlyScheduler()){
            system.abortJob(cron.id);
        }
        
        //Verify nothing is running
        monController.checkRunning();       
        system.assertEquals('Not running.', monController.status);
        
        
        //Verify scheduler is running
        //VL_SchedulerTests.generateSchedulerTestData();
        //hourlyScheduler.start();
        //monController.checkRunning();
        //system.assertEquals('Running.', monController.status);
        Test.stopTest();
    }
    
        
    static testMethod void testHourlyMonitorSchedule(){
        list<VisionLink_Properties__c> customSettings = new list<VisionLink_Properties__c>();
        VisionLink_Properties__c envProp = new VisionLink_Properties__c();
        envProp.Name = 'Environment';
        envProp.text_value__c = 'PROD';
        customSettings.add(envProp);
        
        VisionLink_Properties__c adminEmails = new VisionLink_Properties__c();
        adminEmails.Name = 'Admin Emails';
        adminEmails.text_value__c = 'vltest@cat.com';
        customSettings.add(adminEmails);        
        
        VisionLink_Properties__c exceptionEmail = new VisionLink_Properties__c();
        exceptionEmail.Name = 'Send Exception Emails';
        exceptionEmail.checkbox_value__c = true;
        customSettings.add(exceptionEmail);
        
        insert customSettings;
        
        //Initiate monitor page
        PageReference pageRef = Page.hourlyMonitor;
        Test.setCurrentPage(pageRef);
        HourlyMonitorController monController = new HourlyMonitorController();
        
        Test.startTest();
        System.schedule('Testing', '0 00 0-23 * * ?', New HourlyMonitorController());
        
        //Verify scheduler is running
        monController.checkRunning();
        system.assertEquals('Running.', monController.status);
        
        Test.stopTest();
    }
    
}