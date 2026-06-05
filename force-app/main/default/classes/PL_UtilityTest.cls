@isTest
public class PL_UtilityTest {
    
    @isTest
    static void testGetAssetRecordTypeId() {
        String recordType = 'Managed';
        String recordTypeId = PL_Utility.getAssetRecordTypeId(recordType);
        System.assertNotEquals(null, recordTypeId);
    }
    
    @isTest
    static void testGetManagedRecordTypeId() {
        String recordTypeId = PL_Utility.getManagedRecordTypeId();
        System.assertNotEquals(null, recordTypeId);
    }
    
    @isTest
    static void testGetNonVLRecordTypeId() {
        String recordTypeId = PL_Utility.getNonVLRecordTypeId();
        System.assertNotEquals(null, recordTypeId);
    }
    
    @isTest
    static void testGetUnManagedRecordTypeId() {
        String recordTypeId = PL_Utility.getUnManagedRecordTypeId();
        System.assertNotEquals(null, recordTypeId);
    }
    
    @isTest
    static void testGetCountryCode() {
        String sourceDatabase = 'TestDB';
        String countryCode = PL_Utility.getCountryCode(sourceDatabase);
        System.assertNotEquals(null, countryCode);
    }
    
    @isTest
    static void testUpdateAssetStatus() {

        Asset__c testAsset = new Asset__c(serialnumber__c = '12345678');
        insert testAsset;

        Map<String, Boolean> inputMap = new Map<String, Boolean>();
        inputMap.put('telematicsDataCall', TRUE);
        inputMap.put('startModeConfigCall', TRUE);
        PL_AssetHandlerAPIMockHttp mock = new PL_AssetHandlerAPIMockHttp(inputMap);
        Test.setMock(HttpCalloutMock.class, mock); 
        
        Test.startTest();
        PL_Utility.updateAssetStatus('your_access_token', testAsset);
        Test.stopTest();
    }
    
    @isTest
    static void testRetrievePasscode() {

        Asset__c testAsset = new Asset__c(serialnumber__c = '12345678');
        insert testAsset;

        Map<String, Boolean> inputMap = new Map<String, Boolean>();
        inputMap.put('startCodeCall', TRUE);
        PL_AssetHandlerAPIMockHttp mock = new PL_AssetHandlerAPIMockHttp(inputMap);
        Test.setMock(HttpCalloutMock.class, mock); 

        Test.startTest();
        PL_Utility.retrievePasscode('your_access_token', testAsset);
        Test.stopTest();
    }
    
    @isTest
    static void testIssueShoulderTap() {
        Asset__c testAsset = new Asset__c(serialnumber__c = '12345678');
        insert testAsset;

        Map<String, Boolean> inputMap = new Map<String, Boolean>();
        inputMap.put('shoulderTapCall', TRUE);
        PL_AssetHandlerAPIMockHttp mock = new PL_AssetHandlerAPIMockHttp(inputMap);
        Test.setMock(HttpCalloutMock.class, mock); 

        Test.startTest();
        PL_Utility.issueShoulderTap('your_access_token', testAsset);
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
        Map<Id, GC_Utility.DetailedResponse> result = PL_Utility.cancelSchedules(macsToCancel);
        Test.stopTest();
    }
    
    @isTest
    static void testIssueScheduledTamperCmd() {
        string auth;
        Asset__c testAsset = new Asset__c(
            Name = 'Test Asset',
            serialnumber__c = '12345678'
        );
        insert testAsset;

        Map<String, Boolean> inputMap = new Map<String, Boolean>();
        inputMap.put('authTokenCall', TRUE);
        PL_AssetHandlerAPIMockHttp mock = new PL_AssetHandlerAPIMockHttp(inputMap);
        Test.setMock(HttpCalloutMock.class, mock); 
        
        Map<String, Boolean> inputMap2 = new Map<String, Boolean>();
        inputMap2.put('cmdMsgCall', TRUE);
        PL_AssetHandlerAPIMockHttp mock2 = new PL_AssetHandlerAPIMockHttp(inputMap2);
        Test.setMock(HttpCalloutMock.class, mock2); 
        
        Datetime scheduleDatetime = System.now().addMinutes(10);
        
        Test.startTest();
        PL_Utility.issueTamperCmd(null, testAsset, 'NormalOperation', scheduleDatetime);
        Test.stopTest();
    }
    
    @isTest
    static void testIssueTamperCmd() {
        string auth;
        Asset__c testAsset = new Asset__c(
            Name = 'Test Asset',
            serialnumber__c = '12345678'
        );
        insert testAsset;
        
        Map<String, Boolean> inputMap = new Map<String, Boolean>();
        inputMap.put('cmdMsgCall', TRUE);
        PL_AssetHandlerAPIMockHttp mock = new PL_AssetHandlerAPIMockHttp(inputMap);
        Test.setMock(HttpCalloutMock.class, mock); 
        
        Test.startTest();
        PL_Utility.issueTamperCmd('12344523', testAsset, 'NormalOperation', null);
        Test.stopTest();
    }
    
    @isTest
    static void testIssueScheduledStartCmd() {
        string auth;
        Asset__c testAsset = new Asset__c(
            Name = 'Test Asset',
            serialnumber__c = '12345678'
        );
        insert testAsset;

        Map<String, Boolean> inputMap = new Map<String, Boolean>();
        inputMap.put('cmdMsgCall', TRUE);
        PL_AssetHandlerAPIMockHttp mock = new PL_AssetHandlerAPIMockHttp(inputMap);
        Test.setMock(HttpCalloutMock.class, mock); 
        
        Datetime scheduleDatetime = System.now().addMinutes(10);
        
        Test.startTest();
        PL_Utility.issueStartCmd('12344523', testAsset, 'NormalOperation', scheduleDatetime);
        Test.stopTest();
    }
    
    @isTest
    static void testIssueStartCmd() {
        string auth;
        Asset__c testAsset = new Asset__c(
            Name = 'Test Asset',
            serialnumber__c = '12345678'
        );
        insert testAsset;
        
        Map<String, Boolean> inputMap = new Map<String, Boolean>();
        inputMap.put('cmdMsgCall', TRUE);
        PL_AssetHandlerAPIMockHttp mock = new PL_AssetHandlerAPIMockHttp(inputMap);
        Test.setMock(HttpCalloutMock.class, mock); 
        
        Test.startTest();
        PL_Utility.issueStartCmd('12344523', testAsset, 'NormalOperation', null);
        Test.stopTest();
    }
}