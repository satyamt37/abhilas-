public with sharing class GC_CA_CCA_CancelPaymentHandler {
    /**
* @description: Cancels detailed information for the specified account.
* @param req: RestRequest from API endpoint
* @param context: UserContext with authenticated user and account information
* @return: ApiResponse with account details or error
* @example: GC_MCF_API_Utility.ApiResponse response = GC_CA_CCA_CancelPaymentHandler.handle(req, context);
* @author: Sanfiya Begum (Perficient)
* @date: Feb 2026
*/ 
    public static Boolean isAPIRequest = false;
    public static String currentUser;
    public static GC_MCF_API_Utility.ApiResponse handle(RestRequest req, GC_MCF_API_Utility.UserContext context) {
        Map<String, String> params = req.params;
        List<Account> accountList = New List<Account>();
        String accountId = context.accountId;
        String currentUser = context.currentUser.Id;
        String paymentId = context.paymentId;
        GC_MCF_API_Utility.ApiResponse apiResponse;
        try{
            System.debug('paymentId '+paymentId);
            if(!GC_MCF_API_Utility.hasRecordAccess(currentUser, accountId)) {
                return new GC_MCF_API_Utility.ApiResponse(GC_MCF_API_Constants.HTTP_403, GC_MCF_API_Constants.ERROR_SUB_CODE_403_001, GC_MCF_API_Constants.MSG_INSUFFICIENT_ACCESS);
            } else {
                
                accountList = [
                    SELECT Id,Name, AccountSource ,CurrencyIsoCode,AccountNumber,SOURCE__c,CCAN__c
                    FROM Account  WHERE Id = :accountId WITH USER_MODE];
                //string paymentId='paymentId';
                // if(!req.params.containsKey(confirmationNumber)) {
                //     GC_MCF_API_Utility.ApiResponse resp= GC_MCF_API_Utility.buildMissingFieldError(confirmationNumber);
                //     return resp;
                // }
                // else {
                    //confirmationNumber is present but check if it is blank or not...
                    if(String.isBlank(paymentId)) {
                        GC_MCF_API_Utility.ApiResponse blankResponse= GC_MCF_API_Utility.buildInvalidFieldError(paymentId,GC_MCF_API_Constants.MSG_INVALID_CONFIRMATION_NUMBER);
                        return blankResponse;
                    }
                // }
                System.debug('paymentId '+paymentId);
                Map<String, Object> confirmationParams = new Map<String, Object> ();
                confirmationParams.put('confirmationNumber', paymentId);
                System.debug('confirmationParams '+confirmationParams);
                String confirmationParamsString = JSON.serialize(confirmationParams);
                String reqPayLoad = JSON.serialize( new Map<String, Object>{
                    'conformationData' => confirmationParamsString,
                        'accSourceDb' => accountList[0].SOURCE__c
                        });
                Blob reqPayLoadBinaryData = Blob.valueOf(reqPayLoad);
                
                //Step - 1 Encode Data
                String reqPayLoadEncodedData = EncodingUtil.base64Encode(reqPayLoadBinaryData);
                
                
                //Step - 2: Encrypt the encoded data	
                String reqPayLoadEncryptedString = MCF_EncryptionUtility.getsignedEncryption(reqPayLoadEncodedData);
                
                //Step - 3 pass the encryped data from step 2
                System.debug('req++++++ '+req);
                GC_CA_Web_CancelPayment.WebResponse webResp = GC_CA_PaymentHistoryController.cancelScheduledPayment(reqPayLoadEncryptedString);   
                System.debug('webResp '+webResp); 
                //System.debug('req++++++ '+req);
                if(webResp.isSuccess){
                    Map<String, Object> responseWrapper = new Map<String, Object>{};
                        apiResponse = new GC_MCF_API_Utility.ApiResponse(responseWrapper);
                    apiResponse.statusCode = GC_MCF_API_Constants.HTTP_204;
                }
                System.enqueueJob(
                    new GC_CA_CatCentralIntegrationLogsQueueable(
                        'CancelScheduledPayment','GC_CA_CCA_CancelPaymentHandler',req.httpMethod,req.requestURI,accountId, null,'Cat Central',null,JSON.serialize(req.requestURI),JSON.serialize(webResp),null,webResp.isSuccess,webResp.message
                    ));
                return apiResponse;
            } 
        }catch (Exception e) {
            new GC_CA_CatCentralIntegrationLogsQueueable(
                'CancelScheduledPayment','GC_CA_CCA_CancelPaymentHandler',req.httpMethod,req.requestURI,accountId, null,'Cat Central',null,JSON.serialize(req.requestURI),null,null,false,e,e.getMessage()
            );
            return new GC_MCF_API_Utility.ApiResponse(GC_MCF_API_Constants.HTTP_500, GC_MCF_API_Constants.ERROR_SUB_CODE_500_001, GC_MCF_API_Constants.MSG_UNCAUGHT_ERROR);
        }
        
    }
    
    
}