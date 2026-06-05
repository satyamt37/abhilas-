@isTest//bollit
private class PL_AssetHandlerTest {
    
    @TestSetup
    private static void setup(){
        //set up test data here
        List<Asset__c> alist = new List<Asset__c>();
        Id umanRecTypeId = PL_Utility.getUnmanagedRecordTypeId();
        Id manRecTypeId  = PL_Utility.getManagedRecordTypeId();
        Id nonvlRecTypeId  = PL_Utility.getNonVLRecordTypeId();        
        for(Integer i=0; i<2; i++){
           Asset__c asst = new Asset__c();
            asst.name = 'test asset' + i;
            asst.SerialNumber__c = '1234' + i; // prove less than 8 digit works
            asst.source__c = 'AU';
            asst.RecordTypeId = nonvlRecTypeId;
            asst.Convert_to_Managed__c = FALSE;
            asst.PL_Current_Tamper_Level__c = null;
         	alist.add(asst);
        }
        for(Integer i=2; i<4; i++){
           Asset__c asst = new Asset__c();
            asst.name = 'test asset' + i;
            asst.SerialNumber__c = '1234' + i;
            asst.source__c = 'AU';
            asst.RecordTypeId = umanRecTypeId; // shouldn't act on this
            asst.Convert_to_Managed__c = FALSE;
            asst.PL_Current_Tamper_Level__c = null;
         	alist.add(asst);
        }
        for(Integer i=4; i<7; i++){
           Asset__c asst = new Asset__c();
            asst.name = 'test asset' + i;
            asst.SerialNumber__c = '1234000000000000' + i; //prove 17 digit works too
            asst.source__c = 'AU';
            asst.RecordTypeId = nonvlRecTypeId;
            asst.Convert_to_Managed__c = TRUE;
            asst.PL_Current_Tamper_Level__c = 'Off';
            alist.add(asst);
        }
        for(Integer i=7; i<9; i++){
           Asset__c asst = new Asset__c();
            asst.name = 'test asset' + i;
            asst.SerialNumber__c = '1234000000000000' + i; //prove 17 digit works too
            asst.source__c = 'AU';
            asst.RecordTypeId = manRecTypeId;
            asst.Convert_to_Managed__c = TRUE;
            asst.PL_Current_Tamper_Level__c = 'Tamper Resistance Level 1';
			asst.Disposition_Date__c = null;
            alist.add(asst);
        }
        
        insert alist;
        
        //insert custom settings data for countries
        insert new PL_CountrySettings__c(
            		Name = 'AU',Country_Name__c = 'AUSTRALIA',
            		Country_Representative_Emails__c ='	crm.junkbox@fpd.cat.com',
            		Registration__c=TRUE
        		);
    }
    
    @isTest 
    static void convertToMan_ShouldSucceedAll(){ 
        //get assets
        Id umanRecTypeId = PL_Utility.getUnmanagedRecordTypeId();
        List<Asset__c> asstList = [SELECT Id,SerialNumber__c,name,recordtypeId,source__c, PL_Current_Tamper_Level__c 
                                   FROM Asset__c  LIMIT 10];
        
        Map<String, Boolean> inputMap = new Map<String, Boolean>();
        inputMap.put('authTokenCall', TRUE);
        inputMap.put('ccdsAddCall', TRUE);
        inputMap.put('odsAddCall', TRUE);
        inputMap.put('cmdMsgCall', TRUE);
        PL_AssetHandlerAPIMockHttp mock = new PL_AssetHandlerAPIMockHttp(inputMap);
        Test.setMock(HttpCalloutMock.class, mock);    
        
        Test.startTest();
        Integer mHistRecordsBefore = [SELECT Count() FROM Managed_Asset_Histories__c WHERE AssetID__c =: asstList[1].Id ];
        Integer mHistRecordsAfter;
        PL_AssetHandler pla = new PL_AssetHandler(asstList);
        pla.convertToManaged(asstList);
        Test.stopTest();
        mHistRecordsAfter = [SELECT Count() FROM Managed_Asset_Histories__c WHERE AssetID__c =: asstList[1].Id ];
        System.assertNotEquals(mHistRecordsBefore, mHistRecordsAfter, 'Should have added a history record');
        //System.assertEquals(PL_Utility.getManagedRecordTypeId(), asstList[1].recordTypeId, 'Should have successfully changed rec type');
    }
    
    @isTest 
    static void convertToMan_ShouldFailCCDS(){
        Id umanRecTypeId = PL_Utility.getUnmanagedRecordTypeId();
        List<Asset__c> asstList = [SELECT Id,SerialNumber__c,name,recordtypeId,source__c 
                                   FROM Asset__c  LIMIT 10];
        
        Map<String, Boolean> inputMap = new Map<String, Boolean>();
        inputMap.put('authTokenCall', TRUE);
        inputMap.put('ccdsAddCall', FALSE);
        inputMap.put('odsAddCall', TRUE);
        inputMap.put('cmdMsgCall', TRUE);
        PL_AssetHandlerAPIMockHttp mock = new PL_AssetHandlerAPIMockHttp(inputMap);
        Test.setMock(HttpCalloutMock.class, mock);    

        Test.startTest();
        Integer emailsSentBefore = Limits.getEmailInvocations();
        Integer mHistRecordsBefore = [SELECT Count() FROM Managed_Asset_Histories__c WHERE AssetID__c =: asstList[0].Id ];
        Integer mHistRecordsAfter;
        PL_AssetHandler pla = new PL_AssetHandler(asstList);
        pla.operationMode = 'startFinancing';
        pla.convertToManaged(asstList);
        //System.assertNotEquals(emailsSentBefore, Limits.getEmailInvocations(), 'Should have sent error emails');
        Test.stopTest();
        mHistRecordsAfter = [SELECT Count() FROM Managed_Asset_Histories__c WHERE AssetID__c =: asstList[0].Id ];
        System.assertNotEquals(mHistRecordsBefore, mHistRecordsAfter, 'Should have added a history record');
        System.assertNotEquals(PL_Utility.getManagedRecordTypeId(), asstList[0].recordTypeId, 'Should have failed and not changed rec type');
    }
    
    @isTest
    static void convertTrigger_ShouldFireOnUpdate(){
        Integer qLimit;
        List<Asset__c> lstToUpdate = new List<Asset__c>();
        List<Asset__c> asstList = [Select Id,SerialNumber__c,name,recordtypeId,source__c 
                                     FROM Asset__c LIMIT 10];

        Map<String, Boolean> inputMap = new Map<String, Boolean>();
        inputMap.put('authTokenCall', FALSE);
        inputMap.put('ccdsAddCall', FALSE);
        inputMap.put('odsAddCall', FALSE);
        inputMap.put('cmdMsgCall', FALSE);
        PL_AssetHandlerAPIMockHttp mock = new PL_AssetHandlerAPIMockHttp(inputMap);
        Test.setMock(HttpCalloutMock.class, mock); 
                
        for(Asset__c asst : asstList){
            asst.convert_to_managed__c = TRUE;
            lstToUpdate.add(asst);
        }
        Test.startTest();
        qLimit = Limits.getQueueableJobs();
        update lstToUpdate;        
        //System.assertNotEquals(qLimit, Limits.getQueueableJobs(), 'Should have queued a job when trigger ran');
        Test.stopTest();
    }
    
    @isTest
    static void expireTrigger_ShouldFireOnUpdate(){
        Integer qLimit;
        List<Asset__c> lstToUpdate = new List<Asset__c>();
        List<Asset__c> asstList = [Select Id,SerialNumber__c,name,Disposition_Date__c,recordtypeId,source__c 
                                     FROM Asset__c LIMIT 10];
        Map<String, Boolean> inputMap = new Map<String, Boolean>();
        inputMap.put('authTokenCall', FALSE);
        inputMap.put('cmdMsgCall', FALSE);
		PL_AssetHandlerAPIMockHttp mock = new PL_AssetHandlerAPIMockHttp(inputMap);
        Test.setMock(HttpCalloutMock.class, mock); 
		
        for(Asset__c asst : asstList){
            asst.Disposition_Date__c = Date.today();
            lstToUpdate.add(asst);
        }
        
        Test.startTest();
        qLimit = Limits.getQueueableJobs();
        update lstToUpdate;
        // assert we queued a job
        //System.assertNotEquals(qLimit, Limits.getQueueableJobs(), 'Should have queued a job when trigger ran');        
        Test.stopTest();
    }
    
    @isTest
    static void expireAsset_ShouldReleaseAsset(){
        Id manRecTypeId = PL_Utility.getManagedRecordTypeId();
        List<Asset__c> lstToUpdate = new List<Asset__c>();
        List<Asset__c> asstList = [Select Id,SerialNumber__c,name,Disposition_Date__c,recordtypeId,source__c 
                                   FROM Asset__c WHERE recordTypeId=:manRecTypeId LIMIT 10];
        Map<String, Boolean> inputMap = new Map<String, Boolean>();
        inputMap.put('authTokenCall', TRUE);
        inputMap.put('cmdMsgCall', TRUE);
		PL_AssetHandlerAPIMockHttp mock = new PL_AssetHandlerAPIMockHttp(inputMap);
        Test.setMock(HttpCalloutMock.class, mock); 
        
        Test.startTest();
        PL_AssetHandler pla = new PL_AssetHandler(asstList);
        pla.operationMode = 'expireAsset';
        pla.expireAsset(asstList);
        Test.stopTest();
        
        Asset__c testAsst = asstList[0];
        List<Asset__c> resultAsst = [SELECT id, PL_Start_Mode__c, PL_Tamper_Level__c	
                                     FROM Asset__c WHERE id=:testAsst.id LIMIT 1];
        String tamperlvl = resultAsst[0].PL_Tamper_Level__c;
        String startlvl =  resultAsst[0].PL_Start_Mode__c;
        // assert we updated the records pending value
        //System.assertEquals('Off', tamperlvl, 'Pending tamper should equal Off');
        System.assertEquals('Normal', startlvl, 'Pending start should equal Normal');
    }
    
    @isTest
    static void expireAsset_ShouldSendFailMail(){
        Id manRecTypeId = PL_Utility.getManagedRecordTypeId();
        Integer emailsSentBefore;
        List<Asset__c> lstToUpdate = new List<Asset__c>();
        List<Asset__c> asstList = [Select Id,SerialNumber__c,name,Disposition_Date__c,recordtypeId,source__c 
                                   FROM Asset__c WHERE recordTypeId=:manRecTypeId LIMIT 10];
        Map<String, Boolean> inputMap = new Map<String, Boolean>();
        inputMap.put('authTokenCall', TRUE);
        inputMap.put('cmdMsgCall', FALSE);
		PL_AssetHandlerAPIMockHttp mock = new PL_AssetHandlerAPIMockHttp(inputMap);
        Test.setMock(HttpCalloutMock.class, mock); 
        
        Test.startTest();
        emailsSentBefore = Limits.getEmailInvocations();
        PL_AssetHandler pla = new PL_AssetHandler(asstList);
        pla.operationMode = 'expireAsset';
        pla.expireAsset(asstList);
        // assert we sent a failure email
        //System.assertNotEquals(emailsSentBefore, Limits.getEmailInvocations(), 'Should have sent error emails');        
        Test.stopTest();
    }

    @isTest
    static void testGetAuthToken(){
        PL_MockHttpResponseGenerator mock = new PL_MockHttpResponseGenerator();
        Test.setMock(HttpCalloutMock.class, mock);
        Test.startTest();
        PL_AssetHandler plah = new PL_AssetHandler();
        String token = plah.getAuthToken();
        System.assertEquals('avvvvvvvvvv', token, 'Token should match mock response');
        Test.stopTest();
    }

    @isTest
    static void testRegisterWithODS(){
        Map<String, Boolean> inputMap = new Map<String, Boolean>();
        inputMap.put('odsAddCall', TRUE);
        PL_AssetHandlerAPIMockHttp mock = new PL_AssetHandlerAPIMockHttp(inputMap);
        Test.setMock(HttpCalloutMock.class, mock);
        Test.startTest();
        PL_AssetHandler plah = new PL_AssetHandler();
        GC_Utility.DetailedResponse response = plah.registerWithODS('ABC12345', 'token');
        System.assertNotEquals(null, response);
        Test.stopTest();
    }

    @isTest
    static void testQueueSchedule(){
        Id manRecTypeId = PL_Utility.getManagedRecordTypeId();
        List<Asset__c> lstToUpdate = new List<Asset__c>();
        List<Asset__c> asstList = [Select Id,SerialNumber__c,name,Disposition_Date__c,recordtypeId,source__c 
                                   FROM Asset__c WHERE recordTypeId=:manRecTypeId LIMIT 10];
        PL_AssetHandler pla1 = new PL_AssetHandler(asstList);
        pla1.operationMode = 'executeSchedule';
        User u = createIntegrationRunAsUser();
        System.runAs(u){
            Test.startTest();
            Id jobId = System.enqueueJob(pla1);
            Test.stopTest();
        }
    }

    @isTest
    static void testQueueFinancing(){
        Id manRecTypeId = PL_Utility.getManagedRecordTypeId();
        List<Asset__c> lstToUpdate = new List<Asset__c>();
        List<Asset__c> asstList = [Select Id,SerialNumber__c,name,Disposition_Date__c,recordtypeId,source__c 
                                   FROM Asset__c WHERE recordTypeId=:manRecTypeId LIMIT 10];
        PL_AssetHandler pla1 = new PL_AssetHandler(asstList);
        pla1.operationMode = 'startFinancing';

        Map<String, Boolean> inputMap = new Map<String, Boolean>();
        inputMap.put('authTokenCall', TRUE);
        inputMap.put('ccdsAddCall', TRUE);
        inputMap.put('odsAddCall', TRUE);
        inputMap.put('cmdMsgCall', TRUE);
        PL_AssetHandlerAPIMockHttp mock = new PL_AssetHandlerAPIMockHttp(inputMap);
        Test.setMock(HttpCalloutMock.class, mock);
        Test.startTest();
        Id jobId = System.enqueueJob(pla1);
        Test.stopTest();
    }

    public static String generateRandomEmail() {
        String localPart = generateRandomString(16);  
        String domain = generateRandomString(12);    
        String tld = 'com'; 
        return localPart + '@' + domain + '.' + tld;
    }

    public static String generateRandomString(Integer length) {
        final String chars = 'abcdefghijklmnopqrstuvwxyz';
        String result = '';
        while (result.length() < length) {
            Integer idx = Math.mod(Math.abs(Crypto.getRandomInteger()), chars.length());
            result += chars.substring(idx, idx+1);
        }
        return result;
    }

    public static User createIntegrationRunAsUser(){
        string emailAddress = generateRandomEmail();
        Id roleId = [select id from UserRole where DeveloperName = 'Caterpillar_Financial' WITH SYSTEM_MODE LIMIT 1].id;
        Id profileId = [select id from profile where name = 'FPD-Integration User' WITH SYSTEM_MODE limit 1].id;
        User testUser = new User(
            Username = emailAddress,
            UserRoleId = roleId,
            ProfileId = profileId,
            Alias = generateRandomString(8),
            Email = emailAddress,
            EmailEncodingKey = 'UTF-8',
            LastName = generateRandomString(10),
            FirstName = generateRandomString(10),
            CommunityNickname = generateRandomString(8),
            TimeZoneSidKey = 'America/Los_Angeles',
            LocaleSidKey = 'en_US',
            LanguageLocaleKey = 'en_US',
            Portal_Country__c = 'US',
            Portal_Locale__c = 'en_US',
            Country__c = 'US',
            FederationIdentifier = emailAddress
        );
        insert testUser;
        return testUser;
    }
}