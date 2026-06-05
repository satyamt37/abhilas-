/**
 * OCR_Email_Extraction_Queueable
 * Async orchestrator that triggers Document AI extraction for Cases
 * created via Email-to-Case.
 *
 * Runs after the originating transaction commits, ensuring email
 * attachments (ContentDocumentLink) are queryable. Delegates the
 * actual extraction to AppIntake_OCR_Helper.processDocument().
 *
 * Includes duplicate prevention — skips processing if an
 * Intake_Application__c already exists for the Case (e.g. the user
 * already clicked the manual "Process Application" button).
 */
public with sharing class OCR_Email_Extraction_Queueable implements Queueable {

    private Id caseId;

    public OCR_Email_Extraction_Queueable(Id caseId) {
        this.caseId = caseId;
    }

    public void execute(QueueableContext ctx) {
        try {
            // Skip if an Intake Application already exists (manual button or re-trigger)
            List<Intake_Application__c> existing = [
                SELECT Id
                FROM Intake_Application__c
                WHERE Case__c = :caseId
                LIMIT 1
            ];
            if (!existing.isEmpty()) {
                return;
            }

            AppIntake_OCR_Helper.processDocument(caseId);

        } catch (Exception e) {
            System.debug(
                LoggingLevel.ERROR,
                'OCR_Email_Extraction_Queueable failed for Case ' + caseId + ': ' + e.getMessage()
            );
            // Create an error application record so the failure is visible on the Case
            try {
                if (Schema.sObjectType.Intake_Application__c.isCreateable()) {
                    Intake_Application__c errorApp = new Intake_Application__c(
                        Case__c = caseId,
                        Status__c = 'OCR Error',
                        Rejection_Reason__c = ('Auto-extraction Error: ' + e.getMessage()).left(255)
                    );
                    insert errorApp;
                }
            } catch (Exception nestedEx) {
                System.debug(
                    LoggingLevel.ERROR,
                    'OCR_Email_Extraction_Queueable: failed to create error record for Case '
                        + caseId + ': ' + nestedEx.getMessage()
                );
            }
        }
    }
}