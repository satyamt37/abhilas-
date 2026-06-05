/**
 * @description: Batch class to send an email to technical support for failed file processing
 * @author: Anupam Shrivastava (Perficient)
 * @date: Mar 2026
 */
public with sharing class GC_CA_POS_SendEmailForCapturingTrxError implements Database.Batchable<SObject>, Database.stateful {
    List<String> sourceDB = new List<String>();
    public GC_CA_POS_SendEmailForCapturingTrxError(List<String> sourceDBList) {
        this.sourceDB = sourceDBList;
    }

    public Set<String> countryCodeList = new Set<String>();
        public void sendEmailForCapturingTrxError() {
            if(!countryCodeList.isEmpty()) {
                GC_POS_MW_Support_Emails__mdt emails = [SELECT Id, Recipient_Emails__c FROM GC_POS_MW_Support_Emails__mdt WHERE MasterLabel ='MW Support' WITH USER_MODE LIMIT 1];
                
                String emailBody = System.label.Failed_Capturing_Trx_Email_Body;
                for(String str: countryCodeList) {
                    if (String.isNotBlank(str)) {
                        Map<String, Object> flowParams = new Map<String, Object> {
                            'ToAddress' => emails.Recipient_Emails__c,
                            'Subject'  =>  str + ' '+ System.label.Failed_Capturing_Trx_Email_Subject,
                            'Body'     => emailBody.replace('<country_code__c>', str)
                        };
                        Flow.Interview.Send_Failed_Capturing_Trx_Email_to_Support_Team flow = new Flow.Interview.Send_Failed_Capturing_Trx_Email_to_Support_Team(flowParams);
                        flow.start();
                    }
                }
            }
        }

    public Database.QueryLocator start(Database.BatchableContext BC) {
        return  Database.getQueryLocator([SELECT Id, Capturing_Total_Time__c, Country__r.Country_Code__c FROM POS_Transaction_Details__c WHERE Batch_Status__c = 'Capturing' AND Capturing_Total_Time__c > 6 
        AND Source_Database__c IN:sourceDB WITH USER_MODE]);
    }

    public void execute(Database.BatchableContext BC, List<SObject> scope) {
        if(!scope.isEmpty()) {
       
            List<POS_Transaction_Details__c> capturingTrxList = (List<POS_Transaction_Details__c>)scope;
            for (POS_Transaction_Details__c trx : capturingTrxList) {
                trx.Batch_Status__c = 'SystemError';
                if (trx.Country__r != null && String.isNotBlank(trx.Country__r.Country_Code__c)) {
                    countryCodeList.add(trx.Country__r.Country_Code__c);
                }
            }
            if(!capturingTrxList.isEmpty()) {
                update capturingTrxList;
            }
        }
    }

    public void finish(Database.BatchableContext BC) {
        sendEmailForCapturingTrxError();
    }
}