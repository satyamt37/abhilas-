/*
This page controller uses the Visionlink_History__c object, however the actual data is stored in various rows in the
Properties table.  The fields in the Visionlink_History are there simply as placeholders and allow us to use
apex input/output fields as well as the translation workbench for the field labels.  
*/

public with sharing class VL_BulkDisableController {

        //Hardcoded for now. If more countries are added, lookup user's department (allow admins to manually select)
    private static string COUNTRYID = 'China';
        
    public VisionLink_Shutdown__c vlShutdown {get; set;}
    public list<VisionLink_Shutdown__c> shutdownHistories {get; set;}
    public boolean existingSchedule{get;set;}
    public boolean schedulerRunning {get; set;}	//Refers to scheduled job running in Salesforce
    
    public VL_BulkDisableController (){
        initialize();
        }
    
    private void initialize(){
        existingSchedule = false;
        schedulerRunning = false;
        vlShutdown = VL_Utility.getMasterShutdownRecord();
        if (vlShutdown.shutdown_time__c != null){
                existingSchedule = true;
        }
        if (AdminUtility.getHourlyScheduler().size() > 0){
                schedulerRunning = true;
        }
        
        //Set user field to current user
        vlShutdown.User__c = Userinfo.getFirstName() + ' ' + Userinfo.getLastName();
        
        //Get history records
        shutdownHistories = [select id, name, date__c, shutdown_time__c, shutdown_options__c, dealer_filter__c, 
                            branch_code_filter__c, email_warning_time__c, email_body__c, user__c, Shutdown_Start_Time__c,
                            Shutdown_Finish_Time__c, Total_Machines__c, Failures__c, RecordType.Name
                                from VisionLink_Shutdown__c where name != 'China Schedule' order by createddate desc limit 10];
    }
    
    public PageReference setDisableSchedule(){
        
        //Round up times
        if (vlShutdown.shutdown_time__c != null && vlShutdown.Email_Warning_Time__c!= null){
                vlShutdown.shutdown_time__c = VL_Utility.roundScheduleTimes(datetime.now(), vlShutdown.shutdown_time__c);
                vlShutdown.Email_Warning_Time__c = VL_Utility.roundScheduleTimes(datetime.now(), vlShutdown.Email_Warning_Time__c);     
        }
                
        //Validate and grab any errors
        List<String> messages = validateBulkDisableInput();
        
        system.debug('Messages are: ' + messages + ' size is : ' + messages.size()); 
        
        //Save if no errors
        if(messages.size() == 0){
            return save();
        }
        
        //Otherwise, Add error messages to page if validation fails
        else{
           for(String msg:messages){
                this.addMessage(ApexPages.Severity.ERROR, msg);
            }
            return ApexPages.currentPage();   
                }          
    }
    
    private List<String> validateBulkDisableInput(){
        List<String> result = new List<String>();
                VL_Utility.FilterList filter = new VL_Utility.FilterList();
                
                if (filter.getFilteredMachines(vlShutdown).size() == 0 && filter.numFilters > 0){
                        result.add('No machines found to match filter.');
                }
        return result;
    }
    
    private void addMessage(ApexPages.Severity severity,String message){
        ApexPages.Message myMsg = new ApexPages.Message(severity,message);                     
        ApexPages.addMessage(myMsg);
    }
    
    private PageReference save(){
        //Use try/catch to grab any errors from validation rules and display on page
        try{
                update vlShutdown;
                existingSchedule = true;    
                
                //Insert historical record
                VisionLink_Shutdown__c shutDownHist= new VisionLink_Shutdown__c();              
                shutDownHist = vlShutdown.clone(false, false);
                shutDownHist.CountryId__c = COUNTRYID;
                shutDownHist.date__c = datetime.now();
                shutDownHist.RecordTypeId = VL_Utility.getShutdownRecordTypeId('Pending Schedule'); //Switch to historical schedule recordtype
                insert shutDownHist;              
                                    
                ApexPages.Message infoMessage = new ApexPages.Message(ApexPages.Severity.INFO,'The bulk disable was scheduled sucessfully');
                ApexPages.addMessage(infoMessage);
                initialize();
                return ApexPages.currentPage();
        }
        catch(DmlException ex){
                ApexPages.addMessages(ex);
                return null;
       }
    }
    
    
    public PageReference cancelSchedule(){
        //Setup history record
        VisionLink_Shutdown__c shutDownHist= new VisionLink_Shutdown__c();
        shutDownHist = vlShutdown.clone(false, false);
        
        //Clear out shutdown fields
        vlShutdown.shutdown_time__c = null;
        vlShutdown.dealer_filter__c = null;
        vlShutdown.branch_code_filter__c = null;
        vlShutdown.email_warning_time__c = null;
        vlShutdown.Shutdown_Options__c = null;
        vlShutdown.Branch_Code_Options__c = null;
        vlShutdown.Dealer_Filter_Options__c = null;
        update vlShutdown;
        existingSchedule = false;
        
        //Insert historical record
        shutDownHist.RecordTypeId = VL_Utility.getShutdownRecordTypeId('Cancelation'); //Switch to cancelation recordtype
        shutDownHist.date__c = datetime.now();
        insert shutDownHist;
        
        //Change recordtype of the current "Pending" schedule record
        vlShutdown = [select id from VisionLink_Shutdown__c 
                                                where recordTypeid = :VL_Utility.getShutdownRecordTypeId('Pending Schedule')];
        vlShutdown.RecordTypeId = VL_Utility.getShutdownRecordTypeId('Schedule');
        update vlShutdown;
        initialize();
        
        return ApexPages.currentPage();
    }
    
    public PageReference startHourlyScheduler(){
        hourlyScheduler.start();
        initialize();
        return ApexPages.currentPage();         
    }
}