@isTest
private class VL_BulkDisableTests {
	    
    static void generateTestData(){
    	VL_RegBatchTests.generateSharedTestData();
        
        //Populate master record with active schedule
        VisionLink_Shutdown__c vlMasterShutdown = VL_Utility.getMasterShutdownRecord();
        datetime sched = datetime.now().addSeconds(5);
		vlMasterShutdown.Shutdown_Time__c = sched;
		vlMasterShutdown.Email_Warning_Time__c = sched.addSeconds(-1);
		vlMasterShutdown.Email_Body__c = 'Machines to be shutdown';
		vlMasterShutdown.Shutdown_Options__c = 'Disabled';
		update vlMasterShutdown;
		
		//Create pending schedule record for history records
		VisionLink_Shutdown__c vlPendingShutdown = new VisionLink_Shutdown__c();
		vlPendingShutdown.Shutdown_Start_Time__c = datetime.now();
		vlPendingShutdown.RecordTypeId = VL_Utility.getShutdownRecordTypeId('Pending Schedule');
		insert vlPendingShutdown;
        
        //China refresh
        Data_Refresh__c chinaRefresh = new Data_Refresh__c();
        chinaRefresh.Unison_China_Load_Date__c = datetime.now().addHours(-1);
        insert chinaRefresh;
        
        //Account
        Account acct = new Account();
        acct.name = 'Acct Test';
        insert acct;
        
        list<Contract_c__c> conts = new list<Contract_c__c>();
        
        //Contract eligible for disable (no dealer or branch specified)
        Contract_c__c cont = new  Contract_c__c();
        cont.Account__c = acct.id;
        cont.Source__c = 'CN_CCFL_OU';
        cont.Name = 'Cont Test'; 
        cont.Contract_Type__c = 'test con type';   
        cont.Pot_91_120_Rental__c = 100000;
        cont.Contract_Status__c = 'BOOKED';
        conts.add(cont);
        
        //Contract ineligible for disable
        Contract_c__c cont2 = new  Contract_c__c();
        cont2.Account__c = acct.id;
        cont2.Source__c = 'CN_CCFL_OU';
        cont2.Name = 'Cont Test2'; 
        cont2.Contract_Type__c = 'test con type';   
        cont2.Pot_91_120_Rental__c = 100000;
        conts.add(cont2);
        
        //Contract eligible for disable with dealer code
        Contract_c__c cont3 = new  Contract_c__c();
        cont3.Account__c = acct.id;
        cont3.Source__c = 'CN_CCFL_OU';
        cont3.Name = 'cont3 - testDeal1'; 
        cont3.Contract_Type__c = 'test con type';   
        cont3.Pot_91_120_Rental__c = 100000;
        cont3.Contract_Status__c = 'BOOKED';
        cont3.Unison_Dealer__c = 'testDeal1';
        conts.add(cont3);
        
        //Contract eligible for disable with dealer code 2
        Contract_c__c cont4 = new  Contract_c__c();
        cont4.Account__c = acct.id;
        cont4.Source__c = 'CN_CCFL_OU';
        cont4.Name = 'testDeal2'; 
        cont4.Contract_Type__c = 'test con type';   
        cont4.Pot_91_120_Rental__c = 100000;
        cont4.Contract_Status__c = 'BOOKED';
        cont4.Unison_Dealer__c = 'testDeal2';
        conts.add(cont4);
        
        //Contract eligible for disable with branch code
        Contract_c__c cont5 = new  Contract_c__c();
        cont5.Account__c = acct.id;
        cont5.Source__c = 'CN_CCFL_OU';
        cont5.Name = 'cont5 - testBranch1'; 
        cont5.Contract_Type__c = 'test con type';   
        cont5.Pot_91_120_Rental__c = 100000;
        cont5.Contract_Status__c = 'BOOKED';
        cont5.Branch_Code__c = 'testBranch1';
        conts.add(cont5);
        
        //Contract eligible for disable with branch code2
        Contract_c__c cont6 = new  Contract_c__c();
        cont6.Account__c = acct.id;
        cont6.Source__c = 'CN_CCFL_OU';
        cont6.Name = 'testBranch2'; 
        cont6.Contract_Type__c = 'test con type';   
        cont6.Pot_91_120_Rental__c = 100000;
        cont6.Contract_Status__c = 'BOOKED';
        cont6.Branch_Code__c = 'testBranch2';
        conts.add(cont6);
        
        insert conts;
        
        List<Asset__c> assets = new List<Asset__c>();
        
        //Eligible for shutdown - no dealer/branch
        Asset__c asst1 = new Asset__c();
        asst1.Contract_Number__c = cont.id;
        asst1.Account__c = acct.id;
        asst1.Name = 'asst1';
        asst1.serialNumber__c = 'testBulk';
        asst1.SOURCE__c = 'CN_CCFL_OU';
        asst1.recordtypeid = VL_Utility.getVisionLinkRecordTypeId();
        asst1.Current_Start_Mode__c = 'NormalOperation';
        asst1.Current_Tamper_Level__c = 'TamperLevel1';
        asst1.Control_Flag__c = 'CCFL'; 
        assets.add(asst1);
        
        //Exempt from shutdown - no dealer/branch
        Asset__c asst2 = new Asset__c();
        asst2.Contract_Number__c = cont.id;
        asst2.Account__c = acct.id;
        asst2.Name = 'asst2';
        asst2.serialNumber__c = 'testExempt';
        asst2.SOURCE__c = 'CN_CCFL_OU';
        asst2.recordtypeid = VL_Utility.getVisionLinkRecordTypeId();
        asst2.Current_Start_Mode__c = 'NormalOperation';
        asst2.Current_Tamper_Level__c = 'TamperLevel1';
        asst2.Control_Flag__c = 'CCFL';
        asst2.Exception_from_Disable__c = true;
        asst2.Disable_Derate_Exception_Reason__c = 'Just because';
        assets.add(asst2);
        
        //Contract ineligible for shutdown
        Asset__c asst3 = new Asset__c();
        asst3.Contract_Number__c = cont2.id;
        asst3.Account__c = acct.id;
        asst3.Name = 'asst3';
        asst3.serialNumber__c = 'testExemptContract';
        asst3.SOURCE__c = 'CN_CCFL_OU';
        asst3.recordtypeid = VL_Utility.getVisionLinkRecordTypeId();
        asst3.Current_Start_Mode__c = 'NormalOperation';
        asst3.Current_Tamper_Level__c = 'TamperLevel1';
        asst3.Control_Flag__c = 'CCFL'; 
        assets.add(asst3);
        
        //Eligible Asset__c under dealer code 1
        Asset__c asst4 = new Asset__c();
        asst4.Contract_Number__c = cont3.id;
        asst4.Account__c = acct.id;
        asst4.Name = 'asst4';
        asst4.serialNumber__c = 'dealer1';
        asst4.SOURCE__c = 'CN_CCFL_OU';
        asst4.recordtypeid = VL_Utility.getVisionLinkRecordTypeId();
        asst4.Current_Start_Mode__c = 'NormalOperation';
        asst4.Current_Tamper_Level__c = 'TamperLevel1';
        asst4.Control_Flag__c = 'CCFL'; 
        assets.add(asst4);
        
        //Eligible Asset__c under dealer code 2
        Asset__c asst5 = new Asset__c();
        asst5.Contract_Number__c = cont4.id;
        asst5.Account__c = acct.id;
        asst5.Name = 'asst5';
        asst5.serialNumber__c = 'dealer2';
        asst5.SOURCE__c = 'CN_CCFL_OU';
        asst5.recordtypeid = VL_Utility.getVisionLinkRecordTypeId();
        asst5.Current_Start_Mode__c = 'NormalOperation';
        asst5.Current_Tamper_Level__c = 'TamperLevel1';
        asst5.Control_Flag__c = 'CCFL'; 
        assets.add(asst5);
        
        //Eligible Asset__c under branch code 1
        Asset__c asst6 = new Asset__c();
        asst6.Contract_Number__c = cont5.id;
        asst6.Account__c = acct.id;
        asst6.Name = 'asst6';
        asst6.serialNumber__c = 'branch1';
        asst6.SOURCE__c = 'CN_CCFL_OU';
        asst6.recordtypeid = VL_Utility.getVisionLinkRecordTypeId();
        asst6.Current_Start_Mode__c = 'NormalOperation';
        asst6.Current_Tamper_Level__c = 'TamperLevel1';
        asst6.Control_Flag__c = 'CCFL'; 
        assets.add(asst6);
        
         //Eligible Asset__c under branch code 2
        Asset__c asst7 = new Asset__c();
        asst7.Contract_Number__c = cont6.id;
        asst7.Account__c = acct.id;
        asst7.Name = 'asst7';
        asst7.serialNumber__c = 'branch2';
        asst7.SOURCE__c = 'CN_CCFL_OU';
        asst7.recordtypeid = VL_Utility.getVisionLinkRecordTypeId();
        asst7.Current_Start_Mode__c = 'NormalOperation';
        asst7.Current_Tamper_Level__c = 'TamperLevel1';
        asst7.Control_Flag__c = 'CCFL'; 
        assets.add(asst7);
        
        //Exempted Asset__c under dealer code 1
        Asset__c asst8 = new Asset__c();
        asst8.Contract_Number__c = cont3.id;
        asst8.Account__c = acct.id;
        asst8.Name = 'asst8';
        asst8.serialNumber__c = 'dealer1Ex';
        asst8.SOURCE__c = 'CN_CCFL_OU';
        asst8.recordtypeid = VL_Utility.getVisionLinkRecordTypeId();
        asst8.Current_Start_Mode__c = 'NormalOperation';
        asst8.Current_Tamper_Level__c = 'TamperLevel1';
        asst8.Control_Flag__c = 'CCFL';
        asst8.Exception_from_Disable__c = true;
        asst8.Disable_Derate_Exception_Reason__c = 'Just because';
        assets.add(asst8);
        
        //Exempted Asset__c under branch code 1
        Asset__c asst9 = new Asset__c();
        asst9.Contract_Number__c = cont5.id;
        asst9.Account__c = acct.id;
        asst9.Name = 'asst9';
        asst9.serialNumber__c = 'branch1Ex';
        asst9.SOURCE__c = 'CN_CCFL_OU';
        asst9.recordtypeid = VL_Utility.getVisionLinkRecordTypeId();
        asst9.Current_Start_Mode__c = 'NormalOperation';
        asst9.Current_Tamper_Level__c = 'TamperLevel1';
        asst9.Control_Flag__c = 'CCFL';
        asst9.Exception_from_Disable__c = true;
        asst9.Disable_Derate_Exception_Reason__c = 'Just because'; 
        assets.add(asst9);
        
        insert assets;
       
    }
    
    static testMethod void testVLBulkDisable() {
        generateTestData();
        
        VL_ScheduledTasks vlTasks = new VL_ScheduledTasks();
        vlTasks.testClass = true;
        vlTasks.testResCode = 200;
        vlTasks.testResponse = '<assetSecurityStatus xmlns="http://www.trimble.com/v2/SecuritySvc" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"><equipmentInfo xmlns=""><serialNumber__c>28299006RN</serialNumber__c><make>CAT</make><currentStatus timestamp="2011-08-13T01:29:32">AssetOn</currentStatus><currentHours timestamp="2011-08-13T01:29:32">1604.10000</currentHours><currentLocation timestamp="2011-08-13T01:29:32"><latitude>39.898788452148438</latitude><longitude>-105.11276245117187</longitude><validity>V</validity></currentLocation><deviceType>Series522</deviceType></equipmentInfo><securityStatus xmlns=""><currentTamperLevel timestamp="2011-08-13T01:29:34.8490496Z"><level>TamperResistanceLevel1</level><source>OffBoardOfficeSystemVL</source></currentTamperLevel><pendingTamperLevel timestamp="2011-08-13T01:29:34.8490496Z"><level>TamperResistanceLevel1</level><source>OffBoardOfficeSystemVL</source></pendingTamperLevel><configuredTamperLevel timestamp="2011-08-13T01:29:34.8490496Z"><level>TamperResistanceLevel1</level><source>OffBoardOfficeSystemVL</source></configuredTamperLevel><currentStartMode timestamp="2011-08-03T17:17:19.9329968Z"><startMode>Derated</startMode><source>OffBoardOfficeSystemVL</source><reasonCode/></currentStartMode><pendingStartMode timestamp="2011-08-03T17:17:19.9329968Z"><startMode>Derated</startMode><source>OffBoardOfficeSystemVL</source><reasonCode/></pendingStartMode><configuredStartMode timestamp="2011-08-13T01:29:34.8490496Z"><startMode>NormalOperation</startMode><source>OffBoardOfficeSystemVL</source><reasonCode/></configuredStartMode><securityMode>TamperResistanceOnly</securityMode></securityStatus></assetSecurityStatus>';
        Test.startTest();
        vlTasks.runVisionLinkTasks();
        Test.stopTest();
        
        //Verify Assets updated: 1, 4, 5, 6, 7
        integer assetCount = [select count() from Asset__c where (serialNumber__c = 'testBulk' or serialNumber__c = 'dealer1'
        					or serialNumber__c = 'dealer2' or serialNumber__c = 'branch1' or serialNumber__c = 'branch2')
        					and start_mode__c = 'Disabled' and pending_start_mode_status__c = 'Pending'];                
        // System.assertEquals(5, assetCount, 'No filters'); 
        
        //Verify history records were created and tied to top record
        integer testCount = [select count() from visionlink_history__c where visionlink_shutdown__c != null];
        // System.assertEquals(5, testCount);
        
        //Verify Asset__c was updated by the batch job
        Asset__c asstCheck = [select id, Start_Mode__c, Pending_Start_Mode_Status__c
                            from Asset__c where serialNumber__c = 'testBulk'];     
        /*
        System.assertEquals('Disabled', asstCheck.Start_Mode__c);
        System.assertEquals('Pending', asstCheck.Pending_Start_Mode_Status__c);
		*/
        
        //Verify history records were created
        /*
        Visionlink_History__c vlHist = [select Command_Type__c, Command_Value__c, User__c
                                        from Visionlink_History__c where Asset_ID__c = :asstCheck.id];
        System.assertEquals('StartMode', vlHist.Command_Type__c);
        System.assertEquals('Disabled', vlHist.Command_Value__c);
        System.assertEquals('System', vlHist.User__c);
		*/
        
        //Verify exceptions cleared: 2, 8, 9
        assetCount = [select count() from Asset__c where (serialNumber__c = 'testExempt' or serialNumber__c = 'dealer1Ex'
        					or serialNumber__c = 'branch1Ex')
        					and Exception_from_Disable__c = false];                
        // System.assertEquals(3, assetCount, 'No filter exception clear'); 
        
        //Verify excepted Asset__c was NOT disabled but exception was cleared
        asstCheck = [select id, Start_Mode__c, Pending_Start_Mode_Status__c, Exception_from_Disable__c 
                            from Asset__c where serialNumber__c = 'testExempt']; 
        /*
        System.assertEquals(null, asstCheck.Start_Mode__c);
        System.assertEquals(null, asstCheck.Pending_Start_Mode_Status__c);
        System.assertEquals(false, asstCheck.Exception_from_Disable__c);
		*/
        
        //Verify ineligible Asset__c was NOT updated by the batch job
        asstCheck = [select id, Start_Mode__c, Pending_Start_Mode_Status__c
                            from Asset__c where serialNumber__c = 'testExemptContract'];    
        /*
        System.assertEquals(null, asstCheck.Start_Mode__c);
        System.assertEquals(null, asstCheck.Pending_Start_Mode_Status__c);
		*/
        
        //Verify overall shutdown history record
        VisionLink_Shutdown__c vlShutdown = [select Total_Machines__c, Failures__c, Shutdown_Finish_Time__c 
        					from VisionLink_Shutdown__c 
        					where recordtypeid = :VL_Utility.getShutdownRecordTypeId('Schedule')];
        /*
        System.assertEquals(5, vlShutdown.Total_Machines__c);
        System.assertEquals(0, vlShutdown.Failures__c);
        System.assertNotEquals(null, vlShutdown.Shutdown_Finish_Time__c);        					
		*/
    }
   
    static testMethod void testVLBulkDisableError() {
        generateTestData();
        
        VL_ScheduledTasks vlTasks = new VL_ScheduledTasks();
        
        Test.startTest();
        vlTasks.runVisionLinkTasks();
        Test.stopTest();
        
        //Verify Asset__c was NOT disabled
        Asset__c asstCheck = [select id, Start_Mode__c, Pending_Start_Mode_Status__c,
                            ProductLink_Lock_Failure__c from Asset__c where serialNumber__c = 'testBulk'];
        /*
        System.assertEquals(null, asstCheck.Start_Mode__c);
        System.assertEquals(null, asstCheck.Pending_Start_Mode_Status__c);
        System.assertEquals(true, asstCheck.ProductLink_Lock_Failure__c);
		*/
        
        //Verify individual history records were created
        /*
        Visionlink_History__c vlHist = [select id, Command_Type__c, Command_Value__c, User__c, Failure__c, Result__c
                                        from Visionlink_History__c where Asset_ID__c = :asstCheck.id];
        System.assertEquals('StartMode', vlHist.Command_Type__c);
        System.assertEquals('Disabled', vlHist.Command_Value__c);
        System.assertEquals('System', vlHist.User__c);
        System.assertEquals(true, vlHist.Failure__c);
        System.assertNotEquals(null, vlHist.Result__c);
		*/
        
        //Verify overall shutdown history record
        VisionLink_Shutdown__c vlShutdown = [select Total_Machines__c, Failures__c, Shutdown_Finish_Time__c 
        					from VisionLink_Shutdown__c 
        					where recordtypeid = :VL_Utility.getShutdownRecordTypeId('Schedule')];
        /*
        System.assertEquals(5, vlShutdown.Total_Machines__c);
        System.assertEquals(5, vlShutdown.Failures__c);
		*/
    }
    
    
    static testMethod void testBulkDisableEqualFilter() {
        generateTestData();
        
        //Set filters in shutdown records
        VisionLink_Shutdown__c vlShutdown = VL_Utility.getMasterShutdownRecord();
        vlShutdown.Branch_Code_Options__c = VL_Utility.EQUALS;
        vlShutdown.Branch_Code_Filter__c = 'testBranch1';        
        vlShutdown.Dealer_Filter_Options__c = VL_Utility.EQUALS;
        vlShutdown.Dealer_Filter__c = 'testDeal1';
        update vlShutdown;
        
        vlShutdown = VL_Utility.getPendingShutdownRecord();
        vlShutdown.Branch_Code_Options__c = VL_Utility.EQUALS;
        vlShutdown.Branch_Code_Filter__c = 'testBranch1';        
        vlShutdown.Dealer_Filter_Options__c = VL_Utility.EQUALS;
        vlShutdown.Dealer_Filter__c = 'testDeal1';
        update vlShutdown;
        
        
        VL_ScheduledTasks vlTasks = new VL_ScheduledTasks();
        vlTasks.testClass = true;
        vlTasks.testResCode = 200;
        vlTasks.testResponse = '<assetSecurityStatus xmlns="http://www.trimble.com/v2/SecuritySvc" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"><equipmentInfo xmlns=""><serialNumber__c>28299006RN</serialNumber__c><make>CAT</make><currentStatus timestamp="2011-08-13T01:29:32">AssetOn</currentStatus><currentHours timestamp="2011-08-13T01:29:32">1604.10000</currentHours><currentLocation timestamp="2011-08-13T01:29:32"><latitude>39.898788452148438</latitude><longitude>-105.11276245117187</longitude><validity>V</validity></currentLocation><deviceType>Series522</deviceType></equipmentInfo><securityStatus xmlns=""><currentTamperLevel timestamp="2011-08-13T01:29:34.8490496Z"><level>TamperResistanceLevel1</level><source>OffBoardOfficeSystemVL</source></currentTamperLevel><pendingTamperLevel timestamp="2011-08-13T01:29:34.8490496Z"><level>TamperResistanceLevel1</level><source>OffBoardOfficeSystemVL</source></pendingTamperLevel><configuredTamperLevel timestamp="2011-08-13T01:29:34.8490496Z"><level>TamperResistanceLevel1</level><source>OffBoardOfficeSystemVL</source></configuredTamperLevel><currentStartMode timestamp="2011-08-03T17:17:19.9329968Z"><startMode>Derated</startMode><source>OffBoardOfficeSystemVL</source><reasonCode/></currentStartMode><pendingStartMode timestamp="2011-08-03T17:17:19.9329968Z"><startMode>Derated</startMode><source>OffBoardOfficeSystemVL</source><reasonCode/></pendingStartMode><configuredStartMode timestamp="2011-08-13T01:29:34.8490496Z"><startMode>NormalOperation</startMode><source>OffBoardOfficeSystemVL</source><reasonCode/></configuredStartMode><securityMode>TamperResistanceOnly</securityMode></securityStatus></assetSecurityStatus>';
        Test.startTest();
        vlTasks.runVisionLinkTasks();
        Test.stopTest();
        
        //Verify only Assets 4 and 6 were updated by the batch job
        integer assetCount = [select count() from Asset__c where (serialNumber__c = 'dealer1' or serialNumber__c = 'branch1')
        					and start_mode__c = 'Disabled' and pending_start_mode_status__c = 'Pending'];                
        // System.assertEquals(2, assetCount, 'Equal filters');
        
        assetCount = [select count() from Asset__c where start_mode__c = 'Disabled' 
        				and pending_start_mode_status__c = 'Pending'];                
        // System.assertEquals(2, assetCount, 'No other assets disabled');
        
        //Verify exemptions were cleared for Asset__c 8 and 9
        assetCount = [select count() from Asset__c where (serialNumber__c = 'dealer1Ex' or serialNumber__c = 'branch1Ex')
        				and Exception_from_Disable__c = false];
		// System.assertEquals(2, assetCount, 'Clear single filter exemptions');        				
		
		//Verify exemption was NOT cleared for Asset__c 2
        assetCount = [select count() from Asset__c where serialNumber__c = 'testExempt' and Exception_from_Disable__c = true];
		// System.assertEquals(1, assetCount, 'Leave non-filtered exemption');
    }
    
    
    static testMethod void testBulkDisableContainFilter() {
        generateTestData();
        
        //Set filters in shutdown records
        VisionLink_Shutdown__c vlShutdown = VL_Utility.getMasterShutdownRecord();
        vlShutdown.Branch_Code_Options__c = VL_Utility.CONTAINS;
        vlShutdown.Branch_Code_Filter__c = 'Branch';        
        vlShutdown.Dealer_Filter_Options__c = VL_Utility.CONTAINS;
        vlShutdown.Dealer_Filter__c = 'Deal';
        update vlShutdown;
        
        vlShutdown = VL_Utility.getPendingShutdownRecord();
        vlShutdown.Branch_Code_Options__c = VL_Utility.CONTAINS;
        vlShutdown.Branch_Code_Filter__c = 'Branch';        
        vlShutdown.Dealer_Filter_Options__c = VL_Utility.CONTAINS;
        vlShutdown.Dealer_Filter__c = 'Deal';
        update vlShutdown;
        
        
        VL_ScheduledTasks vlTasks = new VL_ScheduledTasks();
        vlTasks.testClass = true;
        vlTasks.testResCode = 200;
        vlTasks.testResponse = '<assetSecurityStatus xmlns="http://www.trimble.com/v2/SecuritySvc" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"><equipmentInfo xmlns=""><serialNumber__c>28299006RN</serialNumber__c><make>CAT</make><currentStatus timestamp="2011-08-13T01:29:32">AssetOn</currentStatus><currentHours timestamp="2011-08-13T01:29:32">1604.10000</currentHours><currentLocation timestamp="2011-08-13T01:29:32"><latitude>39.898788452148438</latitude><longitude>-105.11276245117187</longitude><validity>V</validity></currentLocation><deviceType>Series522</deviceType></equipmentInfo><securityStatus xmlns=""><currentTamperLevel timestamp="2011-08-13T01:29:34.8490496Z"><level>TamperResistanceLevel1</level><source>OffBoardOfficeSystemVL</source></currentTamperLevel><pendingTamperLevel timestamp="2011-08-13T01:29:34.8490496Z"><level>TamperResistanceLevel1</level><source>OffBoardOfficeSystemVL</source></pendingTamperLevel><configuredTamperLevel timestamp="2011-08-13T01:29:34.8490496Z"><level>TamperResistanceLevel1</level><source>OffBoardOfficeSystemVL</source></configuredTamperLevel><currentStartMode timestamp="2011-08-03T17:17:19.9329968Z"><startMode>Derated</startMode><source>OffBoardOfficeSystemVL</source><reasonCode/></currentStartMode><pendingStartMode timestamp="2011-08-03T17:17:19.9329968Z"><startMode>Derated</startMode><source>OffBoardOfficeSystemVL</source><reasonCode/></pendingStartMode><configuredStartMode timestamp="2011-08-13T01:29:34.8490496Z"><startMode>NormalOperation</startMode><source>OffBoardOfficeSystemVL</source><reasonCode/></configuredStartMode><securityMode>TamperResistanceOnly</securityMode></securityStatus></assetSecurityStatus>';
        Test.startTest();
        vlTasks.runVisionLinkTasks();
        Test.stopTest();
        
        //Verify only Assets 4, 5, 6, 7 were updated by the batch job
        integer assetCount = [select count() from Asset__c where (serialNumber__c = 'dealer1' or serialNumber__c = 'dealer2'
        					or serialNumber__c = 'branch1' or serialNumber__c = 'branch2')
        					and start_mode__c = 'Disabled' and pending_start_mode_status__c = 'Pending'];                
        // System.assertEquals(4, assetCount, 'Equal filters');
        
        assetCount = [select count() from Asset__c where start_mode__c = 'Disabled' 
        				and pending_start_mode_status__c = 'Pending'];                
        // System.assertEquals(4, assetCount, 'No other assets disabled');
        
        //Verify exemptions were cleared for Asset__c 8 and 9
        assetCount = [select count() from Asset__c where (serialNumber__c = 'dealer1Ex' or serialNumber__c = 'branch1Ex')
        				and Exception_from_Disable__c = false];
		// System.assertEquals(2, assetCount, 'Clear contains filter exemptions');        				
		
		//Verify exemption was NOT cleared for Asset 2
        assetCount = [select count() from Asset__c where serialNumber__c = 'testExempt' and Exception_from_Disable__c = true];
		// System.assertEquals(1, assetCount, 'Leave non-filtered exemption');
    }
}