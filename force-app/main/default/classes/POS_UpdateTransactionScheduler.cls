/**
 *  Created By      :   Shankar Vuppula
 *  Created Date    :   2-JUL-2024
 *  Description     :   1) Batch class is triggered when we get an inbound call from DHW indicating update to TSYS is done
 * 						2) We will update the records from capturing to captured
 * 
 *  Description     :   Initial Implementation.
 *******************************************************************************/

global with sharing class POS_UpdateTransactionScheduler implements Database.Batchable<SObject>, Database.Stateful, Database.AllowsCallouts {
    
    String CountryCode='';
    public POS_UpdateTransactionScheduler(String countryCode){
        this.countryCode = countryCode;
    }
    global Database.QueryLocator start(Database.BatchableContext BC) {
        string countrySourceDB;
        GC_CA_Country_API_Configuration__mdt countryConfig = GC_CA_Country_API_Configuration__mdt.getInstance(countryCode);
        if(countryConfig != null ){
            countrySourceDB = countryConfig.Database_Source__c;
        }
        string batchStatus = 'Capturing';
        String query = 'SELECT Id, Batch_Status__c,Source_Database__c FROM POS_Transaction_Details__c WHERE Batch_Status__c =: batchStatus AND  Source_Database__c =: countrySourceDB with user_mode';
        return Database.getQueryLocator(query);
    }
     global void execute(Database.BatchableContext BC, List<sObject> scope) {
        List<POS_Transaction_Details__c> recordsToUpdate = new List<POS_Transaction_Details__c>();
        
        for (sObject record : scope) {
            POS_Transaction_Details__c posTrx = (POS_Transaction_Details__c)record;
            posTrx.Batch_Status__c = 'Captured';
            recordsToUpdate.add(posTrx);
        }
        
        // Use Database.update for error handling
        Database.SaveResult[] results = Database.update(recordsToUpdate, false);
        for (Database.SaveResult sr : results) {
            if(sr.isSuccess()){
                
            }
            if (!sr.isSuccess()) {
                for (Database.Error err : sr.getErrors()) {
                    System.debug('Error updating record: ' + err.getMessage());
                }
            }
        }
    }
    global void finish(Database.BatchableContext BC) {
       // if(countryCode == '' ){
            // Add email code here
            List<DWHClearingFileNotification__mdt> sourceMetadataLst = [select Id,ccEmailAddress__c from DWHClearingFileNotification__mdt where Cycle__c = 'cycle_1'];
            Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
            List<String> lstToAddress = sourceMetadataLst[0].ccEmailAddress__c.split(',');
            mail.setToAddresses(lstToAddress); // SalesforceDeploymentandSupportGroup@cat.com
            System.Domain d = System.DomainParser.parse(URL.getOrgDomainUrl());
            string envName = d.getSandboxName();
            string env = envName;
            string status = (CountryCode != '' &&  CountryCode != null) ? 'SUCCESS' : 'Failed';
            string subject = 'POS Status update to Captured: '+env+' '+status;
            mail.setSubject(subject);
        	String body;
            if (status == 'Failed') {
                body = 'NO POS Records update to Captured , as country code received is blank';
            }else{
                 body = 'POS Status update to Captured: ' + Datetime.now().format('dd-MM-yyyy');
            }
        
            body += '\n\ncountry codes: '+CountryCode;
            
            mail.setPlainTextBody(body);
            
            try {
                Messaging.sendEmail(new Messaging.SingleEmailMessage[] { mail });
            } catch (Exception e) {
                System.debug('Error sending email: ' + e.getMessage());
            }
        //}
    }

}