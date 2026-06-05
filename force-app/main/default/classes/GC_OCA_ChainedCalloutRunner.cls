/**
 * @description Orchestrator class that kicks off the sequential queueable callout chain
 *              for a specific OCA record. The execution order is:
 *
 *                1. PayHistory  (GC_OCA_PayHistoryQueueable)
 *                     ↓ chains to
 *                2. Bridger     (GC_OCA_BridgerQueueable)
 *
 *                     ↓ chains to
 *                3. SOS          (GC_OCA_SOSQueueable)
 *                     - Paper App:     invokeClearIdBusinessVerification
 *                     - Non-Paper App: invokePrimaryApplicantIdVerification (Equifax)
 *                     ↓ chains to
 *                4. Blaze        (GC_OCA_BlazeQueueable)
 *                     - performCatCardBlazeCallout → Auto_Decision__c
 *                     - auto-chains to TSYS via GC_OCA_Schedule_Callout → Application_ID__c
 *
 *              This class provides convenience methods to start the chain with
 *              sensible defaults, or with full customisation of screen component
 *              and country code.
 *
 * Usage (anonymous Apex):
 *   GC_OCA_ChainedCalloutRunner.run('a2bOz00000181xdIAA');
 *
 * @author Auto-generated
 * @date 2026-02-13
 */
public with sharing class GC_OCA_ChainedCalloutRunner {

    // Default screen component used to resolve callout metadata for PayHistory (Data Warehouse)
    private static final String DEFAULT_SCREEN_COMPONENT = 'GC_OCA_Business_Background';

    // Screen component for Bridger + SOS (ID Verification) – different metadata mapping
    private static final String ID_VERIFICATION_SCREEN_COMPONENT = 'GC_OCA_Primary_Applicant';

    /**
     * @description Start the chained callout sequence for the given OCA Id
     *              using defaults (screen = GC_OCA_Business_Background, country derived from OCA Locale).
     *
     * @param ocaId The Online Credit Application record Id
     * @return The Queueable Job Id of the first job (PayHistory)
     */
    public static Id run(Id ocaId) {
        return run(ocaId, DEFAULT_SCREEN_COMPONENT, null);
    }

    /**
     * @description Start the chained callout sequence for the given OCA Id
     *              with explicit screen component and country code.
     *
     * @param ocaId           The Online Credit Application record Id
     * @param screenComponent Screen component name for callout settings lookup
     * @param countryCode     Country code (e.g. 'US', 'CA'). If null, derived from OCA Locale.
     * @return The Queueable Job Id of the first job (PayHistory)
     */
    public static Id run(Id ocaId, String screenComponent, String countryCode) {
        logDebug('===== GC_OCA_ChainedCalloutRunner.run =====');
        logDebug('OCA ID: ' + ocaId + ' | Screen: ' + screenComponent + ' | Country: ' + countryCode);

        // Derive country code from OCA locale if not explicitly provided
        if (String.isBlank(countryCode)) {
            Online_Credit_Application__c oca = [
                SELECT Id, OCA_Locale__c
                FROM Online_Credit_Application__c
                WHERE Id = :ocaId
                LIMIT 1
            ];
            countryCode = GC_OCA_Utils.getLanguageLocale(oca.OCA_Locale__c);
            logDebug('Derived country code from OCA_Locale__c: ' + countryCode);
        }

        // Log current state of target fields BEFORE the chain starts
        logFieldsBefore(ocaId);

        // Enqueue the first job in the chain (PayHistory → Bridger)
        Id jobId = System.enqueueJob(
            new GC_OCA_PayHistoryQueueable(ocaId, screenComponent, countryCode, ID_VERIFICATION_SCREEN_COMPONENT)
        );
        logDebug('PayHistoryQueueable enqueued. Job Id: ' + jobId);
        return jobId;
    }

    /**
     * @description Prepopulate / set the OCA change-tracking flags so the callout
     *              conditions are met, then start the chain.
     *              Use this when the OCA record may not have its "changed" flags set.
     *
     * @param ocaId           The Online Credit Application record Id
     * @param screenComponent Screen component name
     * @param countryCode     Country code
     * @return The Queueable Job Id
     */
    public static Id runWithPrepopulation(Id ocaId, String screenComponent, String countryCode) {
        logDebug('===== GC_OCA_ChainedCalloutRunner.runWithPrepopulation =====');

        // Prepopulate the change flags so PayHistory and Bridger conditions are met
        prepopulateOCAForCallouts(ocaId);

        return run(ocaId, screenComponent, countryCode);
    }

    /**
     * @description Convenience overload – prepopulate + run with defaults.
     *
     * @param ocaId The Online Credit Application record Id
     * @return The Queueable Job Id
     */
    public static Id runWithPrepopulation(Id ocaId) {
        return runWithPrepopulation(ocaId, DEFAULT_SCREEN_COMPONENT, null);
    }

    // ────────────────────────────────────────────────────────────
    //  Private helpers
    // ────────────────────────────────────────────────────────────

    /**
     * @description Sets the Is_Account_fields_Changed__c and Is_OCA_fields_Changed__c
     *              flags to true so that the PayHistory callout conditions in the
     *              existing GC_OCA_QueueableFlowHelper are satisfied. Also clears
     *              Retail_Registry_ID__c and Screening__c so both callouts execute.
     * @param ocaId The OCA record Id to prepopulate
     */
    private static void prepopulateOCAForCallouts(Id ocaId) {
        deleteStaleTrackers(ocaId);

        Online_Credit_Application__c oca = new Online_Credit_Application__c(Id = ocaId);
        setChangeTrackingFlags(oca);
        clearResultFields(oca);

        update oca;
        logDebug('OCA prepopulated for callouts. Changed flags set to true, result fields cleared.');
    }

    /**
     * @description Deletes stale callout tracker records so guards don't block re-execution.
     * @param ocaId The OCA record Id
     */
    private static void deleteStaleTrackers(Id ocaId) {
        List<OCA_Call_History_Tracker__c> staleTrackers = [
            SELECT Id, Callout_Name__c
            FROM OCA_Call_History_Tracker__c
            WHERE Online_Credit_Application__c = :ocaId
              AND Callout_Name__c IN ('DataWarehouse', 'Bridger', 'ClearID', 'ID_Check_Complete', 'EIS', 'ADM')
        ];
        if (!staleTrackers.isEmpty()) {
            delete staleTrackers;
            logDebug('Deleted ' + staleTrackers.size() + ' stale callout tracker records for OCA: ' + ocaId);
        }
    }

    /**
     * @description Sets change-tracking flags to true so callout conditions are met.
     * @param oca The OCA sObject instance to update (in-memory)
     */
    private static void setChangeTrackingFlags(Online_Credit_Application__c oca) {
        oca.Is_Account_fields_Changed__c = true;
        oca.Is_OCA_fields_Changed__c = true;
        oca.Is_Contact_fields_Changed__c = true;
    }

    /**
     * @description Clears result fields so callouts are forced to re-execute.
     * @param oca The OCA sObject instance to update (in-memory)
     */
    private static void clearResultFields(Online_Credit_Application__c oca) {
        oca.Retail_Registry_ID__c = null;
        oca.Screening__c = null;
        oca.ID_Check_Complete__c = null;
        oca.Clear_ID_eID_Number__c = null;
        oca.SoS_Status__c = null;
        oca.Auto_Decision__c = null;
        oca.Application_ID__c = null;
        oca.Blaze_Callout_Complete__c = false;
    }

    /**
     * @description Log the current state of all fields that will be verified
     *              after the callout chain completes.
     * @param ocaId The OCA record Id to log fields for
     */
    private static void logFieldsBefore(Id ocaId) {
        Online_Credit_Application__c oca = [
            SELECT Id,
                   Active_Retail_Contract_Status__c,
                   Retail_Pay_History__c,
                   Pay_History_Passed_Due__c,
                   Retail_Account_Number__c,
                   Retail_Registry_ID__c,
                   Screening__c,
                   Screening_Primary_Contact__c,
                   Is_Account_fields_Changed__c,
                   Is_OCA_fields_Changed__c,
                   Is_Contact_fields_Changed__c,
                   Auto_Decision__c,
                   Application_ID__c,
                   Blaze_Callout_Complete__c
            FROM Online_Credit_Application__c
            WHERE Id = :ocaId
            LIMIT 1
        ];

        logDebug('──── BEFORE Chain – OCA Field Snapshot ────');
        logDebug('Active_Retail_Contract_Status: ' + oca.Active_Retail_Contract_Status__c
            + ' | Retail_Pay_History: ' + oca.Retail_Pay_History__c
            + ' | Pay_History_Passed_Due: ' + oca.Pay_History_Passed_Due__c);
        logDebug('Retail_Account_Number: ' + oca.Retail_Account_Number__c
            + ' | Retail_Registry_ID: ' + oca.Retail_Registry_ID__c);
        logDebug('Screening: ' + oca.Screening__c
            + ' | Screening_Primary_Contact: ' + oca.Screening_Primary_Contact__c);
        logDebug('Is_Account_fields_Changed: ' + oca.Is_Account_fields_Changed__c
            + ' | Is_OCA_fields_Changed: ' + oca.Is_OCA_fields_Changed__c
            + ' | Is_Contact_fields_Changed: ' + oca.Is_Contact_fields_Changed__c);
        logDebug('Auto_Decision: ' + oca.Auto_Decision__c
            + ' | Application_ID: ' + oca.Application_ID__c
            + ' | Blaze_Callout_Complete: ' + oca.Blaze_Callout_Complete__c);
        logDebug('──────────────────────────────────────────');
    }

    // ────────────────────────────────────────────────────────────
    //  Logging helpers – centralizes debug statements
    // ────────────────────────────────────────────────────────────

    /**
     * @description Logs a DEBUG-level message.
     * @param message The message to log
     */
    private static void logDebug(String message) {
        System.debug(LoggingLevel.DEBUG, message);
    }
}