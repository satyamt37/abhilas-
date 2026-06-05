/*
This class primarily controls the hourlyMonitor VF page, which is monitored by SiteScope in Prod to make
sure the HourlyScheduler scheduled job is always running.

However, this class can also be scheduled itself, and its execute method will do a simple monitoring
of the HourlyScheduler job. This is to allow ad-hoc monitoring in TRAIN without worrying about
excessive SiteScope alerts.
*/

global with sharing class HourlyMonitorController implements Schedulable{

    public string status {get; set;}
        
    public void checkRunning(){
        list<crontrigger> hourlyCron = AdminUtility.getHourlyScheduler();
        system.debug('Cron size: ' + hourlyCron);
        if (hourlyCron.size() > 0){
            status = 'Running.';
        }
        else{
            status = 'Not running.';
        }
    }
    
    
    
    public static void start(){
        if (Test.isRunningTest()){
        	system.debug('Starting test schedule');
            System.schedule('HourlyMonitorTest (VisionLink)', AdminUtility.hourlyCron, New HourlyMonitorController ());
        }
        else{
            //Seconds Minutes Hours Day_of_month Month Day_of_week optional_year        
            System.schedule('HourlyMonitor (VisionLink)', AdminUtility.hourlyMonitorCron, New HourlyMonitorController ());   
        }   
    }
    
    global void execute(SchedulableContext ctx){
        checkRunning();
        system.debug('status: ' + status);
        if (VisionLink_Properties__c.getInstance('Send Exception Emails').checkbox_value__c == true &&
        		(status == 'Not running.' || Test.isRunningTest())){
            //Send alert
            string envName = AdminUtility.getEnvironmentByCustomSetting();
            Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();              
            list<String> toAddresses = AdminUtility.getVLAdminEmails();
            mail.setToAddresses(toAddresses);
            mail.setSubject('Hourly Scheduler Not Running - ' + envName);
            mail.setHtmlBody('Hourly Scheduler not running');
            Messaging.sendEmail(new Messaging.SingleEmailMessage[] { mail });
        }
    }
// Commented out during API upgrade from 25 to 31. Test methods must be separate
// Chuck Srodka -- User Story 19545    
/*     static testMethod void testHourlyMonitorNotRunning(){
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
    } */
}