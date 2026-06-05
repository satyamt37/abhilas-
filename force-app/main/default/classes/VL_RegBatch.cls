global with sharing class VL_RegBatch implements Database.Batchable<sObject>, Database.AllowsCallouts,Database.Stateful{
       public List<Asset__c> assets;                               //List of Assets passed to batch instance
           
       List<Asset__c> termAssets = new List<Asset__c>();              //Holds list of VL assets that are term'd
       List<Asset__c> ctlAssets = new List<Asset__c>();               //Holds list of Assets for setting Ctl Flag
       list<String> DupassetName = new list<String>();          //Holds list of duplicate assets
       list<String> RespNotFound = new list<String>();          //Holds list of unknown response assets
       list<String> TemperLevelNotFound = new list<String>();   //Holds list of assets missing tamper level in SIM
       list<Visionlink_History__c> tlHistories;
       list<Visionlink_History__c> cfHistories;
       list<string> failedTLAssets = new list<string>();
       list<string> failedCFAssets = new list<string>();
       VL_Api vapi = new VL_Api();
       integer totalMachines = 0;
       
       Asset__c asst;               //Global asset variable used throughout class
       
       string progValue;                                        //Program value (used for RPO denotation)
       string programType;                                      //Program type (used for RPO denotation)
       
       public boolean testClass;     //Flag for if this is called from a test class to skip API callout
       public integer testResCode;   //Dummy http response code set by testing class
       public string testResponse;  //Dummy http response set by testing class
       
       
 global List<Asset__c> start(Database.BatchableContext info){
        
        //Settings used for test classes to avoid actual API callout error
        if (testClass == true){
            vapi.testClass = true;
            vapi.testResCode = testResCode;
            vapi.testResponse = testResponse; 
        } 
        return assets;
 }
 
 global void execute(Database.BatchableContext info, List<Asset__c> scope){
    
    asst = new Asset__c();
    List<Asset__c> assetsToUpdate = new List<Asset__c>();
    tlHistories = new list<Visionlink_History__c>();
    cfHistories = new list<Visionlink_History__c>();
    
    
    //Main Machine Registration Loop
    for(Asset__c asstLoop : scope)
    {   
        system.debug('Enter Asset__c loop: ' + asstLoop.Name);
        asst = asstLoop.clone(true);    //Transfer batch asset into the global asset for easier accessibility
        string defaultTamperLevel = null;
        string response;
        string Contract_Type;
        
        //Get the program type
        progValue = '';
        VL_CountrySettings__c vlSettings = VL_CountrySettings__c.getInstance(VL_Utility.getCountryCode(asst.SOURCE__c));
        progValue = vlSettings.Program_Type__c;
        
        
        //Convert contract type to uppercase
        if(asst.Contract_Number__r.Contract_Type__c != NULL){Contract_Type = asst.Contract_Number__r.Contract_Type__c.toUpperCase();}
        
               
        //Check for duplicate terminated assets
        List<Asset__c> dupAssets = [select id, name, serialNumber__c, Contract_Number__r.Contract_Status__c from Asset__c 
            where serialNumber__c =:asst.serialNumber__c and Id !=:asst.Id WITH SECURITY_ENFORCED]; 
        if(!dupAssets.isEmpty())
        {
            system.debug('Duplicate Asset__c Found----------------->'+dupAssets.size());       
            for(Asset__c a1 :dupAssets)
            {   
                //If the dupe contract is terminated, clear asset's settings
                if(a1.Contract_Number__r.Contract_Status__c != null && 
                    (a1.Contract_Number__r.Contract_Status__c.toUpperCase() =='TERMINATED' 
                    || a1.Contract_Number__r.Contract_Status__c.toUpperCase() =='EXPIRED'))
                {
                    system.debug('Term detected: clearing old Asset: ' + a1.Name + ' ' + a1.serialNumber__c);
                    a1.Control_Flag__c ='';                 
                    a1.Start_Mode__c ='';
                    a1.Tamper_Level__c ='';
                    termAssets.add(a1);
                }
                //Otherwise, flag as duplicate
                else
                {
                    DupassetName.add(a1.serialNumber__c + '(' + a1.name + ')');                    
                }
            }
        }
    
        //If Sim number starts with T (users use the SIM field to set a default tamper level)
        if(asst.SIM_Number__c != null && asst.SIM_Number__c != '' && asst.SIM_Number__c.startsWith('T'))
        {   
            system.debug('Default tamper level found: ' + asst.SIM_Number__c);
            defaultTamperLevel = 'TamperLevel' +  asst.SIM_Number__c.subString(1,2);
        }
  
        //Call out to VLAPI and deal with response info
        response = getMachineStatus(defaultTamperLevel);
        system.debug('ErrorResponseAPI: ' + vapi.errorResponse);
        string errRsp = 'default';
        if (vapi.errorResponse != null)
            errRsp = vapi.errorResponse;
        system.debug ('errRsp Contains + ' + errRsp.contains('The requested DeviceDetailsXML was empty or not found.'));
        string simNum = 'default';
        if (asst.SIM_Number__c != null)
            simNum = asst.SIM_Number__c;
        system.debug ('simNum Contains + ' + validateSIMCode(simNum)); //ss adding Pl641 and PlE641 machines // All machines contains 41 // //ALM 2189
        if(response == '0' ||(response == '404' && validateSIMCode(simNum) && errRsp.contains('The requested DeviceDetailsXML was empty or not found.') == true)) 
        {
            system.debug('VisionLink machine success');            
            asst.RecordTypeId = VL_Utility.getAssetRecordTypeId('VisionLink'); //Mark machine as VL if successful
        }                         
        
        assetsToUpdate.add(asst); 
        system.debug('End of Loop--------------->');
   }
    
    //Update list of Assets
    if(!assetsToUpdate.isEmpty() && Schema.SObjectType.Asset__c.isUpdateable()){
        SObjectAccessDecision securityDecision = Security.stripInaccessible(AccessType.UPDATABLE, assetsToUpdate);
        update securityDecision.getRecords();
    }
    
    //Insert tamper level history records
    if (!tlHistories.isempty() && Schema.SObjectType.Visionlink_History__c.isCreateable()){
        SObjectAccessDecision securityDecision = Security.stripInaccessible(AccessType.CREATABLE, tlHistories);
        insert securityDecision.getRecords();
    }
    
    //Insert control flag history records
    if (!cfHistories.isempty() && Schema.SObjectType.Visionlink_History__c.isCreateable()){
        SObjectAccessDecision securityDecision = Security.stripInaccessible(AccessType.CREATABLE, cfHistories);
        insert securityDecision.getRecords();
    }
    
    //Update terminated assets
    if(!termAssets.isEmpty() && Schema.SObjectType.Asset__c.isUpdateable()){
        SObjectAccessDecision securityDecision = Security.stripInaccessible(AccessType.UPDATABLE, termAssets);
        update securityDecision.getRecords();
    }
    system.debug('End of Execute--------------->');       
 }
  //ALM 2189
   public boolean validateSIMCode(String simNum)
   {
      boolean result = false;
      String simCodeList = VisionLink_Properties__c.getValues('SIMCode').text_value__c;
      for (String code: simCodeList.split(',')) {
        if (simNum.contains(code)){
           result = true;
        }
      }
      return result;
   }

    public string getMachineStatus(string defaultTamperLevel)
    {   
        system.debug('Checking VL Status');
        vapi.objAsset = asst.clone(true);
        
        
        
        //Try up to 5 times (status call sometimes randomly fails due to China network issues)
        integer i = 1;
        boolean goodResponse = false;
        string response;
        while (i <= 5 && !goodResponse){
            response = vapi.getMachineStatus();
            if (response == '0' || response == '404'){
                goodResponse = true;
            }
            i++;
        }
        asst = vapi.objAsset;
        
        string simNumber = asst.SIM_Number__c;
        
        string Contract_Type;
        if(asst.Contract_Number__r.Contract_Type__c != NULL){Contract_Type = asst.Contract_Number__r.Contract_Type__c.toUpperCase();}
        string errRsp = 'default';
        if (vapi.errorResponse != null)
            errRsp = vapi.errorResponse;
        system.debug ('errRsp Contains + ' + errRsp.contains('The requested DeviceDetailsXML was empty or not found.'));
        string simNum = 'default';
        if (asst.SIM_Number__c != null)
            simNum = asst.SIM_Number__c;
        system.debug ('simNum Contains + ' + simNum.contains('41')); //ss adding Pl641 and PlE641 machines
        if(response == '0' ||(response == '404' && simNum.contains('41') == true && errRsp.contains('The requested DeviceDetailsXML was empty or not found.') == true))
        {                     
            //If contract desc contains 'RPO' and Program type matches dealer type, set control flag to Dealer
            if(asst.Contract_Number__r.Contract_Type__c != null && asst.Contract_Number__r.Program_Type__c !=null
                && Contract_Type.contains('RPO') && asst.Contract_Number__r.Program_Type__c.startsWith(progValue))             
            {  
                system.debug('Dealer control flag detected');
                asst.Control_Flag__c = 'Dealer';                
            }
            
            //Otherwise, Set remaining fields
            else
            {
                system.debug('Main VL Processing------------------------->');
                
                //Only proceed if machine was not previously registered with this tamper level
                //  this keeps us from accidentally setting tamper level/ctl flag multiple times.
                //  The isVisionLink flag will be true if it has been registered already
                                            
                system.debug('Checking for previously registered: ' + VL_Utility.getVisionLinkRecordTypeId());
                system.debug('Assets type: ' + asst.RecordTypeId);
                if (asst.RecordTypeId != VL_Utility.getVisionLinkRecordTypeId()){                
                    Visionlink_History__c vlHistory = new Visionlink_History__c();
                    
                    //Set control flag
                    //ctlAssets.add(asst);
                    vApi.objAsset = asst;
                    string ctlResult = vApi.setControlFlag('CCFL');
                    
                    vlHistory = vApi.prepareHistory('ControlFlag');
                    vlHistory.Command_Value__c = asst.Control_Flag__c;
                    vlHistory.User__c = 'System';
                        
                    if (ctlResult == '0'){
                        asst = vApi.objAsset;
                        cfHistories.add(vlHistory);
                    }
                    else{
                        asst.Control_Flag__c = '';
                        vlHistory.Failure__c = true;
                        vlHistory.Result__c = ctlResult;
                        cfHistories.add(vlHistory);
                        failedCFAssets.add('Name: ' + asst.Name + ' | Result: ' + ctlResult);
                    }
                    
                    //Choose tamper level
                    system.debug('default tamper level: ' + defaultTamperLevel);
                    system.debug('active tamper level: ' + asst.Current_Tamper_Level__c);
                    system.debug('pending tamper level: ' + asst.Tamper_Level__c);
                    string finalTamperLevel = defaultTamperLevel;
                                
                    //If no tamper level was specified in SIM, default to 1 and send alert e-mail
                    if (defaultTamperLevel == null)
                    {
                        system.debug('No TL found, defaulting to Tamperlevel1');
                        finalTamperLevel = 'TamperLevel1';
                        //asst.Tamper_Level__c ='TamperLevel1';
                        TemperLevelNotFound.add(asst.serialNumber__c + '(' + asst.name + ')');  
                    }
                    
                    if (asst.Current_Tamper_Level__c == finalTamperLevel || asst.Tamper_Level__c == finalTamperLevel){
                        system.debug('Asset tamper level is already set! Skipping.');
                    }
                    else{
                        //Set tamper level (tie history to shutdown registration record)
                        system.debug('Setting tamper level.');
                        asst.Tamper_Level__c = finalTamperLevel;
                        vapi.objAsset.Tamper_Level__c = asst.Tamper_Level__c;
                        string tamperResult = vapi.setTamperLevel();
                        vlHistory = new Visionlink_History__c();
                        vlHistory = vapi.prepareHistory('TamperLevel');
                        vlHistory.User__c = 'System';
                        vlHistory.visionlink_shutdown__c = VL_Utility.getLatestRegistrationRecord().id;
                        totalMachines++;
                        if (tamperResult == '0'){
                            system.debug('Result successful.');
                            tlHistories.add(vlHistory);
                        }
                        else{
                            system.debug('Tamper Set failure.');
                            vlHistory.Failure__c = true;
                            vlHistory.Result__c = tamperResult;
                            tlHistories.add(vlHistory);
                            failedTLAssets.add('Name: ' + asst.Name + ' | Result: ' +  tamperResult); //Record failure for later
                        }
                    }
                }                           
            }        
        }
        
        //If response was 404
        //SKC - removed 522 from if SIM_Number__c.contains so that new PL241 and 641 device types will be registered
        else if(response == '404' && !(asst.SIM_Number__c != null && asst.SIM_Number__c.contains('PL')))
        {  
            system.debug('Error: 404 response (machine not found)');
            asst.RecordTypeId = VL_Utility.getNonVisionLinkRecordTypeId();
            //If it's a CAT machine, mark module as PL
            string mfr = asst.Manufacturer__c;
            system.debug('MFR: ' + mfr);
            
            if(mfr !=null && mfr.startsWith('CAT'))
            {
                asst.Module_Type__c = 'PL';
                
                //If contract desc contains 'RPO' and Program type matches dealer type, set control flag to Dealer
                if(asst.Contract_Number__r.Contract_Type__c != null && asst.Contract_Number__r.Program_Type__c !=null
                    && Contract_Type.contains('RPO') && asst.Contract_Number__r.Program_Type__c.startsWith(progValue))             
                {  
                    asst.Control_Flag__c = 'Dealer';                
                }
                else{
                    asst.Control_Flag__c = 'CCFL';    
                }
                
                asst.Current_Start_Mode__c = 'NormalOperation';
            }
            else
            {
                asst.Module_Type__c = 'None';
                //Send an email is pending
            }
        }
    
    
        //All other errors
        else {
            asst.RecordTypeId = VL_Utility.getNonVisionLinkRecordTypeId();
            RespNotFound.add(asst.serialNumber__c + '(' + asst.name + ') Error ' + vapi.errorResponse);
        }   
        
        return response;         
    }  
 
 
 global void finish(Database.BatchableContext info){
    
    VisionLink_Shutdown__c vlShutdown = VL_Utility.getLatestRegistrationRecord();
    vlShutdown.Total_Machines__c = totalMachines;
    if(Schema.SObjectType.VisionLink_Shutdown__c.isUpdateable()) update vlShutdown;
    
    List<String> UserEmail = VL_Utility.getChinaSUEmails();    
    
    //Duplicate serials
    if(!DupassetName.isEmpty()){
        String DupName ='';
        for(integer i=0;i<DupassetName.size();i++){                
            DupName = DupName + ' ' + DupassetName[i] + '<br>';    
        }  
          
        Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();       
        String[] toAddresses = UserEmail;
        mail.setToAddresses(toAddresses );
        mail.setSubject('VisionLink: Duplicate Assets');
        string msg = 'The following VisionLink connected machines are duplicates in Salesforce. Please clean these '+
                        'records so that only one active Asset remains.<br><br>';
        mail.setHTMLBody(msg + DupName);
        Messaging.sendEmail(new Messaging.SingleEmailMessage[] { mail });          
    }
        
    //Bad API response (other than 404)
    if(!RespNotFound.isEmpty()){
        String RepNot ='';
        for(integer i=0;i<RespNotFound.size();i++){    
            RepNot = RepNot + ' '+RespNotFound[i] + '<br>';
        }
        
        Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
        String[] toAddresses = UserEmail; 
        mail.setToAddresses(toAddresses);
        mail.setSubject('VisionLink: Invalid Response');
        string msg = 'The following machines returned with an invalid response from Visionlink. Please contact ' + 
                    'Trimble to resolve the error from these machines. <br><br>'; 
        mail.setHtmlBody(msg + RepNot);
        Messaging.sendEmail(new Messaging.SingleEmailMessage[] { mail });
    } 
        
    //No default Tamper level set
    if(!TemperLevelNotFound.isEmpty()){
        String temperNot ='';
        for(integer i=0;i<TemperLevelNotFound.size();i++){                
                temperNot = temperNot + ' ' + TemperLevelNotFound[i] + '<br>';
        }
        
        Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();       
        String[] toAddresses = UserEmail;
        mail.setToAddresses(toAddresses );
        mail.setSubject('VisionLink: Missing Default Tamper level');
        string msg = 'The following VisionLink connected machines were missing a tamper level setting in the SIM field. They '+
                    'have been assigned a default tamper level of 1.<br><br>'; 
        mail.setHtmlBody(msg + temperNot);
        Messaging.sendEmail(new Messaging.SingleEmailMessage[] { mail });          
    }   
 
    //Send e-mail if there were errors setting tamper level or control flag
    system.debug('Fail TL: ' + failedTLAssets.size() + ' Failed CF: ' + failedCFAssets.size());
    if (!failedTLAssets.isempty() || !failedCFAssets.isempty()){
        Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();       
        String[] toAddresses = UserEmail;
        mail.setToAddresses(toAddresses);
        mail.setSubject('VisionLink: Error Setting Registration Values');
        string msg = '';
        if (!failedTLAssets.isempty()){
            msg += 'There were issues setting initial tamper level for these machines: <br><br> ';
            for (string line : failedTLAssets){
                msg += line + '<br>';
            }
            msg += '<br><br><br>';
        }
        system.debug('Msg after TL loop: ' + msg);
            
        if (!failedCFAssets.isempty()){
            msg += 'There were issues setting initial control flag for these machines: <br><br> ';
            for (string line : failedCFAssets){
                msg += line + '<br>';
            }
        }
        
        system.debug('Msg after CF loop: ' + msg);
                    
        mail.setHtmlBody(msg);
        Messaging.sendEmail(new Messaging.SingleEmailMessage[] { mail });       
    }

 }

    
}