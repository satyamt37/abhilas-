/*
  Created By      :   Shankar Vuppula
*  Created Date    :   2025-03-01
*  Description     :   Routing class is responsible for PATCH , Depending on Country , will route to TSYS or FISERV systems
* 1) Remove Authorizations, voiding
* 2) Creating New Authorization
*
*/ 

public with sharing class GC_CA_POS_PatchHandler {
    public static string accountCountry; 
    public static boolean isvoided = false;
    public static GC_CA_POS_APIGenericJSON.APIResponse patchRequest(GC_CA_POS_APIGenericJSON.APIRequest jsonRequest) {
        GC_CA_POS_APIGenericJSON.APIResponse response = new GC_CA_POS_APIGenericJSON.APIResponse();
        try {
            // Validate required parameters
            //AuthReverseRequest jsonRequest = (AuthReverseRequest)JSON.deserialize(AuthReverseRequest, AuthReverseRequest.class);
            
            if (jsonRequest == null ) {
                return buildErrorResponse(400, 'Request Body Parameters cannot be null or empty','validation check','',isvoided);
            }
            
            String accountNumber = jsonRequest.accountNumber;
            accountCountry = jsonRequest.accountCountry;
            boolean isSDS = jsonRequest.isSameDaySale ;
            
            if (String.isBlank(accountNumber)) {
                return buildErrorResponse(400, 'Account number is required','validation check','',isvoided);
            }
            //accountCountry fallback value (current user - Portal_Country__c or LocalSideKey) in case of no accountCountry value received from  LWC.
            if (String.isBlank(accountCountry)) {
                accountCountry = GC_Utility.currentUserCountry;
            }
            
            //make sure user has access to the account
            List<Account> lstAccount = [SELECT Id, AccountNumber FROM Account WHERE AccountNumber = :accountNumber and recordtype.Name = 'Commercial Account Type' WITH USER_MODE];            
            
            if((lstAccount == null || lstAccount.isEmpty()) && !isSDS){
                return null;
            } else {
                GC_CA_Country_API_Configuration__mdt countryConfig = API_POS_Utility.getCountryAPIConfigs(accountCountry);
                //57981 - For AU Calling Fiserv - Account Detail Inquiry API for Account details.
                if(countryConfig?.API_Service_Name__c == API_POS_Constants.FISV_SERVICE) {
                    response = getFISERVReversal(jsonRequest);
                } else if(countryConfig?.API_Service_Name__c == API_POS_Constants.TSYS_SERVICE){
                    response = getTSYSPatchCall(jsonRequest);
                    System.debug('37----> '+response);
                }
            }
        }
        catch(exception ex){
            return buildErrorResponse(400, ex.getMessage(),'Exception Occured','',isvoided);
        }
        return response;
    }
    
    private static GC_CA_POS_APIGenericJSON.APIResponse getTSYSPatchCall(GC_CA_POS_APIGenericJSON.APIRequest jsonReq) {
        GC_CA_POS_APIGenericJSON.APIResponse CalloutResponse = new GC_CA_POS_APIGenericJSON.APIResponse();
        GC_CA_POS_APIGenericJSON.APIResponse VoidCalloutResponse = new GC_CA_POS_APIGenericJSON.APIResponse();
        system.debug('**jsonReq***'+jsonReq);
		VoidCalloutResponse = GC_CA_POS_VoidHandler.getTSYSVoidCall(jsonReq);
       
        system.debug('***VoidCalloutResponse***'+VoidCalloutResponse);
        if(!VoidCalloutResponse.isSuccess && VoidCalloutResponse.statusCode != 200){
            return buildErrorResponse(VoidCalloutResponse.statusCode,VoidCalloutResponse.errorMessage,VoidCalloutResponse.CustomErrorMessage,VoidCalloutResponse.apiErrorMessage,isvoided);
        }else if(VoidCalloutResponse.isSuccess && VoidCalloutResponse.statusCode == 200){
            isvoided = true;
            jsonReq.amount = string.isblank(jsonReq.patchAmount) ? jsonReq.amount : jsonReq.patchAmount ; 
            CalloutResponse = GC_CA_POS_AuthHandler.getTSYSAuthCall(jsonReq);
            CalloutResponse.isvoided = isvoided;
            system.debug('***CalloutResponse***'+CalloutResponse);
        }
        
        return CalloutResponse;
    }
    
    /**
     * Making out FISERV call for patch 
     * 
     */ 
    
    private static GC_CA_POS_APIGenericJSON.APIResponse getFISERVReversal(GC_CA_POS_APIGenericJSON.APIRequest jsonReq) {
        GC_CA_POS_APIGenericJSON.APIResponse CalloutResponse = new GC_CA_POS_APIGenericJSON.APIResponse();
        
        
        // STEP1 : Send Void Request first
        GC_CA_Web_Fiserv_GenerateJSON.AuthRevRequestBody reversalReqBody = GC_CA_Web_Fiserv_AuthReversalGeneric.prepareJSON(jsonReq,'E',accountCountry);
       String endpoint  = 'GISDataPower_FPDMiddleware_FISV_Reversal';
        GC_CA_Web_Fiserv_GenerateJSON.WebResponse reversalResponse = GC_CA_Web_Fiserv_AuthReversalGeneric.makeCallout(endpoint,reversalReqBody);
        if(reversalResponse.errorCode != '' && reversalResponse.errorCode != null){
             return buildErrorResponse(400,reversalResponse.message ,'VOID Error',reversalResponse.cause,false);
        }else if(reversalResponse.action != 'A'){
            return buildErrorResponse(400,reversalResponse.message ,'VOID Failed',reversalResponse.reasonDesc,false);
        }else{
            // STEP 2: if void is successfull then do a new authorization 
             isvoided = true;
            String endpointAuth  = 'GISDataPower_FPDMiddleware_FISV_Authorization';
            system.debug('**Before amount update**'+jsonReq.amount);
            jsonReq.amount = string.isblank(jsonReq.patchAmount) ? jsonReq.amount : jsonReq.patchAmount ; 
            system.debug('**after amount update**'+jsonReq.amount);
            GC_CA_Web_Fiserv_GenerateJSON.AuthRevRequestBody authReqBody = GC_CA_Web_Fiserv_AuthReversalGeneric.prepareJSON(jsonReq,'D',accountCountry);
            system.debug('**authReqBody***'+authReqBody);
            GC_CA_Web_Fiserv_GenerateJSON.WebResponse authResponse = GC_CA_Web_Fiserv_AuthReversalGeneric.makeCallout(endpointAuth,authReqBody);
            system.debug('**authResponse***'+authResponse);
            if(authResponse.errorCode != '' && authResponse.errorCode != null){
                return buildErrorResponse(400,authResponse.message ,'AUTH Error',authResponse.cause,true);
            }else{
                // Need to verify here if Action != A then we should consider it as success or failure
                CalloutResponse.isSuccess = true;
                 CalloutResponse.statusCode = 200;
                CalloutResponse.approvalCode = authResponse.authRefNbr;
                CalloutResponse.TransactionDate = authResponse.effDate;
                CalloutResponse.TransactionTime = authResponse.timeVal;
                if(authResponse.action == 'A'){
                    CalloutResponse.statusMsg = API_POS_Constants.APPROVED;
                }else{
                    CalloutResponse.statusMsg = API_POS_Constants.DECLINED;
                }
                 CalloutResponse.isvoided = isvoided;
                CalloutResponse.authId = authResponse.authCode;
            }
            
        }
        
        
        return CalloutResponse;
    }
    
    private static GC_CA_POS_APIGenericJSON.APIResponse buildErrorResponse(Integer statusCode, String errorMessage, String CustomErrorMessage,string apiErrorMessage,boolean isvoided) {
        GC_CA_POS_APIGenericJSON.APIResponse response = new GC_CA_POS_APIGenericJSON.APIResponse();
        response.isSuccess = false;
        response.statusCode = statusCode;
        response.errorMessage = errorMessage;
        response.CustomErrorMessage = CustomErrorMessage;
        response.apiErrorMessage = apiErrorMessage;
        response.isvoided = isvoided;
        return response;
    }
    
}