/*Author: Brian Beaird
Test class for Hourly (VisionLink) Scheduler class
*/
@isTest
public class VL_SchedulerTests {

    public static void generateSchedulerTestData(){
        VL_RegBatchTests.generateSharedTestData();
        
        //Populate master record with active schedule
        VisionLink_Shutdown__c vlMasterShutdown = VL_Utility.getMasterShutdownRecord();
		datetime sched = datetime.now().addSeconds(5);
		vlMasterShutdown.Shutdown_Time__c = sched;
		update vlMasterShutdown;
        
        //China refresh
        Data_Refresh__c chinaRefresh = new Data_Refresh__c();
        chinaRefresh.Unison_China_Load_Date__c = datetime.now().addDays(-2);
        insert chinaRefresh;
    }
    
    //----------------SCHEDULER TESTS-------------------------------
    static testMethod void VLScheduler(){
        //1.) Initiates scheduler
        //2.) Covers "Daily" machine update code
        //3.) Tests disable halt for China dataload
        system.debug('**********Testing VL Scheduler.**********');
        generateSchedulerTestData();
                
        VisionLink_Properties__c updateHour= [select id from VisionLink_Properties__c where name = 'UpdateHour'];
        updateHour.text_value__c = datetime.now().hour().format();
        update updateHour;
        
        //Purposely clear conversion rate
        VL_CountrySettings__c vlSetting = VL_CountrySettings__c.getInstance('cn');
        vlSetting.conversionrate__c = 0;
        update vlSetting;
        
        Test.StartTest();
        HourlyScheduler.start();
        Test.stopTest();
        
        //Verify the disable schedule was not cleared        
        VisionLink_Shutdown__c vlShutdown = new VisionLink_Shutdown__c();
        vlShutdown = VL_Utility.getMasterShutdownRecord();
        system.debug('vlShutdown time: ' + vlShutdown.Shutdown_Time__c);
        date testDate = Date.newInstance(vlShutdown.Shutdown_Time__c.year(),
            vlShutdown.Shutdown_Time__c.month(),vlShutdown.Shutdown_Time__c.day());
        system.AssertEquals(testDate, system.today());
        
        //Verify conversion rate was updated
        double rate = [Select conversionrate from CurrencyType where isocode = 'CNY'].conversionRate;
        system.AssertEquals(rate, VL_CountrySettings__c.getInstance('cn').conversionrate__c);
    }

    static testMethod void VLSchedulerSandbox(){
        //1.) Tests running in sandbox and canceling scheduler via AdminUtility
        
        //Set Environment to null
        VisionLink_Properties__c envProp = new  VisionLink_Properties__c();
        envProp.Name = 'Environment';
        insert envProp;
        
        Test.StartTest();
        HourlyScheduler.start();
        Test.stopTest();
        
        //Verify environment was set
        envProp = [Select name  From visionLink_Properties__c where name = 'Environment'];
        system.AssertNotEquals('', envProp.name);
    }
    
}