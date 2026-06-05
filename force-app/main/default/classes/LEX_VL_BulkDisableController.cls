public with sharing class LEX_VL_BulkDisableController {
    private static String COUNTRYID = 'China';
    private static String COUNTRYSCHEDULENAME = 'China Schedule';

    @AuraEnabled
    public static List<VisionLink_Shutdown__c> getShutdownHistories() {
        list<VisionLink_Shutdown__c> shutdownHistories = [
                SELECT Id, Name, Date__c, Shutdown_Time__c, Shutdown_Options__c, Dealer_Filter__c,
                        Branch_Code_Filter__c, Email_Warning_Time__c, Email_Body__c, User__c, Shutdown_Start_Time__c,
                        Shutdown_Finish_Time__c, Total_Machines__c, Failures__c, RecordType.Name
                FROM VisionLink_Shutdown__c
                WHERE Name != :COUNTRYSCHEDULENAME
                ORDER by CreatedDate DESC
                LIMIT 10
        ];
        return shutdownHistories;
    }

    @AuraEnabled
    public static Boolean isSchedulerRunning() {
        return (AdminUtility.getHourlyScheduler().size() > 0);
    }

    @AuraEnabled
    public static Boolean isExistingSchedule() {
        VisionLink_Shutdown__c vlShutdown = getVisionLinkShutdown();
        if (vlShutdown == null) {
            return false;
        } else {
            return vlShutdown.Shutdown_Time__c != null;
        }
    }

    @AuraEnabled
    public static VisionLink_Shutdown__c getVisionLinkShutdown() {
        return VL_Utility.getMasterShutdownRecord();
    }


    @AuraEnabled
    public static VisionLinkShutdownWrapper getVisionLinkShutdownWrapper() {
        return new VisionLinkShutdownWrapper();
    }

    public class VisionLinkShutdownWrapper {
        @AuraEnabled public Boolean isSchedulerRunning { public get; private set; }
        @AuraEnabled public Boolean isExistingSchedule { public get; private set; }
        @AuraEnabled public List<VisionLink_Shutdown__c> shutdownHistories { public get; private set; }
        @AuraEnabled public VisionLink_Shutdown__c visionLinkShutdown { public get; private set; }

        public VisionLinkShutdownWrapper() {
            isSchedulerRunning = isSchedulerRunning();
            isExistingSchedule = isExistingSchedule();
            shutdownHistories = getShutdownHistories();
            visionLinkShutdown = getVisionLinkShutdown();
        }
    }

    public class ScheduleWrapper {
        @AuraEnabled public Boolean isSuccess { public get; private set; }
        @AuraEnabled public List<String> messages { public get; private set; }

        public ScheduleWrapper() {
            messages = new List<String>();
            isSuccess = false;
        }
    }

    @AuraEnabled
    public static ScheduleWrapper setDisableSchedule(VisionLink_Shutdown__c vlShutdown) {

        //Round up times
        if (vlShutdown.Shutdown_Time__c != null && vlShutdown.Email_Warning_Time__c != null) {
            vlShutdown.Shutdown_Time__c = VL_Utility.roundScheduleTimes(Datetime.now(), vlShutdown.Shutdown_Time__c);
            vlShutdown.Email_Warning_Time__c = VL_Utility.roundScheduleTimes(Datetime.now(), vlShutdown.Email_Warning_Time__c);
        }

        //Validate and grab any errors
        ScheduleWrapper response = LEX_VL_BulkDisableController.validateBulkDisableInput(vlShutdown);

        System.debug('Messages are: ' + response.messages + ' size is : ' + response.messages.size());

        //Save if no errors
        if (response.messages.size() == 0) {
            return LEX_VL_BulkDisableController.save(vlShutdown);
        }

        //Otherwise, Add error messages to page if validation fails
        else {
            return response;
        }
    }

    private static ScheduleWrapper validateBulkDisableInput(VisionLink_Shutdown__c vlShutdown) {
        ScheduleWrapper response = new ScheduleWrapper();
        VL_Utility.FilterList filter = new VL_Utility.FilterList();

        if (filter.getFilteredMachines(vlShutdown).size() == 0 && filter.numFilters > 0) {
            response.messages.add('No machines found to match filter.');
        } else {
            response.isSuccess = true;
        }

        return response;
    }

    private static ScheduleWrapper save(VisionLink_Shutdown__c vlShutdown) {
        ScheduleWrapper response = new ScheduleWrapper();

        //Use try/catch to grab any errors from validation rules and display on page
        try {
            if(Schema.sObjectType.VisionLink_Shutdown__c.isUpdateable()) update vlShutdown;

            //Insert historical record
            VisionLink_Shutdown__c shutDownHist = new VisionLink_Shutdown__c();
            shutDownHist = vlShutdown.clone(false, false);
            shutDownHist.CountryId__c = COUNTRYID;
            shutDownHist.Date__c = Datetime.now();
            shutDownHist.RecordTypeId = VL_Utility.getShutdownRecordTypeId('Pending Schedule'); //Switch to historical schedule recordtype
            if(Schema.sObjectType.VisionLink_Shutdown__c.isCreateable()) insert shutDownHist;

            response.messages.add('The bulk disable was scheduled sucessfully');
            response.isSuccess = true;
            return response;

        } catch (DmlException ex) {
            response.messages.add(ex.getMessage());
            return response;
        }
    }

    @AuraEnabled
    public static ScheduleWrapper cancelSchedule(VisionLink_Shutdown__c vlShutdown) {
        //Setup history record
        ScheduleWrapper response = new ScheduleWrapper();

        VisionLink_Shutdown__c shutDownHist = new VisionLink_Shutdown__c();
        shutDownHist = vlShutdown.clone(false, false);

        //Clear out shutdown fields
        vlShutdown.Shutdown_Time__c = null;
        vlShutdown.Dealer_Filter__c = null;
        vlShutdown.Branch_Code_Filter__c = null;
        vlShutdown.Email_Warning_Time__c = null;
        vlShutdown.Shutdown_Options__c = null;
        vlShutdown.Branch_Code_Options__c = null;
        vlShutdown.Dealer_Filter_Options__c = null;
        if(Schema.sObjectType.VisionLink_Shutdown__c.isUpdateable()) update vlShutdown;

        //Insert historical record
        shutDownHist.RecordTypeId = VL_Utility.getShutdownRecordTypeId('Cancelation'); //Switch to cancelation recordtype
        shutDownHist.Date__c = Datetime.now();
        if(Schema.sObjectType.VisionLink_Shutdown__c.isCreateable()) insert shutDownHist;

        //Change recordtype of the current "Pending" schedule record
        vlShutdown = [
                SELECT Id
                FROM VisionLink_Shutdown__c
                WHERE RecordTypeId = :VL_Utility.getShutdownRecordTypeId('Pending Schedule')
        ];
        vlShutdown.RecordTypeId = VL_Utility.getShutdownRecordTypeId('Schedule');
        if(Schema.sObjectType.VisionLink_Shutdown__c.isUpdateable()) update vlShutdown;

        response.isSuccess = true;
        return response;
    }

    @AuraEnabled
    public static ScheduleWrapper startHourlyScheduler() {
        ScheduleWrapper response = new ScheduleWrapper();
        HourlyScheduler.start();
        response.isSuccess = true;
        return response;
    }
}