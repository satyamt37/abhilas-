/*****************************************************************
* Created Date : 09/17/2024
* Class Name : GC_CVA_AutoRenewalBatch
* Version : v1.0
* Description : Batch job class to complete auto created CVA Renewal Opportunities
******************************************************************/

public with sharing class GC_CVA_AutoRenewalBatch implements Database.Batchable<sObject>, Schedulable, Database.Stateful {
    public GC_CVA_Feature_Active__c lastrun;
    private String opportunityId;
    private boolean isOppIdPresent=false;
    List<String> failedStates = new List<String>{'Pricing Failed', 'Vertex Failed', 'Docs Failed', 'DocuSign Failed'};
    List<String> closedStages = new List<String>{'Closed Won', 'Closed Lost', 'Closed No Sale', 'Expired'};
    /*String query = 'SELECT Id, Renewal__c, Renewal_Batch_Status__c, Renewal_Integration_Error__c, Account.Customer_Division__c, CreatedDate, '
        + 'Name, Model__c, CurrencyIsoCode, Serial_Number__c, Contract_Number__c, CVA_Contract_Type__c, AccountId, Product_Group__c, '
        + 'CVA_Months__c, CVA_PM_Hours__c, Preventative_Maintenance__c, Remaining_Intervals__c, StageName, CVA_Contact_Email__c, '
        + 'CVA_Contact_First_Name__c, CVA_Contact_Last_Name__c, CVA_Contact_Mobile__c '
        + 'FROM Opportunity WHERE '
        + 'Renewal__c = true '
        + 'AND StageName NOT IN :closedStages '
        + 'AND Account.Customer_Division__c NOT IN: unsupportedCustomerDivisions '
        + 'AND Renewal_Batch_Status__c != \'Batch Complete\' '
        + 'AND (Renewal_Batch_Status__c IN :failedStates OR (Renewal_Batch_Status__c = \'Created by Automation\')) '
        + 'AND CreatedDate > :lastBatchRun';   
	*/
    public GC_CVA_AutoRenewalBatch(){
        this.init();
    }

    public GC_CVA_AutoRenewalBatch(Id oppId){
        this.opportunityId = oppId;
        this.init();
        isOppIdPresent = true;
        //query = query + ' AND Id = \'' + String.escapeSingleQuotes(oppId) +'\'';
    }
    
    public void execute(SchedulableContext sc)
    {
        Database.executeBatch(new GC_CVA_AutoRenewalBatch(), this.batchSize());
    }
    
    public Database.QueryLocator start(Database.BatchableContext bc) {
        Datetime lastBatchRun = this.lastrun.LastRun__c;
        List<String> failedStates = new List<String>{'Pricing Failed', 'Vertex Failed', 'Docs Failed', 'DocuSign Failed'};
        List<String> unsupportedCustomerDivisions = new List<String>{'Corporate Account','Pipeline Account','National Account'};
        
         String query = 'SELECT Id, Renewal__c, Renewal_Batch_Status__c, Renewal_Integration_Error__c, Account.Customer_Division__c, CreatedDate, ' +
        'Name, Model__c, CurrencyIsoCode, Serial_Number__c, Contract_Number__c, CVA_Contract_Type__c, AccountId, Product_Group__c, ' +
        'CVA_Months__c, CVA_PM_Hours__c, Preventative_Maintenance__c, Remaining_Intervals__c, StageName, CVA_Contact_Email__c, ' +
        'CVA_Contact_First_Name__c, CVA_Contact_Last_Name__c, CVA_Contact_Mobile__c ' +
        'FROM Opportunity ' +
        'WHERE Renewal__c = true ' +
        'AND StageName NOT IN :closedStages ' +
        'AND Account.Customer_Division__c NOT IN :unsupportedCustomerDivisions ' +
        'AND Renewal_Batch_Status__c != \'Batch Complete\' ' +
        'AND (Renewal_Batch_Status__c IN :failedStates OR (Renewal_Batch_Status__c = \'Created by Automation\')) ' +
        'AND CreatedDate > :lastBatchRun';
		if(isOppIdPresent)
        {
             query = query + ' AND Id = \'' + String.escapeSingleQuotes(this.opportunityId) +'\''; 
        }
    
        return Database.getQueryLocator(query);
    }
    
    public void execute(Database.BatchableContext bc, List<Opportunity> scope) {
        System.debug('scope '+scope);
        for(Opportunity opp : scope) {
            system.debug('####################'+opp.Renewal_Batch_Status__c);
            if(failedStates.contains(opp.Renewal_Batch_Status__c)) { // check to see if the opp had previously failed in the process and determine where to restart
                switch on opp.Renewal_Batch_Status__c {
                    
                    when 'Pricing Failed'{
                         System.enqueueJob(new GC_CVA_AR_PricingAPIJob(opp));
                    }
                    when 'Vertex Failed' {
                        System.enqueueJob(new GC_CVA_AR_VertexAPIJob(opp));
                    }
                    when 'Docs Failed' {
                          System.enqueueJob(new GC_CVA_AR_EdocsAPIJob(opp));
                    }
                    when 'DocuSign Failed' {
                        System.enqueueJob(new GC_CVA_AR_DocusignAPIJob(opp));
                    }
                }
            } else {
                System.enqueueJob(new GC_CVA_AR_PricingAPIJob(opp)); // start at the beginning of the process if the Opp hasn't been processed previously and had a failure
            }
        }
    }
    
    public void finish(Database.BatchableContext bc) {
    }
    
    private void init(){
        this.lastRun = [
            SELECT Id, Name, Active__c, Batch_Run__c, LastRun__c
            FROM GC_CVA_Feature_Active__c
            WHERE Name = 'GC_CVA_AutoRenewalBatch'
        ];
    }
    
    public Integer batchSize(){
        Integer batchSize;
        String batch = GC_CVA_Utilities.getSetting('MaxBatchSize', null, 'GC_CVA_AutoRenewalBatch');
        if(batch!=null) {
            batchSize = Integer.valueOf(batch);
        } else {
            batchSize = 1;
        }
        return batchSize;
    }
}