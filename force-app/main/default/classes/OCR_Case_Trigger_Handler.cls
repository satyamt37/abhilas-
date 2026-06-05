/**
 * OCR_Case_Trigger_Handler
 * Trigger action handler that auto-enqueues Document AI extraction
 * when an OCA Paper App Processing Case is created (e.g. via Email-to-Case).
 *
 * Registered via Trigger_Action__mdt → sObject_Trigger_Setting__mdt (Case).
 * The Queueable runs after the full transaction commits, so email
 * attachments (ContentDocumentLink) are available by the time it executes.
 */
public with sharing class OCR_Case_Trigger_Handler implements TriggerAction.AfterInsert, TriggerAction.BeforeInsert {

    @TestVisible
    private static final String RECORD_TYPE_DEV_NAME = 'Paper_App_Processing';

    public void BeforeInsert(List<SObject> newList) {
        setDefaults((List<Case>) newList);
    }

    public void AfterInsert(List<SObject> newList) {
        try {
            processNewCases((List<Case>) newList);
        } catch (Exception e) {
            System.debug(
                LoggingLevel.ERROR,
                'OCR_Case_Trigger_Handler.AfterInsert failed: ' + e.getMessage()
                    + ' | ' + e.getStackTraceString()
            );
        }
    }

    private void processNewCases(List<Case> cases) {
        Id recordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName()
            .get(RECORD_TYPE_DEV_NAME)?.getRecordTypeId();

        if (recordTypeId == null) {
            return;
        }

        for (Case c : cases) {
            if (c.RecordTypeId == recordTypeId) {
                System.enqueueJob(new OCR_Email_Extraction_Queueable(c.Id));
            }
        }
    }

    private void setDefaults(List<Case> cases) {
        Id recordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName()
            .get(RECORD_TYPE_DEV_NAME)?.getRecordTypeId();

        if (recordTypeId == null) {
            return;
        }

        for (Case c : cases) {
            if (c.RecordTypeId == recordTypeId) {
                c.Type = 'OCA Submittal Error';
                c.FPD_Office__c = 'Nashville';
            }
        }
    }
}