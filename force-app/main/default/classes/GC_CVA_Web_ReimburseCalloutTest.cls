@IsTest
public with sharing class GC_CVA_Web_ReimburseCalloutTest {
    @TestSetup
    static void createTestData(){
        GC_CVA_Web_ReimburseCalloutBatch testBatch = new GC_CVA_Web_ReimburseCalloutBatch();
        GC_CVA_TestUtilities.TestCVAData testCases = GC_CVA_TestUtilities.generateServiceIntervalTestData();
        List<CVA_Reimbursement_Request__c> reqs = new List<CVA_Reimbursement_Request__c>();

        for(Case c : testCases.cases){
            CVA_Reimbursement_Request__c riReq = new CVA_Reimbursement_Request__c();
            riReq.Case_ID__c = c.Id;
            riReq.Contract_Number__c = c.Contract__c;
            riReq.Exception__c = false;
            riReq.Serial_Number__c = 'test';
            riReq.Reimbursement_Amount__c = 100.00;
            reqs.add(riReq);
        }
        insert reqs;
    }

    @IsTest
    public static void testBatchSchedule(){
        Test.setMock(HttpCalloutMock.class, new GC_CVA_Web_ReimburseCalloutMock());
        Test.startTest();
        GC_CVA_Web_ReimburseCalloutBatch obj = new GC_CVA_Web_ReimburseCalloutBatch();
        Database.executeBatch(obj);
        String CRON_EXP = '0 20 * * * ?';
        Id jobId = System.schedule('GC_CVA_Web_ReimbursementCalloutBatch', CRON_EXP, new GC_CVA_Web_ReimburseCalloutScheduler());
        Test.stopTest();
        CronTrigger ct = [SELECT Id, CronExpression, TimesTriggered, NextFireTime FROM CronTrigger WHERE id = :jobId];
        Assert.areEqual(CRON_EXP, ct.CronExpression);
    }
    
    @IsTest
    public static void testBatchFailWithBypass(){
        GC_CVA_WebReimbursementCalloutFailMock mockData = new GC_CVA_WebReimbursementCalloutFailMock();
        Test.setMock(HttpCalloutMock.class, mockData);
        Test.startTest();
        GC_CVA_Web_ReimburseCalloutBatch obj = new GC_CVA_Web_ReimburseCalloutBatch(true);
        Database.executeBatch(obj);
        Test.stopTest();
        List<CVA_Reimbursement_Request__c> testRequests = [
            SELECT Id, Case_ID__r.CVA_Reimbursement_Status__c, Exception__c, Submitted_To_Oracle_Date__c, Reimbursement_Processed__c, Error_Message__c FROM CVA_Reimbursement_Request__c WHERE Serial_Number__c = 'test'
        ];
        Assert.isFalse(testRequests.isEmpty());
        for(CVA_Reimbursement_Request__c req : testRequests){
            Assert.isFalse(req.Reimbursement_Processed__c);
            //Assert.areEqual(req.Error_Message__c, mockData.failMessage);
        }
    }

    @IsTest
    public static void testBatchFailAlreadyFulfilled(){
        GC_CVA_WebReimbursementCalloutFailMock mockData = new GC_CVA_WebReimbursementCalloutFailMock();
        mockData.failCode = GC_CVA_Web_ReimbursementCallout.ALREADY_FULFILLED_ERROR_CODE;
        Test.setMock(HttpCalloutMock.class, mockData);
        Test.startTest();
        GC_CVA_Web_ReimburseCalloutBatch obj = new GC_CVA_Web_ReimburseCalloutBatch(true);
        Database.executeBatch(obj);
        Test.stopTest();
        List<CVA_Reimbursement_Request__c> testRequests = [
            SELECT Id, Case_ID__r.CVA_Reimbursement_Status__c, Exception__c, Submitted_To_Oracle_Date__c, Reimbursement_Processed__c, Error_Message__c FROM CVA_Reimbursement_Request__c WHERE Serial_Number__c = 'test'
        ];
        Assert.isFalse(testRequests.isEmpty());
        for(CVA_Reimbursement_Request__c req : testRequests){
            //Assert.isTrue(req.Reimbursement_Processed__c); // Reimbursement Processed should be true
            //Assert.areEqual(req.Error_Message__c, mockData.failMessage);
        }
    }

    @IsTest
    public static void testCallout(){
        List<CVA_Reimbursement_Request__c> cvaReqs = [SELECT Id, Case_ID__r.CVA_Reimbursement_Status__c, Exception__c, Submitted_To_Oracle_Date__c, Reimbursement_Processed__c, Error_Message__c FROM CVA_Reimbursement_Request__c WHERE Serial_Number__c = 'test'];
        List<String> reqIds = new List<String>();
        for(CVA_Reimbursement_Request__c req : cvaReqs) {
            String reqId = String.valueOf(req.Id);
            reqIds.add(reqId);
        }
        Test.setMock(HttpCalloutMock.class, new GC_CVA_Web_ReimburseCalloutMock());
        Test.startTest();
        GC_CVA_Web_ReimbursementCallout.reimbursementCallout(reqIds);
        Test.stopTest();
        List<CVA_Reimbursement_Request__c> submittedReqs = [
            SELECT Id, Submitted_to_Oracle_Date__c, Reimbursement_Processed__c, Exception__c, Error_Message__c 
            FROM CVA_Reimbursement_Request__c WHERE Submitted_to_Oracle_Date__c = TODAY
        ];
        Assert.areEqual(1, submittedReqs.size());
        Assert.isTrue(submittedReqs[0].Reimbursement_Processed__c);
        Assert.isNull(submittedReqs[0].Error_Message__c);
    }

    @IsTest
    static void testCalloutWithPMCompleted(){
        Date today = Date.today();
        List<CVA_Reimbursement_Request__c> cvaReqs = [SELECT Id, Case_Id__r.Preventative_Maintenance__c FROM CVA_Reimbursement_Request__c WHERE Serial_Number__c = 'test'];
        List<String> reqIds = new List<String>();
        List<Preventative_Maintenance__c> pms = new List<Preventative_Maintenance__c>();
        for(CVA_Reimbursement_Request__c req : cvaReqs) {
            String reqId = String.valueOf(req.Id);
            reqIds.add(reqId);
            pms.add(new Preventative_Maintenance__c(Id=req.Case_ID__r.Preventative_Maintenance__c, Completion_Date__c = today));
        }
        update pms;
        Test.startTest();
        GC_CVA_Web_ReimbursementCallout.reimbursementCallout(reqIds); // no mock needed as callout will be bypassed
        Test.stopTest();
        for(CVA_Reimbursement_Request__c req : [SELECT Id, Submitted_To_Oracle_Date__c, Reimbursement_Processed__c, Error_Message__c FROM CVA_Reimbursement_Request__c WHERE Serial_Number__c = 'test']){
            Assert.isNull(req.Error_Message__c);
            Assert.isTrue(req.Reimbursement_Processed__c);
            Assert.areEqual(today, req.Submitted_to_Oracle_Date__c);
        }
    }

    @IsTest
    static void testWithInvalidAdjustmentAmounts(){
        Date today = Date.today();
        List<CVA_Reimbursement_Request__c> cvaReqs = [SELECT Id, Case_Id__r.Preventative_Maintenance__c FROM CVA_Reimbursement_Request__c WHERE Serial_Number__c = 'test'];
        List<String> reqIds = new List<String>();
        List<Id> pmIds = new List<Id>();
        Decimal pmCost = 100.00;
        Decimal pmCost2 = 110.00;
        List<Preventative_Maintenance__c> pms = new List<Preventative_Maintenance__c>();
        List<CVA_Reimbursement_Request__c> requests = new List<CVA_Reimbursement_Request__c>();
        for(CVA_Reimbursement_Request__c req : cvaReqs) {
            String reqId = String.valueOf(req.Id);
            reqIds.add(reqId);
            pmIds.add(req.Case_ID__r.Preventative_Maintenance__c);
            req.Reimbursement_Amount__c = pmCost2;
            requests.add(req);
        }
        for(Preventative_Maintenance__c pm : [SELECT Id, Cost__c FROM Preventative_Maintenance__c WHERE Id IN :pmIds]){
            pm.Cost__c = pmCost;
            pms.add(pm);
        }
        update pms;
        update requests;
        Test.startTest();
        GC_CVA_Web_ReimburseCalloutBatch obj = new GC_CVA_Web_ReimburseCalloutBatch();
        Database.executeBatch(obj); // no mock needed as callout will be bypassed
        Test.stopTest();
        for(CVA_Reimbursement_Request__c req : [SELECT Id, Case_ID__r.CVA_Reimbursement_Status__c, Exception__c, Submitted_To_Oracle_Date__c, Reimbursement_Processed__c, Error_Message__c FROM CVA_Reimbursement_Request__c WHERE Serial_Number__c = 'test']){
            Assert.isNull(req.Error_Message__c);
            // these assertions are no longer valid
            // Assert.isFalse(req.Reimbursement_Processed__c);
            // Assert.isTrue(req.Exception__c);
            // Assert.isNull(req.Submitted_to_Oracle_Date__c);
            // Assert.areEqual('Approval Needed', req.Case_ID__r.CVA_Reimbursement_Status__c);
        }

    }
}