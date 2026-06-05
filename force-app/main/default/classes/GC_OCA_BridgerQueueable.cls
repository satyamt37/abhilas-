/**
 * @description Queueable job that executes the Bridger (screening) callout
 *              for a given OCA record. This is designed to be chained after
 *              the GC_OCA_PayHistoryQueueable completes.
 *
 *              Sequence: 1) PayHistory (previous) → 2) Bridger (this job) → 3) SOS (chained)
 *
 *              Fields verified after this call:
 *                - Screening__c
 *                - Screening_Primary_Contact__c (for Paper App)
 *
 * @author Auto-generated
 * @date 2026-02-13
 */
public class GC_OCA_BridgerQueueable implements Queueable, Database.AllowsCallouts {

    private Id ocaId;
    private String screenComponent;
    private String countryCode;
    private static final Boolean IS_DEBUG_ENABLED = true;

    /**
     * @description Constructor
     * @param ocaId The Id of the Online Credit Application record
     * @param screenComponent The OmniScript screen component name
     * @param countryCode The country code for callout resolution
     */
    public GC_OCA_BridgerQueueable(Id ocaId, String screenComponent, String countryCode) {
        this.ocaId = ocaId;
        this.screenComponent = screenComponent;
        this.countryCode = countryCode;
    }

    /**
     * @description Queueable execute – performs the Bridger screening callout.
     * @param context The QueueableContext provided by the platform
     */
    public void execute(QueueableContext context) {
        System.attachFinalizer(new BridgerFinalizer(ocaId, screenComponent, countryCode));
        logDebug('===== GC_OCA_BridgerQueueable START =====');
        logDebug('OCA ID: ' + ocaId + ' | Screen: ' + screenComponent + ' | Country: ' + countryCode);

        try {
            Online_Credit_Application__c ocaData = GC_OCA_Utils.getOcaApplicationWithRelations(ocaId);
            logDebug('OCA Data retrieved. Name: ' + ocaData.Name);

            Map<String, GC_OCA_Callout_Mapping__mdt> settingMap = resolveCalloutSettings();
            executeBridgerCallout(settingMap, ocaData);

            logBridgerFields(ocaId);
            chainSOSQueueable();

        } catch (Exception ex) {
            logError('EXCEPTION in GC_OCA_BridgerQueueable: ' + ex.getMessage());
            logError('Stack: ' + ex.getStackTraceString());
            chainSOSQueueableWithFallback();
        }

        logDebug('===== GC_OCA_BridgerQueueable END =====');
    }

    // ────────────────────────────────────────────────────────────
    //  Private helpers
    // ────────────────────────────────────────────────────────────

    /**
     * @description Creates a tracker record directly with 'Completed' status.
     *              Used in Queueable context where trackCalloutStart (DML) cannot
     *              precede the callout.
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

    /**
     * @description Retrieve OCA Owners ordered by Is_Primary__c DESC
     * @param ocaRecordId The OCA record Id to query owners for
     * @return List of Online_Credit_Application_Owner__c records ordered by Is_Primary__c DESC
     */
    private List<Online_Credit_Application_Owner__c> getOwners(Id ocaRecordId) {
        GC_CA_DomainLayer.QueryEditor ownerQuery = new GC_CA_DomainLayer.QueryEditor(
            'Online_Credit_Application_Owner__c',
            ' WHERE Online_Credit_Application__c = \'' + String.escapeSingleQuotes(String.valueOf(ocaRecordId)) +
            '\' ORDER BY Is_Primary__c DESC',
            GC_OCA_Utils.ocaOwnerRelationshipField,
            true
        );
        return (List<Online_Credit_Application_Owner__c>) ownerQuery.ResultSet;
    }

    /**
     * @description Re-query the OCA record and log the Bridger-related fields
     *              so the developer can verify the callout results in the debug log.
     * @param ocaRecordId The OCA record Id to verify
     */
    private void logBridgerFields(Id ocaRecordId) {
        Online_Credit_Application__c oca = [
            SELECT Id,
                   Screening__c,
                   Screening_Primary_Contact__c
            FROM Online_Credit_Application__c
            WHERE Id = :ocaRecordId
            LIMIT 1
        ];
        logDebug('──── Bridger Field Verification ────');
        logDebug('Screening__c                    : ' + oca.Screening__c);
        logDebug('Screening_Primary_Contact__c    : ' + oca.Screening_Primary_Contact__c);
        logDebug('────────────────────────────────────');
    }

    // ────────────────────────────────────────────────────────────
    //  Extracted helpers to reduce execute() NCSS
    // ────────────────────────────────────────────────────────────

    /**
     * @description Resolves callout settings from custom metadata for the current country/screen.
     * @return Map of callout name to GC_OCA_Callout_Mapping__mdt settings
     */
    private Map<String, GC_OCA_Callout_Mapping__mdt> resolveCalloutSettings() {
        logDebug('Querying GC_OCA_Callout_Mapping__mdt: Type=CatCard, Country=' + countryCode + ', Screen=' + screenComponent);
        List<GC_OCA_Callout_Mapping__mdt> settings = GC_OCA_Utils.getCallOutSettingByScreenName(
            'CatCard',
            countryCode,
            screenComponent
        );
        logDebug('Callout settings returned: ' + settings.size() + ' records');

        Map<String, GC_OCA_Callout_Mapping__mdt> settingMap = new Map<String, GC_OCA_Callout_Mapping__mdt>();
        for (GC_OCA_Callout_Mapping__mdt s : settings) {
            settingMap.put(s.Callout__c, s);
            logDebug('  Setting → Callout__c: ' + s.Callout__c + ', Id: ' + s.Id + ', Inactive__c: ' + s.Inactive__c);
        }
        return settingMap;
    }

    /**
     * @description Executes the Bridger callout if the setting is present in the map.
     * @param settingMap Map of callout name to metadata settings
     * @param ocaData The OCA record with related data
     */
    private void executeBridgerCallout(Map<String, GC_OCA_Callout_Mapping__mdt> settingMap, Online_Credit_Application__c ocaData) {
        if (!settingMap.containsKey(GC_OCA_Utils.BRIDGER)) {
            logWarn('No Bridger callout setting found – skipping. Keys: ' + settingMap.keySet());
            return;
        }

        GC_OCA_Callout_Mapping__mdt bridgerSetting = settingMap.get(GC_OCA_Utils.BRIDGER);
        logDebug('Bridger setting found: ' + bridgerSetting.Id);

        // NOTE: trackCalloutStart is intentionally NOT called here.
        // It performs DML (INSERT) which would block the subsequent SOAP callout
        // with "You have uncommitted work pending" error.

        List<Online_Credit_Application_Owner__c> owners = getOwners(ocaData.Id);
        logOwners(owners);
        logBridgerPayload(ocaData);

        GC_OCA_GlobalCallout.invokeBridger(ocaData, bridgerSetting, screenComponent, owners);
        logDebug('Bridger callout completed successfully');

        createCompletedTracker(GC_OCA_Utils.BRIDGER, ocaId);
    }

    /**
     * @description Logs OCA owner details for debugging.
     * @param owners The list of OCA owners to log
     */
    private void logOwners(List<Online_Credit_Application_Owner__c> owners) {
        logDebug('Owners retrieved: ' + owners.size());
        for (Online_Credit_Application_Owner__c o : owners) {
            logDebug('  Owner: ' + o.Id + ' | Primary: ' + o.Is_Primary__c
                + ' | Contact: ' + o.Contact__r.FirstName + ' ' + o.Contact__r.LastName);
        }
    }

    /**
     * @description Logs the Bridger request payload for debugging.
     * @param ocaData The OCA record with related Account data
     */
    private void logBridgerPayload(Online_Credit_Application__c ocaData) {
        logDebug('──── Bridger REQUEST PAYLOAD ────');
        logDebug('OCA Id: ' + ocaData.Id + ' | Name: ' + ocaData.Name);
        logDebug('Account: ' + ocaData.Account__r.Name);
        logDebug('Billing: ' + ocaData.Account__r.BillingStreet + ', '
            + ocaData.Account__r.BillingCity + ', ' + ocaData.Account__r.BillingState
            + ' ' + ocaData.Account__r.BillingPostalCode
            + ' (' + ocaData.Account__r.Billing_Country_OCA__c + ')');
        logDebug('Mexico_Business_type: ' + ocaData.Mexico_Business_type__c
            + ' | OCA_Locale: ' + ocaData.OCA_Locale__c);
        logDebug('RecordTypeId: ' + ocaData.RecordTypeId
            + ' | Is Paper App? ' + GC_OCA_Utils.isThisOCAOfPaperAppCatCardType(ocaData.RecordTypeId));
        logDebug('─────────────────────────────────');
    }

    /**
     * @description Chains the SOS Queueable as the next step in the sequence.
     */
    private void chainSOSQueueable() {
        logDebug('Enqueuing GC_OCA_SOSQueueable...');
        System.enqueueJob(new GC_OCA_SOSQueueable(ocaId, screenComponent, countryCode));
    }

    /**
     * @description Attempts to chain the SOS Queueable with error handling.
     *              Used in catch blocks to ensure the sequence continues.
     */
    private void chainSOSQueueableWithFallback() {
        try {
            System.enqueueJob(new GC_OCA_SOSQueueable(ocaId, screenComponent, countryCode));
        } catch (Exception chainEx) {
            logError('Failed to chain SOSQueueable: ' + chainEx.getMessage());
        }
    }

    // ────────────────────────────────────────────────────────────
    //  Logging helpers – centralizes debug statements
    // ────────────────────────────────────────────────────────────

    /**
     * @description Logs a DEBUG-level message when debug is enabled.
     * @param message The message to log
     */
    private static void logDebug(String message) {
        if (IS_DEBUG_ENABLED) {
            System.debug(LoggingLevel.DEBUG, message);
        }
    }

    /**
     * @description Logs a WARN-level message.
     * @param message The message to log
     */
    private static void logWarn(String message) {
        System.debug(LoggingLevel.WARN, message);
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
     * @description Finalizer for the BridgerQueueable job. Ensures the SOS
     *              queueable is chained even if the Bridger job fails unexpectedly.
     */
    private class BridgerFinalizer implements System.Finalizer {
        private Id ocaId;
        private String screenComponent;
        private String countryCode;

        /**
         * @description Constructor
         * @param ocaId The OCA record Id
         * @param screenComponent The screen component name
         * @param countryCode The country code
         */
        public BridgerFinalizer(Id ocaId, String screenComponent, String countryCode) {
            this.ocaId = ocaId;
            this.screenComponent = screenComponent;
            this.countryCode = countryCode;
        }

        /**
         * @description Called by the platform after the Queueable finishes.
         * @param ctx The FinalizerContext provided by the platform
         */
        public void execute(System.FinalizerContext ctx) {
            System.ParentJobResult result = ctx.getResult();
            if (result == System.ParentJobResult.SUCCESS) {
                System.debug(LoggingLevel.DEBUG, 'BridgerQueueable completed successfully.');
            } else {
                System.debug(LoggingLevel.ERROR, 'BridgerQueueable FAILED. Exception: ' + ctx.getException());
                // Attempt to chain SOS even on failure so the sequence continues
                try {
                    System.enqueueJob(new GC_OCA_SOSQueueable(ocaId, screenComponent, countryCode));
                    System.debug(LoggingLevel.WARN, 'Chained SOSQueueable from Finalizer after Bridger failure.');
                } catch (Exception ex) {
                    System.debug(LoggingLevel.ERROR, 'Finalizer failed to chain SOSQueueable: ' + ex.getMessage());
                }
            }
        }
    }
}