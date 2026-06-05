/*
*********************************************************
Apex Trigger Name    : GC_MCEmailPETrigger
Created Date       : September 11, 2025
@description       : Intercepts MC_Email__e platform events to create MC_Email_Message__c records for Marketing Cloud email framework.
                     This trigger must be configured to a batch size of "1" and to run as the "Caterpillar Financial" (default workflow) user.
                     Please see the following article for details on the configuration:
                     https://developer.salesforce.com/docs/atlas.en-us.api_tooling.meta/api_tooling/tooling_api_objects_platformeventsubscriberconfig.htm
@author            : Karl Houseknecht
Modification Log:
Ver   Date         Author                   Modification
1.0   09-11-2025   Karl Houseknecht         Initial Version
*********************************************************
*/
trigger GC_MCEmailPETrigger on MC_Email__e (after insert) {
    GC_MCEmailHelper.createEmailRecords(trigger.new[0]);
}