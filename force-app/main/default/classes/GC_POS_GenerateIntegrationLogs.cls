/*
 *  Created By      :   Anupam Shrivastava
 *  Created Date    :   2025-10-15
 *  @description    :   This class generates integration logs for the POS transactions
 ******************************************************************************
 * Date             Developer                               Description       
 ******************************************************************************
 * 2025-10-15     CAT FI Perficient ( Anupam Shrivastava)       Initial Creation
 */
public with sharing class GC_POS_GenerateIntegrationLogs {
    
    private static final String STATUS_SUCCESS = 'SUCCESS';
    private static final String STATUS_FAILURE = 'FAILURE';
    private static final String POS_RECORD_TYPE = 'Point_of_Sale';
    private static String SOURCE = 'POS';
    public static List<Integration_Logs__c> logsToBeInserted = new List<Integration_Logs__c>();

    //US- This method is developed as we require to display Integration Log number immediately after the callout execution.
    public static void generateIntegrationLog(String source, String statusMessage, String message, String posTRXId, Boolean isSuccess, String endPoint) {
        if (String.isBlank(source) || String.isBlank(posTRXId)) {
            throw new IntegrationLogException(System.Label.gc_CPC_POS_TransactionIdRequired);
        }

        Id posRecordTypeId = Schema.SObjectType.Integration_Logs__c
            .getRecordTypeInfosByDeveloperName()
            .get(POS_RECORD_TYPE)
            .getRecordTypeId();

        if (posRecordTypeId == null) {
            throw new IntegrationLogException(System.Label.gc_CPC_POS_RecordTypeNotFound);
        }

        try {
            Integration_Logs__c log = new Integration_Logs__c(
            Source__c = source,
            Status_Message__c = statusMessage,
            Exception_Message__c = message,
            POS_Transaction_Detail__c = posTRXId,
            Status__c = isSuccess ? STATUS_SUCCESS : STATUS_FAILURE,
            RecordTypeId = posRecordTypeId,
            Endpoint__c = endPoint
        );
            IntegrationLogHelper obj = new IntegrationLogHelper();
            obj.insertLogInSystemMode(log);
        } catch (Exception ex) {
            System.debug('**Exception **'+ex.getMessage());
            System.debug('Message: ' + ex.getMessage());    
            System.debug('Cause: ' + ex.getCause());    
            System.debug('Line number: ' + ex.getLineNumber());    
            System.debug('Stack trace: ' + ex.getStackTraceString());
            Integration_Logs__c errLog = new Integration_Logs__c();
            errLog.Status__c = isSuccess ? STATUS_SUCCESS : STATUS_FAILURE;
            errLog.Source__c = Source;
            errLog.Status_Message__c = STATUS_FAILURE;
            errLog.Exception_Message__c = ex.getMessage() + ex.getLineNumber() +  ex.getStackTraceString(); 
            IntegrationLogHelper obj = new IntegrationLogHelper();
            obj.insertLogInSystemMode(errLog);
        }
    }

    //this method is used to generate the integration log record to insert later and prevent the callout error
    public static Integration_Logs__c generateIntegrationLogsForLaterInsertion(String source, String statusMessage, String message, String posTRXId, Boolean isSuccess, String endPoint) {
        Integration_Logs__c log = new Integration_Logs__c(
            Source__c = source,
            Status_Message__c = statusMessage,
            Exception_Message__c = message,
            POS_Transaction_Detail__c = posTRXId,
            Status__c = isSuccess ? STATUS_SUCCESS : STATUS_FAILURE,
            RecordTypeId = Schema.SObjectType.Integration_Logs__c.getRecordTypeInfosByDeveloperName().get(POS_RECORD_TYPE).getRecordTypeId(),
            Endpoint__c = endPoint
        );
        return log;
    }

    //this method is used to insert the logs asynchronously
    public static void insertLogsAsync() {
        if(!logsToBeInserted.isEmpty()) {
            try {
                IntegrationLogHelper obj = new IntegrationLogHelper();
                obj.insertLogInSystemMode(logsToBeInserted);
            }catch(Exception ex) {
                System.debug('**Exception **'+ex.getMessage());
                System.debug('Message: ' + ex.getMessage());    
                System.debug('Cause: ' + ex.getCause());    
                System.debug('Line number: ' + ex.getLineNumber());    
                System.debug('Stack trace: ' + ex.getStackTraceString());
                Integration_Logs__c errLog = new Integration_Logs__c();
                errLog.Source__c = SOURCE;
                errLog.Status_Message__c = STATUS_FAILURE;
                errLog.Exception_Message__c = ex.getMessage() + ex.getLineNumber() +  ex.getStackTraceString(); 
                IntegrationLogHelper obj = new IntegrationLogHelper();
                obj.insertLogInSystemMode(errLog);
            }
        }
    }

    // //US- This method is developed as we require to display Integration Log number immediately after the callout execution.
    // public static void generateIntegrationLogAPI(RestRequest requestObj, RestResponse responseObj, String source, String statusMessage, String message, String posTRXId, Boolean isSuccess, String endPoint) {
    //     if (String.isBlank(source) || String.isBlank(posTRXId)) {
    //         throw new IntegrationLogException(System.Label.gc_CPC_POS_TransactionIdRequired);
    //     }

    //     Id posRecordTypeId = Schema.SObjectType.Integration_Logs__c
    //         .getRecordTypeInfosByDeveloperName()
    //         .get(POS_RECORD_TYPE)
    //         .getRecordTypeId();

    //     if (posRecordTypeId == null) {
    //         throw new IntegrationLogException(System.Label.gc_CPC_POS_RecordTypeNotFound);
    //     }

    //     Map<String, Object> requestObject = new Map<String, Object>();
    //         Map<String, Object> responseObject = new Map<String, Object>();
    //         try{
    //             if(requestObj.httpMethod == 'GET'){
    //                 requestObject = requestObj.params;
    //             }else{
    //                 requestObject = (Map<String, Object>) JSON.deserializeUntyped(requestObj.requestBody.toString());
    //             }
                
    //         }catch(exception e){
    //             string Req = requestObj.toString();
    //             Req = Req + '**req body**'+ String.valueOf(requestObj.requestBody);
    //             // eventLog.Request__c = Req;
    //             //eventLog.Request__c = eventLog.Request__c + '**req body**'+ requestObj.requestBody.toString();
    //             system.debug('**e**'+e.getStackTraceString());
    //         }
    //         try{
    //             responseObject = (Map<String, Object>) JSON.deserializeUntyped(responseObj.responseBody.toString());
    //         }catch(exception e){
    //             system.debug('**e**'+e.getStackTraceString());
    //         }
    //         String requestring = JSON.serializePretty(requestObject, true);
    //         String responseString = JSON.serializePretty(responseObject, true);


    //     try {
    //         Integration_Logs__c log = new Integration_Logs__c(
    //         Source__c = source,
    //         Status_Message__c = statusMessage,
    //         Exception_Message__c = message,
    //         POS_Transaction_Detail__c = posTRXId,
    //         Status__c = isSuccess ? STATUS_SUCCESS : STATUS_FAILURE,
    //         RecordTypeId = posRecordTypeId,
    //         Endpoint__c = endPoint,
    //         Request__c =  (!String.isBlank(requestring) && requestring.length() > 131070) ? requestring.abbreviate(131070) : requestring,
    //         Response__c = (!String.isBlank(responseString) && responseString.length() > 131070) ? responseString.abbreviate(131070) : responseString
    //     );
    //         IntegrationLogHelper obj = new IntegrationLogHelper();
    //         obj.insertLogInSystemMode(log);
    //     } catch (Exception ex) {
    //         System.debug('**Exception **'+ex.getMessage());
    //         System.debug('Message: ' + ex.getMessage());    
    //         System.debug('Cause: ' + ex.getCause());    
    //         System.debug('Line number: ' + ex.getLineNumber());    
    //         System.debug('Stack trace: ' + ex.getStackTraceString());
    //         Integration_Logs__c errLog = new Integration_Logs__c();
    //         errLog.Status__c = isSuccess ? STATUS_SUCCESS : STATUS_FAILURE;
    //         errLog.Source__c = Source;
    //         errLog.Status_Message__c = STATUS_FAILURE;
    //         errLog.Exception_Message__c = ex.getMessage() + ex.getLineNumber() +  ex.getStackTraceString(); 
    //         IntegrationLogHelper obj = new IntegrationLogHelper();
    //         obj.insertLogInSystemMode(errLog);
    //     }
    // }

    //Using without sharing as current user may not have access to Integration Log object or POS Transaction object
    private without sharing class IntegrationLogHelper {
        public void insertLogInSystemMode(Integration_Logs__c log) {
            System.debug('logs '+log);
            Database.SaveResult[] results = Database.insert(new List<Integration_Logs__c>{log}, AccessLevel.SYSTEM_MODE);
            System.debug('results >>'+results);
            if (!results[0].isSuccess()) {
                for(Database.Error err : results[0].getErrors()) {
                    System.debug('Error: ' + err.getMessage());
                    System.debug('Fields: ' + err.getFields());
                    System.debug('Status: ' + err.getStatusCode());
                }
            }                
        }
        public void insertLogInSystemMode(List<Integration_Logs__c> logs) {
            System.debug('logs '+logs);
            // insert logs;
            Database.SaveResult[] results = Database.insert(logs, AccessLevel.SYSTEM_MODE);
            System.debug('results >>'+results);
            if (!results[0].isSuccess()) {
                for(Database.Error err : results[0].getErrors()) {
                    System.debug('Error: ' + err.getMessage());
                    System.debug('Fields: ' + err.getFields());
                    System.debug('Status: ' + err.getStatusCode());
                }
            }
        }
    }

    public class IntegrationLogException extends Exception {}
}