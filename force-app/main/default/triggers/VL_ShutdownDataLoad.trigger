/**This trigger can start the Registration process, bulk enable and 
    reset of the exceptions on the product link machines**/
    
trigger VL_ShutdownDataLoad on VisionLink_Shutdown__c (after insert) {
    boolean isRegistration = false;
    boolean isImport = false;
    boolean testClass;   //Flag for if this is called from a test class to skip API callout
    integer testResCode;     //Dummy http response code set by testing class
    string testResponse;  //Dummy http response set by testing class
    string shutDownId;
    

    
    //Figure out what type(s) of records were inserted
    for(VisionLink_Shutdown__c  dataLoadRecord :Trigger.new){
        if(dataLoadRecord.RecordTypeId ==VL_Utility.getShutdownRecordTypeId('Registration')){
            
            //Only run registration in production
            if (Test.isRunningTest() || AdminUtility.getEnvironmentByUser() == 'PROD'){
                isRegistration = true;  
            }
        }
        
        if(dataLoadRecord.RecordTypeId == VL_Utility.getShutdownRecordTypeId('Tianza Legacy Import')){
            isImport = true; 
            shutDownId = dataLoadRecord.Id; //Save this ID for later
            system.debug('Shutdown id is: ' + shutDownid);
        }
        
        //For test class purposes
        if (dataLoadRecord.Email_Body__c == 'Testing Batch'){
            testClass = true;
            testResCode = integer.ValueOf(dataLoadRecord.Branch_Code_Filter__c);
            testResponse = '<assetSecurityStatus xmlns="http://www.trimble.com/v2/SecuritySvc" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"><equipmentInfo xmlns=""><serialNumber__c>28299006RN</serialNumber__c><make>CAT</make><currentStatus timestamp="2011-08-13T01:29:32">AssetOn</currentStatus><currentHours timestamp="2011-08-13T01:29:32">1604.10000</currentHours><currentLocation timestamp="2011-08-13T01:29:32"><latitude>39.898788452148438</latitude><longitude>-105.11276245117187</longitude><validity>V</validity></currentLocation><deviceType>Series522</deviceType></equipmentInfo><securityStatus xmlns=""><currentTamperLevel timestamp="2011-08-13T01:29:34.8490496Z"><level>TamperResistanceLevel3</level><source>OffBoardOfficeSystemVL</source></currentTamperLevel><pendingTamperLevel timestamp="2011-08-13T01:29:34.8490496Z"><level>TamperResistanceLevel3</level><source>OffBoardOfficeSystemVL</source></pendingTamperLevel><configuredTamperLevel timestamp="2011-08-13T01:29:34.8490496Z"><level>TamperResistanceLevel3</level><source>OffBoardOfficeSystemVL</source></configuredTamperLevel><currentStartMode timestamp="2011-08-03T17:17:19.9329968Z"><startMode>Derated</startMode><source>OffBoardOfficeSystemVL</source><reasonCode/></currentStartMode><pendingStartMode timestamp="2011-08-03T17:17:19.9329968Z"><startMode>Derated</startMode><source>OffBoardOfficeSystemVL</source><reasonCode/></pendingStartMode><configuredStartMode timestamp="2011-08-13T01:29:34.8490496Z"><startMode>NormalOperation</startMode><source>OffBoardOfficeSystemVL</source><reasonCode/></configuredStartMode><securityMode>TamperResistanceOnly</securityMode></securityStatus></assetSecurityStatus>';
        }
    }
    
    //If registration, start registration and auto-enable processes
    if(isRegistration)
    {
        startLegacyRegistration();
        startVLRegistration();
        startAutoEnable();
    }
    
    //If Tianza import, start the productlink exception clear process and
    // write history entries for updated machines
    if(isImport){
        clearPLExceptions(); 
        insertPLHistories();
    }
    
    /*Registration for Legacy Machines*/
    void startLegacyRegistration(){
        list<Asset__c> legacyAssets = new list<Asset__c>();
        legacyAssets = [select  id, name, serialNumber__c, SIM_Number__c, Contract_Number__r.Contract_Type__c, 
                            Contract_Number__r.Program_Type__c, source__c from Asset__c
                        where source__c = 'CN_CCFL_OU'
                        and Module_Type__c = null
                        and Contract_Number__r.Contract_status__c != 'Expired'
                        and Contract_Number__r.Contract_Status__c != 'Terminated'
                        and (SIM_Number__c != null and (not SIM_Number__c like 'T%'))                       
                        ];
                        
        if (legacyAssets.size() > 0){
            id recordType = VL_Utility.getNonVisionLinkRecordTypeId();
            //Process the Assets
            list<Asset__c> assetsToUpdate = new list<Asset__c>();
            for (asset__c asst : legacyAssets){
                asst = VL_LegacyRegistration.registerLegacy(asst, recordType); 
                assetsToUpdate.add(asst);
            }
            update assetsToUpdate;
        }
    }
    

    /*Registration for VisionLink Machines*/
    void startVLRegistration(){     
        list<Asset__c> vlAssets = new list<Asset__c>();
        vlAssets = [select id ,name,Module_Type__c,SIM_Number__c,serialNumber__c,Contract_Number__c,Control_Flag__c,
                        Manufacturer__c,Contract_Number__r.Term__c,Contract_Number__r.Name,
                        Contract_Number__r.Program_Type__c, Contract_Number__r.Contract_Type__c, Usage_Type__c, 
                        recordTypeId, Pending_Start_Mode_Status__c, source__c,Current_Tamper_Level__c
                        from Asset__c
                        where source__c = 'CN_CCFL_OU'
                        and Module_Type__c = null
                        and Contract_Number__r.Contract_status__c != 'Expired'
                        and Contract_Number__r.Contract_Status__c != 'Terminated'];
                        
        if (vlAssets.size() > 0){
            VL_RegBatch rbatch = new VL_RegBatch();
            
            //Set test vars if needed
            if (testClass==true){
                rbatch.testClass = true;
                rbatch.testResCode = testResCode;
                rbatch.testResponse = testResponse;
            }
            rbatch.assets = vlAssets;
            system.debug('Kicking off VL Registration. Assets: ' + rbatch.assets.size());
            Database.executeBatch(rbatch,1);
        }
    }
    
    
    /*Auto-Enables VisionLink machines if they are no longer past due*/
    void startAutoEnable(){      
        list<Asset__c> enableAssets = new list<Asset__c>();
        
        enableAssets = [select id, start_mode__c, current_tamper_level__c, name,Module_Type__c,
                            SIM_Number__c,serialNumber__c,Control_Flag__c, Manufacturer__c,
                            Contract_Number__r.Term__c,Contract_Number__r.Name, Pending_Start_Mode_Status__c, source__c
                            from Asset__c
                            where recordTypeId = :VL_Utility.getVisionLinkRecordTypeId()
                            and source__c = 'CN_CCFL_OU'
                            and Current_Tamper_Level__c != null
                            and Control_Flag__c = 'CCFL'
                            and Contract_Number__r.Shutdown_Eligible__c != true
                            and Contract_Number__r.Max_Past_Due__c = 'Non-PD'
                            and Contract_Number__r.Payments_Outstanding__c >5
                            and Contract_Number__r.Prevent_Auto_Enablement__c !=true
                            and Start_mode__c != 'NormalOperation'
                            and (Start_Mode__c = 'Disabled' or Current_Start_Mode__c = 'Disabled'
                            or Start_Mode__c = 'Derated' or Current_Start_Mode__c = 'Derated')];
        if (!(enableAssets.isempty())){
            VL_SetBatch VLBatch = new VL_SetBatch();
            
            //Set test vars if needed
            if (testClass==true){
                VLBatch.testClass = true;
                VLBatch.testResCode = testResCode;
                VLBatch.testResponse = testResponse;
            }
            VLBatch.command = 'NormalOperation';
            VLBatch.commandType = 'Startmode';
            VLBatch.assets = enableAssets;
            Database.executeBatch(VLBatch,10);   
        }
    }
    
    
    /*Clear exceptions for Legacy machines after file is imported*/
    void clearPLExceptions(){
        list<Asset__c> assetsToClear = new list<Asset__c>();
        for (asset__c a : [Select id, name, serialNumber__c from Asset__c 
                        where source__c = 'CN_CCFL_OU'
                        and recordTypeId = :VL_Utility.getNonVisionLinkRecordTypeId()
                        and Exception_from_Disable__c = true]) {
    
            a.Exception_from_Disable__c = false;
            a.Disable_Derate_Exception_Reason__c = null;
            assetsToClear.add(a);
        }
        update assetsToClear;
    }
    
    /*Write history entries for machines updated by the import file*/
    void insertPLHistories(){
        list<Asset__c> assets = new list<Asset__c>();
        list<Visionlink_History__c> plHistories = new list<Visionlink_History__c>();
        
        //Look up the last import record to tie these histories to
        
        for (asset__c asst : [select id, name, Current_Start_Mode__c, ProductLink_Import__c, 
                            ProductLink_Lock_Failure__c, ProductLink_Unlock_Failure__c, ProductLink_user__c 
                            from Asset__c where source__c = 'CN_CCFL_OU' and ProductLink_Import__c = true]){
            asst.ProductLink_Import__c = false; //Clear the import flag
            assets.add(asst);
            
            Visionlink_History__c history = new Visionlink_History__c();
            history.Asset_ID__c = asst.id;
            history.Command_Type__c = 'Start Mode';
            history.Date__c = datetime.now();
            history.visionlink_shutdown__c = shutDownId;
            history.User__c = '(PL Import)';
            
            //Add the China user if it exists in the record
            if (asst.ProductLink_user__c != null){
            	history.User__c = asst.ProductLink_user__c + ' (PL Import)';
            }
            
            
            
            
            
            //Lock Failure
            if (asst.ProductLink_Lock_Failure__c == true){
                history.Command_Value__c = 'Disabled';
                history.Result__c = 'Failed'; 
                history.Failure__c = true;  
            }
            
            //Unlock failure
            else if (asst.ProductLink_Unlock_Failure__c == true){
                history.Command_Value__c = 'NormalOperation'; 
                history.Result__c = 'Failed'; 
                history.Failure__c = true;   
            }
            
            //Successful
            else{
                history.Result__c = 'Success';
                history.Command_Value__c = asst.Current_Start_Mode__c ;
            }
            
            plHistories.add(history);
        }
        update assets;
        insert plHistories;
        
        //Update shutdown record with total
        system.debug('number is: ' +  assets.size());
        VisionLink_Shutdown__c vlShutdown = [select id from VisionLink_Shutdown__c where id = :shutDownId];
        vlShutdown.Total_Machines__c = assets.size();
        update vlShutdown;
    }

}