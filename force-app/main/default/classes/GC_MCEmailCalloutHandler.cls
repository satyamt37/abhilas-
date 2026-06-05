/*
*********************************************************
Apex Class Name    : GC_MCEmailCalloutHandler
Created Date       : September 11, 2025
@description       : Flow invocable method used to start a Marketing Cloud Email Journey
                     This is called from GC_MC_Email_Message_FlowTrigger and should not be called from anywhere else.
@author            : Karl Houseknecht
Modification Log:
Ver   Date         Author                   Modification
1.0   09-11-2025   Karl Houseknecht         Initial Version
*********************************************************
*/
public with sharing class GC_MCEmailCalloutHandler {
    /*
    *********************************************************
    Apex Class Name    : GC_MCEmailCalloutHandler.EmailJourneyParams
    @description       : Input parameters for Flow Invocable method to send Marketing Cloud emails
    *********************************************************
    */
    public class EmailJourneyParams{
        @InvocableVariable(label='MC_Email_Message__c Id' description='The Salesforce record Id of the MC_Email_Message__c record' required=true)
        public Id emailMessageId;
    }

    /*
    *********************************************************
    @Method Name    : startEmailJourney
    @author         : Karl Houseknecht
    @description    : Initiates the callout to Marketing Cloud
                      This should be called only from GC_MC_Email_Message_FlowTrigger
    @param          : params - contains a record id for a MC_Email_Message__c record
    @return         : void
    ********************************************************
    */
    @InvocableMethod(label='Start MC Email Journey' description='Calls MC API to start an email journey')
    public static void startEmailJourney(List<EmailJourneyParams> params){
        GC_MCEmailHelper.startEmailJourney(params[0].emailMessageId);
    }
}