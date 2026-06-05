/*
  Created By      :   Shankar Vuppula
*  Created Date    :   2025-03-01
*  Description     :   Routing class is responsible for VOID , Depending on Country , will route to TSYS or FISERV systems
*
*/ 

public with sharing class GC_CA_POS_VoidHandler {
    public static string accountCountry; 
    public static String posTRXId;
    public static Boolean createIntegrationLog = false;
	 // Void Request 
    public static GC_CA_POS_APIGenericJSON.APIResponse getVoidRequest(GC_CA_POS_APIGenericJSON.APIRequest jsonRequest) {
        GC_CA_POS_APIGenericJSON.APIResponse response = new GC_CA_POS_APIGenericJSON.APIResponse();
        try {
            if (jsonRequest == null ) {
                return buildErrorResponse(400, 'Request Body Parameters cannot be null or empty','validation check','');
            }
            
            String accountNumber = jsonRequest.accountNumber;
            accountCountry = jsonRequest.accountCountry;
            boolean isSDS = jsonRequest.isSameDaySale ;
            
            if (String.isBlank(accountNumber)) {
                return buildErrorResponse(400, 'Account number is required','validation check','');
            }
            //accountCountry fallback value (current user - Portal_Country__c or LocalSideKey) in case of no accountCountry value received from  LWC.
            if (String.isBlank(accountCountry)) {
                accountCountry = GC_Utility.currentUserCountry;
            }
            
            //make sure user has access to the account
            List<Account> lstAccount = [SELECT Id, AccountNumber FROM Account WHERE AccountNumber = :accountNumber and recordtype.DeveloperName = :API_POS_Constants.COMMERCIAL_ACCOUNT_TYPE WITH USER_MODE];//75775
            
            if((lstAccount == null || lstAccount.isEmpty()) && !isSDS){
                return null;
            } else {
                GC_CA_Country_API_Configuration__mdt countryConfig = API_POS_Utility.getCountryAPIConfigs(accountCountry);
                //57981 - For AU Calling Fiserv - Account Detail Inquiry API for Account details.
                if(countryConfig?.API_Service_Name__c == API_POS_Constants.FISV_SERVICE) {
                    response = getFISERVReversal(jsonRequest);
                } else if(countryConfig?.API_Service_Name__c == API_POS_Constants.TSYS_SERVICE){
                    response = getTSYSVoidCall(jsonRequest);
                }
                system.debug('***response**'+response);
            }
        }
        catch(exception ex){
            system.debug('***Exception****'+ex.getStackTraceString());
            return buildErrorResponse(400, ex.getMessage(),'Exception Occured',ex.getStackTraceString());
        }
        
        return response;
    }
    
    /*
     * Fiserv Callout for Void/Reversal
     * Do all the necessary security checks before using this method. Checked the logged in user has access to the Account 
     */ 
    public static GC_CA_POS_APIGenericJSON.APIResponse getFISERVReversal(GC_CA_POS_APIGenericJSON.APIRequest jsonReq) {
        GC_CA_POS_APIGenericJSON.APIResponse CalloutResponse = new GC_CA_POS_APIGenericJSON.APIResponse();
        GC_CA_Web_Fiserv_GenerateJSON.AuthRevRequestBody reqBody = GC_CA_Web_Fiserv_AuthReversalGeneric.prepareJSON(jsonReq,'E',accountCountry);
        
        // Named credentail which will have full endpoint URL
        String endpoint  = 'GISDataPower_FPDMiddleware_FISV_Reversal';
        GC_CA_Web_Fiserv_GenerateJSON.WebResponse webResp = GC_CA_Web_Fiserv_AuthReversalGeneric.makeCallout(endpoint,reqBody);
        if(webResp.errorCode != '' && webResp.errorCode != null){
            if(createIntegrationLog) {
                GC_POS_GenerateIntegrationLogs.generateIntegrationLog(API_POS_Utility.Source,webResp.message,webResp.reasonDesc, posTRXId, false, 'Void');
            }
            return buildErrorResponse(400,webResp.message ,'VOID Error',webResp.cause);
        }else if(webResp.action != 'A'){

            if(createIntegrationLog) {
                GC_POS_GenerateIntegrationLogs.generateIntegrationLog(API_POS_Utility.Source,webResp.message,webResp.reasonDesc, posTRXId, false,'Void');
            }
            return buildErrorResponse(400,webResp.message ,'VOID Error',webResp.reasonDesc);
        }else{
            CalloutResponse.isSuccess = true;
            CalloutResponse.statusCode = 200;
            CalloutResponse.approvalCode = webResp.authRefNbr;
            CalloutResponse.TransactionDate = webResp.effDate;
            CalloutResponse.TransactionTime = webResp.timeVal;
            if(webResp.action == 'A'){
                CalloutResponse.statusMsg = API_POS_Constants.APPROVED;
            } else {
                CalloutResponse.statusMsg = API_POS_Constants.DECLINED;
            }
            CalloutResponse.authId = webResp.authCode;
            if(createIntegrationLog) {
                GC_POS_GenerateIntegrationLogs.logsToBeInserted.add(GC_POS_GenerateIntegrationLogs.generateIntegrationLogsForLaterInsertion(API_POS_Utility.Source,webResp.message,webResp.reasonDesc, posTRXId, true,'Void'));
            }
        }
        return CalloutResponse;
    }
    
     // TSYS Void call
    public static GC_CA_POS_APIGenericJSON.APIResponse getTSYSVoidCall(GC_CA_POS_APIGenericJSON.APIRequest jsonReq) {
        GC_CA_POS_APIGenericJSON.APIResponse CalloutResponse = new GC_CA_POS_APIGenericJSON.APIResponse();
        //If auth id is empty or null need to dos step 1 ( get authorization us-37333)
        GC_CA_Web_TSYS_GenerateJSON.WebResponse webResponseGetAuth = New GC_CA_Web_TSYS_GenerateJSON.WebResponse();
        GC_CA_Web_TSYS_GenerateJSON.webRequest reqParamsGetAuth = New GC_CA_Web_TSYS_GenerateJSON.webRequest();
        GC_CA_Web_TSYS_GenerateJSON.Amount amountParamsRemoveAuth=New GC_CA_Web_TSYS_GenerateJSON.Amount() ;
        GC_CA_Web_TSYS_GenerateJSON.webRequest reqParamsRemoveAuth= New GC_CA_Web_TSYS_GenerateJSON.webRequest();
        GC_CA_Web_TSYS_GenerateJSON.WebResponse  webResponseRemoveAuth = New GC_CA_Web_TSYS_GenerateJSON.WebResponse();
        string authId='';
        system.debug('**jsonReq.effectiveDate***'+jsonReq);
        //step 1: get authorization us-37333
        Date dateTrans = Date.valueof(jsonReq.transactionDate);
        system.debug('**dateTrans***'+dateTrans);
        datetime dateTransaction = DateTime.newInstance(dateTrans.year(), dateTrans.month(),dateTrans.day());
        reqParamsGetAuth.transactionId=API_POS_Utility.generateRandomNumber();
        reqParamsGetAuth.cardNumber=jsonReq.accountNumber;
        reqParamsGetAuth.fromv= dateTransaction.format('yyyy-MM-dd');
        reqParamsGetAuth.to=system.now().format('YYYY-MM-dd');
        webResponseGetAuth= GC_CA_Web_GetAuthByCard.getAuthorizationsByCard(reqParamsGetAuth);
        if(webResponseGetAuth.detail != null)
        {
            if(createIntegrationLog) {
                 GC_POS_GenerateIntegrationLogs.generateIntegrationLog(API_POS_Utility.Source,'TsysErrorMessage','getAuth api error', posTRXId, false, 'Void');
            }
            return buildErrorResponse(400, 'getAuth api error','TsysErrorMessage','');
        }
        //if integration is successfull need to find the authorization id
        else
        {
            for(GC_CA_Web_TSYS_GenerateJSON.authorizations objAuth: webResponseGetAuth.authorizations){
               // system.debug('*objAuth**'+objAuth);
                if(objAuth.authorizationCode == jsonReq.approvalCode ){
                    authId = objAuth.authorizationId;
                    break;
                }
            } 
        }
        //If  auth id is empty or null then throw the custom error msg
        if(authId == ''){
            if(createIntegrationLog) {
                 GC_POS_GenerateIntegrationLogs.generateIntegrationLog(API_POS_Utility.Source,'TsysErrorMessage','authId is empty', posTRXId, false, 'Void');
            }
            return buildErrorResponse(400, 'authId is empty','TsysErrorMessage','');
        }
        // If auth id is found then proceed with step 2
		else{
            //step 2: remove auth
            string amountValue=String.valueOf(jsonReq.amount);
            amountParamsRemoveAuth.value= amountValue;
            amountParamsRemoveAuth.currencyv=jsonReq.authorizationCurrency;
            
            reqParamsRemoveAuth.cardNumber=jsonReq.accountNumber;
            reqParamsRemoveAuth.amount=amountParamsRemoveAuth;
            reqParamsRemoveAuth.authorizationId=authId;
            reqParamsRemoveAuth.virtualCardReversal=false;
            reqParamsRemoveAuth.typev=API_POS_Constants.PURCHASE_REVERSAL;
            
            webResponseRemoveAuth=GC_CA_Web_RemoveAuthorizations.removeAuthorizationsByCard(reqParamsRemoveAuth);
            if(webResponseRemoveAuth.detail != null && webResponseRemoveAuth.detail !='')
            { 
                if(createIntegrationLog) {
                     GC_POS_GenerateIntegrationLogs.generateIntegrationLog(API_POS_Utility.Source,'TsysErrorMessage','removeAuth api error', posTRXId, false, 'Void');
                }
                return buildErrorResponse(400, 'removeAuth api error','TsysErrorMessage',webResponseRemoveAuth.detail);
            }
            CalloutResponse.isSuccess = true;
            CalloutResponse.statusCode = 200; 
            if(createIntegrationLog) {
                GC_POS_GenerateIntegrationLogs.logsToBeInserted.add(GC_POS_GenerateIntegrationLogs.generateIntegrationLogsForLaterInsertion(API_POS_Utility.Source,'SUCCESS','VOID Success', posTRXId, true,'Void'));
            }
        }        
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