@IsTest 
public with sharing class GC_CustomLabelCleanupBatchTest {
    public static List<String> usedLabels = new List<String>();
    public static List<String> unusedLabels = new List<String>();
    public static Map<String, String> exceptions = new Map<String, String>();
    public static List<String> missingMetadata = new List<String>();
    public static Boolean reinitializeBatch = false;
    public static Integer emailInvocations;
    private static String uname = 'CustomLabelCleanupUser';
    private static String randomString = generateRandomString(16);
    private static String username = uname + '@customlabelcleanuptest.cat.com';
    private static Integer fullLabelCount = generateTestLabels(true).size();
    private static Integer partialLabelCount = generateTestLabels(false).size();

    @TestSetup
    static void makeData(){
        User curUser = new User(Id=UserInfo.getUserId());
		Id systemAdminProfileId = [SELECT Id FROM Profile WHERE Name = 'System Administrator'].Id;
		User testUser = new User(
			Username = username,
			Email = username,
			FirstName = 'US',
			LastName = 'testUser',
			FederationIdentifier = randomString,
			Alias = 'testuUS',
			ProfileId = systemAdminProfileId,
			Country__c = 'US',
			UserRoleId = [SELECT Id FROM UserRole WHERE Name = 'Caterpillar Financial'].Id,
			Elevated_Access_Reason__c = 'Deployment',
			LocaleSidKey = 'en_US',
			LanguageLocaleKey = 'en_US',
			TimeZoneSidKey = 'America/Los_Angeles',
			EmailEncodingKey='UTF-8'
		);
		System.runAs(curUser){
			insert testUser;
		}
    }

    @IsTest
    static void testSchedulable(){
        User testUser = [SELECT Id FROM User WHERE Username = :username];
        String CRON_EXP = '0 20 * * * ?';
        Id jobId;
        GC_CustomLabelCleanupBatchTest.CustomLabelCleanupTestParams params = 
                new GC_CustomLabelCleanupBatchTest.CustomLabelCleanupTestParams('MetadataComponentDependencyFlow', null);
        Test.setMock(HttpCalloutMock.class, new CustomLabelCleanupMock(params));
        Test.startTest();
        System.runAs(testUser){
            jobId = System.schedule('GC_CustomLabelCleanupScheduler', CRON_EXP, new GC_CustomLabelCleanupScheduler('MetadataComponentDependencyFlow', null));
        }
        Test.stopTest();
        CronTrigger ct = [SELECT Id, CronExpression, TimesTriggered, NextFireTime FROM CronTrigger WHERE id = :jobId];
        Assert.areEqual(CRON_EXP, ct.CronExpression);
    }

    @IsTest
    static void testBatchSizeTooBig(){
        GC_CustomLabelCleanupBatchTest.CustomLabelCleanupTestParams params = 
                new GC_CustomLabelCleanupBatchTest.CustomLabelCleanupTestParams('MetadataComponentDependencyFlow', null);
        User testUser = [SELECT Id FROM User WHERE Username = :username];
        Test.setMock(HttpCalloutMock.class, new CustomLabelCleanupMock(params));
        Test.startTest();
        System.runAs(testUser){
            GC_CustomLabelCleanupBatch mybatch = new GC_CustomLabelCleanupBatch();
            Database.executeBatch(mybatch, 50);
        }
        Test.stopTest();
        Assert.isTrue(reinitializeBatch);
    }

    @IsTest
    static void testMetadataComponentDependencyFlow(){
        GC_CustomLabelCleanupBatchTest.CustomLabelCleanupTestParams params = 
                new GC_CustomLabelCleanupBatchTest.CustomLabelCleanupTestParams('MetadataComponentDependencyFlow', null);
        params.markJobAsComplete = true; // for additional coverage
        params.addNextUrlToToolingCall = true; // for additional coverage
        runTest(params);
        Assert.areEqual(fullLabelCount, usedLabels.size() + unusedLabels.size());
        Assert.areEqual(partialLabelCount, usedLabels.size());
        Assert.areEqual(fullLabelCount - partialLabelCount, unusedLabels.size());
        Assert.isTrue(exceptions.isEmpty());
        Assert.areEqual(1, emailInvocations);
    }

    @IsTest
    static void testMetadataComponentDependencyFlowException(){
        GC_CustomLabelCleanupBatchTest.CustomLabelCleanupTestParams params = 
                new GC_CustomLabelCleanupBatchTest.CustomLabelCleanupTestParams('MetadataComponentDependencyFlow', null);
        params.throwException = true;
        runTest(params);
        Assert.areEqual(fullLabelCount, usedLabels.size() + unusedLabels.size());
        Assert.areEqual(partialLabelCount, usedLabels.size());
        Assert.areEqual(fullLabelCount - partialLabelCount, unusedLabels.size());
        Assert.isFalse(exceptions.isEmpty());
    }
    
    @IsTest
    static void testBulkApiCalloutException(){
        GC_CustomLabelCleanupBatchTest.CustomLabelCleanupTestParams params = 
                new GC_CustomLabelCleanupBatchTest.CustomLabelCleanupTestParams('MetadataComponentDependencyFlow', null);
        params.throwExceptionInBulkApiCallout = true;
        runTest(params);
        Assert.areEqual(fullLabelCount, usedLabels.size() + unusedLabels.size());
        Assert.areEqual(partialLabelCount, usedLabels.size());
        Assert.areEqual(fullLabelCount - partialLabelCount, unusedLabels.size());
        Assert.isFalse(exceptions.isEmpty());
    }

    @IsTest
    static void testBulkApiStatusCalloutException(){
        GC_CustomLabelCleanupBatchTest.CustomLabelCleanupTestParams params = 
                new GC_CustomLabelCleanupBatchTest.CustomLabelCleanupTestParams('MetadataComponentDependencyFlow', null);
        params.throwExceptionInBulkApiStatusCall = true;
        runTest(params);
        Assert.areEqual(fullLabelCount, usedLabels.size() + unusedLabels.size());
        Assert.areEqual(partialLabelCount, usedLabels.size());
        Assert.areEqual(fullLabelCount - partialLabelCount, unusedLabels.size());
        Assert.isFalse(exceptions.isEmpty());
    }

    @IsTest
    static void testBulkApiResultCalloutException(){
        GC_CustomLabelCleanupBatchTest.CustomLabelCleanupTestParams params = 
                new GC_CustomLabelCleanupBatchTest.CustomLabelCleanupTestParams('MetadataComponentDependencyFlow', null);
        params.throwExceptionInBulkApiResults = true;
        runTest(params);
        Assert.areEqual(fullLabelCount, usedLabels.size() + unusedLabels.size());
        Assert.areEqual(partialLabelCount, usedLabels.size());
        Assert.areEqual(fullLabelCount - partialLabelCount, unusedLabels.size());
        Assert.isFalse(exceptions.isEmpty());
    }

    @IsTest
    static void testBulkApiResultCalloutIncompleteJob(){
        GC_CustomLabelCleanupBatchTest.CustomLabelCleanupTestParams params = 
                new GC_CustomLabelCleanupBatchTest.CustomLabelCleanupTestParams('MetadataComponentDependencyFlow', null);
        params.throwExceptionForIncompleteJob = true;
        runTest(params);
        Assert.areEqual(fullLabelCount, usedLabels.size() + unusedLabels.size());
        Assert.areEqual(partialLabelCount, usedLabels.size());
        Assert.areEqual(fullLabelCount - partialLabelCount, unusedLabels.size());
        Assert.isFalse(exceptions.isEmpty());
    }

    @IsTest
    static void testLightningComponentResource(){
        GC_CustomLabelCleanupBatchTest.CustomLabelCleanupTestParams params = 
                new GC_CustomLabelCleanupBatchTest.CustomLabelCleanupTestParams('LightningComponentResource', null);
        runTest(params);
        Assert.areEqual(fullLabelCount, usedLabels.size() + unusedLabels.size());
        Assert.areEqual(partialLabelCount, usedLabels.size());
        Assert.areEqual(fullLabelCount - partialLabelCount, unusedLabels.size());
        Assert.isTrue(exceptions.isEmpty());
    }

    @IsTest
    static void testApexClass(){
        GC_CustomLabelCleanupBatchTest.CustomLabelCleanupTestParams params = 
                new GC_CustomLabelCleanupBatchTest.CustomLabelCleanupTestParams('ApexClass', null);
        runTest(params);
        Assert.areEqual(fullLabelCount, usedLabels.size() + unusedLabels.size());
        Assert.areNotEqual(0, unusedLabels.size());
        Assert.isTrue(exceptions.isEmpty());
    }

    @IsTest
    static void testApexComponent(){
        GC_CustomLabelCleanupBatchTest.CustomLabelCleanupTestParams params = 
                new GC_CustomLabelCleanupBatchTest.CustomLabelCleanupTestParams('ApexComponent', null);
        runTest(params);
        Assert.areEqual(fullLabelCount, usedLabels.size() + unusedLabels.size());
        Assert.areNotEqual(0, unusedLabels.size());
        Assert.isTrue(exceptions.isEmpty());
    }

    @IsTest
    static void testApexPage(){
        GC_CustomLabelCleanupBatchTest.CustomLabelCleanupTestParams params = 
                new GC_CustomLabelCleanupBatchTest.CustomLabelCleanupTestParams('ApexPage', null);
        runTest(params);
        Assert.areEqual(fullLabelCount, usedLabels.size() + unusedLabels.size());
        Assert.areNotEqual(0, unusedLabels.size());
        Assert.isTrue(exceptions.isEmpty());
    }

    @IsTest
    static void testApexTrigger(){
        GC_CustomLabelCleanupBatchTest.CustomLabelCleanupTestParams params = 
                new GC_CustomLabelCleanupBatchTest.CustomLabelCleanupTestParams('ApexTrigger', null);
        runTest(params);
        Assert.areEqual(fullLabelCount, usedLabels.size() + unusedLabels.size());
        Assert.areNotEqual(0, unusedLabels.size());
        Assert.isTrue(exceptions.isEmpty());
    }

    @IsTest
    static void testAuraDefinition(){
        GC_CustomLabelCleanupBatchTest.CustomLabelCleanupTestParams params = 
                new GC_CustomLabelCleanupBatchTest.CustomLabelCleanupTestParams('AuraDefinition', null);
        runTest(params);
        Assert.areEqual(fullLabelCount, usedLabels.size() + unusedLabels.size());
        Assert.areNotEqual(0, unusedLabels.size());
        Assert.isTrue(exceptions.isEmpty());
    }

    @IsTest
    static void testEmailTemplate(){
        GC_CustomLabelCleanupBatchTest.CustomLabelCleanupTestParams params = 
                new GC_CustomLabelCleanupBatchTest.CustomLabelCleanupTestParams('EmailTemplate', null);
        runTest(params);
        Assert.areEqual(fullLabelCount, usedLabels.size() + unusedLabels.size());
        Assert.areNotEqual(0, unusedLabels.size());
        Assert.isTrue(exceptions.isEmpty());
    }

    @IsTest
    static void testCustomMetadataValuesSingle(){
        String metadataType;
        for(GC_CustomLabelCleanupReference__mdt record : GC_CustomLabelCleanupReference__mdt.getAll().values()){
            if(record.Source__c == 'Custom Metadata' && record.Value_Type__c == 'Single'){
                String baseMetadataType = record.Custom_Metadata_Type__c.replaceAll('[^a-zA-Z_0-9]', '');
                if(baseMetadataType.endsWithIgnoreCase('__mdt') && System.Type.forName(baseMetadataType)!=null){
                    System.Type myType = System.Type.forName(baseMetadataType);
                    sObject myInstance = (sObject) myType.newInstance();
                    metadataType = myInstance.getSObjectType().getDescribe().getName();
                    break;
                }
            }
        }
        if(String.isNotBlank(metadataType)){
            GC_CustomLabelCleanupBatchTest.CustomLabelCleanupTestParams params = 
                new GC_CustomLabelCleanupBatchTest.CustomLabelCleanupTestParams('CustomMetadataValues', metadataType);
            runTest(params);
            Assert.areEqual(fullLabelCount, usedLabels.size() + unusedLabels.size());
            Assert.areNotEqual(0, unusedLabels.size());
            Assert.isTrue(exceptions.isEmpty());
        }
    }

    @IsTest
    static void testCustomMetadataValuesList(){
        String metadataType;
        for(GC_CustomLabelCleanupReference__mdt record : GC_CustomLabelCleanupReference__mdt.getAll().values()){
            if(record.Source__c == 'Custom Metadata' && record.Value_Type__c == 'List'){
                String baseMetadataType = record.Custom_Metadata_Type__c.replaceAll('[^a-zA-Z_0-9]', '');
                if(baseMetadataType.endsWithIgnoreCase('__mdt') && System.Type.forName(baseMetadataType)!=null){
                    System.Type myType = System.Type.forName(baseMetadataType);
                    sObject myInstance = (sObject) myType.newInstance();
                    metadataType = myInstance.getSObjectType().getDescribe().getName();
                    break;
                }
            }
        }
        if(String.isNotBlank(metadataType)){
            GC_CustomLabelCleanupBatchTest.CustomLabelCleanupTestParams params = 
                new GC_CustomLabelCleanupBatchTest.CustomLabelCleanupTestParams('CustomMetadataValues', metadataType);
            runTest(params);
            Assert.areEqual(fullLabelCount, usedLabels.size() + unusedLabels.size());
            Assert.areNotEqual(0, unusedLabels.size());
            Assert.isTrue(exceptions.isEmpty());
        }
    }

    private static void runTest(GC_CustomLabelCleanupBatchTest.CustomLabelCleanupTestParams params){
        User testUser = [SELECT Id FROM User WHERE Username = :username];
        Test.setMock(HttpCalloutMock.class, new CustomLabelCleanupMock(params));
        Test.startTest();
        System.runAs(testUser){
            GC_CustomLabelCleanupBatch mybatch = new GC_CustomLabelCleanupBatch(params.context, params.customMetadata);
            Database.executeBatch(mybatch, 1);
        }
        Test.stopTest();
    }

    private static List<String> generateTestLabels(Boolean fullList){
        List<String> labels = new List<String>{
            'GC_CA_Web_Test',
            'GC_Ins',
            'GC_Ins_Test'
        };
        for(GC_CustomLabelCleanupReference__mdt rec: [
            SELECT Id, Standalone_Value__c FROM GC_CustomLabelCleanupReference__mdt
            WHERE Source__c = 'Standalone Value'
        ]){
            labels.add(rec.Standalone_Value__c);
        }
        if(fullList){
            labels.addAll(new List<String>{
                'This_Should_Be_Flagged_As_Unused',
                'This_Should_Be_Flagged_As_Unused_Too',
                'This_Should_Be_Flagged_As_Unused_As_Well',
                'This_Should_Be_Flagged_As_Unused_Likewise'
            });
        }
        return labels;
    }

    private static String generateTestBlock(){
        String result = 'we\'ll start with @salesforce/label/c.Custom_Label_Name then move on to {$!Label.Label_name}. ';
        result += 'From there, we\'ll move on to System.Label.c.Label_Name and hit System.Label.get(null, \'label_name\'). ';
        result += 'That will bring us to GC_Utility.getLabelTranslated(\'label_name\', locale) and System.Label.get(null, \'label_name\'); ';
        result += 'We can follow that up with abelTranslator.translate(\'GP_English\', langCode); and finish off with our special case, ';
        result += 'which involves let allLabels =[\'GC_OCA_IsJointApp_Coapp_Part_1\',\'GC_OCA_Label_Agree_to_Terms\',';
        result += '\'GC_OCA_Cat_Terms_Of_Use_Title\',\'GC_OCA_IsJointApp_Part_2\',\'GC_OCA_IsJointApp\'];';
        result += 'var getLabelTranslation = cmp.get(\'c.getLabelTranslation\'); ';
        result += 'and that should cover all of our bases for the test';
        while(result.length() < 12000){
            result += result;
        }
        return result;
    }

    private static GC_CustomLabelCleanupBatch.ToolingResponse generateTestToolingResponse(HttpRequest req, String entityTypeName){
        GC_CustomLabelCleanupBatch.ToolingResponse response = new GC_CustomLabelCleanupBatch.ToolingResponse();
        List<GC_CustomLabelCleanupBatch.ToolingRecord> records = new List<GC_CustomLabelCleanupBatch.ToolingRecord>();
        response.done = true;
        response.nextRecordsUrl = null;
        response.queryLocator = null;
        response.entityTypeName = entityTypeName;
        Boolean fullList = (entityTypeName == 'ExternalString') ? true : false;
        for(String value : generateTestLabels(fullList)){
            GC_CustomLabelCleanupBatch.ToolingRecord record = new GC_CustomLabelCleanupBatch.ToolingRecord();
            record.attributes = null;
            record.Name = value;
            record.RefMetadataComponentName = value;
            record.Source = generateTestBlock();
            records.add(record);
        }
        response.records = records;
        response.size = records.size();
        response.totalSize = records.size();
        return response;
    }

    private static GC_CustomLabelCleanupBatch.BulkApiResponse generateBulkApiResponse(HttpRequest req){
        GC_CustomLabelCleanupBatch.BulkApiResponse response = new GC_CustomLabelCleanupBatch.BulkApiResponse();
        Boolean isComplete = (req.getMethod().toLowerCase() == 'get') ? true : false;
        response.id = UserInfo.getUserId();
        response.state = (isComplete) ? 'JobComplete' : 'UploadComplete';
        return response;
    }

    private static String generateBulkApiResults(HttpRequest req){
        String response;
        for(String label : generateTestLabels(false)){
            response += '"' + label + '"\n';
        }
        return response;
    }

    private static String generateRandomString(Integer len) {
		final String chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789abcdefghijklmnopqrstuvwxyz';
		String randStr = '';
		while (randStr.length() < len) {
		   Integer idx = Math.mod(Math.abs(Crypto.getRandomInteger()), chars.length());
		   randStr += chars.substring(idx, idx+1);
		}
		return randStr; 
	}

    private inherited sharing class CustomLabelCleanupTestParams{
        public String context;
        public String customMetadata;
        public Boolean throwException;
        public Boolean throwExceptionInBulkApiCallout;
        public Boolean throwExceptionInBulkApiStatusCall;
        public Boolean throwExceptionInBulkApiResults;
        public Boolean throwExceptionForIncompleteJob;
        public Boolean markJobAsComplete;
        public Boolean addNextUrlToToolingCall;
        public CustomLabelCleanupTestParams(String ctx, String cmd){
            this.context = ctx;
            this.customMetadata = cmd;
            this.throwException = false;
            this.throwExceptionInBulkApiCallout = false;
            this.throwExceptionInBulkApiStatusCall = false;
            this.throwExceptionInBulkApiResults = false;
            this.throwExceptionForIncompleteJob = false;
            this.markJobAsComplete = false;
            this.addNextUrlToToolingCall = false;
        }
    }

    private with sharing class CustomLabelCleanupMock implements HttpCalloutMock {
        GC_CustomLabelCleanupBatchTest.CustomLabelCleanupTestParams params;
        public CustomLabelCleanupMock(GC_CustomLabelCleanupBatchTest.CustomLabelCleanupTestParams params){
            this.params = params;
        }
        public HttpResponse respond(HttpRequest request) {
            String endpoint = request.getEndpoint();
            HttpResponse res = new HttpResponse();
            Boolean throwException = this.params.throwException;
            if(endpoint.contains(GC_CustomLabelCleanupBatch.toolingApiEndpoint)){
                String entityTypeName;
                String jsonData = request.getBody();
                if(jsonData.contains('ExternalString') || endpoint.contains('ExternalString')){
                    entityTypeName = 'ExternalString';
                    throwException = false; // we don't want it throwing an exception before even getting into the batch
                } else if(jsonData.contains('MetadataComponentDependency') || endpoint.contains('MetadataComponentDependency')){
                    entityTypeName = 'MetadataComponentDependencyFlow';
                } else if(jsonData.contains('LightningComponentResource') || endpoint.contains('LightningComponentResource')){
                    entityTypeName = 'LightningComponentResource';
                }
                GC_CustomLabelCleanupBatch.ToolingResponse resp = generateTestToolingResponse(request, entityTypeName);
                if(entityTypeName == 'ExternalString' && this.params.addNextUrlToToolingCall){
                    this.params.addNextUrlToToolingCall = false;
                    resp.nextRecordsUrl = endpoint;
                    resp.done = false;
                }
                res.setHeader('Content-Type', 'application/json');
                res.setBody(JSON.serialize(resp));
            } else if(endpoint.contains(GC_CustomLabelCleanupBatch.bulkApiEndpoint)){
                if(request.getMethod().toLowerCase()=='get' && endpoint.endsWithIgnoreCase('/results')){
                    if(this.params.throwExceptionInBulkApiResults){
                        throwException = true;
                    } else {
                        throwException = false;
                    }
                    String resp = generateBulkApiResults(request);
                    res.setHeader('Content-Type', 'text/csv charset=utf-8');
                    res.setBody(resp);
                } else {
                    if(request.getMethod().toLowerCase()=='post'){
                        if(this.params.throwExceptionInBulkApiCallout){
                            throwException = true;
                        } else {
                            throwException = false;
                        }
                    } else {
                        if(this.params.throwExceptionInBulkApiStatusCall){
                            throwException = true;
                        } else {
                            throwException = false;
                        }
                    }
                    GC_CustomLabelCleanupBatch.BulkApiResponse resp = generateBulkApiResponse(request);
                    if(this.params.throwExceptionForIncompleteJob){
                        resp.state = 'UploadComplete';
                    } else if(this.params.markJobAsComplete){
                        resp.state = 'JobComplete';
                    }
                    res.setHeader('Content-Type', 'application/json');
                    res.setBody(JSON.serialize(resp));
                }
            }
            if(throwException){
                res.setStatusCode(400);
                res.setStatus('Error');
            } else {
                res.setStatusCode(200);
                res.setStatus('OK');
            }
            return res;
        }
    }
    
}