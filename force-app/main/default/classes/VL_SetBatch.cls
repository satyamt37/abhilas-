/*Author: Brian Beaird
Batch class for VisionLink set commands that accepts a query string
*/
global with sharing class VL_SetBatch implements Database.Batchable<sObject>, Database.AllowsCallouts,Database.Stateful{

    public List<Asset__c> assets;
    
    public string commandType;                          //StartMode, TamperLevel, ControlFlag
    public String command;                              //For Bulk action, the command to disable or derate
    boolean isBulkShutdown = false;
    string prevStartMode;                               //Used for reverting in case of error
    string prevPending;                                 //Used for reverting pending status
    integer totalAssets = 0;                            //Counter of total assets processed
    list<String> assetList = new list<String>();        //List of Assets processed
    list<String> failedAssets = new list<String>();     //List of Assets that fail to update
    public VisionLink_Shutdown__c vlShutdown;
    
    //Flags for running from test classes
    public boolean testClass;    //Flag for if this is called from a test class to skip API callout
    public integer testResCode;  //Dummy http response code set by testing class
    public string testResponse;  //Dummy http response set by testing class

    global List<Asset__c> start(Database.BatchableContext info){ 
        system.debug('Command at start of list: ' + command);
        if (command == 'Disabled' || command == 'Derated'){
            isBulkShutdown = true;
            
            //For bulk shutdown, lookup shutdown record to tie assets, mark start time, and update record type
            //vlShutdown = VL_Utility.getPendingShutdownRecord();       
            vlShutdown.Shutdown_Start_Time__c = datetime.now();
            if(Schema.SObjectType.VisionLink_Shutdown__c.isUpdateable()) update vlShutdown;
        }
        
        return assets;
    }
       
    global void execute(Database.BatchableContext BC, List<Asset__c> scope){
        system.debug('Executing set batch');
        VL_Api vlApi= new VL_Api ();
        list<Visionlink_History__c> vlHistories =  new list<Visionlink_History__c>();
        
        if (testClass == true){
            vlApi.testClass = true;
            vlApi.testResCode = testResCode;
            vlApi.testResponse = testResponse; 
        }        
        
        
        List<Asset__c> assetsToUpdate = new List<Asset__c>();
        for(Asset__c a : scope){
            Visionlink_History__c vlHistory = new Visionlink_History__c();
          //  command = 'NormalOperation';
            system.debug('Batch action on: ' + a.Id + '. Type: ' + commandType + ' Command: ' + command);           
            vlApi.objAsset = a;
            string result;          
            
             
            //For clearing control flag/tamper level after contract expiration
            if (commandType == 'Expired'){
           
          
                
                //set start mode.
                  string startresult = vlApi.setStartMode();
                  

                  vlApi.objAsset.Start_Mode__c = a.Start_Mode__c;
                  
                  system.debug('Start result: ' + startresult );
                  
                  vlHistory = vlApi.prepareHistory('StartMode');
                  vlHistory.User__c = 'System';
                  vlHistory.Command_Value__c = 'NormalOperation ';

                  
                   if (startresult == '0'){
                    system.debug('Successful result');
                    a = vlApi.objAsset;
                    vlHistories.add(vlHistory);
                }
                else
                {
                    system.debug('Failed Start result: ' + a.Pending_Start_Mode_Status__c );
                    vlHistory.Failure__c = true;
                    vlHistory.Result__c = startresult;
                    vlHistories.add(vlHistory);
                } 
                        system.debug('Checking permissions for setting command...' + vlHistories );

                //Tamper level first
                vlApi.objAsset.Tamper_Level__c = a.Tamper_Level__c;
                string tamperResult = vlApi.setTamperLevel();
                
                vlHistory = vlApi.prepareHistory('TamperLevel');
                vlHistory.Date__c = datetime.now().addSeconds(5);   //Make sure tamper flag entry shows up after start mode level

                vlHistory.User__c = 'System';
                vlHistory.Command_Value__c = 'Expired - Off ';
                
                if (tamperResult == '0'){
                    system.debug('Successful result');
                    a = vlApi.objAsset;
                    vlHistories.add(vlHistory);
                }
                else
                {
                    system.debug('Failed result. Still: ' + a.Pending_Tamper_Level_Status__c);
                    vlHistory.Failure__c = true;
                    vlHistory.Result__c = tamperResult;
                    vlHistories.add(vlHistory);
                } 
                
                                        system.debug('Checking permissions for setting command2222...' + vlHistories );

                //Now control flag
                string controlResult = vlApi.setControlFlag(command);
                
                vlHistory = new VisionLink_History__c();
                vlHistory = vlApi.prepareHistory('ControlFlag');
                vlHistory.Date__c = datetime.now().addSeconds(10);   //Make sure ctl flag entry shows up after tamper level
                vlHistory.Command_Value__c = 'Expired - Clear';
                vlHistory.User__c = 'System';
                
                if (controlResult == '0'){
                    a.Control_Flag__c = '';
                    vlHistories.add(vlHistory);
                }
                else{
                    vlHistory.Failure__c = true;
                    vlHistory.Result__c = controlResult;
                    vlHistories.add(vlHistory);
                }
      system.debug('Checking permissions for setting command3333...' + vlHistories );

                if (tamperResult == '0' && controlResult == '0' ){
                    result = '0';
                    assetsToUpdate.add(a);
                }
                else{
                    result = '<br/>&nbsp;&nbsp;&nbsp; -Tamper result: ' + tamperResult + 
                             '<br/>&nbsp;&nbsp;&nbsp; -Control result: ' + controlResult +                        
                             '<br/>&nbsp;&nbsp;&nbsp; -StartMode result: ' + startresult ;

                }
            }            
            
            //For setting Start Mode
            else{               
                //If this is called with a command set, set the Start mode with that            
                //Otherwise, use asset's start mode field
                if (command != null){
                    system.debug('Bulk shutdown/Enable: Setting start mode to: ' + command);
                    prevStartMode = a.Start_Mode__c;
                    prevPending = a.Pending_Start_Mode_Status__c; 
                    a.Start_Mode__c = command;
                    vlApi.objAsset.Start_Mode__c = command;
                    result = vlApi.setStartMode();
                    vlHistory = vlApi.prepareHistory('StartMode');
                    vlHistory.User__c = 'System';
                    //
                    if (isBulkShutdown){
                        vlHistory.VisionLink_Shutdown__c = vlShutdown.id;   //Attach history to shutdown record
                    }          
                }
                else{
                    system.debug('Individual schedule: Setting start mode to: ' + a.Start_Mode__c);
                    vlApi.objAsset.Start_Mode__c = a.Start_Mode__c;
                    result = vlApi.setStartMode();
                    vlHistory = vlApi.prepareHistory('StartMode');
                    vlHistory.User__c = 'System';
                }
                
                system.debug('Result is: ' + result);
                //Process result
                if (result == '0'){
                    a = vlApi.objAsset;
                    system.debug('Clearing sched command');
                    a.Schedule_Command__c = null;   //Clear scheduled command
                    a.ProductLink_Lock_Failure__c = false;
                    a.ProductLink_Unlock_Failure__c = false;
                }
                //Take note of failures
                else{
                    vlHistory.Failure__c = true;
                    vlHistory.Result__c = result;
                    
                    if (a.Start_Mode__c == 'Disabled' || a.Start_Mode__c == 'Derated'){                     
                        a.ProductLink_Lock_Failure__c = true;
                    }
                    else{
                        a.ProductLink_Unlock_Failure__c = true;
                    }
                    
                    //Roll back start mode setting for bulk failures
                    if (command != null){
                        a.Start_Mode__c = prevStartMode;    //Roll back start mode setting for bulk failures    
                    }
                    
                    a.Pending_Start_Mode_Status__c = prevPending;
                }
                
                system.debug('Add a to update: ' + a);
                assetsToUpdate.add(a);
                vlHistories.add(vlHistory);
            }
                        
            totalAssets++;
            assetList.add('ID: ' + a.id + ' || Name: ' + a.Name + ' || StartModeCommand: ' + a.Start_Mode__c + ' || Result: ' + result);            
            
            //Add Asset__c to error list if there was a problem with the API response
            if (result != '0'){
                    system.debug('Update failed: ' + a.serialNumber__c + ' Details: ' + result);                 
                    failedAssets.add('Asset ID: ' + a.id + ' | Serial: ' + a.serialNumber__c + ' | StartModeCommand: ' + a.Start_Mode__c + ' | Details: ' + result);
            }                     
        }
        system.debug('Assets to update: ' + assetsToUpdate.size());
        //update assetsToUpdate;
        if(!assetsToUpdate.isEmpty() && Schema.SObjectType.Asset__c.isUpdateable()){
            SObjectAccessDecision securityDecision = Security.stripInaccessible(AccessType.UPDATABLE, assetsToUpdate);
            update securityDecision.getRecords();
        }
        //insert vlHistories;
        if(!vlHistories.isEmpty() && Schema.SObjectType.Visionlink_History__c.isCreateable())
        {
        SObjectAccessDecision securityDecision = Security.stripInaccessible(AccessType.CREATABLE, vlHistories);
        insert securityDecision.getRecords();
        }
    }   
           
    global void finish(Database.BatchableContext info){
        
        //For bulk disable, clear exceptions and update shutdown record
        if (isBulkShutdown){
            VL_Utility.resetExceptions(vlShutdown);
            vlShutdown.Failures__c = failedAssets.size();
            vlShutdown.Shutdown_Finish_Time__c = datetime.now();
            if(Schema.SObjectType.VisionLink_Shutdown__c.isUpdateable()) update vlShutdown;
        }
        
        //Send an e-mail of any failures        
        //Figure out what environment we're sending from by using the custom setting
        string envName = AdminUtility.getEnvironmentByCustomSetting();
        
        
        Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();              
        list<String> toAddresses = AdminUtility.getVLAdminEmails();
        mail.setToAddresses(toAddresses );
        
        if(!failedAssets.isEmpty()){
            String emailBody= failedAssets.size().format() + ' out of ' + totalAssets.format() + 
                ' machines failed while setting ' + commandType + ' .<br><br>';            
            for(integer i=0;i<failedAssets.size();i++){                 
                    emailBody = emailBody + failedAssets[i] + '<br/>';
            }
            
            mail.setSubject('Individual Machine Set Failure-' + envName);
            
            //For bulk disable, override subject
            if (isBulkShutdown){
                mail.setSubject('Bulk ' + command + ' Update Failure-' + envName);
            }
            mail.setHtmlBody(emailBody);
            if (VisionLink_Properties__c.getInstance('Send Exception Emails').checkbox_value__c == true){
                Messaging.sendEmail(new Messaging.SingleEmailMessage[] { mail });   
            }
            
            
        }
        
        //For logging purposes, e-mail the full list, too
        string emailBody = 'Total Assets: ' + totalAssets + '<br/>';
        emailBody += '<html><table>';
        
        for(integer i=0;i<assetList.size();i++){
                emailBody += '<tr><td>' + assetList[i] + '</td></tr>';
        }
        emailBody += '</table></html>';
        mail.setSubject(commandType + ' VisionLink Ind Set Batch Results-' + envName);
        //For bulk disable, override subject
        if (isBulkShutdown){
            mail.setSubject(commandType + ' VisionLink Bulk Set Batch Results-' + envName);
        }            
        mail.setHtmlBody(emailBody);
        if (VisionLink_Properties__c.getInstance('Send Logging Emails').checkbox_value__c == true){
            Messaging.sendEmail(new Messaging.SingleEmailMessage[] { mail });   
        }
            
    }
}