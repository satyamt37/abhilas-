/**
 * @author  dbacher, salesforce.com
 * @date    7/18/18
 * @group   
 *
 * @description
 * Summary:      Trigger for all Online Credit Application functions
 * Test Class:   OnlineCreditAppTriggerHandlerTest
 *
 * @changes
 * -----------------------------------------------------------------------------
 * Date         Developer           Description
 * -----------------------------------------------------------------------------
 * 7/18/18      dbacher             Initial Creation (US416)
 */

trigger OnlineCreditApplicationTrigger on Online_Credit_Application__c (before insert, before update, after insert, after update) {
    system.debug('inside OnlineCreditApplicationTrigger'); 
    if (Trigger.isBefore) {
        if (Trigger.isInsert){
            OnlineCreditApplicationTriggerHandler.checkForActiveOCA(Trigger.new);
            
        }
        else if (Trigger.isUpdate) {
            OnlineCreditApplicationTriggerHandler.setSubmittedDate(Trigger.new, trigger.oldMap);
            OnlineCreditApplicationTriggerHandler.checkFederalTaxIDCount(Trigger.new, trigger.oldMap); //added by ashwini k
        }
    }
    if(Trigger.isAfter) {
        if (Trigger.isInsert){
            OnlineCreditApplicationTriggerHandler.getOnlineCreditApplicationList(trigger.new,trigger.oldMap); //added by ankita
            OnlineCreditApplicationTriggerHandler.copyOCAStatusToAccount(Trigger.new, null);
        }
        else if (Trigger.isUpdate) {
            OnlineCreditApplicationTriggerHandler.getOnlineCreditApplicationList(trigger.new,trigger.oldMap); //added by ankita
            System.debug('in trigger.update: calling -> OnlineCreditApplicationTriggerHandler.copyOCAStatusToAccount'); 
            OnlineCreditApplicationTriggerHandler.copyOCAStatusToAccount(Trigger.new, Trigger.oldMap);
            System.debug('in trigger.update: calling -> OnlineCreditApplicationTriggerHandler.copyOCAStatusToOCAOwners');
            OnlineCreditApplicationTriggerHandler.copyOCAStatusToOCAOwners(Trigger.newMap, Trigger.oldMap);
            System.debug('in trigger.update: calling -> OnlineCreditApplicationTriggerHandler.sendOCAEmails');
            OnlineCreditApplicationTriggerHandler.sendOCAEmails(Trigger.newMap, Trigger.oldMap);
            //OnlineCreditApplicationTriggerHandler.shareOCAWithAdditionalOwners(Trigger.newMap, Trigger.oldMap);
            OnlineCreditApplicationTriggerHandler.sendEditedFieldsBridgerCallout(Trigger.new, Trigger.oldMap); //added by Ashwini
        }
    }
    system.debug('existing OnlineCreditApplicationTrigger');
}