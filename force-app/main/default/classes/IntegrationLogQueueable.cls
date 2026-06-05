/***
 * class to Integration logs where do not use middleware, where either SFDC is the source system or we directly do outbound call to endpoints without middleware
 * Version V1
 * May-1-2024 
 * Shankar Vuppula 
 */ 

public with sharing class IntegrationLogQueueable implements Queueable {
    public RestRequest  requestObj;
    public RestResponse responseObj;
    public exception exObj;
    public boolean isSuccess;
    public String Source;
    public string trackingId;
    public string validationError;
    public final string IS_SUCCESS = 'SUCCESS';
    public final string IS_FAILURE = 'FAILURE';
    public final string EXCEPTION_ERR = 'EXCEPTION';
    public Boolean posTrxIdExist = false;
    public String posTrxId;
    
    
    /*
     * Constructor to load the intial values needed to create Integration Log
     * Params
     * requestObj - RestRequest of the request
     * responseObj - RestResponse of the Request
     * errorObj - Any exception occured during the process, send exception object
     * isSuccess - If the inetgeration call is success or any failure due to validations or exceptions
     * Source - Source system of the Inbound/ outbound call
     * trackingId - trackingId that you are using to send external systems to track the exact record 
     * validationError - Any meaningful message that you want to write for easy debugging looking at the record
     */ 
  
     public IntegrationLogQueueable(RestRequest  requestObj ,RestResponse responseObj, exception errorObj,boolean isSuccess,String Source,string trackingId,string validationError ) {
        this.requestObj = requestObj;
        this.responseObj = responseObj;
        this.exObj = errorObj;
        this.isSuccess = isSuccess;
        this.Source = Source;
        this.trackingId = trackingId;
        this.validationError = validationError;
    }   

    public IntegrationLogQueueable(RestRequest  requestObj ,RestResponse responseObj, exception errorObj,boolean isSuccess,String Source,string trackingId,string validationError, String posTrxId ) {
        this.requestObj = requestObj;
        this.responseObj = responseObj;
        this.exObj = errorObj;
        this.isSuccess = isSuccess;
        this.Source = Source;
        this.trackingId = trackingId;
        this.validationError = validationError;
        this.posTrxIdExist = String.isNotEmpty(posTrxId) ? true : false;
        System.debug('posTrxId +++ '+posTrxId);
        this.posTrxId = String.isNotEmpty(posTrxId) ? posTrxId : '';
    }
    
    
    public void execute(QueueableContext context) {
        Integration_Logs__c eventLog = createEventLog();
    }
    
    /*
     * create InetgerationLog record 
     */ 
    public Integration_Logs__c createEventLog(){
        try{
            Integration_Logs__c eventLog = new Integration_Logs__c();
            //60308 - Populating Cat Card POS RecordType for Integration Log. Also populating Endpoint.
            Id catCardPOSRecTypeId = Schema.SObjectType.Integration_Logs__c.getRecordTypeInfosByDeveloperName().get('Point_of_Sale').getRecordTypeId();
            eventLog.recordTypeId = catCardPOSRecTypeId;
            //populating endpoint
            eventLog.Endpoint__c = requestObj.requestURI;

            eventLog.Status__c = isSuccess ? IS_SUCCESS : IS_FAILURE;
            eventLog.Source__c = Source;  
            eventLog.TrackingId__c = trackingId; //requestObj.headers.get('X-Cat-API-Tracking-Id');
            Map<String, Object> requestObject = new Map<String, Object>();
            Map<String, Object> responseObject = new Map<String, Object>();
            try{
                if(requestObj.httpMethod == 'GET'){
                    requestObject = requestObj.params;
                }else{
                    requestObject = (Map<String, Object>) JSON.deserializeUntyped(requestObj.requestBody.toString());
                }
                
            }catch(exception e){
                string Req = requestObj.toString();
                Req = Req + '**req body**'+ String.valueOf(requestObj.requestBody);
                eventLog.Request__c = Req;
                //eventLog.Request__c = eventLog.Request__c + '**req body**'+ requestObj.requestBody.toString();
                system.debug('**e**'+e.getStackTraceString());
            }
            try{
                responseObject = (Map<String, Object>) JSON.deserializeUntyped(responseObj.responseBody.toString());
            }catch(exception e){
                system.debug('**e**'+e.getStackTraceString());
            }
            String exceptionString = '';
            if( this.exObj != null){
                system.debug('*** this.exObj**'+ this.exObj.getMessage() + '##' + this.exObj.getCause() + '##' + this.exObj.getLineNumber() + '##' + this.exObj.getStackTraceString());
               exceptionString =   'Message: ' + this.exObj.getMessage() + ' Cause: ' + this.exObj.getCause() + ' At Line #:' + this.exObj.getLineNumber() + ' Stack Trace: ' + this.exObj.getStackTraceString();
            }
            String requestring = JSON.serializePretty(requestObject, true);
            String responseString = JSON.serializePretty(responseObject, true);

            //60308 - this would be populated from either: accountId or Number or Name or dealerLocationId. 
            //This will help to quickly find all API interactions for a specific account or dealer location regardless of the type of the api or which system originated it.
            eventLog.Search_Identifier__c = populateAccountIdentifier(requestObject);
            
            eventLog.Request__c =  (!String.isBlank(requestring) && requestring.length() > 131070) ? requestring.abbreviate(131070) : requestring ;
            eventLog.Response__c = (!String.isBlank(responseString) && responseString.length() > 131070) ? responseString.abbreviate(131070) : responseString ;
            eventLog.Exception_Message__c = (!String.isBlank(exceptionString) && exceptionString.length() > 131070) ? exceptionString.abbreviate(131070) : exceptionString ;
            eventLog.Validation_Reason__c = (!String.isBlank(validationError) && validationError.length() > 254) ? exceptionString.abbreviate(254) : validationError ;
            if(posTrxIdExist) {
                eventLog.POS_Transaction_Detail__c = String.isNotEmpty(posTrxId) ? posTrxId :getPOSTransactionDetail(this.requestObj);
            }
            System.debug('**eventLog **'+eventLog);
            insert eventLog;
            return eventLog;
        }catch(exception ex){
           System.debug('**Exception **'+ex.getMessage());
            System.debug('Message: ' + ex.getMessage());    
            System.debug('Cause: ' + ex.getCause());    
            System.debug('Line number: ' + ex.getLineNumber());    
            System.debug('Stack trace: ' + ex.getStackTraceString());
            Integration_Logs__c errLog = new Integration_Logs__c();
            errLog.Status__c = isSuccess ? IS_SUCCESS : IS_FAILURE;
            errLog.TrackingId__c = trackingId; 
            errLog.Source__c = Source;
            errLog.Status_Message__c = EXCEPTION_ERR;
            errLog.Exception_Message__c = ex.getMessage() + ex.getLineNumber() +  ex.getStackTraceString(); 
            insert errLog;
            return errLog;
        }
        
    }

    public String populateAccountIdentifier(Map<String, Object> requestPayload) {
        String accountIdentifier = '';
        
        // Check for accountId first (most common in Salesforce)
        if (requestPayload.containsKey('accountId') && requestPayload.get('accountId') != null) {
            accountIdentifier = (String)requestPayload.get('accountId');
        }
        // Check for accountNumber if accountId is not present
        else if (requestPayload.containsKey('accountNumber') && requestPayload.get('accountNumber') != null) {
            accountIdentifier = (String)requestPayload.get('accountNumber');
        }
        // Check for accountRowId if neither accountId nor accountNumber is present
        else if (requestPayload.containsKey('accountRowId') && requestPayload.get('accountRowId') != null) {
            accountIdentifier = (String)requestPayload.get('accountRowId');
        }
        // If no direct account identifier is found, try to use dealerLocationId as fallback
        else if (requestPayload.containsKey('dealerLocationId') && requestPayload.get('dealerLocationId') != null) {
            accountIdentifier = (String)requestPayload.get('dealerLocationId');
        }
        // If no identifier is found, store accountName if available
        else if (requestPayload.containsKey('accountName') && requestPayload.get('accountName') != null) {
            accountIdentifier = (String)requestPayload.get('accountName');
        } else {
            accountIdentifier = '';
        }
        return accountIdentifier;
    }

    public String getPOSTransactionDetail(RestRequest requestObj) {
        try{
            Blob trxDetail = requestObj.requestBody;
            String bodyString = trxDetail.toString();
            Map<String, Object> bodyMap = (Map<String, Object>) JSON.deserializeUntyped(bodyString);
			String posTrxId = (String) bodyMap.get('posTransactionId');
            return String.isNotEmpty(posTrxId) ? posTrxId : '';

        }catch(Exception e){
            System.debug('Exception Message: '+ e.getMessage());
            return null;
        }
    }
    
    
    
    /* public void createEventLogAttachment(Integration_Logs__c eventLog,string reqStrMessage,string rawStrResponse){
        list<ContentVersion> contVersionList = new list<ContentVersion>();
        //string reqStrMessage = API_POS_Utility.serializeStrJson(reqMessage);
        //string rawStrResponse = API_POS_Utility.serializeStrJson(rawResponse);
        system.debug('**reqStrMessage**'+reqStrMessage);
        system.debug('**rawStrResponse**'+rawStrResponse);
        ContentVersion CV = new ContentVersion();
        CV.contentLocation = 'S';
        if(string.isNotBlank(reqStrMessage))
        CV.VersionData = BLOB.valueOf(reqStrMessage);
        else
        CV.VersionData = BLOB.valueOf('Empty Request Message');
        CV.Title = 'API_POS_Request_'+eventLog.Id;
        CV.PathOnClient = 'API_POS_Request_'+eventLog.Id+'.txt';
        contVersionList.add(CV);
        
        ContentVersion CV1 = new ContentVersion();
        CV1.contentLocation = 'S';
        if(string.isNotBlank(rawStrResponse))
        CV1.VersionData = BLOB.valueOf(rawStrResponse);
        else
        CV1.VersionData = BLOB.valueOf('Empty Raw Response');
        CV1.Title = 'API_POS_Response_'+eventLog.Id;
        CV1.PathOnClient = 'API_POS_Response_'+eventLog.Id+'.txt';
        contVersionList.add(CV1);
        insert contVersionList;
        
        list<ContentDocumentLink> cdList = new list<ContentDocumentLink>();
        ContentDocumentLink cd = new ContentDocumentLink();
        cd.ContentDocumentId = [select Id,ContentDocumentId From ContentVersion where Id =: cv.Id].ContentDocumentId;
        cd.LinkedEntityId = eventLog.Id;
        cd.ShareType = 'V';
        cdList.add(cd);
        
        ContentDocumentLink cd1 = new ContentDocumentLink();
        cd1.ContentDocumentId = [select Id,ContentDocumentId From ContentVersion where Id =: cv1.Id].ContentDocumentId;
        cd1.LinkedEntityId = eventLog.Id;
        cd1.ShareType = 'V';
        cdList.add(cd1);
        insert cdList;
        }*/
}