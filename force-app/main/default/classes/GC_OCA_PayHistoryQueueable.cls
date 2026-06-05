/**
 * @description Queueable job that executes the Pay History (Data Warehouse) callout
 *              for a given OCA record. Upon successful completion, chains to the
 *              GC_OCA_BridgerQueueable to execute the Bridger callout next.
 *
 *              Sequence: 1) PayHistory → 2) Bridger → 3) SOS → 4) Blaze
 *
 *              Fields verified after this call:
 *                - Active_Retail_Contract_Status__c
 *                - Retail_Pay_History__c
 *                - Pay_History_Passed_Due__c
 *                - Retail_Account_Number__c
 *                - Retail_Registry_ID__c
 *
 * @author Auto-generated
 * @date 2026-02-13
 */
public class GC_OCA_PayHistoryQueueable implements Queueable, Database.AllowsCallouts {

    private Id ocaId;
    private String screenComponent;
    private String countryCode;
    // Screen component to pass to Bridger/SOS (ID Verification uses a different metadata mapping)
    private String idVerificationScreenComponent;

    /**
     * @description Full constructor
     * @param ocaId The Online Credit Application record Id
     * @param screenComponent Screen component name for callout settings lookup
     * @param countryCode Country code (e.g. 'US', 'CA')
     * @param idVerificationScreenComponent Screen component for Bridger/SOS chaining
     */
    public GC_OCA_PayHistoryQueueable(Id ocaId, String screenComponent, String countryCode, String idVerificationScreenComponent) {
        this.ocaId = ocaId;
        this.screenComponent = screenComponent;
        this.countryCode = countryCode;
        this.idVerificationScreenComponent = idVerificationScreenComponent;
    }

    /**
     * @description Backward-compatible constructor (defaults ID verification screen to GC_OCA_Primary_Applicant)
     * @param ocaId The Online Credit Application record Id
     * @param screenComponent Screen component name for callout settings lookup
     * @param countryCode Country code (e.g. 'US', 'CA')
     */
    public GC_OCA_PayHistoryQueueable(Id ocaId, String screenComponent, String countryCode) {
        this(ocaId, screenComponent, countryCode, 'GC_OCA_Primary_Applicant');
    }

    /**
     * @description Queueable execute – performs the PayHistory callout then enqueues
     *              the Bridger queueable as the next step in the chain.
     * @param context The QueueableContext provided by the platform
     */
    public void execute(QueueableContext context) {
        System.attachFinalizer(new PayHistoryFinalizer(ocaId, idVerificationScreenComponent, countryCode));
        logDebug('===== GC_OCA_PayHistoryQueueable START =====');
        logDebug('OCA ID: ' + ocaId + ' | Screen: ' + screenComponent + ' | Country: ' + countryCode);

        try {
            Online_Credit_Application__c ocaData = GC_OCA_Utils.getOcaApplicationWithRelations(ocaId);
            logDebug('OCA Data retrieved. Name: ' + ocaData.Name);

            Map<String, GC_OCA_Callout_Mapping__mdt> settingMap = resolveCalloutSettings();
            executePayHistoryCallout(settingMap, ocaData);

            logPayHistoryFields(ocaId);
            chainBridgerQueueable();

        } catch (Exception ex) {
            logError('EXCEPTION in GC_OCA_PayHistoryQueueable: ' + ex.getMessage());
            logError('Stack: ' + ex.getStackTraceString());
            chainBridgerQueueableWithFallback();
        }

        logDebug('===== GC_OCA_PayHistoryQueueable END =====');
    }

    // ────────────────────────────────────────────────────────────
    //  Private helpers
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
     * @description Executes the PayHistory (DataWarehouse) callout if the setting is present.
     * @param settingMap Map of callout name to metadata settings
     * @param ocaData The OCA record with related data
     */
    private void executePayHistoryCallout(Map<String, GC_OCA_Callout_Mapping__mdt> settingMap, Online_Credit_Application__c ocaData) {
        if (!settingMap.containsKey(GC_OCA_Utils.DATA_WAREHOUSE)) {
            logWarn('No DataWarehouse callout setting found – skipping PayHistory. Keys: ' + settingMap.keySet());
            return;
        }

        GC_OCA_Callout_Mapping__mdt dwSetting = settingMap.get(GC_OCA_Utils.DATA_WAREHOUSE);
        logDebug('DataWarehouse setting found: ' + dwSetting.Id);

        // NOTE: trackCalloutStart is intentionally NOT called here.
        // It performs DML (INSERT) which would block the subsequent SOAP callout.

        List<Online_Credit_Application_Owner__c> owners = getOwners(ocaData.Id);
        logDebug('Owners retrieved: ' + owners.size());
        logPayHistoryPayload(ocaData);

        GC_OCA_GlobalCallout.invokegetPayHistory(ocaData, dwSetting, screenComponent, owners);
        logDebug('PayHistory callout completed successfully');

        createCompletedTracker(GC_OCA_Utils.DATA_WAREHOUSE, ocaId);
    }

    /**
     * @description Logs the PayHistory request payload for debugging.
     * @param ocaData The OCA record with related Account data
     */
    private void logPayHistoryPayload(Online_Credit_Application__c ocaData) {
        logDebug('──── PayHistory REQUEST PAYLOAD ────');
        logDebug('OCA Name (AppId): ' + ocaData.Name
            + ' | Registry_ID: ' + ocaData.Account__r.Registry_ID__c);
        logDebug('Federal_Tax_ID_Number: ' + ocaData.Federal_Tax_ID_Number__c);
        logDebug('Account: ' + ocaData.Account__r.Name
            + ' | ShippingStreet: ' + ocaData.Account__r.ShippingStreet
            + ' | ShippingCountry: ' + ocaData.Account__r.ShippingCountry
            + ' | ShippingPostalCode: ' + ocaData.Account__r.ShippingPostalCode);
        logDebug('────────────────────────────────────');
    }

    /**
     * @description Chains the Bridger Queueable as the next step in the sequence.
     */
    private void chainBridgerQueueable() {
        logDebug('Enqueuing GC_OCA_BridgerQueueable with screen: ' + idVerificationScreenComponent);
        System.enqueueJob(new GC_OCA_BridgerQueueable(ocaId, idVerificationScreenComponent, countryCode));
    }

    /**
     * @description Attempts to chain the Bridger Queueable with error handling.
     */
    private void chainBridgerQueueableWithFallback() {
        try {
            System.enqueueJob(new GC_OCA_BridgerQueueable(ocaId, idVerificationScreenComponent, countryCode));
        } catch (Exception chainEx) {
            logError('Failed to chain BridgerQueueable: ' + chainEx.getMessage());
        }
    }

    /**
     * @description Retrieve OCA Owners ordered by Is_Primary__c DESC
     * @param ocaRecordId The OCA record Id to query owners for
     * @return List of Online_Credit_Application_Owner__c records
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
     * @description Re-query the OCA record and log the PayHistory-related fields
     *              so the developer can verify the callout results in the debug log.
     * @param ocaRecordId The OCA record Id to verify
     */
    private void logPayHistoryFields(Id ocaRecordId) {
        Online_Credit_Application__c oca = [
            SELECT Id,
                   Active_Retail_Contract_Status__c,
                   Retail_Pay_History__c,
                   Pay_History_Passed_Due__c,
                   Retail_Account_Number__c,
                   Retail_Registry_ID__c
            FROM Online_Credit_Application__c
            WHERE Id = :ocaRecordId
            LIMIT 1
        ];
        logDebug('──── PayHistory Field Verification ────');
        logDebug('Active_Retail_Contract_Status: ' + oca.Active_Retail_Contract_Status__c
            + ' | Retail_Pay_History: ' + oca.Retail_Pay_History__c
            + ' | Pay_History_Passed_Due: ' + oca.Pay_History_Passed_Due__c);
        logDebug('Retail_Account_Number: ' + oca.Retail_Account_Number__c
            + ' | Retail_Registry_ID: ' + oca.Retail_Registry_ID__c);
        logDebug('──────────────────────────────────────');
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
     * @description Finalizer for the PayHistoryQueueable job. Ensures the Bridger
     *              queueable is chained even if the PayHistory job fails unexpectedly.
     */
    private class PayHistoryFinalizer implements System.Finalizer {
        private Id ocaId;
        private String idVerificationScreenComponent;
        private String countryCode;

        /**
         * @description Constructor
         * @param ocaId The OCA record Id
         * @param idVerificationScreenComponent The screen component for Bridger/SOS
         * @param countryCode The country code
         */
        public PayHistoryFinalizer(Id ocaId, String idVerificationScreenComponent, String countryCode) {
            this.ocaId = ocaId;
            this.idVerificationScreenComponent = idVerificationScreenComponent;
            this.countryCode = countryCode;
        }

        /**
         * @description Called by the platform after the Queueable finishes.
         * @param ctx The FinalizerContext provided by the platform
         */
        public void execute(System.FinalizerContext ctx) {
            System.ParentJobResult result = ctx.getResult();
            if (result == System.ParentJobResult.SUCCESS) {
                System.debug(LoggingLevel.DEBUG, 'PayHistoryQueueable completed successfully.');
            } else {
                System.debug(LoggingLevel.ERROR, 'PayHistoryQueueable FAILED. Exception: ' + ctx.getException());
                try {
                    System.enqueueJob(new GC_OCA_BridgerQueueable(ocaId, idVerificationScreenComponent, countryCode));
                    System.debug(LoggingLevel.WARN, 'Chained BridgerQueueable from Finalizer after PayHistory failure.');
                } catch (Exception ex) {
                    System.debug(LoggingLevel.ERROR, 'Finalizer failed to chain BridgerQueueable: ' + ex.getMessage());
                }
            }
        }
    }
}