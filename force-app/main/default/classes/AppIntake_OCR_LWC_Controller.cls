/**
 * AppIntake_OCR_LWC_Controller
 * Thin @AuraEnabled controller for triggering on-demand OCR processing from the UI.
 * Called by the "Process Application" button on the Case record page.
 */
public with sharing class AppIntake_OCR_LWC_Controller {

    /**
     * Triggers Document AI processing for a Case's attached scan.
     * @param caseId The Case Id with an attached scanned application
     * @return The Id of the newly created Intake_Application__c record
     */
    @AuraEnabled
    public static Id processDocument(String caseId) {
        try {
            return AppIntake_OCR_Helper.processDocument(Id.valueOf(caseId));
        } catch (AppIntake_OCR_Helper.AppIntakeException e) {
            throw new AuraHandledException(e.getMessage());
        } catch (Exception e) {
            throw new AuraHandledException('An error occurred while processing the document: ' + e.getMessage());
        }
    }

    /**
     * Returns the current status of an Intake_Application__c record.
     * Used by the LWC to poll for async Queueable completion.
     */
    @AuraEnabled
    public static String getApplicationStatus(String applicationId) {
        List<Intake_Application__c> apps = [
            SELECT Status__c
            FROM Intake_Application__c
            WHERE Id = :applicationId
            LIMIT 1
        ];
        if (apps.isEmpty()) {
            throw new AuraHandledException('Application record not found.');
        }
        return apps[0].Status__c;
    }
}