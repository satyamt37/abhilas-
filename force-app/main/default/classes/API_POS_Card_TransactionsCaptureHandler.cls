/**
* @description       : 
* @author            : ChangeMeIn@UserSettingsUnder.SFDoc
* @group             : 
* @last modified on  : 30-05-2024
* @last modified by  : Sanfiya Begum
**/
public with sharing class API_POS_Card_TransactionsCaptureHandler extends API_POS_AbstractHandler {   
    /**
* This method handles the dealer and commerce transaction capture
*
* @param req - The REST request object containing the request parameters.
* @param rsp - The REST response object to send the response to the client.
*/
    
    public static list<POS_Transaction_Details__c> posTransactionDetails;
    public static list<POS_Transaction_Details__c> posTransactionDetailsStatusList;
    public static list<Dealer_Location__c> dealerLocationList;
    public static Request reqst;
    public static RestRequest restreqst;
    public static RestResponse resp;
    
    
    public static void handleDealerRequest(RestRequest req, RestResponse rsp) {
        try {
            resp = rsp;
            restreqst = req;
            API_POS_Utility.getApiInfo(req.requestURI);
            
            API_POS_AbstractHandler.handle(req,rsp);
            if(API_POS_AbstractHandler.err != null){
                System.enqueueJob(new IntegrationLogQueueable(req,rsp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'validation error'));
                return;
            }
            if(API_POS_Utility.IS_CARD_DEALER){
                reqst = API_POS_AbstractHandler.requestTyped;
                CardCommonValidations();
                if(resp.responseBody != null){
                    return;
                }
                cardDealerValidations();
                if(resp.responseBody != null){
                    return;
                }
                updateTransactionDetailRecord();
                
                
            }
            if(API_POS_Utility.IS_CARD_COMMERCE){
                reqst = API_POS_AbstractHandler.requestTyped;
                CardCommonValidations();
                if(resp.responseBody != null){
                    return;
                }
                // CardCommerceValidations(); 
                // if(resp.responseBody != null){
                //     return;
                // }
                updateTransactionDetailRecord();
                
            }
            
            
        }
        catch (exception e) {
            rsp.statusCode = 400;
            rsp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateErrorResponse(''));
            System.enqueueJob(new IntegrationLogQueueable(req,rsp,e,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'exception occured'));
            return;
        }
    }
    public static void CardCommonValidations()
    {
        posTransactionDetails = [Select Id, Name, Batch_Status__c,Transaction_Status__c,Dealer_Invoice_Number__c,
                                 Dealer_Code__c,Dealer_Name__c,Transacting_Account_Name__c,Transacting_Account_Number__c
                                 FROM POS_Transaction_Details__c  WHERE Id =:reqst.posTransactionId WITH USER_MODE];
        // System.debug('inside method 2 '+posTransactionDetails);
        if (posTransactionDetails.isEmpty()) {
            resp.statusCode = 400;
            resp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateErrorResponse('posTransactionId'));
            System.enqueueJob(new IntegrationLogQueueable(restreqst,resp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'posTransactionDetailId not found'));
            return;
        }
        else
        {
            if(posTransactionDetails[0].Batch_Status__c != null){
                resp.statusCode = 400;
                if(API_POS_Utility.IS_CARD_COMMERCE){
                    resp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateCustomMessage('TrxStatus',posTransactionDetails[0].Batch_Status__c.deleteWhitespace()));
                }
                else {
                    if(API_POS_Utility.IS_CARD_DEALER){
                        resp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateCustomMessage('authStatus',posTransactionDetails[0].Batch_Status__c.deleteWhitespace()));
                        
                    }
                }
                System.enqueueJob(new IntegrationLogQueueable(restreqst,resp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'Batch Status is not equal to null'));
                return;
                
            }
            else{
                if(posTransactionDetails[0].Transaction_Status__c != API_POS_Constants.OPEN_AUTH){
                    
                    resp.statusCode = 400;
                    System.enqueueJob(new IntegrationLogQueueable(restreqst,resp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'Transaction status is not equal to open auth'));
                    if(API_POS_Utility.IS_CARD_COMMERCE){
                        resp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateCustomMessage('TrxStatus',posTransactionDetails[0].Transaction_Status__c.deleteWhitespace()));
                    }
                    else {
                        if(API_POS_Utility.IS_CARD_DEALER){
                            resp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateCustomMessage('authStatus',posTransactionDetails[0].Transaction_Status__c.deleteWhitespace()));
                            
                        }
                    }
                    return;
                }
            }
            
        }
    }
    public static void CardDealerValidations()
    {
        dealerLocationList = [SELECT 
                              Id, Name,Dealer_Name__c, Dealer_Code__c
                              FROM Dealer_Location__c 
                              WHERE Id =:reqst.dealerLocationId
                              AND Dealer_Name__c =:posTransactionDetails[0].Dealer_Name__c
                              AND Dealer_Code__c =:posTransactionDetails[0].Dealer_Code__c 
                              WITH USER_MODE 
                              LIMIT 1];
        if (dealerLocationList.isEmpty()) {
            resp.statusCode = 400;
            resp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateErrorResponse('dealerLocationId'));
            System.enqueueJob(new IntegrationLogQueueable(restreqst,resp,null,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'dealerLocationId not found'));
            return;
        }
    }
    public static void CardCommerceValidations()
    {
    }
    public static void updateTransactionDetailRecord()
    {
        try{
            posTransactionDetails[0].Transaction_Status__c = API_POS_Constants.APPROVED;
            posTransactionDetails[0].Batch_Status__c =  API_POS_AbstractHandler.getValueFromApiEnumToSFValueMap('Batch_Status_Pending_Capture').SF_Value__c;
            if(API_POS_Utility.IS_CARD_COMMERCE){
                if(reqst.dealerDocumentNumber == null||reqst.dealerDocumentNumber=='')
                {
                    posTransactionDetails[0].Dealer_Invoice_Number__c=posTransactionDetails[0].Dealer_Invoice_Number__c;
                }
                else{
                    posTransactionDetails[0].Dealer_Invoice_Number__c=reqst.dealerDocumentNumber;
                }
            }
            SObjectAccessDecision updateOrder = Security.stripInaccessible(AccessType.UPDATABLE, posTransactionDetails);
            update updateOrder.getRecords();
            API_POS_Utility.Response response=new API_POS_Utility.Response(
                posTransactionDetails[0].Id,
                posTransactionDetails[0].Name,
                API_POS_AbstractHandler.getValueFromApiEnumToSFValueMap('Batch_Status_Pending_Capture').API_Enum_Value__c
            );
            resp.statusCode = 200;
            resp.responseBody = API_POS_Utility.serializeJson(response); 
            System.enqueueJob(new IntegrationLogQueueable(restreqst,resp,null,true,API_POS_Utility.Source,API_POS_Utility.trackingId,''));
            return;
            
        }
        catch(Exception e){
            System.enqueueJob(new IntegrationLogQueueable(restreqst,resp,e,false,API_POS_Utility.Source,API_POS_Utility.trackingId,'exception occured'));
            System.debug('***Message: ' + e.getMessage());    
            System.debug('***Cause: ' + e.getCause());    
            System.debug('****Line number: ' + e.getLineNumber());    
            System.debug('****Stack trace: ' + e.getStackTraceString());
        }
    }
    
}