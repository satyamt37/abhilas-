/**
 *  Created By      :   Shankar Vuppula
 *  Created Date    :   2-JUL-2024
 *  Description     :   1) Batch class runs at 4PM CST daily and will update all pos transaction detail records from Pending Capture to capturing and exclude same day sale transactions
 * 						2) Will update DWH after records are updated in a calout and will send out email to support team
 * 						3) Records will be locked once status is updated
 * 
 *  Description     :   Initial Implementation. 
 *******************************************************************************/

global with sharing class POS_UpdateTransactionCapturingScheduler implements Database.Batchable<SObject>, Database.Stateful, Database.AllowsCallouts {
    global Integer recordsUpdatedCount = 0;
    List<String> countryCodes = new List<String>();
    String cycleName; 
    List<DWHClearingFileNotification__mdt> sourceMetadataLst = new list<DWHClearingFileNotification__mdt>();
    public POS_UpdateTransactionCapturingScheduler(String cycleName){
        this.cycleName = String.escapeSingleQuotes(cycleName);
        System.debug('---cycle Name---'+this.cycleName);
    }
    public POS_UpdateTransactionCapturingScheduler(){}
    global Database.QueryLocator start(Database.BatchableContext BC) {
        List<String> sourceDBs = new List<String>();
        sourceMetadataLst = [SELECT Cycle__c,Source_Database__c,EmailAddress__c,ccEmailAddress__c FROM DWHClearingFileNotification__mdt 
                                                                  WHERE Cycle__c = :cycleName 
                                                                WITH USER_MODE];
        System.debug('meta data list ' + sourceMetadataLst);
       
        if(!sourceMetadataLst.isEmpty() && sourceMetadataLst[0].Source_Database__c != ''){
            sourceDBs = sourceMetadataLst[0].Source_Database__c.split(',');
        }

        for(string sdb: sourceDBs){
            string cc =  sdb.split('_')[1];
            countryCodes.add(cc);
        }

        return Database.getQueryLocator([SELECT Id, Batch_Status__c, Transaction_Status__c, Source_Database__c FROM POS_Transaction_Details__c WHERE Batch_Status__c = 'Pending Capture' AND Transaction_Status__c = 'Approved' AND Account__c != null AND Source_Database__c IN :sourceDBs WITH USER_MODE]);
    }

    global void execute(SchedulableContext sc) {
        POS_UpdateTransactionCapturingScheduler updateStatusbatchCapturing = new POS_UpdateTransactionCapturingScheduler(this.cycleName); 
        Database.executeBatch(updateStatusbatchCapturing);
    }
    
    global void execute(Database.BatchableContext BC, List<sObject> scope) {
        List<POS_Transaction_Details__c> recordsToUpdate = new List<POS_Transaction_Details__c>();
        
        for (sObject record : scope) {
            POS_Transaction_Details__c posTrx = (POS_Transaction_Details__c)record;
            posTrx.Batch_Status__c = 'Capturing';
            posTrx.Capturing_Start_Time__c = System.now();
            recordsToUpdate.add(posTrx);
        }
        
        // Use Database.update for error handling
        Database.SaveResult[] results = Database.update(recordsToUpdate, false);
        for (Database.SaveResult sr : results) {
            if(sr.isSuccess()){
                recordsUpdatedCount++; // Increment counter for each sccessful update
            }
            if (!sr.isSuccess()) {
                for (Database.Error err : sr.getErrors()) {
                    System.debug('Error updating record: ' + err.getMessage());
                }
            }
        }
    }
    
    global void finish(Database.BatchableContext BC) {
        Boolean calloutSuccess = false;
        calloutSuccess = makeCallout(); 
        // Send email notification
        sendEmail(calloutSuccess);
        GC_CA_POS_SendEmailTrxErrScheduler sendEmailBatch = new GC_CA_POS_SendEmailTrxErrScheduler(this.cycleName);
        Datetime dt = Datetime.now().addHours(7);
        String timeStr = dt.format('ss mm HH dd MM ? yyyy');
        System.schedule('POS Transaction Error Email for ' + String.join(countryCodes, ', ') + ' scheduled for ' + dt , timeStr, sendEmailBatch);
    }
    
    public Boolean makeCallout() {
        HttpRequest req = new HttpRequest();
        req.setEndpoint('callout:GISDataPower_FPDMiddleware_updatePOSTrx');
        req.setMethod('POST');
        req.setTimeout(120000);  //max time
        req.setHeader('Content-Type', 'application/json');
        JSONGenerator gen = JSON.createGenerator(true);
        gen.writeStartObject();
        //gen.writeObjectField('filename', dhw.fileName__c);
        //gen.writeObjectField('filepath', dhw.filePath__c);
        string transactionId = 'DWH'+ system.now();
        gen.writeObjectField('transactionId',transactionId);
        gen.writeObjectField('countryCode',countryCodes);
        gen.writeEndObject();
        System.debug('***json payload***' + gen.getAsString()); 
        req.setBody(gen.getAsString());
        
        Http http = new Http();
        Boolean success = false;
        try{
            HttpResponse res = http.send(req);
            if (res.getStatusCode() == 200) {
                success = true;
            }
        }catch (Exception e) {
            System.debug('Callout failed: ' + e.getMessage());
        }
        return success;
    }
    
    
    private void sendEmail(Boolean calloutSuccess) {
        Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
        List<String> lstToAddress = sourceMetadataLst[0].EmailAddress__c.split(',');
        List<String> lstCCToAddress = sourceMetadataLst[0].ccEmailAddress__c.split(',');
        mail.setToAddresses(lstToAddress); // ISDWETL@cat.com 
        mail.setCcAddresses(lstCCToAddress); // cc: SalesforceDeploymentandSupportGroup@cat.com
        System.Domain d = System.DomainParser.parse(URL.getOrgDomainUrl());
        string envName = d.getSandboxName();
        string env = envName;
        string status = calloutSuccess ? 'SUCCESS' : 'Failed';
        string subject = 'Draft 256 Process at '+env+' '+status;
        mail.setSubject(subject);
        String body = 'Date of draft 256 run extract for : ' + Datetime.now().format('dd-MM-yyyy');
        body += '\n\ncountry codes: '+countryCodes;
        body += '\n\nTransactions Source Counts: '+recordsUpdatedCount;
        if (!calloutSuccess) {
            body += ' However, the callout to the external system failed.';
        }
        mail.setPlainTextBody(body);
        
        try {
            Messaging.sendEmail(new Messaging.SingleEmailMessage[] { mail });
        } catch (Exception e) {
            System.debug('Error sending email: ' + e.getMessage());
        }
    }
}