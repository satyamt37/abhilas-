public with sharing class GC_CVA_Web_ReimburseCalloutBatch implements Database.Batchable<sObject>, Database.AllowsCallouts, Database.Stateful {
    String query;
    Boolean bypassDate = false;
    Set<Id> casesToFlag;
    
    public GC_CVA_Web_ReimburseCalloutBatch(){
        this.bypassDate = false;
        this.casesToFlag = new Set<Id>();
    }
    
    public GC_CVA_Web_ReimburseCalloutBatch(Boolean bypassDate){
        this();
        this.bypassDate = bypassDate;
    }
    
    public Database.QueryLocator start(Database.BatchableContext bc) {
        //only pull Ids when it is not the last 5 days of the month
        if(Date.today().month() == Date.today().addDays(5).month() || this.bypassDate==true) {
            query = 'SELECT Id FROM CVA_Reimbursement_Request__c WHERE Reimbursement_Processed__c = false AND (Exception__c = FALSE OR (Exception__c = TRUE AND Approver_CWS_ID__c != NULL))';
        } else {
            query = 'SELECT Id FROM CVA_Reimbursement_Request__c WHERE CALENDAR_YEAR(Submitted_to_Oracle_Date__c) = 1111';
        }
        return Database.getQueryLocator(query);
    }

    public void execute(Database.BatchableContext bc, List<CVA_Reimbursement_Request__c> scope) {
        List<String> reqIds = new List<String>();
        for(CVA_Reimbursement_Request__c req : scope) {
            reqIds.add(req.Id);
        }
        GC_CVA_Web_ReimbursementCallout.reimburseResponseWrapper response = GC_CVA_Web_ReimbursementCallout.reimbursementCallout(reqIds);
        if(response.casesToFlag != null && ! response.casesToFlag.isEmpty()){
            this.casesToFlag.addAll(response.casesToFlag);
        }
    }

    public void finish(Database.BatchableContext bc) {
        if(! this.casesToFlag.isEmpty()){
            GC_CVA_Web_ReimbursementCallout.FlagCases cases = new GC_CVA_Web_ReimbursementCallout.FlagCases(this.casesToFlag);
			System.enqueueJob(cases);
        }
    }
}