@IsTest 
public with sharing class GC_CVA_ReportControllerTest {
    public static Integer testPmHours = 500;
    public static String testDealerInvoice = 'DEALER_TEST';

    @TestSetup
    static void makeData(){
        Map<String, Set<String>> myMap = GC_CVA_DealerCodeGroupController.getDealerCodeMap();
        for(String dealerCode : myMap.keySet()){
            GC_CVA_TestUtilities.customDealerCode = new List<String>{dealerCode};
            break;
        }
        List<User> dealers = GC_CVA_TestUtilities.generateUnisonDealers(1);
        GC_CVA_TestUtilities.assignMcfCvaOperatorPermissionSet(dealers[0].Id);
        List<Account> customers = GC_CVA_TestUtilities.generateUnisonCustomers(dealers, 5); // create 5 customers so we can get 5 cases
        List<Case> cases = GC_CVA_TestUtilities.generateServiceIntervals(dealers, customers);
        List<Preventative_Maintenance__c> pms = [SELECT Id, Asset__c, Asset__r.Contract_Number__c FROM Preventative_Maintenance__c];
        List<Asset__Share> assetShares = new List<Asset__Share>();
        List<CaseShare> caseShares = new List<CaseShare>();
        List<Contract_c__Share> contractShares = new List<Contract_c__Share>();
        List<Asset__c> assets = new List<Asset__c>();
        List<Contract_c__c> contracts = new List<Contract_c__c>();
        for(Preventative_Maintenance__c pm : pms){
            pm.Cost__c = 500;
            assetShares.add(new Asset__Share(ParentId=pm.Asset__c, UserOrGroupId=dealers[0].Id, RowCause='Manual', AccessLevel='Edit'));
            contractShares.add(new Contract_c__Share(ParentId=pm.Asset__r.Contract_Number__c, UserOrGroupId=dealers[0].Id, RowCause='Manual', AccessLevel='Edit'));
            assets.add(new Asset__c(Id=pm.Asset__c, CVA_Status__c='ACTIVE'));
            contracts.add(new Contract_c__c(Id=pm.Asset__r.Contract_Number__c, CVA_Status__c='ACTIVE'));
        }
        for(Case c : cases){
            caseShares.add(new CaseShare(CaseId=c.Id, UserOrGroupId=dealers[0].Id, RowCause='Manual',CaseAccessLevel='Edit'));
        }
        //update pms;
        //update assets;
        //update contracts;
        insert contractShares;
        insert assetShares;
        insert caseShares;
    }

    @IsTest
    static void getReportListTest(){
        List<GC_CVA_Report_Setting__mdt> expected = GC_CVA_Report_Setting__mdt.getAll().values();
        Test.startTest();
        List<GC_CVA_ReportController.ReportSetting> actual = GC_CVA_ReportController.getReportList();
        Test.stopTest();
        Assert.areEqual(expected.size(), actual.size());
    }

    @IsTest
    static void getPendingReimbursementReportTest(){
        GC_CVA_ReportController.SearchParams params = new GC_CVA_ReportController.SearchParams();
        List<SObject> results;
        params.isPending = true;
        Test.startTest();
        List<User> testUser = [SELECT Id FROM User WHERE Username LIKE 'testDealer%@fpd.cat.com' AND Profile.Name = 'FPD-Dealer Partner'];
        List<CVA_Reimbursement_Request__c> requests;
        System.runAs(testUser[0]){
            List<Case> cases = [SELECT Id FROM Case WHERE RecordType.Name = 'Customer Services' AND Type = 'Service Interval'];
            requests = generateReimbursementRequests(cases);
            results = GC_CVA_ReportController.getReimbursementReport(params);
        }
        Test.stopTest();
        Assert.isNotNull(results);
        Assert.areEqual(requests.size(), results.size());
    }

    @IsTest
    static void getPaidReimbursementReport(){
        GC_CVA_ReportController.SearchParams params = new GC_CVA_ReportController.SearchParams();
        params.isPending = false;
        Date today = Date.today();
        List<SObject> results;
        List<SObject> results2;
        params.startDate = JSON.serialize(today).replaceAll('"', '');
        params.endDate = JSON.serialize(today).replaceAll('"', '');
        Test.startTest();
        List<User> testUser = [SELECT Id FROM User WHERE Username LIKE 'testDealer%@fpd.cat.com' AND Profile.Name = 'FPD-Dealer Partner'];
        List<Preventative_Maintenance__c> pms = [SELECT Id FROM Preventative_Maintenance__c];
        System.runAs(testUser[0]){
            for(Preventative_Maintenance__c pm : pms){
                pm.Completion_Date__c = today.addDays(-2);
                pm.Reimbursement_Date__c = today.addDays(-2);
            }
            update pms;
            results = GC_CVA_ReportController.getReimbursementReport(params);
            params.startDate = null;
            params.endDate = null;
            results2 = GC_CVA_ReportController.getReimbursementReport(params);
        }
        Test.stopTest();
        Assert.areEqual(0, results.size());
        Assert.areEqual(pms.size(), results2.size());
    }

    @IsTest
    static void getMachineConnectivityReportTest(){
        GC_CVA_ReportController.SearchParams params = new GC_CVA_ReportController.SearchParams();
        params.notReporting = false;
        Test.startTest();
        List<User> testUser = [SELECT Id FROM User WHERE Username LIKE 'testDealer%@fpd.cat.com' AND Profile.Name = 'FPD-Dealer Partner'];
        List<Asset__c> assets;
        List<Asset__c> result;
        System.runAs(testUser[0]){
            assets = [SELECT Id FROM Asset__c];
            result = GC_CVA_ReportController.getMachineConnectivityReport(params);
        }
        Test.stopTest();
        Assert.isNotNull(assets);
        Assert.isFalse(assets.isEmpty());
        Assert.areEqual(assets.size()-7, result.size());
    }

    @IsTest
    static void getNotReportingTestWithNoResults(){
        GC_CVA_ReportController.SearchParams params = new GC_CVA_ReportController.SearchParams();
        params.notReporting = true;
        Test.startTest();
        List<User> testUser = [SELECT Id FROM User WHERE Username LIKE 'testDealer%@fpd.cat.com' AND Profile.Name = 'FPD-Dealer Partner'];
        List<Asset__c> assets;
        List<Asset__c> result;
        System.runAs(testUser[0]){
            assets = [SELECT Id FROM Asset__c];
            result = GC_CVA_ReportController.getMachineConnectivityReport(params);
        }
        Test.stopTest();
        Assert.isNotNull(assets);
        Assert.isFalse(assets.isEmpty());
        Assert.areEqual(0, result.size());
    }

    @IsTest
    static void getNotReportingTestWithResults(){
        GC_CVA_ReportController.SearchParams params = new GC_CVA_ReportController.SearchParams();
        params.notReporting = true;
        Test.startTest();
        List<User> testUser = [SELECT Id FROM User WHERE Username LIKE 'testDealer%@fpd.cat.com' AND Profile.Name = 'FPD-Dealer Partner'];
        List<Asset__c> assets = [SELECT Id FROM Asset__c];
        for(Asset__c a : assets){
            a.PL_Machine_Status_TimeStamp__c = Datetime.now().addDays(-75);
        }
        update assets;
        List<Asset__c> result;
        System.runAs(testUser[0]){
            assets = [SELECT Id FROM Asset__c];
            result = GC_CVA_ReportController.getMachineConnectivityReport(params);
        }
        Test.stopTest();
        Assert.isFalse(assets.isEmpty());
        Assert.areEqual(assets.size()-7, result.size());
    }

    @TestVisible
    private static List<CVA_Reimbursement_Request__c> generateReimbursementRequests(List<Case> cases){
        String approver = GC_CVA_Utilities.getSetting('Field', 'Approver CWS ID', 'GC_CVA_PartDetailsController');
        List<CVA_Reimbursement_Request__c> reimbursementRequests = new List<CVA_Reimbursement_Request__c>();
        for(CaseAssets__c caseAsset : [
            SELECT Id, Case__c, Case__r.Id, Case__r.Preventative_Maintenance__r.Cost__c, 
                    Asset__r.Contract_Number__r.Name, Asset__r.SerialNumber__c, 
                    Case__r.Preventative_Maintenance__r.Interval_Sequence__c, 
                    Case__r.Preventative_Maintenance__r.Interval_Name__c, 
                    Case__r.CVA_Fulfillment_Target_Hours__c, Case__r.Account.Supplier_Number__c, 
                    Case__r.CVA_Reimbursement_Status__c, Case__r.Fulfilled__c
            FROM CaseAssets__c 
            WHERE Case__c IN :cases
        ]){
            CVA_Reimbursement_Request__c reimbursementRequest = new CVA_Reimbursement_Request__c();
            Decimal pmCostFromRecord = caseAsset.Case__r.Preventative_Maintenance__r.Cost__c;
            if(pmCostFromRecord==null){
                pmCostFromRecord = 0;
            }
            Decimal reimbursementAmt = pmCostFromRecord;
            Decimal adjustmentAmount = 0;
            reimbursementRequest.Approver_CWS_ID__c = approver;
            reimbursementRequest.Case_ID__c = caseAsset.Case__c;
            reimbursementRequest.Contract_Number__c = caseAsset.Asset__r.Contract_Number__r.Name;
            reimbursementRequest.Serial_Number__c = caseAsset.Asset__r.SerialNumber__c;
            reimbursementRequest.Interval_Name__c = caseAsset.Case__r.Preventative_Maintenance__r.Interval_Name__c;
            reimbursementRequest.Interval_Sequence__c = caseAsset.Case__r.Preventative_Maintenance__r.Interval_Sequence__c;
            reimbursementRequest.Published_Cost__c = caseAsset.Case__r.Preventative_Maintenance__r.Cost__c;
            reimbursementRequest.Dealer_Invoice_Number__c = testDealerInvoice;
            reimbursementRequest.Adjustment_Amount__c = adjustmentAmount;
            reimbursementRequest.Exception__c = (adjustmentAmount > 0) ? true : false;
            reimbursementRequest.Adjustment_Code__c = 'DA';
            reimbursementRequest.Reimbursement_Amount__c = reimbursementAmt;
            reimbursementRequest.Fulfillment_Ending_Hours__c = testPmHours;
            reimbursementRequests.add(reimbursementRequest);
        }
        insert reimbursementRequests;
        return reimbursementRequests;
    }
}