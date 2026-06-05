/**
 * @author  dbacher, salesforce.com
 * @date    9/11/18
 * @group   
 *
 * @description
 * Summary:      Lightning conversion of unittests
 * Test Class:   tests LEX_VL_DetailController
 *
 * @changes
 * -----------------------------------------------------------------------------
 * Date         Developer           Description
 * -----------------------------------------------------------------------------
 * 9/11/18      dbacher             US544
 */

@isTest
private class LEX_VL_DetailControllerTest {
    private static Asset__c asst;
    private static Asset__c asst2;

    private static void generateTestData(){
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
        asst = new Asset__c();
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
        asst2 = new Asset__c();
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

    private static Asset__c queryAsset(String assetId){
        return [SELECT Id, Current_Hours__c, Current_Start_Mode__c, Current_Tamper_Level__c, Pending_Start_Mode_Status__c,
                Pending_Tamper_Level_Status__c, Schedule_Command__c, Start_Mode__c, Start_Mode_TimeStamp__c, Tamper_Level__c,
                Tamper_Level_Timestamp__c, VisionLink_Status__c, VisionLink_Timestamp__c, SerialNumber__c, SOURCE__c, Module_Type__c
        FROM Asset__c
        WHERE Id = :assetId];
    }

    static testMethod void testVLGetStatus() {
        generateTestData();

        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new VL_MockHttpResponse(VL_MockHttpResponse.GETSTATUS_RESPONSE, 200));
        LEX_VL_DetailController.updateStatus(asst);
        Test.stopTest();

        asst = queryAsset(asst.Id);

        //validate handleEquipmentInfo
        system.assertEquals('AssetOn', asst.VisionLink_Status__c);
        //system.assertEquals('1604.10000', asst.Current_Hours__c);
        system.assertEquals('PL522', asst.Module_Type__c);
        system.assertEquals('TamperLevel1', asst.Current_Tamper_Level__c);
    }

    static testMethod void testVLGetStatusOther() {
        generateTestData();

        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new VL_MockHttpResponse(VL_MockHttpResponse.GETSTATUSOTHER_RESPONSE, 200));
        LEX_VL_DetailController.updateStatus(asst);
        Test.stopTest();

        asst = queryAsset(asst.Id);

        //validate handleEquipmentInfo
        system.assertEquals(null, asst.tamper_level__c);    //Null because of resetPending (values were the same)
        system.assertEquals('Off', asst.Current_Tamper_Level__c);
        system.assertEquals(null, asst.current_start_mode__c);
    }

    static testMethod void testVLApiGetStatusErrorCodes() {
        generateTestData();

        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new VL_MockHttpResponse(VL_MockHttpResponse.GETSTATUSOTHER_RESPONSE, 403));
        try {
            LEX_VL_DetailController.updateStatus(asst);
            System.assert(true, 'There should have been a 403 error');
        }
        catch(AuraHandledException e){
            System.assert(e.getMessage().containsIgnoreCase('Error: Bad VL Credentials'), e.getMessage());
        }

        Test.setMock(HttpCalloutMock.class, new VL_MockHttpResponse(VL_MockHttpResponse.GETSTATUSOTHER_RESPONSE, 404));
        try {
            LEX_VL_DetailController.updateStatus(asst);
            System.assert(true, 'There should have been a 404 error');
        }
        catch(AuraHandledException e){
            System.assert(e.getMessage().containsIgnoreCase('Error:  VL Asset__c Not Found'), e.getMessage());
        }
        Test.stopTest();
    }

    static testMethod void testVLGetStatusApiMissing(){
        generateTestData();

        asst.Source__c = null;
        asst.Tamper_Level__c = 'TamperLevel1';  //Needed to test with setTamperLevel()
        update asst;

        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new VL_MockHttpResponse(VL_MockHttpResponse.GETSTATUSOTHER_RESPONSE, 404));
        try{
            LEX_VL_DetailController.updateStatus(asst);
            System.assert(true, 'There should have been an error');
        }
        catch(AuraHandledException e){
            System.assert(e.getMessage().containsIgnoreCase('Error Building API request'), e.getMessage());
        }

        Test.stopTest();
    }

    static testMethod void testVLSetStartMode(){
        generateTestData();

        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new VL_MockHttpResponse(VL_MockHttpResponse.GETSTATUS_RESPONSE, 200));
        //Test valid Start mode for controller
        LEX_VL_DetailController.setStartMode(asst, 'Derated');
        Test.stopTest();

        //Verify values were set correctly
        asst = queryAsset(asst.Id);
        system.assertEquals('Derated', asst.start_mode__c);
        system.assertEquals('Pending', asst.pending_start_mode_status__c);
    }

    static testMethod void testVLSetStartModeApiMissing(){
        generateTestData();

        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new VL_MockHttpResponse(VL_MockHttpResponse.GETSTATUSOTHER_RESPONSE, 404));
        try{
            LEX_VL_DetailController.setStartMode(asst, 'Derated');
            System.assert(true, 'There should have been an error');
        }
        catch(AuraHandledException e){
            System.assert(e.getMessage().containsIgnoreCase('404'), e.getMessage());
        }
        Test.stopTest();
    }

    static testMethod void testVLSetTamperLevel(){
        generateTestData();

        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new VL_MockHttpResponse(VL_MockHttpResponse.GETSTATUS_RESPONSE, 200));

        //Test with TamperLevel3
        LEX_VL_DetailController.setTamperLevel(asst, 'TamperLevel3');
        Test.stopTest();

        //Verify values were set correctly
        asst = queryAsset(asst.Id);
        system.assertEquals('TamperLevel3', asst.tamper_level__c);
        system.assertEquals('Pending', asst.pending_tamper_level_status__c);
    }

    static testMethod void testVLSetTamperLevelApiMissing(){
        generateTestData();

        asst.Tamper_Level__c = 'TamperLevel1';  //Needed to test with setTamperLevel()
        update asst;

        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new VL_MockHttpResponse(VL_MockHttpResponse.GETSTATUSOTHER_RESPONSE, 404));
        try{
            LEX_VL_DetailController.setTamperLevel(asst, 'TamperLevel1');
            System.assert(true, 'There should have been an error');
        }
        catch(AuraHandledException e){
            System.assert(e.getMessage().containsIgnoreCase('404'), e.getMessage());
        }
        Test.stopTest();
    }

    static testMethod void testVLSetSchedule(){
        generateTestData();

        datetime myDate = Datetime.now();

        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new VL_MockHttpResponse(VL_MockHttpResponse.GETSTATUS_RESPONSE, 200));
        LEX_VL_DetailController.setSchedule(asst, 'Disabled', String.valueOf(myDate.getTime()));
        Test.stopTest();

        myDate = myDate.addHours(1).addMinutes(-myDate.minute());
        myDate = myDate.addSeconds(-myDate.second());

        //Verify schedule was set with history
        asst = queryAsset(asst.Id);
        system.assertEquals(myDate, asst.Schedule_Command__c);
        system.assertEquals('Scheduled', asst.Pending_Start_Mode_Status__c);
    }

    static testMethod void testVLSetScheduleNoTamperLevel(){
        generateTestData();

        Datetime myDate = Datetime.now();

        asst.Current_Tamper_Level__c = null;
        update asst;

        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new VL_MockHttpResponse(VL_MockHttpResponse.GETSTATUS_RESPONSE, 200));
        try {
            LEX_VL_DetailController.setSchedule(asst, 'Disabled', String.valueOf(myDate.getTime()));
            System.assert(true, 'There should have been an error');
        }
        catch(AuraHandledException e){
            System.assert(e.getMessage().containsIgnoreCase('Cannot set start mode if Tamper Level is Off.'), e.getMessage());
        }
        Test.stopTest();
    }

    static testMethod void testVLCancelSchedule(){
        generateTestData();

        asst.Schedule_Command__c = datetime.now();
        asst.Pending_Start_Mode_Status__c = 'Scheduled';
        asst.Start_Mode__c = 'Derated';
        update asst;

        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new VL_MockHttpResponse(VL_MockHttpResponse.GETSTATUS_RESPONSE, 200));
        LEX_VL_DetailController.cancelSchedule(asst);
        Test.stopTest();

        //Verify schedule was set with history
        asst = queryAsset(asst.Id);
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
}