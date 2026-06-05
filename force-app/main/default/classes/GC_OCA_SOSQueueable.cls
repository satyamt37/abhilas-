/**
 * @description Queueable job that executes the SOS (Secretary of State) verification
 *              callouts for a given OCA record. This is designed to be chained after
 *              the GC_OCA_BridgerQueueable completes.
 *
 *              Sequence: 1) PayHistory → 2) Bridger → 3) SOS (this job) → 4) Blaze (chained)
 *
 *              SOS contains two sub-calls that are mutually exclusive based on record type:
 *                A) invokeClearIdBusinessVerification – Paper App ONLY (ClearID Business Verification)
 *                B) invokePrimaryApplicantIdVerification – Equifax / ID Check – NOT for Paper App
 *
 *              Fields verified after ClearID (Paper App):
 *                - ID_Check_Complete__c (on OCA)
 *                - Clear_ID_eID_Number__c (on OCA)
 *                - SoS_Status__c (on OCA, if ESC path)
 *
 *              Fields verified after Equifax (non-Paper App):
 *                - ID_Check_Complete__c (on OCA Owner)
 *                - Clear_ID_eID_Number__c (on OCA Owner)
 *                - Risk_Inform_Search__c (on OCA Owner)
 *
 * @author Auto-generated
 * @date 2026-02-13
 */
public class GC_OCA_SOSQueueable implements Queueable, Database.AllowsCallouts {

    private Id ocaId;
    private String screenComponent;
    private String countryCode;

    // ClearID metadata is mapped to this screen, not the same screen as Bridger
    private static final String CLEARID_SCREEN = 'GC_OCA_Model_PaperApp';

    /**
     * @description Constructor
     * @param ocaId The Online Credit Application record Id
     * @param screenComponent The OmniScript screen component name
     * @param countryCode The country code for callout resolution
     */
    public GC_OCA_SOSQueueable(Id ocaId, String screenComponent, String countryCode) {
        this.ocaId = ocaId;
        this.screenComponent = screenComponent;
        this.countryCode = countryCode;
    }

    /**
     * @description Queueable execute – determines record type and runs the appropriate
     *              verification callout (ClearID for Paper App, Equifax for others).
     * @param context The QueueableContext provided by the platform
     */
    public void execute(QueueableContext context) {
        System.attachFinalizer(new SOSFinalizer(ocaId, screenComponent, countryCode));
        logDebug('===== GC_OCA_SOSQueueable START =====');
        logDebug('OCA ID: ' + ocaId + ' | Screen: ' + screenComponent + ' | Country: ' + countryCode);

        try {
            Online_Credit_Application__c ocaData = GC_OCA_Utils.getOcaApplicationWithRelations(ocaId);
            logDebug('OCA Data retrieved. Name: ' + ocaData.Name + ' | RecordTypeId: ' + ocaData.RecordTypeId);

            Map<String, GC_OCA_Callout_Mapping__mdt> settingMap = resolveCalloutSettings();
            List<Online_Credit_Application_Owner__c> owners = getOwners(ocaData.Id);
            logDebug('Owners retrieved: ' + owners.size());

            Boolean isPaperApp = determinePaperAppStatus(ocaData);

            if (isPaperApp) {
                executeClearIdBusinessVerification(ocaData, settingMap, owners);
            } else {
                executeEquifaxIdCheck(ocaData, settingMap, owners);
            }

            logSOSFields(ocaId, isPaperApp);
            chainBlazeQueueable();

        } catch (Exception ex) {
            logError('EXCEPTION in GC_OCA_SOSQueueable: ' + ex.getMessage());
            logError('Stack: ' + ex.getStackTraceString());
            chainBlazeQueueableWithFallback();
        }

        logDebug('===== GC_OCA_SOSQueueable END =====');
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
     * @description Determines whether the OCA is a Paper App based on record type, method, and status.
     * @param ocaData The OCA record with related data
     * @return True if the OCA is a Paper App (legacy or OCA Global)
     */
    private Boolean determinePaperAppStatus(Online_Credit_Application__c ocaData) {
        Map<Id, Schema.RecordTypeInfo> rtInfosById = Schema.SObjectType.Online_Credit_Application__c.getRecordTypeInfosById();
        Schema.RecordTypeInfo rtInfo = rtInfosById.get(ocaData.RecordTypeId);
        String rtDeveloperName = (rtInfo != null) ? rtInfo.getDeveloperName() : '';

        Boolean isOcaGlobalPaperApp = (
            rtDeveloperName == 'OCA_Global_Record_Type'
            && ocaData.Application_Method__c == 'Paper'
            && String.valueOf(ocaData.Status__c) == 'Submitted'
        );
        Boolean isLegacyPaperApp = GC_OCA_Utils.isThisOCAOfPaperAppCatCardType(ocaData.RecordTypeId);
        Boolean isPaperApp = isOcaGlobalPaperApp || isLegacyPaperApp;

        logDebug('RecordType: ' + rtDeveloperName
            + ' | App Method: ' + ocaData.Application_Method__c
            + ' | Status: ' + ocaData.Status__c);
        logDebug('Is OCA Global Paper App: ' + isOcaGlobalPaperApp
            + ' | Is Legacy Paper App: ' + isLegacyPaperApp
            + ' | Is Paper App (combined): ' + isPaperApp);

        return isPaperApp;
    }

    /**
     * @description Chains the Blaze Queueable as the next step in the sequence.
     */
    private void chainBlazeQueueable() {
        logDebug('Enqueuing GC_OCA_BlazeQueueable...');
        System.enqueueJob(new GC_OCA_BlazeQueueable(ocaId, screenComponent, countryCode));
    }

    /**
     * @description Attempts to chain the Blaze Queueable with error handling.
     */
    private void chainBlazeQueueableWithFallback() {
        try {
            System.enqueueJob(new GC_OCA_BlazeQueueable(ocaId, screenComponent, countryCode));
        } catch (Exception chainEx) {
            logError('Failed to chain BlazeQueueable: ' + chainEx.getMessage());
        }
    }

    // ────────────────────────────────────────────────────────────
    //  ClearID Business Verification (Paper App only)
    // ────────────────────────────────────────────────────────────

    /**
     * @description Executes ClearID Business Verification for Paper App OCA records.
     *              Calls GC_OCA_GlobalCallout.invokeClearIdBusinessVerification.
     * @param ocaData The OCA record with related data
     * @param settingMap Map of callout name to metadata settings
     * @param owners List of OCA owners
     */
    private void executeClearIdBusinessVerification(
        Online_Credit_Application__c ocaData,
        Map<String, GC_OCA_Callout_Mapping__mdt> settingMap,
        List<Online_Credit_Application_Owner__c> owners
    ) {
        logDebug('── Executing ClearID Business Verification (Paper App) ──');
        logClearIdPayload(ocaData);

        Map<String, GC_OCA_Callout_Mapping__mdt> clearIdSettingMap = resolveClearIdSettings(settingMap);

        if (clearIdSettingMap.containsKey(GC_OCA_Utils.CLEARID)) {
            GC_OCA_Callout_Mapping__mdt clearIdSetting = clearIdSettingMap.get(GC_OCA_Utils.CLEARID);
            logDebug('ClearID setting found: ' + clearIdSetting.Id);
            logOwners(owners);

            logDebug('Calling invokeClearIdBusinessVerification...');
            GC_OCA_GlobalCallout.invokeClearIdBusinessVerification(ocaData, clearIdSetting, screenComponent, owners);
            logDebug('ClearID Business Verification callout completed successfully');

            createCompletedTracker(GC_OCA_Utils.CLEARID, ocaData.Id);
        } else {
            logWarn('No ClearID callout setting found – skipping. Keys: ' + clearIdSettingMap.keySet());
        }
    }

    /**
     * @description Resolves the ClearID settings, falling back to the CLEARID_SCREEN if needed.
     * @param settingMap The current setting map from the primary screen
     * @return Map containing ClearID settings
     */
    private Map<String, GC_OCA_Callout_Mapping__mdt> resolveClearIdSettings(Map<String, GC_OCA_Callout_Mapping__mdt> settingMap) {
        logDebug('Checking settingMap for ClearID key ("' + GC_OCA_Utils.CLEARID + '"): ' + settingMap.keySet());
        if (settingMap.containsKey(GC_OCA_Utils.CLEARID)) {
            return settingMap;
        }

        logDebug('ClearID not found under screen "' + screenComponent + '", looking up under "' + CLEARID_SCREEN + '"');
        List<GC_OCA_Callout_Mapping__mdt> clearIdSettings = GC_OCA_Utils.getCallOutSettingByScreenName(
            'CatCard', countryCode, CLEARID_SCREEN
        );
        logDebug('ClearID settings from ' + CLEARID_SCREEN + ': ' + clearIdSettings.size() + ' records');

        Map<String, GC_OCA_Callout_Mapping__mdt> clearIdSettingMap = new Map<String, GC_OCA_Callout_Mapping__mdt>();
        for (GC_OCA_Callout_Mapping__mdt s : clearIdSettings) {
            logDebug('  Setting → Callout__c: ' + s.Callout__c + ', Id: ' + s.Id + ', Inactive__c: ' + s.Inactive__c);
            clearIdSettingMap.put(s.Callout__c, s);
        }
        return clearIdSettingMap;
    }

    /**
     * @description Logs the ClearID request payload for debugging.
     * @param ocaData The OCA record with related Account data
     */
    private void logClearIdPayload(Online_Credit_Application__c ocaData) {
        logDebug('──── ClearID REQUEST CONTEXT ────');
        logDebug('OCA Id: ' + ocaData.Id + ' | Name: ' + ocaData.Name);
        logDebug('Account: ' + ocaData.Account__r.Name);
        logDebug('Billing: ' + ocaData.Account__r.BillingStreet + ', '
            + ocaData.Account__r.BillingCity + ', ' + ocaData.Account__r.BillingState
            + ' ' + ocaData.Account__r.BillingPostalCode);
        logDebug('ID_Check_Complete: ' + ocaData.ID_Check_Complete__c
            + ' | Clear_ID_eID_Number: ' + ocaData.Clear_ID_eID_Number__c
            + ' | SoS_Status: ' + ocaData.SoS_Status__c);
        logDebug('─────────────────────────────────');
    }

    // ────────────────────────────────────────────────────────────
    //  Equifax / ID Check (NOT for Paper App)
    // ────────────────────────────────────────────────────────────

    /**
     * @description Executes Equifax Primary Applicant ID Verification for non-Paper App records.
     *              Calls GC_OCA_GlobalCallout.invokePrimaryApplicantIdVerification.
     * @param ocaData The OCA record with related data
     * @param settingMap Map of callout name to metadata settings
     * @param owners List of OCA owners
     */
    private void executeEquifaxIdCheck(
        Online_Credit_Application__c ocaData,
        Map<String, GC_OCA_Callout_Mapping__mdt> settingMap,
        List<Online_Credit_Application_Owner__c> owners
    ) {
        logDebug('── Executing Equifax ID Check (non-Paper App) ──');
        logDebug('Checking settingMap for ID_Check_Complete key ("' + GC_OCA_Utils.ID_Check_Complete + '"): ' + settingMap.keySet());

        if (!settingMap.containsKey(GC_OCA_Utils.ID_Check_Complete)) {
            logWarn('No ID Check callout setting found – skipping Equifax. Keys: ' + settingMap.keySet());
            return;
        }

        GC_OCA_Callout_Mapping__mdt idCheckSetting = settingMap.get(GC_OCA_Utils.ID_Check_Complete);
        logDebug('ID Check setting found: ' + idCheckSetting.Id);

        List<Online_Credit_Application_Owner__c> primaryOwners = filterPrimaryOwners(owners);
        logDebug('Primary owners count: ' + primaryOwners.size());

        if (primaryOwners.isEmpty()) {
            logWarn('No primary owners found – skipping Equifax ID Check');
            return;
        }

        logEquifaxPayload(ocaData, primaryOwners);

        logDebug('Calling invokePrimaryApplicantIdVerification...');
        GC_OCA_GlobalCallout.invokePrimaryApplicantIdVerification(
            ocaData, idCheckSetting, screenComponent, primaryOwners
        );
        logDebug('Equifax ID Check callout completed successfully');

        createCompletedTracker(GC_OCA_Utils.ID_Check_Complete, ocaData.Id);
    }

    /**
     * @description Filters the owner list to primary owners only.
     * @param owners Full list of OCA owners
     * @return List of primary owners only
     */
    private List<Online_Credit_Application_Owner__c> filterPrimaryOwners(List<Online_Credit_Application_Owner__c> owners) {
        List<Online_Credit_Application_Owner__c> primaryOwners = new List<Online_Credit_Application_Owner__c>();
        for (Online_Credit_Application_Owner__c owner : owners) {
            if (owner.Is_Primary__c == true) {
                primaryOwners.add(owner);
            }
        }
        return primaryOwners;
    }

    /**
     * @description Logs the Equifax request payload for debugging.
     * @param ocaData The OCA record
     * @param primaryOwners List of primary OCA owners
     */
    private void logEquifaxPayload(Online_Credit_Application__c ocaData, List<Online_Credit_Application_Owner__c> primaryOwners) {
        logDebug('──── Equifax REQUEST CONTEXT ────');
        logDebug('OCA Id: ' + ocaData.Id + ' | Name: ' + ocaData.Name);
        for (Online_Credit_Application_Owner__c po : primaryOwners) {
            logDebug('  Primary Owner: ' + po.Id + ' | Contact: ' + po.Contact__r.FirstName + ' ' + po.Contact__r.LastName);
        }
        logDebug('─────────────────────────────────');
    }

    // ────────────────────────────────────────────────────────────
    //  Private helpers
    // ────────────────────────────────────────────────────────────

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
     * @description Logs owner details for debugging.
     * @param owners The list of OCA owners to log
     */
    private void logOwners(List<Online_Credit_Application_Owner__c> owners) {
        logDebug('Owners count: ' + owners.size());
        for (Online_Credit_Application_Owner__c o : owners) {
            logDebug('  Owner: ' + o.Id + ' | Primary: ' + o.Is_Primary__c);
        }
    }

    /**
     * @description Re-query the OCA record and owners, then log SOS-related fields.
     * @param ocaRecordId The OCA record Id to verify
     * @param isPaperApp Whether the OCA is a Paper App
     */
    private void logSOSFields(Id ocaRecordId, Boolean isPaperApp) {
        Online_Credit_Application__c oca = [
            SELECT Id,
                   ID_Check_Complete__c,
                   Clear_ID_eID_Number__c,
                   SoS_Status__c
            FROM Online_Credit_Application__c
            WHERE Id = :ocaRecordId
            LIMIT 1
        ];

        logDebug('──── SOS Field Verification (OCA) ────');
        logDebug('ID_Check_Complete: ' + oca.ID_Check_Complete__c
            + ' | Clear_ID_eID_Number: ' + oca.Clear_ID_eID_Number__c
            + ' | SoS_Status: ' + oca.SoS_Status__c);

        List<Online_Credit_Application_Owner__c> owners = [
            SELECT Id, Is_Primary__c, ID_Check_Complete__c,
                   Clear_ID_eID_Number__c, Screening__c, Risk_Inform_Search__c
            FROM Online_Credit_Application_Owner__c
            WHERE Online_Credit_Application__c = :ocaRecordId
            ORDER BY Is_Primary__c DESC
        ];
        for (Online_Credit_Application_Owner__c owner : owners) {
            logDebug('Owner ' + owner.Id + ' (Primary=' + owner.Is_Primary__c + '):'
                + ' ID_Check=' + owner.ID_Check_Complete__c
                + ' | ClearID=' + owner.Clear_ID_eID_Number__c
                + ' | RiskInform=' + owner.Risk_Inform_Search__c);
        }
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
     * @description Finalizer for the SOSQueueable job. Ensures the Blaze
     *              queueable is chained even if the SOS job fails unexpectedly.
     */
    private class SOSFinalizer implements System.Finalizer {
        private Id ocaId;
        private String screenComponent;
        private String countryCode;

        /**
         * @description Constructor
         * @param ocaId The OCA record Id
         * @param screenComponent The screen component name
         * @param countryCode The country code
         */
        public SOSFinalizer(Id ocaId, String screenComponent, String countryCode) {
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
                System.debug(LoggingLevel.DEBUG, 'SOSQueueable completed successfully.');
            } else {
                System.debug(LoggingLevel.ERROR, 'SOSQueueable FAILED. Exception: ' + ctx.getException());
                try {
                    System.enqueueJob(new GC_OCA_BlazeQueueable(ocaId, screenComponent, countryCode));
                    System.debug(LoggingLevel.WARN, 'Chained BlazeQueueable from Finalizer after SOS failure.');
                } catch (Exception ex) {
                    System.debug(LoggingLevel.ERROR, 'Finalizer failed to chain BlazeQueueable: ' + ex.getMessage());
                }
            }
        }
    }
}