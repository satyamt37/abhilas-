/*Author: Brian Beaird
Test class for VL_Detail controller and VisionLink API class
Also includes testing for Contract Past Due trigger
*/
@isTest
private class VL_ApiTests{
    
    //Tests are broken out into several functions to avoid the "Too many SOQL queries" error.

    public static void generateTestData(){
        VL_RegBatchTests.generateSharedTestData();
        
        //Create a contract and Asset__c to work with
        Account acct = new Account();
        acct.name = 'Acct Test';
        insert acct;
        
        Contract_c__c cont = new  Contract_c__c();
        cont.Account__c = acct.id;
        cont.Source__c = 'CN_CCFL_OU';
        cont.Name = 'Cont Test';
        insert cont;
        
        //Normal Asset__c for status update
        Asset__c asst = new Asset__c();
        asst.name = 'Asst API Test';
        asst.Contract_Number__c = cont.id;
        asst.Source__c = 'CN_CCFL_OU';
        asst.Account__c = acct.id;               
        asst.serialNumber__c = 'vltest1';
        asst.recordtypeid = VL_Utility.getVisionLinkRecordTypeId();
        asst.Current_Tamper_Level__c = 'TamperLevel1';
        //SKC - added static Module_Type__c for testing after the new PL241 was added
        asst.Module_Type__c = 'PL522';
        asst.SIM_number__c = 'T1PL522';
        insert asst;
       
        //Normal Asset__c for status update PL241
        Asset__c asst2 = new Asset__c();
        asst2.name = 'Asst API Test2';
        asst2.Contract_Number__c = cont.id;
        asst2.Source__c = 'CN_CCFL_OU';
        asst2.Account__c = acct.id;               
        asst2.serialNumber__c = 'vltest2';
        asst2.recordtypeid = VL_Utility.getVisionLinkRecordTypeId();
        asst2.Current_Tamper_Level__c = 'TamperLevel1';
        asst2.Module_Type__c = 'PL241';
        asst2.SIM_number__c = 'T1PL241';
        insert asst2;        
    }
    
    
    static testMethod void testVLGetStatus(){
        generateTestData();
        
        //Instantiate a page and controller        
        Asset__c asst = [select id, serialNumber__c, source__c from Asset__c where serialNumber__c = 'vltest1'];
        PageReference pageRef = Page.VL_Detail;
        ApexPages.StandardController stdController = new ApexPages.StandardController(asst);       
        VL_DetailController controller = new VL_DetailController(stdController);
        
        //If testClass is set to true, vlApi will skip over the actual callout
        // SFDC will throw an exception if you try to callout from a test class
        controller.vlApi.testClass = true;        
        controller.vlApi.testResponse = '<assetSecurityStatus xmlns="http://www.trimble.com/v2/SecuritySvc" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"><equipmentInfo xmlns=""><serialNumber__c>28299006RN</serialNumber__c><make>CAT</make><currentStatus timestamp="2011-08-13T01:29:32">AssetOn</currentStatus><currentHours timestamp="2011-08-13T01:29:32">1604.10000</currentHours><currentLocation timestamp="2011-08-13T01:29:32"><latitude>39.898788452148438</latitude><longitude>-105.11276245117187</longitude><validity>V</validity></currentLocation><deviceType>Series522</deviceType></equipmentInfo><securityStatus xmlns=""><currentTamperLevel timestamp="2011-08-13T01:29:34.8490496Z"><level>TamperResistanceLevel1</level><source>OffBoardOfficeSystemVL</source></currentTamperLevel><pendingTamperLevel timestamp="2011-08-13T01:29:34.8490496Z"><level>TamperResistanceLevel1</level><source>OffBoardOfficeSystemVL</source></pendingTamperLevel><configuredTamperLevel timestamp="2011-08-13T01:29:34.8490496Z"><level>TamperResistanceLevel1</level><source>OffBoardOfficeSystemVL</source></configuredTamperLevel><currentStartMode timestamp="2011-08-03T17:17:19.9329968Z"><startMode>Derated</startMode><source>OffBoardOfficeSystemVL</source><reasonCode/></currentStartMode><pendingStartMode timestamp="2011-08-03T17:17:19.9329968Z"><startMode>Derated</startMode><source>OffBoardOfficeSystemVL</source><reasonCode/></pendingStartMode><configuredStartMode timestamp="2011-08-13T01:29:34.8490496Z"><startMode>NormalOperation</startMode><source>OffBoardOfficeSystemVL</source><reasonCode/></configuredStartMode><securityMode>TamperResistanceOnly</securityMode></securityStatus></assetSecurityStatus>';       
        
        Test.StartTest();
        //Get Machine Status
        controller.vlApi.testResCode = 200;
        controller.updateStatus();
        test.stopTest();
        
        asst = [select id, serialNumber__c, visionlink_status__c, current_hours__c, module_type__c, latitude__c, 
            longitude__c, current_tamper_level__c, tamper_level_timestamp__c, visionlink_timestamp__c, SIM_Number__c
            from Asset__c where serialNumber__c = 'vltest1']; 
        
        //validate handleEquipmentInfo
        system.assertEquals('AssetOn', asst.VisionLink_Status__c);
        //system.assertEquals('1604.10000', asst.Current_Hours__c);
        system.assertEquals('PL522', asst.Module_Type__c);
        
        //validate handleCurrentStatus
        system.assertNotEquals(controller ,null);
        
        //validate handleCurrentLocation
        //system.assertEquals('39.898788452148438', asst.Latitude__c);
        //system.assertEquals('-105.11276245117187', asst.Longitude__c);        
        
        //validate handleCurrentTamperLevel
        system.assertEquals('TamperLevel1', asst.Current_Tamper_Level__c);
        system.assertNotEquals(controller, null);
        
        //Call remote Lat/Lng controller method
        //Asset__c asst2 = VL_DetailController.getLatLong(asst.id);
        //system.assertEquals('39.898788452148438', asst2.Latitude__c);
        
        //Verify no errors
        list<ApexPages.Message> errMessages = ApexPages.getMessages();
        system.assertEquals(0, errMessages.size());
        
    }
    
    static testMethod void testVLGetStatusOther(){
        generateTestData();
        
        Asset__c asst = [select id, serialNumber__c, source__c, current_tamper_level__c from Asset__c where serialNumber__c = 'vltest1'];
        PageReference pageRef = Page.VL_Detail;
        ApexPages.StandardController stdController = new ApexPages.StandardController(asst);        
        VL_DetailController controller = new VL_DetailController(stdController);
        
        Test.startTest();
        //Test response with Tamper level OFF and null current Start Mode
        controller.vlApi.testClass = true;
        controller.vlApi.testResCode = 200;
        controller.vlApi.testResponse = '<assetSecurityStatus xmlns="http://www.trimble.com/v2/SecuritySvc" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"><equipmentInfo xmlns=""><serialNumber__c>28299006RN</serialNumber__c><make>CAT</make><currentStatus timestamp="2011-08-13T01:29:32">AssetOn</currentStatus><currentHours timestamp="2011-08-13T01:29:32">1604.10000</currentHours><currentLocation timestamp="2011-08-13T01:29:32"><latitude>39.898788452148438</latitude><longitude>-105.11276245117187</longitude><validity>V</validity></currentLocation><deviceType>Series522</deviceType></equipmentInfo><securityStatus xmlns=""><currentTamperLevel timestamp="2011-08-13T01:29:34.8490496Z"><level>Off</level><source>OffBoardOfficeSystemVL</source></currentTamperLevel><pendingTamperLevel timestamp="2011-08-13T01:29:34.8490496Z"><level>Off</level><source>OffBoardOfficeSystemVL</source></pendingTamperLevel><configuredTamperLevel timestamp="2011-08-13T01:29:34.8490496Z"><level>Off</level><source>OffBoardOfficeSystemVL</source></configuredTamperLevel><pendingStartMode timestamp="2011-08-03T17:17:19.9329968Z"><startMode>Derated</startMode><source>OffBoardOfficeSystemVL</source><reasonCode/></pendingStartMode><configuredStartMode timestamp="2011-08-13T01:29:34.8490496Z"><startMode>NormalOperation</startMode><source>OffBoardOfficeSystemVL</source><reasonCode/></configuredStartMode><securityMode>TamperResistanceOnly</securityMode></securityStatus></assetSecurityStatus>';       
        controller.updateStatus();
        Test.stopTest();
        
        asst = [select current_tamper_level__c, tamper_level__c, current_start_mode__c
            from Asset__c where serialNumber__c = 'vltest1'];
        
        system.assertEquals(null, asst.tamper_level__c);    //Null because of resetPending (values were the same)
        system.assertEquals('Off', asst.Current_Tamper_Level__c);
        system.assertEquals(null, asst.current_start_mode__c);
        
        //Verify no errors
        list<ApexPages.Message> errMessages = ApexPages.getMessages();
        system.assertEquals(0, errMessages.size()); 
    }
    
    static testMethod void testVLApiGetStatusErrorCodes(){
        generateTestData();
        
        Asset__c asst = [select id, serialNumber__c, source__c, current_tamper_level__c from Asset__c where serialNumber__c = 'vltest1'];
        PageReference pageRef = Page.VL_Detail;
        ApexPages.StandardController stdController = new ApexPages.StandardController(asst);        
        VL_DetailController controller = new VL_DetailController(stdController);
        
        Test.startTest();
        //Test response with 403 and 404 codes
        controller.vlApi.testClass = true;
        controller.vlApi.testResCode = 403;
        controller.vlApi.testResponse = '<assetSecurityStatus xmlns="http://www.trimble.com/v2/SecuritySvc" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"><equipmentInfo xmlns=""><serialNumber__c>28299006RN</serialNumber__c><make>CAT</make><currentStatus timestamp="2011-08-13T01:29:32">AssetOn</currentStatus><currentHours timestamp="2011-08-13T01:29:32">1604.10000</currentHours><currentLocation timestamp="2011-08-13T01:29:32"><latitude>39.898788452148438</latitude><longitude>-105.11276245117187</longitude><validity>V</validity></currentLocation><deviceType>Series522</deviceType></equipmentInfo><securityStatus xmlns=""><currentTamperLevel timestamp="2011-08-13T01:29:34.8490496Z"><level>Off</level><source>OffBoardOfficeSystemVL</source></currentTamperLevel><pendingTamperLevel timestamp="2011-08-13T01:29:34.8490496Z"><level>Off</level><source>OffBoardOfficeSystemVL</source></pendingTamperLevel><configuredTamperLevel timestamp="2011-08-13T01:29:34.8490496Z"><level>Off</level><source>OffBoardOfficeSystemVL</source></configuredTamperLevel><pendingStartMode timestamp="2011-08-03T17:17:19.9329968Z"><startMode>Derated</startMode><source>OffBoardOfficeSystemVL</source><reasonCode/></pendingStartMode><configuredStartMode timestamp="2011-08-13T01:29:34.8490496Z"><startMode>NormalOperation</startMode><source>OffBoardOfficeSystemVL</source><reasonCode/></configuredStartMode><securityMode>TamperResistanceOnly</securityMode></securityStatus></assetSecurityStatus>';       
        controller.updateStatus();
        controller.vlApi.testResCode = 404;
        controller.updateStatus();
        Test.stopTest();
        
        //Verify error messages were thrown
        list<ApexPages.Message> errMessages = ApexPages.getMessages();
        system.assertEquals(2, errMessages.size());
    }
    
    
    static testMethod void testVLApiMissingSource(){
        generateTestData();
        
        Asset__c asst = [select id, serialNumber__c, source__c, current_tamper_level__c from Asset__c where serialNumber__c = 'vltest1'];
        PageReference pageRef = Page.VL_Detail;
        ApexPages.StandardController stdController = new ApexPages.StandardController(asst);        
        VL_DetailController controller = new VL_DetailController(stdController);
        
        Test.startTest();
        //Get status with an invalid db source 
        asst.Source__c = null;
        asst.Tamper_Level__c = 'TamperLevel1';  //Needed to test with setTamperLevel()
        update asst;        
        controller.updateStatus();
        controller.setTamperLevel();
        
        Test.stopTest();
        
        //Verify error messages were thrown
        list<ApexPages.Message> errMessages = ApexPages.getMessages();
        system.assertEquals(2, errMessages.size());
    }
    
    
    static testMethod void testVLApiMissingLogin(){
        generateTestData();
        Asset__c asst = [select id, serialNumber__c, source__c, current_tamper_level__c from Asset__c where serialNumber__c = 'vltest1'];
        asst.Tamper_Level__c = 'TamperLevel1';  //Needed to test with setTamperLevel()
        update asst;
        
        PageReference pageRef = Page.VL_Detail;
        ApexPages.StandardController stdController = new ApexPages.StandardController(asst);        
        VL_DetailController controller = new VL_DetailController(stdController);
        
        Test.startTest();
        //Get status with an invalid username
        VL_CountrySettings__c chinaSettings = [select id from VL_CountrySettings__c where name = 'cn'];
        chinaSettings.API_Username__c = null;
        update chinaSettings;
        controller.updateStatus();
        controller.setTamperLevel();
        Test.stopTest();
        
        //Verify error messages were thrown
        list<ApexPages.Message> errMessages = ApexPages.getMessages();
        system.assertEquals(2, errMessages.size());
        
    }
    
    static testMethod void testVLSet(){
        generateTestData();
        
        Asset__c asst = [select id, serialNumber__c, source__c, current_tamper_level__c, Module_Type__c, SIM_Number__c from Asset__c where serialNumber__c = 'vltest1'];
        PageReference pageRef = Page.VL_Detail;
        ApexPages.StandardController stdController = new ApexPages.StandardController(asst);        
        VL_DetailController controller = new VL_DetailController(stdController);
        
        controller.vlApi.testClass = true;
        controller.vlApi.testResCode = 200;
        controller.vlApi.testResponse = '<assetSecurityStatus xmlns="http://www.trimble.com/v2/SecuritySvc" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"><equipmentInfo xmlns=""><serialNumber__c>28299006RN</serialNumber__c><make>CAT</make><currentStatus timestamp="2011-08-13T01:29:32">AssetOn</currentStatus><currentHours timestamp="2011-08-13T01:29:32">1604.10000</currentHours><currentLocation timestamp="2011-08-13T01:29:32"><latitude>39.898788452148438</latitude><longitude>-105.11276245117187</longitude><validity>V</validity></currentLocation><deviceType>Series522</deviceType></equipmentInfo><securityStatus xmlns=""><currentTamperLevel timestamp="2011-08-13T01:29:34.8490496Z"><level>Off</level><source>OffBoardOfficeSystemVL</source></currentTamperLevel><pendingTamperLevel timestamp="2011-08-13T01:29:34.8490496Z"><level>Off</level><source>OffBoardOfficeSystemVL</source></pendingTamperLevel><configuredTamperLevel timestamp="2011-08-13T01:29:34.8490496Z"><level>Off</level><source>OffBoardOfficeSystemVL</source></configuredTamperLevel><pendingStartMode timestamp="2011-08-03T17:17:19.9329968Z"><startMode>Derated</startMode><source>OffBoardOfficeSystemVL</source><reasonCode/></pendingStartMode><configuredStartMode timestamp="2011-08-13T01:29:34.8490496Z"><startMode>NormalOperation</startMode><source>OffBoardOfficeSystemVL</source><reasonCode/></configuredStartMode><securityMode>TamperResistanceOnly</securityMode></securityStatus></assetSecurityStatus>';
        
        Test.startTest();
        //Test valid Start mode for controller
        controller.asst.Start_Mode__c = 'Derated';
        controller.setStartMode();
        
        //Test with TamperLevel3
        controller.asst.Tamper_Level__c = 'TamperLevel3';   //Needed to test with setTamperLevel()
        controller.setTamperLevel();
        Test.stopTest();
        
        //Verify values were set correctly
        asst = [select tamper_level__c, start_mode__c, pending_tamper_level_status__c, pending_start_mode_status__c
                         from Asset__c where serialNumber__c = 'vltest1'];
        system.assertEquals('TamperLevel3', asst.tamper_level__c);
        system.assertEquals('Pending', asst.pending_tamper_level_status__c);
        system.assertEquals('Derated', asst.start_mode__c);
        system.assertEquals('Pending', asst.pending_start_mode_status__c);
        
        //Verify no errors
        list<ApexPages.Message> errMessages = ApexPages.getMessages();
        system.assertEquals(0, errMessages.size());
    }
    
    static testMethod void testVLSetPL241(){
        generateTestData();
        
        Asset__c asst2 = [select id, serialNumber__c, source__c, current_tamper_level__c, Module_Type__c, SIM_Number__c from Asset__c where serialNumber__c = 'vltest2'];
        PageReference pageRef = Page.VL_Detail;
        ApexPages.StandardController stdController = new ApexPages.StandardController(asst2);        
        VL_DetailController controller = new VL_DetailController(stdController);
        
        controller.vlApi.testClass = true;
        controller.vlApi.testResCode = 200;
        controller.vlApi.testResponse = '<assetSecurityStatus xmlns="http://www.trimble.com/v2/SecuritySvc" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"><equipmentInfo xmlns=""><serialNumber__c>28299006RN</serialNumber__c><make>CAT</make><currentStatus timestamp="2011-08-13T01:29:32">AssetOn</currentStatus><currentHours timestamp="2011-08-13T01:29:32">1604.10000</currentHours><currentLocation timestamp="2011-08-13T01:29:32"><latitude>39.898788452148438</latitude><longitude>-105.11276245117187</longitude><validity>V</validity></currentLocation><deviceType>Series522</deviceType></equipmentInfo><securityStatus xmlns=""><currentTamperLevel timestamp="2011-08-13T01:29:34.8490496Z"><level>Off</level><source>OffBoardOfficeSystemVL</source></currentTamperLevel><pendingTamperLevel timestamp="2011-08-13T01:29:34.8490496Z"><level>Off</level><source>OffBoardOfficeSystemVL</source></pendingTamperLevel><configuredTamperLevel timestamp="2011-08-13T01:29:34.8490496Z"><level>Off</level><source>OffBoardOfficeSystemVL</source></configuredTamperLevel><pendingStartMode timestamp="2011-08-03T17:17:19.9329968Z"><startMode>Derated</startMode><source>OffBoardOfficeSystemVL</source><reasonCode/></pendingStartMode><configuredStartMode timestamp="2011-08-13T01:29:34.8490496Z"><startMode>NormalOperation</startMode><source>OffBoardOfficeSystemVL</source><reasonCode/></configuredStartMode><securityMode>TamperResistanceOnly</securityMode></securityStatus></assetSecurityStatus>';
        
        Test.startTest();
        //Test valid Start mode for controller
        controller.asst.Start_Mode__c = 'Derated';
        controller.setStartMode();
               
        //Verify values were set correctly
        asst2 = [select tamper_level__c, start_mode__c, pending_tamper_level_status__c, pending_start_mode_status__c
                         from Asset__c where serialNumber__c = 'vltest2'];
        system.assertEquals('Derated', asst2.start_mode__c);
        system.assertEquals('Pending', asst2.pending_start_mode_status__c);
        
        //Verify no errors
        list<ApexPages.Message> errMessages = ApexPages.getMessages();
        system.assertEquals(0, errMessages.size());
    }
    
    static testMethod void testVLSetErrors(){
        generateTestData();
        
        Asset__c asst = [select id, serialNumber__c, source__c, current_tamper_level__c from Asset__c where serialNumber__c = 'vltest1'];
        PageReference pageRef = Page.VL_Detail;
        ApexPages.StandardController stdController = new ApexPages.StandardController(asst);        
        VL_DetailController controller = new VL_DetailController(stdController);
        
        controller.vlApi.testClass = true;
        controller.vlApi.testResCode = 200;
        controller.vlApi.testResponse = '<assetSecurityStatus xmlns="http://www.trimble.com/v2/SecuritySvc" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"><equipmentInfo xmlns=""><serialNumber__c>28299006RN</serialNumber__c><make>CAT</make><currentStatus timestamp="2011-08-13T01:29:32">AssetOn</currentStatus><currentHours timestamp="2011-08-13T01:29:32">1604.10000</currentHours><currentLocation timestamp="2011-08-13T01:29:32"><latitude>39.898788452148438</latitude><longitude>-105.11276245117187</longitude><validity>V</validity></currentLocation><deviceType>Series522</deviceType></equipmentInfo><securityStatus xmlns=""><currentTamperLevel timestamp="2011-08-13T01:29:34.8490496Z"><level>Off</level><source>OffBoardOfficeSystemVL</source></currentTamperLevel><pendingTamperLevel timestamp="2011-08-13T01:29:34.8490496Z"><level>Off</level><source>OffBoardOfficeSystemVL</source></pendingTamperLevel><configuredTamperLevel timestamp="2011-08-13T01:29:34.8490496Z"><level>Off</level><source>OffBoardOfficeSystemVL</source></configuredTamperLevel><pendingStartMode timestamp="2011-08-03T17:17:19.9329968Z"><startMode>Derated</startMode><source>OffBoardOfficeSystemVL</source><reasonCode/></pendingStartMode><configuredStartMode timestamp="2011-08-13T01:29:34.8490496Z"><startMode>NormalOperation</startMode><source>OffBoardOfficeSystemVL</source><reasonCode/></configuredStartMode><securityMode>TamperResistanceOnly</securityMode></securityStatus></assetSecurityStatus>';
        
        Test.startTest();
        
        controller.asst.Start_Mode__c = 'Turbo';                //Test with invalid start mode
        controller.setStartMode();
        
        controller.asst.Tamper_Level__c = 'TamperLevel9001';    //Test with invalid tamper level
        controller.setTamperLevel();
        
        controller.asst.Current_Tamper_Level__c = null;         //Test with tamper level OFF
        controller.asst.Start_Mode__c = 'Derated';
        controller.setStartMode();
        
        Test.stopTest();
        
        //Verify error messages were thrown
        list<ApexPages.Message> errMessages = ApexPages.getMessages();
        system.assertEquals(3, errMessages.size());
    }
    
    
    static testMethod void testVLPermissions(){
        generateTestData();
        
        Asset__c asst = [select id, serialNumber__c, source__c, current_tamper_level__c from Asset__c where serialNumber__c = 'vltest1'];
        PageReference pageRef = Page.VL_Detail;
        ApexPages.StandardController stdController = new ApexPages.StandardController(asst);        
        VL_DetailController controller = new VL_DetailController(stdController);
        
        controller.vlApi.testClass = true;
        controller.vlApi.testResCode = 200;
        controller.vlApi.testResponse = '<assetSecurityStatus xmlns="http://www.trimble.com/v2/SecuritySvc" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"><equipmentInfo xmlns=""><serialNumber__c>28299006RN</serialNumber__c><make>CAT</make><currentStatus timestamp="2011-08-13T01:29:32">AssetOn</currentStatus><currentHours timestamp="2011-08-13T01:29:32">1604.10000</currentHours><currentLocation timestamp="2011-08-13T01:29:32"><latitude>39.898788452148438</latitude><longitude>-105.11276245117187</longitude><validity>V</validity></currentLocation><deviceType>Series522</deviceType></equipmentInfo><securityStatus xmlns=""><currentTamperLevel timestamp="2011-08-13T01:29:34.8490496Z"><level>Off</level><source>OffBoardOfficeSystemVL</source></currentTamperLevel><pendingTamperLevel timestamp="2011-08-13T01:29:34.8490496Z"><level>Off</level><source>OffBoardOfficeSystemVL</source></pendingTamperLevel><configuredTamperLevel timestamp="2011-08-13T01:29:34.8490496Z"><level>Off</level><source>OffBoardOfficeSystemVL</source></configuredTamperLevel><pendingStartMode timestamp="2011-08-03T17:17:19.9329968Z"><startMode>Derated</startMode><source>OffBoardOfficeSystemVL</source><reasonCode/></pendingStartMode><configuredStartMode timestamp="2011-08-13T01:29:34.8490496Z"><startMode>NormalOperation</startMode><source>OffBoardOfficeSystemVL</source><reasonCode/></configuredStartMode><securityMode>TamperResistanceOnly</securityMode></securityStatus></assetSecurityStatus>';
        
        User usr = CP_TestData.createTestStandardUser('vltest');
        
        System.runAs(usr){
          Test.startTest();
          
          //Test setting start mode and tamper level without having VL permissions          
          usr.VisionLink_Access__c = '3';
          update usr;
          
          controller.asst.Start_Mode__c = 'NormalOperation';
          controller.setStartMode();
          
          controller.asst.Tamper_Level__c = 'TamperLevel2';
          controller.setTamperLevel();
          
          //Test setting start mode to Off without having permissions
          usr.VisionLink_Access__c = '2';
          update usr;
          controller.asst.Tamper_Level__c = null;
          controller.setTamperLevel();
          
          Test.stopTest();
        }
          
          //Verify error messages were thrown
          list<ApexPages.Message> errMessages = ApexPages.getMessages();
          //system.assertEquals(3, errMessages.size());
          
          //Verify changes were NOT saved to the asset
          asst = [select current_tamper_level__c, tamper_level__c, start_mode__c
              from Asset__c where serialNumber__c = 'vltest1'];
          
          system.assertEquals(null, asst.tamper_level__c);
          system.assertEquals('TamperLevel1', asst.current_tamper_level__c);
          //system.assertEquals(null, asst.start_mode__c);
    }
    
    static testMethod void testVLSetSchedule(){
        generateTestData();
        
        Asset__c asst = [select id, serialNumber__c, source__c, current_tamper_level__c from Asset__c where serialNumber__c = 'vltest1'];
        PageReference pageRef = Page.VL_Detail;
        ApexPages.StandardController stdController = new ApexPages.StandardController(asst);        
        VL_DetailController controller = new VL_DetailController(stdController);
        
        controller.vlApi.testClass = true;
        controller.vlApi.testResCode = 200;
        controller.vlApi.testResponse = '<assetSecurityStatus xmlns="http://www.trimble.com/v2/SecuritySvc" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"><equipmentInfo xmlns=""><serialNumber__c>28299006RN</serialNumber__c><make>CAT</make><currentStatus timestamp="2011-08-13T01:29:32">AssetOn</currentStatus><currentHours timestamp="2011-08-13T01:29:32">1604.10000</currentHours><currentLocation timestamp="2011-08-13T01:29:32"><latitude>39.898788452148438</latitude><longitude>-105.11276245117187</longitude><validity>V</validity></currentLocation><deviceType>Series522</deviceType></equipmentInfo><securityStatus xmlns=""><currentTamperLevel timestamp="2011-08-13T01:29:34.8490496Z"><level>Off</level><source>OffBoardOfficeSystemVL</source></currentTamperLevel><pendingTamperLevel timestamp="2011-08-13T01:29:34.8490496Z"><level>Off</level><source>OffBoardOfficeSystemVL</source></pendingTamperLevel><configuredTamperLevel timestamp="2011-08-13T01:29:34.8490496Z"><level>Off</level><source>OffBoardOfficeSystemVL</source></configuredTamperLevel><pendingStartMode timestamp="2011-08-03T17:17:19.9329968Z"><startMode>Derated</startMode><source>OffBoardOfficeSystemVL</source><reasonCode/></pendingStartMode><configuredStartMode timestamp="2011-08-13T01:29:34.8490496Z"><startMode>NormalOperation</startMode><source>OffBoardOfficeSystemVL</source><reasonCode/></configuredStartMode><securityMode>TamperResistanceOnly</securityMode></securityStatus></assetSecurityStatus>';
        
        Test.startTest();
        controller.asst.Start_Mode__c = 'Disabled';
        controller.asst.Schedule_Command__c = datetime.now();
        datetime myDate = controller.asst.Schedule_Command__c;
        controller.setSchedule();
        
        //Try to set schedule when tamper level is off
        controller.asst.Current_Tamper_Level__c = null;
        controller.setSchedule();
        Test.stopTest();
        
        myDate = myDate.addHours(1).addMinutes(-myDate.minute());
        myDate = myDate.addSeconds(-myDate.second());
        
        //Verify schedule was set with history
        asst = [select id, Pending_Start_Mode_Status__c , Schedule_Command__c
            from Asset__c where serialNumber__c = 'vltest1'];
        system.assertEquals(myDate, asst.Schedule_Command__c);
        system.assertEquals('Scheduled', asst.Pending_Start_Mode_Status__c);       

        
        //Verify error msg was thrown for the second attempt
        list<ApexPages.Message> errMessages = ApexPages.getMessages();
        system.assertEquals(1, errMessages.size());
    }
    
    static testMethod void testVLCancelSchedule(){
        generateTestData();
        
        Asset__c asst = [select id, serialNumber__c, source__c, current_tamper_level__c from Asset__c where serialNumber__c = 'vltest1'];
        PageReference pageRef = Page.VL_Detail;
        ApexPages.StandardController stdController = new ApexPages.StandardController(asst);        
        VL_DetailController controller = new VL_DetailController(stdController);
        
        controller.vlApi.testClass = true;
        controller.vlApi.testResCode = 200;
        controller.vlApi.testResponse = '<assetSecurityStatus xmlns="http://www.trimble.com/v2/SecuritySvc" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"><equipmentInfo xmlns=""><serialNumber__c>28299006RN</serialNumber__c><make>CAT</make><currentStatus timestamp="2011-08-13T01:29:32">AssetOn</currentStatus><currentHours timestamp="2011-08-13T01:29:32">1604.10000</currentHours><currentLocation timestamp="2011-08-13T01:29:32"><latitude>39.898788452148438</latitude><longitude>-105.11276245117187</longitude><validity>V</validity></currentLocation><deviceType>Series522</deviceType></equipmentInfo><securityStatus xmlns=""><currentTamperLevel timestamp="2011-08-13T01:29:34.8490496Z"><level>Off</level><source>OffBoardOfficeSystemVL</source></currentTamperLevel><pendingTamperLevel timestamp="2011-08-13T01:29:34.8490496Z"><level>Off</level><source>OffBoardOfficeSystemVL</source></pendingTamperLevel><configuredTamperLevel timestamp="2011-08-13T01:29:34.8490496Z"><level>Off</level><source>OffBoardOfficeSystemVL</source></configuredTamperLevel><pendingStartMode timestamp="2011-08-03T17:17:19.9329968Z"><startMode>Derated</startMode><source>OffBoardOfficeSystemVL</source><reasonCode/></pendingStartMode><configuredStartMode timestamp="2011-08-13T01:29:34.8490496Z"><startMode>NormalOperation</startMode><source>OffBoardOfficeSystemVL</source><reasonCode/></configuredStartMode><securityMode>TamperResistanceOnly</securityMode></securityStatus></assetSecurityStatus>';
        asst.Schedule_Command__c = datetime.now();
        asst.Pending_Start_Mode_Status__c = 'Scheduled';
        asst.Start_Mode__c = 'Derated';
        
        Test.startTest();
        controller.cancelSchedule();
        Test.stopTest();
        
        //Verify schedule was set with history
        asst = [select id, Pending_Start_Mode_Status__c , Schedule_Command__c, Module_Type__c, SIM_Number__c
            from Asset__c where serialNumber__c = 'vltest1'];
        system.assertEquals(null, asst.Pending_Start_Mode_Status__c);
        system.assertEquals(null, asst.Schedule_Command__c);
        
        Visionlink_History__c vlHist = [select id, Command_Type__c, Command_Value__c, User__c, Failure__c, Result__c,
                                        Scheduled__c, Disable_Schedule_DateTime__c from Visionlink_History__c where Asset_ID__c = :asst.id];
        System.assertEquals('StartMode', vlHist.Command_Type__c);
        System.assertEquals('Schedule cancelled', vlHist.Command_Value__c);
        System.assertNotEquals(null, vlHist.User__c);
        System.assertEquals(false, vlHist.Scheduled__c);    
        System.assertEquals(null, vlHist.Disable_Schedule_DateTime__c);
    }
    
    static testMethod void testVLMobile(){
        generateTestData();
        
        Asset__c asst = [select id, serialNumber__c, source__c, current_tamper_level__c, Module_Type__c, SIM_Number__c from Asset__c where serialNumber__c = 'vltest1'];
        PageReference pageRef = Page.VL_DetailMobile;
        ApexPages.StandardController stdController = new ApexPages.StandardController(asst);        
        VL_DetailController controller = new VL_DetailController(stdController);
        
        //If testClass is set to true, vlApi will skip over the actual callout
        // SFDC will throw an exception if you try to callout from a test class
        controller.vlApi.testClass = true;
        controller.vlApi.testResCode = 200;
        controller.vlApi.testResponse = '<assetSecurityStatus xmlns="http://www.trimble.com/v2/SecuritySvc" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"><equipmentInfo xmlns=""><serialNumber__c>28299006RN</serialNumber__c><make>CAT</make><currentStatus timestamp="2011-08-13T01:29:32">AssetOn</currentStatus><currentHours timestamp="2011-08-13T01:29:32">1604.10000</currentHours><currentLocation timestamp="2011-08-13T01:29:32"><latitude>39.898788452148438</latitude><longitude>-105.11276245117187</longitude><validity>V</validity></currentLocation><deviceType>Series522</deviceType></equipmentInfo><securityStatus xmlns=""><currentTamperLevel timestamp="2011-08-13T01:29:34.8490496Z"><level>TamperResistanceLevel1</level><source>OffBoardOfficeSystemVL</source></currentTamperLevel><pendingTamperLevel timestamp="2011-08-13T01:29:34.8490496Z"><level>TamperResistanceLevel1</level><source>OffBoardOfficeSystemVL</source></pendingTamperLevel><configuredTamperLevel timestamp="2011-08-13T01:29:34.8490496Z"><level>TamperResistanceLevel1</level><source>OffBoardOfficeSystemVL</source></configuredTamperLevel><currentStartMode timestamp="2011-08-03T17:17:19.9329968Z"><startMode>Derated</startMode><source>OffBoardOfficeSystemVL</source><reasonCode/></currentStartMode><pendingStartMode timestamp="2011-08-03T17:17:19.9329968Z"><startMode>Derated</startMode><source>OffBoardOfficeSystemVL</source><reasonCode/></pendingStartMode><configuredStartMode timestamp="2011-08-13T01:29:34.8490496Z"><startMode>NormalOperation</startMode><source>OffBoardOfficeSystemVL</source><reasonCode/></configuredStartMode><securityMode>TamperResistanceOnly</securityMode></securityStatus></assetSecurityStatus>';
       
        Test.StartTest();
        
        controller.disableMachine();
        controller.derateMachine();
        controller.enableMachine();
        
        test.stopTest();
        
        //Verify no errors
        list<ApexPages.Message> errMessages = ApexPages.getMessages();
        system.assertEquals(0, errMessages.size());
    }
}