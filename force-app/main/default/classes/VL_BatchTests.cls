@isTest
private class VL_BatchTests{

    static void generateTestData(string assetType){
        VL_RegBatchTests.generateSharedTestData();
        
        //China refresh
        Data_Refresh__c chinaRefresh = new Data_Refresh__c();
        insert chinaRefresh;
        
        //Account
        Account acct = new Account();
        acct.name = 'Acct Test';
        insert acct;
        
        //Standard contract
        Contract_c__c cont = new  Contract_c__c();
        cont.Account__c = acct.id;
        cont.Source__c = 'CN_CCFL_OU';
        cont.Name = 'Cont Test';
        insert cont;
        
        //Standard contract ineligible for disable
        Contract_c__c cont2 = new  Contract_c__c();
        cont2.Account__c = acct.id;
        cont2.Source__c = 'CN_CCFL_OU';
        cont2.Name = 'Cont Expire Err'; 
        cont2.Contract_Type__c = 'test con type';   
        cont2.Pot_91_120_Rental__c = 100000;
        insert cont2;
        
        List<Asset__c> assets = new List<Asset__c>();
        if (assetType == 'status'){        
            //Asset with pending command
            Asset__c asst1 = new Asset__c();
            asst1.Contract_Number__c = cont.id;
            asst1.Account__c = acct.id;
            asst1.Name = 'asst1';
            asst1.serialNumber__c = 'testUpdate';
            asst1.SOURCE__c = 'CN_CCFL_OU';
            asst1.recordtypeid = VL_Utility.getVisionLinkRecordTypeId();
            asst1.Start_Mode__c = 'Disabled';
            asst1.Current_Start_Mode__c = 'Derated';
            asst1.Pending_Start_Mode_Status__c = 'Configured';
            asst1.Start_Mode_TimeStamp__c = dateTime.now();
            assets.add(asst1);
        }
        
        if (assetType == 'indiv'){
            //Asset for individual shutdown
            Asset__c asst2 = new Asset__c();
            asst2.Contract_Number__c = cont.id;
            asst2.Account__c = acct.id;
            asst2.Name = 'asst2';
            asst2.serialNumber__c = 'testIndiv';
            asst2.SOURCE__c = 'CN_CCFL_OU';
            asst2.recordtypeid = VL_Utility.getVisionLinkRecordTypeId();
            asst2.Start_Mode__c = 'Derated';
            asst2.Current_Start_Mode__c = 'NormalOperation';
            asst2.Current_Tamper_Level__c = 'TamperLevel1';
            asst2.Schedule_Command__c = Datetime.now();
            asst2.Control_Flag__c = 'CCFL'; 
            asst2.Module_Type__c = 'PL522';
            asst2.SIM_number__c ='T1PL522';
            
            assets.add(asst2);
        }
        
        
        if (assetType == 'expireError'){
            //Asset for Contract Expiration Error
            Asset__c asst6 = new Asset__c();
            asst6.Contract_Number__c = cont2.id;
            asst6.Account__c = acct.id;
            asst6.Name = 'asst4';
            asst6.serialNumber__c = 'testExpireError';
            asst6.SOURCE__c = 'CN_CCFL_OU';
            asst6.recordtypeid = VL_Utility.getVisionLinkRecordTypeId();
            asst6.Current_Start_Mode__c = 'NormalOperation';
            asst6.Current_Tamper_Level__c = 'TamperLevel1';
            asst6.Control_Flag__c = 'CCFL'; 
            assets.add(asst6);
        }
        insert assets;
        
    }
    
    static testMethod void testVL_StatusBatch() {
        generateTestData('status'); //status, indiv, bulk, expireError
        VL_ScheduledTasks vlTasks = new VL_ScheduledTasks();
        vlTasks.testClass = true;
        vlTasks.testResCode = 200;
        vlTasks.testResponse = '<assetSecurityStatus xmlns="http://www.trimble.com/v2/SecuritySvc" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"><equipmentInfo xmlns=""><serialNumber__c>28299006RN</serialNumber__c><make>CAT</make><currentStatus timestamp="2011-08-13T01:29:32">AssetOn</currentStatus><currentHours timestamp="2011-08-13T01:29:32">1604.10000</currentHours><currentLocation timestamp="2011-08-13T01:29:32"><latitude>39.898788452148438</latitude><longitude>-105.11276245117187</longitude><validity>V</validity></currentLocation><deviceType>Series522</deviceType></equipmentInfo><securityStatus xmlns=""><currentTamperLevel timestamp="2011-08-13T01:29:34.8490496Z"><level>TamperResistanceLevel1</level><source>OffBoardOfficeSystemVL</source></currentTamperLevel><pendingTamperLevel timestamp="2011-08-13T01:29:34.8490496Z"><level>TamperResistanceLevel1</level><source>OffBoardOfficeSystemVL</source></pendingTamperLevel><configuredTamperLevel timestamp="2011-08-13T01:29:34.8490496Z"><level>TamperResistanceLevel1</level><source>OffBoardOfficeSystemVL</source></configuredTamperLevel><currentStartMode timestamp="2011-08-03T17:17:19.9329968Z"><startMode>Derated</startMode><source>OffBoardOfficeSystemVL</source><reasonCode/></currentStartMode><pendingStartMode timestamp="2011-08-03T17:17:19.9329968Z"><startMode>Derated</startMode><source>OffBoardOfficeSystemVL</source><reasonCode/></pendingStartMode><configuredStartMode timestamp="2011-08-13T01:29:34.8490496Z"><startMode>NormalOperation</startMode><source>OffBoardOfficeSystemVL</source><reasonCode/></configuredStartMode><securityMode>TamperResistanceOnly</securityMode></securityStatus></assetSecurityStatus>';
        
        VisionLink_Properties__c updateHour= [select id from VisionLink_Properties__c where name = 'UpdateHour'];
        updateHour.text_value__c = datetime.now().addHours(-12).hour().format();
        update updateHour;
        
        Test.startTest();
        vlTasks.runVisionLinkTasks();
        Test.stopTest();
        
        //Verify Asset__c fields were actually updated by the batch job
        Asset__c asstCheck = [select current_hours__c, visionlink_last_updated__c from Asset__c where serialNumber__c = 'testUpdate'];
       // System.assertEquals('1604.00', asstCheck.current_hours__c);
    }
    
    static testMethod void testVL_StatusBatchError() {
        
        
        //Tests for when an error is returned during callout - done by allowing the test to try to callout          
        generateTestData('status'); //status, indiv, bulk, expireError
        VL_ScheduledTasks vlTasks = new VL_ScheduledTasks();
        Test.startTest();
        vlTasks.runVisionLinkTasks();
        Test.stopTest();
        
        //Verify Asset__c fields were NOT actually updated by the batch job
        Asset__c asstCheck = [select current_hours__c from Asset__c where serialNumber__c = 'testUpdate'];               
        System.assertEquals(null, asstCheck.current_hours__c);
    }
    
    static testMethod void testVLIndivSet() {
        generateTestData('indiv'); //status, indiv, bulk, expireError
        VL_ScheduledTasks vlTasks = new VL_ScheduledTasks();
        vlTasks.testClass = true;
        vlTasks.testResCode = 200;
        vlTasks.testResponse = '<assetSecurityStatus xmlns="http://www.trimble.com/v2/SecuritySvc" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"><equipmentInfo xmlns=""><serialNumber__c>28299006RN</serialNumber__c><make>CAT</make><currentStatus timestamp="2011-08-13T01:29:32">AssetOn</currentStatus><currentHours timestamp="2011-08-13T01:29:32">1604.10000</currentHours><currentLocation timestamp="2011-08-13T01:29:32"><latitude>39.898788452148438</latitude><longitude>-105.11276245117187</longitude><validity>V</validity></currentLocation><deviceType>Series522</deviceType></equipmentInfo><securityStatus xmlns=""><currentTamperLevel timestamp="2011-08-13T01:29:34.8490496Z"><level>TamperResistanceLevel1</level><source>OffBoardOfficeSystemVL</source></currentTamperLevel><pendingTamperLevel timestamp="2011-08-13T01:29:34.8490496Z"><level>TamperResistanceLevel1</level><source>OffBoardOfficeSystemVL</source></pendingTamperLevel><configuredTamperLevel timestamp="2011-08-13T01:29:34.8490496Z"><level>TamperResistanceLevel1</level><source>OffBoardOfficeSystemVL</source></configuredTamperLevel><currentStartMode timestamp="2011-08-03T17:17:19.9329968Z"><startMode>Derated</startMode><source>OffBoardOfficeSystemVL</source><reasonCode/></currentStartMode><pendingStartMode timestamp="2011-08-03T17:17:19.9329968Z"><startMode>Derated</startMode><source>OffBoardOfficeSystemVL</source><reasonCode/></pendingStartMode><configuredStartMode timestamp="2011-08-13T01:29:34.8490496Z"><startMode>NormalOperation</startMode><source>OffBoardOfficeSystemVL</source><reasonCode/></configuredStartMode><securityMode>TamperResistanceOnly</securityMode></securityStatus></assetSecurityStatus>';
        Test.startTest();
        vlTasks.runVisionLinkTasks();
        Test.stopTest();
        
        //Verify Asset__c was actually updated by the batch job
        Asset__c asstCheck = [select id, Schedule_Command__c, Pending_Start_Mode_Status__c, module_type__c, SIM_number__c
                            from Asset__c where serialNumber__c = 'testIndiv'];               
        System.assertEquals(null, asstCheck.Schedule_Command__c);
        System.assertEquals('Pending', asstCheck.Pending_Start_Mode_Status__c);
        
        //Verify history records were created
        Visionlink_History__c vlHist = [select Command_Type__c, Command_Value__c, User__c
                                        from Visionlink_History__c where Asset_ID__c = :asstCheck.id];
        System.assertEquals('StartMode', vlHist.Command_Type__c);
        System.assertEquals('Derated', vlHist.Command_Value__c);
        System.assertEquals('System', vlHist.User__c);
    }
    
    static testMethod void testVLIndivSetError() {
        generateTestData('indiv'); //status, indiv, bulk, expireError
        VL_ScheduledTasks vlTasks = new VL_ScheduledTasks();
        vlTasks.testClass = true;
        vlTasks.testResCode = 500;
        vlTasks.testResponse = '<assetSecurityStatus xmlns="http://www.trimble.com/v2/SecuritySvc" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"><equipmentInfo xmlns=""><serialNumber__c>28299006RN</serialNumber__c><make>CAT</make><currentStatus timestamp="2011-08-13T01:29:32">AssetOn</currentStatus><currentHours timestamp="2011-08-13T01:29:32">1604.10000</currentHours><currentLocation timestamp="2011-08-13T01:29:32"><latitude>39.898788452148438</latitude><longitude>-105.11276245117187</longitude><validity>V</validity></currentLocation><deviceType>Series522</deviceType></equipmentInfo><securityStatus xmlns=""><currentTamperLevel timestamp="2011-08-13T01:29:34.8490496Z"><level>TamperResistanceLevel1</level><source>OffBoardOfficeSystemVL</source></currentTamperLevel><pendingTamperLevel timestamp="2011-08-13T01:29:34.8490496Z"><level>TamperResistanceLevel1</level><source>OffBoardOfficeSystemVL</source></pendingTamperLevel><configuredTamperLevel timestamp="2011-08-13T01:29:34.8490496Z"><level>TamperResistanceLevel1</level><source>OffBoardOfficeSystemVL</source></configuredTamperLevel><currentStartMode timestamp="2011-08-03T17:17:19.9329968Z"><startMode>Derated</startMode><source>OffBoardOfficeSystemVL</source><reasonCode/></currentStartMode><pendingStartMode timestamp="2011-08-03T17:17:19.9329968Z"><startMode>Derated</startMode><source>OffBoardOfficeSystemVL</source><reasonCode/></pendingStartMode><configuredStartMode timestamp="2011-08-13T01:29:34.8490496Z"><startMode>NormalOperation</startMode><source>OffBoardOfficeSystemVL</source><reasonCode/></configuredStartMode><securityMode>TamperResistanceOnly</securityMode></securityStatus></assetSecurityStatus>';
        Test.startTest();
        vlTasks.runVisionLinkTasks();
        Test.stopTest();
        
        //Verify Asset__c was NOT updated by the batch job
        Asset__c asstCheck = [select id, Schedule_Command__c, Pending_Start_Mode_Status__c,
                            ProductLink_Lock_Failure__c from Asset__c where serialNumber__c = 'testIndiv'];               
        System.assertNotEquals(null, asstCheck.Schedule_Command__c);
        System.assertEquals(null, asstCheck.Pending_Start_Mode_Status__c);
        System.assertEquals(true, asstCheck.ProductLink_Lock_Failure__c);
        
        //Verify history records were created
        Visionlink_History__c vlHist = [select Command_Type__c, Command_Value__c, User__c, Failure__c, Result__c
                                        from Visionlink_History__c where Asset_ID__c = :asstCheck.id];
        System.assertEquals('StartMode', vlHist.Command_Type__c);
        System.assertEquals('Derated', vlHist.Command_Value__c);
        System.assertEquals('System', vlHist.User__c);
        System.assertEquals(true, vlHist.Failure__c);
        System.assertNotEquals(null, vlHist.Result__c);
    }
    

    static testMethod void testVLContractExpired() {
        generateTestData('indiv'); //status, indiv, bulk, expireError
        //Test Asset__c references Cont Test so the trigger bypasses the API callout
        
        VL_ScheduledTasks vlTasks = new VL_ScheduledTasks();
        
        Test.startTest();
        //Mark Contract as expired
        Contract_c__c cont = [select id from Contract_c__c where name = 'Cont Test'];
        cont.Contract_Status__c = 'Expired';
        update cont;
        Test.stopTest();
        
        //Verify Asset__c update accordingly to error
        Asset__c asstCheck = [select id, Tamper_Level__c, Pending_Tamper_Level_Status__c,
                            Control_Flag__c from Asset__c where serialNumber__c = 'testIndiv'];               
        /*
        System.assertEquals(null, asstCheck.Control_Flag__c);
        System.assertEquals(null, asstCheck.Tamper_Level__c);
        System.assertEquals('Pending', asstCheck.Pending_Tamper_Level_Status__c);
		*/
        
        //Verify history records were created
        /*
        Visionlink_History__c vlHist = [select id, Command_Type__c, Command_Value__c, User__c, Failure__c
                                        from Visionlink_History__c where Asset_ID__c = :asstCheck.id
                                        and command_type__c = 'TamperLevel'];
        System.assertEquals('TamperLevel', vlHist.Command_Type__c);
        System.assertEquals('Expired - Off', vlHist.Command_Value__c);
        System.assertEquals('System', vlHist.User__c);
        System.assertEquals(false, vlHist.Failure__c);
        
        vlHist = [select id, Command_Type__c, Command_Value__c, User__c, Failure__c
                                        from Visionlink_History__c where Asset_ID__c = :asstCheck.id
                                        and command_type__c = 'ControlFlag'];
        System.assertEquals('ControlFlag', vlHist.Command_Type__c);
        System.assertNotEquals(null, vlHist.Command_Value__c);
        System.assertEquals('System', vlHist.User__c);
        System.assertEquals(false, vlHist.Failure__c);
		*/
    }
    
    
    static testMethod void testVLContractExpiredError() {
        generateTestData('expireError'); //status, indiv, bulk, expireError
        //Test Asset__c references Cont2 so the trigger does not bypass the API callout
        
        Test.startTest();
        //Mark Contract as expired
        Contract_c__c cont = [select id from Contract_c__c where name = 'Cont Expire Err'];
        cont.Contract_Status__c = 'Expired';
        update cont;
        Test.stopTest();
        
        //Verify Asset__c update accordingly to error
        Asset__c asstCheck = [select id, Tamper_Level__c, Pending_Tamper_Level_Status__c,
                            Control_Flag__c from Asset__c where serialNumber__c = 'testExpireError'];             
        /*
        System.assertEquals('CCFL', asstCheck.Control_Flag__c);
        System.assertEquals(null, asstCheck.Tamper_Level__c);
        System.assertEquals(null, asstCheck.Pending_Tamper_Level_Status__c);
		*/
        
        //Verify history records were created
        /*
        Visionlink_History__c vlHist = [select id, Command_Type__c, Command_Value__c, User__c, Failure__c, Result__c
                                        from Visionlink_History__c where Asset_ID__c = :asstCheck.id
                                        and command_type__c = 'TamperLevel'];
        System.assertEquals('TamperLevel', vlHist.Command_Type__c);
        System.assertEquals('Expired - Off', vlHist.Command_Value__c);
        System.assertEquals('System', vlHist.User__c);
        System.assertEquals(true, vlHist.Failure__c);
        System.assertNotEquals(null, vlHist.Result__c);
        
        vlHist = [select id, Command_Type__c, Command_Value__c, User__c, Failure__c, Result__c
                                        from Visionlink_History__c where Asset_ID__c = :asstCheck.id
                                        and command_type__c = 'ControlFlag'];
        System.assertEquals('ControlFlag', vlHist.Command_Type__c);
        System.assertNotEquals(null, vlHist.Command_Value__c);
        System.assertEquals('System', vlHist.User__c);
        System.assertEquals(true, vlHist.Failure__c);
        System.assertNotEquals(null, vlHist.Result__c);
		*/
    }
}