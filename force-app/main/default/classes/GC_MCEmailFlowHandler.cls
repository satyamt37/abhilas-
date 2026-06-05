/*
*********************************************************
Apex Class Name    : GC_MCEmailFlowHandler
Created Date       : September 11, 2025
@description       : Flow invocable method used to send Marketing Cloud emails.
@author            : Karl Houseknecht
Modification Log:
Ver   Date         Author                   Modification
1.0   09-11-2025   Karl Houseknecht         Initial Version
2.0   01-06-2026   Karl Houseknecht         Secondary Related Record Functionality
*********************************************************
*/
public with sharing class GC_MCEmailFlowHandler {
    
    /*
    *********************************************************
    Apex Class Name    : GC_MCEmailFlowHandler.EmailInfo
    @description       : Input parameters for Flow Invocable method to send Marketing Cloud emails
    *********************************************************
    */
    public class EmailInfo{
        @InvocableVariable(label='Template Name' description='The message template name as defined in GC_MC_Email_Template__mdt.Template_Name__c' required=true)
        public string templateName;
        
        @InvocableVariable(label='Related Record Id' description='The Salesforce Id of the related record.' required=true)
        public Id relatedRecordId;

        @InvocableVariable(label='Secondary Related Record Id' description='The Salesforce Id of a secondary related record.' required=false)
        public Id secondaryRelatedRecordId;
        
        @InvocableVariable(label='Contact Id' description='The Salesforce Contact Id of the recipient.' required=true)
        public string contactId;
        
        @InvocableVariable(label='Source' description='The programmatic method that initiated the email. Example: <flow name - action name> or <classname.methodname>' required=true)
        public string source;
    }

    /*
    *********************************************************
    @Method Name    : sendEmail
    @author         : Karl Houseknecht
    @description    : Initiates the email send process by creating MC_Email__e events.
                      This should be called from a Flow
    @param          : emailInfos - The information about an email including:
                      metadata template name
                      contact id
                      related record id
                      programmatic source of the send
    @return         : void
    ********************************************************
    */
    @InvocableMethod(label='Send MC Email' description='Sends an email through Marketing Cloud.')
    public static void sendEmail(List<EmailInfo> emailInfos){
        GC_MCEmailHelper.sendEmail(emailInfos);
    }
    
}