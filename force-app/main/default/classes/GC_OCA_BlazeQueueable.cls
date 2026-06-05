/**
 * @description Queueable job that executes the Blaze (EIS) callout
 *              for a given OCA record. This is the final step in the
 *              queueable callout chain.
 *
 *              Sequence: 1) PayHistory → 2) Bridger → 3) SOS → 4) Blaze (this job)
 *
 *              Fields verified after this call:
 *                - Auto_Decision__c
 *
 * @author Auto-generated
 * @date 2026-02-14
 */
public class GC_OCA_BlazeQueueable implements Queueable, Database.AllowsCallouts {

    private Id ocaId;
    private String screenComponent;
    private String countryCode;

    /**
     * @description Constructor
     * @param ocaId The Online Credit Application record Id
     * @param screenComponent Screen component name used to resolve callout settings
     * @param countryCode Country code (e.g. 'US') used to look up callout metadata
     */
    public GC_OCA_BlazeQueueable(Id ocaId, String screenComponent, String countryCode) {
        this.ocaId = ocaId;
        this.screenComponent = screenComponent;
        this.countryCode = countryCode;
    }

    /**
     * @description Queueable execute – performs the Blaze callout.
     *              This is the final step in the chain.
     * @param context The QueueableContext provided by the platform
     */
    public void execute(QueueableContext context) {
        System.attachFinalizer(new BlazeFinalizer(ocaId));
        logDebug('===== GC_OCA_BlazeQueueable START =====');
        logDebug('OCA ID: ' + ocaId + ' | Screen: ' + screenComponent + ' | Country: ' + countryCode);

        try {
            executeBlazeCallout();
        } catch (Exception ex) {
            logError('EXCEPTION in GC_OCA_BlazeQueueable: ' + ex.getMessage());
            logError('Stack: ' + ex.getStackTraceString());
        }

        logDebug('===== GC_OCA_BlazeQueueable END =====');
    }

    // ────────────────────────────────────────────────────────────
    //  Extracted helpers
    // ────────────────────────────────────────────────────────────

    /**
     * @description Performs the Blaze callout, logs results, and creates
     *              a completed tracker record.
     */
    private void executeBlazeCallout() {
        // performCatCardBlazeCallout handles:
        //   - Blaze (EIS) HTTP callout via GC_OCA_BlazeCalloutWrapper.makeBlazeCall
        //   - Database update with Blaze results (Auto_Decision__c, bureau data, etc.)
        //   - TSYS chaining via System.enqueueJob(GC_OCA_Schedule_Callout)
        // The guard in performBlazeCallout now accepts OCA Global + Paper + Submitted
        GC_OCA_Utils.performCatCardBlazeCallout(ocaId);
        logDebug('Blaze callout completed successfully');

        logBlazeFields(ocaId);
        createCompletedTracker('EIS', ocaId);
    }

    // ────────────────────────────────────────────────────────────
    //  Private helpers
    // ────────────────────────────────────────────────────────────

    /**
     * @description Re-query the OCA record and log the Blaze-related fields
     *              so the developer can verify the callout results in the debug log.
     * @param ocaRecordId The OCA record Id to query and log
     */
    private void logBlazeFields(Id ocaRecordId) {
        Online_Credit_Application__c oca = [
            SELECT Id,
                   Auto_Decision__c,
                   Application_ID__c,
                   Blaze_Callout_Complete__c,
                   Blaze_Classification__c,
                   PD__c,
                   CRR__c,
                   PayNet_MasterScore__c,
                   Callouts_Incomplete__c
            FROM Online_Credit_Application__c
            WHERE Id = :ocaRecordId
            LIMIT 1
        ];
        logDebug('──── Blaze Field Verification ────');
        logDebug('Auto_Decision: ' + oca.Auto_Decision__c
            + ' | Application_ID: ' + oca.Application_ID__c
            + ' | Blaze_Complete: ' + oca.Blaze_Callout_Complete__c);
        logDebug('Classification: ' + oca.Blaze_Classification__c
            + ' | PD: ' + oca.PD__c
            + ' | CRR: ' + oca.CRR__c);
        logDebug('PayNet_MasterScore: ' + oca.PayNet_MasterScore__c
            + ' | Callouts_Incomplete: ' + oca.Callouts_Incomplete__c);
        logDebug('──────────────────────────────────');
    }

    /**
     * @description Creates a tracker record directly with 'Completed' status.
     * @param calloutName The name of the callout to track
     * @param ocaRecordId The OCA record Id to associate the tracker with
     */
    private void createCompletedTracker(String calloutName, Id ocaRecordId) {
        OCA_Call_History_Tracker__c tracker = new OCA_Call_History_Tracker__c();
        tracker.Online_Credit_Application__c = ocaRecordId;
        tracker.Callout_Name__c = calloutName;
        tracker.Status__c = 'Completed';
        Database.insert(new List<OCA_Call_History_Tracker__c>{tracker}, false, System.AccessLevel.SYSTEM_MODE);
        logDebug('Created Completed tracker for ' + calloutName + ' on OCA ' + ocaRecordId);
    }

    // ────────────────────────────────────────────────────────────
    //  Logging helpers
    // ────────────────────────────────────────────────────────────

    /**
     * @description Logs a DEBUG-level message.
     * @param message The message to log
     */
    private static void logDebug(String message) {
        System.debug(LoggingLevel.DEBUG, message);
    }

    /**
     * @description Logs an ERROR-level message.
     * @param message The message to log
     */
    private static void logError(String message) {
        System.debug(LoggingLevel.ERROR, message);
    }

    // ────────────────────────────────────────────────────────────
    //  Finalizer inner class
    // ────────────────────────────────────────────────────────────

    /**
     * @description Finalizer for the BlazeQueueable job. Logs success or failure.
     *              Since Blaze is the last step in the chain, there is nothing to
     *              chain on failure — just log the error.
     */
    private class BlazeFinalizer implements System.Finalizer {
        private Id ocaId;

        /**
         * @description Constructor
         * @param ocaId The OCA record Id
         */
        public BlazeFinalizer(Id ocaId) {
            this.ocaId = ocaId;
        }

        /**
         * @description Called by the platform after the Queueable finishes.
         * @param ctx The FinalizerContext provided by the platform
         */
        public void execute(System.FinalizerContext ctx) {
            System.ParentJobResult result = ctx.getResult();
            if (result == System.ParentJobResult.SUCCESS) {
                System.debug(LoggingLevel.DEBUG, 'BlazeQueueable completed successfully for OCA ' + ocaId);
            } else {
                System.debug(LoggingLevel.ERROR, 'BlazeQueueable FAILED for OCA ' + ocaId + '. Exception: ' + ctx.getException());
            }
        }
    }
}