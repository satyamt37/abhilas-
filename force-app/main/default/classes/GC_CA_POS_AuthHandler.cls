/*
  Created By      :   Shankar Vuppula
*  Created Date    :   2025-03-01
*  Description     :   Routing class is responsible for Authorizations , Depending on Country , will route to TSYS or FISERV systems
*
*/ 

public with sharing class GC_CA_POS_AuthHandler {
    public static string accountCountry;
    public static GC_CA_POS_APIGenericJSON.APIResponse getAuthRequest(GC_CA_POS_APIGenericJSON.APIRequest jsonRequest) {
        GC_CA_POS_APIGenericJSON.APIResponse response = new GC_CA_POS_APIGenericJSON.APIResponse();
        try{
            if (jsonRequest == null ) {
                return buildErrorResponse(400, 'Request Body Parameters cannot be null or empty','validation check','');
            }
            
            String accountNumber = jsonRequest.accountNumber;
            accountCountry = jsonRequest.accountCountry;
            boolean isSDS = false;
            if(jsonRequest.isSameDaySale != null){
                isSDS = jsonRequest.isSameDaySale ;
            }
            if (String.isBlank(accountNumber)) {
                return buildErrorResponse(400, 'Account number is required','validation check','');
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
                System.debug('****ountryConfig?.API_Service_Name__c****'+countryConfig?.API_Service_Name__c);
                if(countryConfig?.API_Service_Name__c == API_POS_Constants.FISV_SERVICE) {
                    System.debug('****41****');
                    response = getFISERVAuth(jsonRequest);
                } else if(countryConfig?.API_Service_Name__c == API_POS_Constants.TSYS_SERVICE){
                    System.debug('****43****');
                    response = getTSYSAuthCall(jsonRequest);
                }
            }
            
        }catch(exception e){
            System.debug('e getErrorLine '+e.getLineNumber());
            System.debug('e getErrorLine '+e.getMessage());
            return buildErrorResponse(400, e.getMessage(),'Exception occured','');
        }
        return response;
    }
    
    // Auth callout to FISERV system
    public static GC_CA_POS_APIGenericJSON.APIResponse getFISERVAuth(GC_CA_POS_APIGenericJSON.APIRequest jsonReq) {
        GC_CA_POS_APIGenericJSON.APIResponse CalloutResponse = new GC_CA_POS_APIGenericJSON.APIResponse();
        GC_CA_Web_Fiserv_GenerateJSON.AuthRevRequestBody reqBody = GC_CA_Web_Fiserv_AuthReversalGeneric.prepareJSON(jsonReq,'D',accountCountry);
        system.debug('***FISV ReqBody***'+reqBody);
        String endpoint  = 'GISDataPower_FPDMiddleware_FISV_Authorization';
        GC_CA_Web_Fiserv_GenerateJSON.WebResponse webResp = GC_CA_Web_Fiserv_AuthReversalGeneric.makeCallout(endpoint,reqBody);
        system.debug('***FISV webResp**'+webResp);
        if(webResp.errorCode != '' && webResp.errorCode != null){
             return buildErrorResponse(400,webResp.message ,'AUTH Error',webResp.cause);
        }
        // Need to check webResp.action, if its NULL, return error response -- DR
        else if(webResp.errorCode == null && webResp.action == null){
            return buildErrorResponse(400,webResp.message ,'AUTH Error',webResp.cause);
        }
        else{
            // Need to verify here if Action != A then we should consider it as success or failure
            CalloutResponse.isSuccess = true;
            CalloutResponse.statusCode = 200;
            CalloutResponse.approvalCode = webResp.authRefNbr;
            CalloutResponse.TransactionDate = webResp.effDate;
            CalloutResponse.TransactionTime = webResp.timeVal;
            if(webResp.action == 'A'){
                CalloutResponse.statusMsg = API_POS_Constants.APPROVED;
            }else{
                CalloutResponse.statusMsg = API_POS_Constants.DECLINED;
            }
            CalloutResponse.authId = webResp.authCode;
        }
        
        return CalloutResponse;
    }
    
        public static GC_CA_POS_APIGenericJSON.APIResponse getTSYSAuthCall(GC_CA_POS_APIGenericJSON.APIRequest jsonReq) {
        //    try {
        GC_CA_Web_TSYS_GenerateJSON.webRequest tsysReq = new GC_CA_Web_TSYS_GenerateJSON.webRequest();
        GC_CA_Web_TSYS_GenerateJSON.WebResponse tsysResponse = new GC_CA_Web_TSYS_GenerateJSON.WebResponse();
        tsysReq.cardNumber = jsonReq.accountNumber;
        tsysReq.transactionId = API_POS_Utility.generateRandomNumber();
        GC_CA_Web_TSYS_GenerateJSON.amount reqAmt = new GC_CA_Web_TSYS_GenerateJSON.amount();
        reqAmt.value = jsonReq.amount;
        reqAmt.currencyv = jsonReq.authorizationCurrency;
        tsysReq.amount = reqAmt;
        tsysReq.authorizationCurrency = jsonReq.authorizationCurrency;
        tsysReq.merchantCategoryCode = jsonReq.merchantCategoryCode;
        tsysReq.typev = API_POS_Constants.PURCHASE;
        GC_CA_Web_TSYS_GenerateJSON.cardExpiration reqCardInfo = new GC_CA_Web_TSYS_GenerateJSON.cardExpiration();
        reqCardInfo.nonExpiring = 'true';
        reqCardInfo.unavailable = 'false';
        reqCardInfo.datev = system.now().addYears(50).format('yyyy-MM-dd');
        tsysReq.cardExpiration = reqCardInfo;
        tsysResponse = GC_CA_Web_RequestAuthByCard.getAuthorizationsByCard(tsysReq);
        GC_CA_POS_APIGenericJSON.APIResponse CalloutResponse = new GC_CA_POS_APIGenericJSON.APIResponse();
        if(tsysResponse.detail != null && tsysResponse.status != null ){
            CalloutResponse.errorMessage = tsysResponse.detail;
            CalloutResponse.isSuccess = false;
            CalloutResponse.statusCode = 400;
            CalloutResponse.apiErrorMessage = tsysResponse.detail;
        }
        else if(tsysResponse.detail == null && tsysResponse.response == null){
            CalloutResponse.errorMessage = tsysResponse.detail;
            CalloutResponse.isSuccess = false;
            CalloutResponse.statusCode = 400;
            
        }else{
            CalloutResponse.isSuccess = true;
            CalloutResponse.statusCode = tsysResponse.status;
            CalloutResponse.approvalCode = tsysResponse.approvalCode;
            CalloutResponse.TransactionDate = system.today().format();
            CalloutResponse.TransactionTime = system.now().format();
            CalloutResponse.statusMsg = tsysResponse.response == API_POS_Constants.APPROVED ? API_POS_Constants.APPROVED : API_POS_Constants.DECLINED;
            CalloutResponse.statusCode = 200;
        }
        /*    system.debug('***tsysResponse**'+tsysResponse);
        return CalloutResponse;
            }
            catch(exception e) {
                System.debug('e getMessage:- '+e.getMessage());
                System.debug('e getLineNumber:- '+e.getLineNumber());
                return null;
            }*/
        //CalloutResponse.response = tsysResponse;
        //CalloutResponse.isSuccess = tsysResponse.isSuccess;
        
        system.debug('***tsysResponse**'+tsysResponse);
        return CalloutResponse;
        
    }
    
    
    private static GC_CA_POS_APIGenericJSON.APIResponse buildErrorResponse(Integer statusCode, String errorMessage, String CustomErrorMessage,string apiErrorMessage) {
        GC_CA_POS_APIGenericJSON.APIResponse response = new GC_CA_POS_APIGenericJSON.APIResponse();
        response.isSuccess = false;
        response.statusCode = statusCode;
        response.errorMessage = errorMessage;
        response.CustomErrorMessage = CustomErrorMessage;
        response.apiErrorMessage = apiErrorMessage;
        return response;
    }
}