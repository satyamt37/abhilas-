/**
 * Owner        : Anupam Shrivastava
 * @description : Queueable class to create Integration_Logs__c records for
 *                Cat Central Account Management related integrations.
 *                This is intended for use by the GC_CA_CCA_* handler classes
 *                that call downstream Cat Central / payment / invoice APIs.
 */
public with sharing class GC_CA_CatCentralIntegrationLogsQueueable implements Queueable {

    // Core context
    public final String apiName;
    public final String handlerName;
    public final String httpMethod;
    public final String endpoint;
    public final String accountId;
    public final String paymentId;
    public final String sourceSystem;
    public final String trackingId;
    public final String message;

    // Payloads and diagnostics
    public final String requestBodyJson;
    public final String responseBodyJson;
    public final String validationError;
    public final Boolean isSuccess;
    public final Exception exObj;

    // Status helpers
    public final String IS_SUCCESS  = 'SUCCESS';
    public final String IS_FAILURE  = 'FAILURE';
    public final String EXCEPTION_ERR = 'EXCEPTION';

    /**
     * @description Full constructor capturing all useful context for logging.
     * @param apiName         Logical API name (e.g., 'GetBankAccounts')
     * @param handlerName     Calling handler class (e.g., 'GC_CA_CCA_BankAccountsHandler')
     * @param httpMethod      HTTP method used in downstream callout
     * @param endpoint        Downstream endpoint URL
     * @param accountId       Related Account Id (if any)
     * @param paymentId       Related payment identifier (if any)
     * @param sourceSystem    Source system identifier (defaults to 'CAT_CENTRAL' if blank)
     * @param trackingId      Optional tracking id
     * @param requestBodyJson Serialized request body sent to downstream system
     * @param responseBodyJson Serialized response body received from downstream system
     * @param validationError Any validation / business message to help debugging
     * @param isSuccess       True if integration considered successful
     * @param exObj           Exception encountered during processing (if any)
     */
    public GC_CA_CatCentralIntegrationLogsQueueable(
        String apiName,
        String handlerName,
        String httpMethod,
        String endpoint,
        String accountId,
        String paymentId,
        String sourceSystem,
        String trackingId,
        String requestBodyJson,
        String responseBodyJson,
        String validationError,
        Boolean isSuccess,
        Exception exObj,
        String message
    ) {
        this.apiName         = apiName;
        this.handlerName     = handlerName;
        this.httpMethod      = httpMethod;
        this.endpoint        = endpoint;
        this.accountId       = accountId;
        this.paymentId       = paymentId;
        this.sourceSystem    = sourceSystem;
        this.trackingId      = trackingId;
        this.requestBodyJson  = requestBodyJson;
        this.responseBodyJson = responseBodyJson;
        this.validationError  = validationError;
        this.isSuccess        = isSuccess;
        this.exObj            = exObj;
        this.message          = message;
    }

    /**
     * @description Convenience constructor without exception.
     */
    public GC_CA_CatCentralIntegrationLogsQueueable(
        String apiName,
        String handlerName,
        String httpMethod,
        String endpoint,
        String accountId,
        String paymentId,
        String sourceSystem,
        String trackingId,
        String requestBodyJson,
        String responseBodyJson,
        String validationError,
        Boolean isSuccess,
        String message
    ) {
        this(
            apiName,
            handlerName,
            httpMethod,
            endpoint,
            accountId,
            paymentId,
            sourceSystem,
            trackingId,
            requestBodyJson,
            responseBodyJson,
            validationError,
            isSuccess,
            null,
            message
        );
    }

    public void execute(QueueableContext context) {
        createEventLog();
    }

    /**
     * @description Creates an Integration_Logs__c record for the Cat Central call.
     */
    public Integration_Logs__c createEventLog() {
        try {
            Integration_Logs__c eventLog = new Integration_Logs__c();

            try {
                Map<String, Schema.RecordTypeInfo> rtInfos =
                    Schema.SObjectType.Integration_Logs__c.getRecordTypeInfosByDeveloperName();
                if (rtInfos != null && rtInfos.containsKey('Cat_Central')) {
                    eventLog.RecordTypeId =
                        rtInfos.get('Cat_Central').getRecordTypeId();
                }
            } catch (Exception ignoreRtEx) {
                // Safe to ignore; logging will proceed without a specific record type.
            }

            eventLog.Endpoint__c = endpoint;
            eventLog.Status__c   = (isSuccess == true) ? IS_SUCCESS : IS_FAILURE;
            eventLog.Source__c   = String.isBlank(sourceSystem) ? 'CAT_CENTRAL' : sourceSystem;
            eventLog.TrackingId__c = trackingId;

            

            String searchIdentifier = '';
            if (!String.isBlank(accountId)) {
                searchIdentifier = accountId;
            } else if (!String.isBlank(paymentId)) {
                searchIdentifier = paymentId;
            }
            eventLog.Search_Identifier__c = searchIdentifier;

            String exceptionString = '';
            if (exObj != null) {
                exceptionString =
                    'Message: ' + exObj.getMessage() +
                    ' Cause: '   + String.valueOf(exObj.getCause()) +
                    ' At Line #: ' + String.valueOf(exObj.getLineNumber()) +
                    ' Stack Trace: ' + exObj.getStackTraceString();
            }

            String reqString  = requestBodyJson;
            String respString = responseBodyJson;

            if (!String.isBlank(reqString) && reqString.length() > 131070) {
                reqString = reqString.abbreviate(131070);
            }
            if (!String.isBlank(respString) && respString.length() > 131070) {
                respString = respString.abbreviate(131070);
            }
            if (!String.isBlank(exceptionString) && exceptionString.length() > 131070) {
                exceptionString = exceptionString.abbreviate(131070);
            }


            eventLog.Request__c          = reqString;
            eventLog.Response__c         = respString;
            eventLog.Exception_Message__c = exceptionString;
            eventLog.Validation_Reason__c = message;

            insert eventLog;
            return eventLog;
        } catch (Exception ex) {
            Integration_Logs__c errLog = new Integration_Logs__c();
            errLog.Status__c = (isSuccess == true) ? IS_SUCCESS : IS_FAILURE;
            errLog.TrackingId__c = trackingId;
            errLog.Source__c = String.isBlank(sourceSystem) ? 'CAT_CENTRAL' : sourceSystem;
            errLog.Status_Message__c = EXCEPTION_ERR;
            errLog.Exception_Message__c =
                ex.getMessage() +
                ' Line: ' + String.valueOf(ex.getLineNumber()) +
                ' Stack: ' + ex.getStackTraceString();
            insert errLog;
            return errLog;
        }
    }
}