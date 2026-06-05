/*
*********************************************************
Apex Class Name    : GC_MCEmailPEFlowHandler
Created Date       : September 11, 2025
@description       : Flow invocable method used to subscribe to a GC_Email__e Platform Event
                     This is called from GC_MC_Email_PE_FlowTrigger and should not be called from anywhere else.
@author            : Karl Houseknecht
Modification Log:
Ver   Date         Author                   Modification
1.0   09-11-2025   Karl Houseknecht         Initial Version
*********************************************************
*/
public with sharing class GC_MCEmailPEFlowHandler {
    /*
    *********************************************************
    Apex Class Name    : GC_MCEmailPEFlowHandler.MCEmailPlatformEvent
    @description       : Input parameters for Flow Invocable method to handle GC_Email__e Platform Events
    *********************************************************
    */
    public class MCEmailPlatformEvent{
        @InvocableVariable(label='MC Email Platform Event' description='The MC_Email__e Platform Event' required=true)
        public MC_Email__e event;
    }

    /*
    *********************************************************
    @Method Name    : handleMCEmailPlatformEvent
    @author         : Karl Houseknecht
    @description    : Handles the MC_Email__e platform event by creating a MC_Email_Message__c record for each event
                      This should be called only from GC_MC_Email_PE_FlowTrigger
    @param          : events - contains a MC_Email__e Platform Event record
    @return         : void
    ********************************************************
    */
    @InvocableMethod(label='Handle MC Email Platform Event' description='Handles the MC Email Platform Event and creates MC_Email_Message__c record')
    public static void handleMCEmailPlatformEvent(List<MCEmailPlatformEvent> events){
        GC_MCEmailHelper.createEmailRecords(events[0].event);
    }
}