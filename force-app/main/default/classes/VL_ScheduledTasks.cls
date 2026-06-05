/*The VisionLink Scheduler flow:
    1.) Call a new instance of VLStatusScheduler
    2.) The "execute" method calls up to 4 different batch jobs and tasks, processing one record at a time to avoid governor API limits
            a.) VL_StatusBatch
            b.) Individual disable/derate batch (for individually scheduled machines)
            c.) Send Lead time e-mail (for bulk disable/derate)
            d.) Bulk disable/derate for VL machines (and clear exception flag)                  
    3.) The Batch jobs pass Asset__c records one at a time to the various methods to update the status and start mode
*/

public with sharing class VL_ScheduledTasks{

    public List<Asset__c> statusAssets = new List<Asset__c>();
    public boolean testClass;    //Flag for if this is called from a test class to skip API callout
    public integer testResCode;  //Dummy http response code set by testing class
    public string testResponse;  //Dummy http response set by testing class
    VL_StatusBatch statusBatch; 
    VL_SetBatch setBatch;
    
    public void runVisionLinkTasks(){
        string env;
        
        //Assign test information if applicable
        statusBatch =  new VL_StatusBatch();
        setBatch = new VL_SetBatch();
        if  (testClass == true){
            statusBatch.testClass = true;
            statusBatch.testResCode = testResCode;
            statusBatch.testResponse = testResponse;
            setBatch.testClass = true;          
            setBatch.testResCode = testResCode;
            setBatch.testResponse = testResponse;
        }
        
        if (Test.isRunningTest()){
            env = AdminUtility.getEnvironmentByCustomSetting();
        }
        else{
            env = AdminUtility.getEnvironmentByUser();
        }
        
        //Kill scheduler if it's running in any sandbox
        if (env != 'PROD'){
            system.debug('Sandbox env (' + env + ') detected.  Killing scheduler and initiating refresh reset class');
            AdminUtility.resetRefresh();
        }
        else{           
                runIndividualSchedule();
                sendLeadEmail();
                runBulkDisable();
                runStatusBatch();       
                updateConversionRate();
        }
        
    }
        
    
    void runStatusBatch(){
        /*************************Status Update batch****************************************
        //This periodically polls machines that have pending machines to see if they have taken effect
        //It has two schedules: 1 that runs hourly and another that runs daily at 1 am CST
        //This is to minimize purposeless hourly polling of machines that don't need it*/
        
        VisionLink_Properties__c hourProp = VisionLink_Properties__c.getInstance('UpdateHour');
        //string updateHour = hourProp.text_value__c;
        integer nowHour = datetime.now().hour();
        integer updateHour = integer.valueOf(hourProp.text_value__c);
        
        //ALM 3795 - Added a switch statement by using existing unused custom setting. New soql query limits assets to those on booked contracts.
        boolean newCodeSwitch = hourProp.Checkbox_Value__c;
        if (nowHour == updateHour){       
            if(newCodeSwitch){
                //Daily Update: All VL machines with a contract status of BOOKED      
                statusAssets = [Select id, name, serialNumber__c, Contract_Number__c, start_mode__c, 
                                tamper_level__c, Schedule_Command__c, source__c
                                from Asset__c 
                                where recordtypeid = :VL_Utility.getVisionLinkRecordTypeId() and Schedule_Command__c = null and contract_status_code__c = 'BOOKED'];    
            }
            else{
                //Daily Update: All VL machines         
                statusAssets = [Select id, name, serialNumber__c, Contract_Number__c, start_mode__c, 
                                tamper_level__c, Schedule_Command__c, source__c
                                from Asset__c 
                                where recordtypeid = :VL_Utility.getVisionLinkRecordTypeId() and Schedule_Command__c = null];         	        
            }
        }
        
        //Hourly Update: only for machines that we expect will likely be updated soon (allow the daily update a 5-hour window)
        //Criteria: 1.) Has pending commands.  2.) Status is not "AssetOff".  3.) Start mode is not null            
        else if (nowHour < updateHour || nowHour > updateHour + 5){
            statusAssets = [Select id, name, serialNumber__c, Contract_Number__c, start_mode__c, 
            	tamper_level__c, Schedule_Command__c, source__c 
            from Asset__c 
            where recordtypeid = :VL_Utility.getVisionLinkRecordTypeId() and source__c = 'CN_CCFL_OU' and Schedule_Command__c = null and
            (Pending_Start_Mode_Status__c != null or Pending_Tamper_Level_Status__c != null)
            and visionlink_status__c != 'AssetOff' and current_start_mode__c != null and visionlink_last_updated__c < 10];
        }
        
        //If any machines need updating, execute the batch
        if (!(statusAssets.isempty())){
            system.debug('Running status update batch.');
            statusBatch.assets = statusAssets;
            database.executebatch(statusBatch, 1);
        }   
    }
    
    
    void runIndividualSchedule(){
        /*****************************Individual Machine disable/derate*****************
        //Disable or Derate any individual machine that has been set to have it scheduled*/
        List<Asset__c> vlIndAssets = new List<Asset__c>();
        vlIndAssets = [Select id, name, serialNumber__c, current_tamper_level__c, start_mode__c, 
                        schedule_command__c, Pending_Start_Mode_Status__c, source__c, Module_Type__c, SIM_Number__c
                        from Asset__c 
                        where recordtypeid = :VL_Utility.getVisionLinkRecordTypeId()
                        and source__c = 'CN_CCFL_OU' and time_until_schedule__c < .5];
        
        if (!(vlIndAssets.isempty())){
            system.debug('Kicking off Individual Action');
            setBatch.assets = vlIndAssets;
            setBatch.commandType = 'StartMode';
            database.executebatch(setBatch, 10);    
        }        
    }

            
    void sendLeadEmail(){
        /*********************************Lead Time E-mail************************************
        //Send out an e-mail notification about an impending automatic shutdown*/
        VisionLink_Shutdown__c vlShutdown = VL_Utility.getMasterShutdownRecord();
              
        datetime emailTime = vlShutdown.Email_Warning_Time__c;
        system.debug('Checking to see if Lead time e-mail should be sent.  Next schedule: ' + emailTime);
        if (emailTime != null && emailTime.date() == Datetime.now().date() && emailTime.hour() == Datetime.now().hour()){
            
            //Figure out what environment we're sending from by using the custom setting
            VisionLink_Properties__c envProp = VisionLink_Properties__c.getInstance('Environment');
            string envName = AdminUtility.getEnvironmentByCustomSetting();
            
            Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
            
            String[] toAddresses = new String[]{};
            
            //Send e-mail to anyone in the China VL shutdown group
            List<String> userList = new List<String>();
		    Group g = [SELECT (select userOrGroupId from groupMembers) FROM group WHERE developername = 'VisionLink_Shutdown_China']; 
			for (GroupMember gm : g.groupMembers) {        
				userList.add(gm.userOrGroupId);
			}    
			User[] usr = [SELECT email FROM user WHERE id IN :userList and isactive = true];    
			for(User u : usr) {        
				toAddresses.add(u.email);
			}
            
            
            system.debug('Mail going out to: ' + toAddresses);
                            
            mail.setToAddresses(toAddresses);
            
            string orginfo = userinfo.getOrganizationId() + ' ' + userinfo.getOrganizationName();
            mail.setSenderDisplayName('Salesforce Support - ' + envName);
            mail.setSubject('VisionLink Machines to be shutdown-' + envName.toUpperCase());         
            system.debug('email message in visionlinkscheduler is' + vlShutdown.Email_Body__c);         
            mail.setHtmlBody(vlShutdown.Email_Body__c);
            mail.setCharset('UTF-8');
            Messaging.sendEmail(new Messaging.SingleEmailMessage[] { mail });
        }
    }
    
    public void runBulkDisable(){
        //VL_SetBatch setBatch = new VL_SetBatch();
        /**************************Bulk disable/derate*********************************
        //Run the bulk disable batch if it is time*/
        datetime shutdownTime;
        VisionLink_Shutdown__c vlShutdown = VL_Utility.getMasterShutdownRecord();
        
        shutdownTime = vlShutdown.Shutdown_Time__c;
            
        system.debug('Checking to see if disable should run.  Next schedule: ' + shutdownTime);
        Data_Refresh__c chinaRefresh = [select Unison_China_Load_Date__c from Data_Refresh__c];
        system.debug('Last China Update: ' + chinaRefresh.Unison_China_Load_Date__c);
        
        if (shutDownTime != null && shutDownTime.date() == Datetime.now().date() && shutDownTime.hour() == Datetime.now().hour()){
            if (datetime.Now() < chinaRefresh.Unison_China_Load_Date__c.addHours(24)){
                system.debug('Kick off the bulk shutdown: ' + vlShutdown.shutdown_options__c);
                
                list<Asset__c> assetsToShutdown = new List<Asset__c>();
                
                
                //Base list of eligible machines
                assetsToShutdown= [SELECT id, Name, serialNumber__c, Current_Tamper_Level__c, start_mode__c,
                            Pending_Start_Mode_Status__c, source__c, Module_Type__c, SIM_Number__c FROM Asset__c
                            WHERE recordtypeid = :VL_Utility.getVisionLinkRecordTypeId()
                            and source__c = 'CN_CCFL_OU' 
                            AND Machine_Shutdown_Eligible__c = 1];
                            
                system.debug('Base list of assets: ' + assetsToShutdown.size());                            
                
                                     
                //Apply filters if they exist
                VL_Utility.FilterList filter = new VL_Utility.FilterList();                
                list<Asset__c> filteredAssets = filter.getFilteredMachines(vlShutdown);
                system.debug('Num of filters assets: ' + filteredAssets.size());
                if (filteredAssets.size() > 0){
                    //Pull Assets for shutdown that appear in either filter results
                    assetsToShutdown= [SELECT id, Name, serialNumber__c, Current_Tamper_Level__c, start_mode__c,
                                     Pending_Start_Mode_Status__c, source__c, Module_Type__c, SIM_Number__c from Asset__c
                                     where id in :assetsToShutdown and id in :filteredAssets]; 
                                     //(id in :branchIds or id in :dealerIds)];
                }
                
                //Update pending shutdown record
                VisionLink_Shutdown__c vlShutdownPending = VL_Utility.getPendingShutdownRecord();
                vlShutdownPending.Shutdown_Start_Time__c = datetime.now();
                vlShutdownPending.Shutdown_Finish_Time__c = datetime.now();
                vlShutdownPending.RecordTypeId = VL_Utility.getShutdownRecordTypeId('Schedule');
                vlShutdownPending.Total_Machines__c = assetsToShutdown.size();
                update vlShutdownPending;
                
                
                system.debug('# of Assets to VL_SetBatch for bulk shut down is ' + assetsToShutdown.size());
                setBatch.assets = assetsToShutdown;  
                system.debug('vlShutdown info: '+vlshutdown);
                setBatch.command = vlShutdown.shutdown_options__c;
                setBatch.commandType = 'StartMode';
                setBatch.vlShutdown = vlShutdownPending;
                
                database.executebatch(setBatch, 10);
                
                //Clear dates to reset the master schedule record
                vlShutdown.Shutdown_Time__c = null;
                vlShutdown.Email_Warning_Time__c = null;
                update vlShutdown;                

            }        
            else{
                system.debug('Data refresh is too old; aborting bulk action');                
                sendBulkDisableAlert(); //If > 24 hours have passed since last data load, abort the disable and send an alert
                VL_Utility.resetExceptions(vlShutdown);
            }
        }
    }   
    
    void sendBulkDisableAlert(){
        Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
                
        list<String> toAddresses = VL_Utility.getChinaSUEmails();
        
        //Send e-mail to admins and China SU's    
        for (User usr : [select email from user where profile.name = 'System Administrator' and isActive = true]){
            toAddresses.add(usr.email);
        } 
        
        system.debug('Mail going out to: ' + toAddresses);
        mail.setToAddresses(toAddresses);
        string orginfo = userinfo.getOrganizationId() + ' ' + userinfo.getOrganizationName();
        mail.setSenderDisplayName('Salesforce Support - ');
        mail.setSubject('Unison China Dataload Not Completed, Bulk Disable Not Run' );                      
        mail.setHtmlBody('VisionLink Bulk Disable was not run due to Unison China Data Refresh not complete');
        Messaging.sendEmail(new Messaging.SingleEmailMessage[] { mail });   
    }
    
    void updateConversionRate(){
    	VL_CountrySettings__c vlSetting = VL_CountrySettings__c.getInstance('cn');
    	double settingRate = vlSetting.ConversionRate__c;
    	double actualRate = [Select conversionrate from CurrencyType where isocode = 'CNY'].conversionRate;
    	if (settingRate !=  actualRate){
    	 	vlSetting.ConversionRate__c = actualRate;
    	 	update vlSetting;
    	}
    }
}