@isTest
private class LEX_PL_DetailControllerTest {

    @isTest
    static void testGetUserVLAccess() {
        String userVLAccess = LEX_PL_DetailController.getUserVLAccess();
    }

    @isTest
    static void testUpdateStatus() {
        Asset__c testAsset = new Asset__c(serialnumber__c = '12345678');
        insert testAsset;

        Map<String, Boolean> inputMap = new Map<String, Boolean>();
        inputMap.put('telematicsDataCall', TRUE);
        inputMap.put('startModeConfigCall', TRUE);
        inputMap.put('authTokenCall', TRUE);
        PL_AssetHandlerAPIMockHttp mock = new PL_AssetHandlerAPIMockHttp(inputMap);
        Test.setMock(HttpCalloutMock.class, mock); 

        Test.startTest();
        LEX_PL_DetailController.updateStatus(testAsset);
        Test.stopTest();
    }

    @isTest
    static void testRetrievePasscode() {
        Asset__c testAsset = new Asset__c(serialnumber__c = '12345678');
        insert testAsset;
        
        Map<String, Boolean> inputMap = new Map<String, Boolean>();
        inputMap.put('startCodeCall', TRUE);
        inputMap.put('authTokenCall', TRUE);
        PL_AssetHandlerAPIMockHttp mock = new PL_AssetHandlerAPIMockHttp(inputMap);
        Test.setMock(HttpCalloutMock.class, mock); 
        
        Test.startTest();
        LEX_PL_DetailController.retrievePasscode(testAsset);
        Test.stopTest();
    }
    
        @isTest
    static void testIssueShoulderTap() {
        Asset__c testAsset = new Asset__c(serialnumber__c = '12345678');
        insert testAsset;
        
        Map<String, Boolean> inputMap = new Map<String, Boolean>();
        inputMap.put('shoulderTapCall', TRUE);
        inputMap.put('authTokenCall', TRUE);        
        PL_AssetHandlerAPIMockHttp mock = new PL_AssetHandlerAPIMockHttp(inputMap);
        Test.setMock(HttpCalloutMock.class, mock); 
        
        Test.startTest();
        GC_Utility.DetailedResponse response = LEX_PL_DetailController.issueShoulderTap(testAsset);
        Test.stopTest();
    }

    @isTest
    static void testCancelSchedules() {
        Asset__c testAsset = new Asset__c(serialnumber__c = '12345678');
        insert testAsset;
        
        Managed_Asset_Command__c mac = new Managed_Asset_Command__c(FPD_Asset__c = testAsset.Id,Command__c = 'NormalOperation');
        insert mac;

        Map<Id, Managed_Asset_Command__c> macsToCancel = new Map<Id, Managed_Asset_Command__c>();
        macsToCancel.put(mac.Id, mac);
        
        Test.startTest();
        Map<Id, GC_Utility.DetailedResponse> responseMap = LEX_PL_DetailController.cancelSchedules(macsToCancel);
        Test.stopTest();
    }

    @isTest
    static void testIssueTamperCmd() {
        Asset__c testAsset = new Asset__c(serialnumber__c = '12345678');
        insert testAsset;
        
        Map<String, Boolean> inputMap = new Map<String, Boolean>();
        inputMap.put('cmdMsgCall', TRUE);
        inputMap.put('authTokenCall', TRUE);
        PL_AssetHandlerAPIMockHttp mock = new PL_AssetHandlerAPIMockHttp(inputMap);
        Test.setMock(HttpCalloutMock.class, mock); 
        
        Test.startTest();
        GC_Utility.DetailedResponse response = LEX_PL_DetailController.issueTamperCmd(testAsset, 'NormalOperation', null);
        Test.stopTest();
       
    }

    @isTest
    static void testIssueStartCmd() {
		Asset__c testAsset = new Asset__c(serialnumber__c = '12345678');
        insert testAsset;
        
        Map<String, Boolean> inputMap = new Map<String, Boolean>();
        inputMap.put('cmdMsgCall', TRUE);
        inputMap.put('authTokenCall', TRUE);
        PL_AssetHandlerAPIMockHttp mock = new PL_AssetHandlerAPIMockHttp(inputMap);
        Test.setMock(HttpCalloutMock.class, mock); 
        
        Test.startTest();
        GC_Utility.DetailedResponse response = LEX_PL_DetailController.issueStartCmd(testAsset, 'NormalOperation', null);
        Test.stopTest();
    }

    @isTest
    static void testSelectCheckbox() {
        Asset__c testAsset = new Asset__c(serialnumber__c = '12345678',Convert_to_Managed__c = TRUE);
        insert testAsset;
        
        Map<String, Boolean> inputMap = new Map<String, Boolean>();
        inputMap.put('ccdsAddCall', TRUE);
        inputMap.put('authTokenCall', TRUE);
        PL_AssetHandlerAPIMockHttp mock = new PL_AssetHandlerAPIMockHttp(inputMap);
        Test.setMock(HttpCalloutMock.class, mock); 
        
        Test.startTest();
        LEX_PL_DetailController.selectCheckbox(testAsset);
        Test.stopTest();
    }
    
    @isTest
    static void ManagedAsstCmdTriggerTest(){
        Profile adminProfile = [SELECT Id FROM Profile WHERE Name = 'System Administrator' LIMIT 1];
        User testUser = new User(
            Username = 'lexpldetailtest@cat.com',
            Lastname = 'test',
            email = 'lexpldetail@test.com',
            Alias = 'pltest',
            TimeZoneSidKey = 'America/Chicago',
            LocaleSidKey = 'en_US',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_US',
            ProfileId = adminProfile.Id,
            VisionLink_Access__c = '1',
            FederationIdentifier = 'fed'
        );
        insert testUser;
        
        Asset__c testAsset = new Asset__c(serialnumber__c = '12345678');
        insert testAsset;
        
        Managed_Asset_Command__c mac = new Managed_Asset_Command__c(FPD_Asset__c = testAsset.Id,Command__c = 'NormalOperation');
        insert mac;
        
        System.runAs(testUser){
            Test.startTest();
            delete mac;
            Test.stopTest();
        }
    }
}