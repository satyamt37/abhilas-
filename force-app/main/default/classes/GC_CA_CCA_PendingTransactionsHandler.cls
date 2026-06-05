/**
 *  Created By      :   Clay Phillips
 *  Created Date    :   02-11-2026
 *  @description    :   This class calls either the Tsys or Fiserv API to get pending transactions for the mobile app.
 *                      Used in GC_CA_CCA_TransactionsHandler
 ******************************************************************************
 * Date             Developer                               Description       
 ******************************************************************************
 * FEB 11 2026      CAT FI Perficient (Clay Phillips)       Initial Creation
**/


public with sharing class GC_CA_CCA_PendingTransactionsHandler {
    /**
     * @description: Retrieves pending transactions for the specified account from TSYS or Fiserv.
     * @param req: RestRequest from API endpoint
     * @param context: UserContext with authenticated user and account information
     * @return: ApiResponse with pending transactions or error
     * @example: GC_MCF_API_Utility.ApiResponse response = GC_CA_CCA_PendingTransactionsHandler.handle(req, context);
     */
    public static GC_MCF_API_Utility.ApiResponse handle(RestRequest req, GC_MCF_API_Utility.UserContext context){
        //Get the country API configuration so we can determine whether to call TSYS for Fiserv
        GC_CA_Country_API_Configuration__mdt countryConfig = API_POS_Utility.getCountryAPIConfigs(context.countryConfig.Country_Code__c);

        Object responseObj;
        //Conditional for FISERV
        if(countryConfig?.API_Service_Name__c == API_POS_Constants.FISV_SERVICE){
            //Create the param map needed for the Fiserv call
            List<Account> accounts = [SELECT Id, AccountNumber FROM Account WHERE Id = :context.accountId WITH USER_MODE];
            Map<String, String> paramMap = new Map<String, String>();
            paramMap.put('accountCountry', context.countryConfig.Country_Code__c);
            paramMap.put('accountNumber', accounts[0].AccountNumber);
           
            GC_CA_Web_Fiserv_OutStandingAuthInq.WebResponse webResponse = GC_CA_Web_Fiserv_OutStandingAuthInq.getOutstandingAuthorisations(paramMap);

            //If the callout succeeds, transform the response into the ApiResponse. Else, return the details of the error
            if(webResponse?.isSuccess == true){
                Map<String, Object> fiservRespMap = (Map<String, Object>) JSON.deserializeUntyped(webResponse.response);
                responseObj = processFISVResponse(fiservRespMap, context);
            } else{
                return new GC_MCF_API_Utility.ApiResponse(webResponse.statusCode, String.valueOf(webResponse.statusCode), webResponse.message);
            }
        } else{ //Conditional for TSYS
            GC_CA_AuthorizationController.WebApiRespWrapper webApiRespWrapper = GC_CA_AuthorizationController.getAuthorizationData(context.accountId);
            GC_CA_Web_GetAuthorizations.WebResponse webResponse = webApiRespWrapper.paymentAuthorizationResp;
            GC_CA_Web_GetAuthorizations.GetAuthorizationsResp tsysResponse = webResponse.resp;

            //If the callout succeeds, transform the response into the ApiResponse. Else, return the details of the error
            if(webResponse?.isSuccess == true){
                responseObj = processTSYSResponse(tsysResponse, context);
            } else{
                GC_MCF_API_Utility.ApiResponse errorResponse;
                if(webResponse.error != null && webResponse.error.errors != null && !webResponse.error.errors.isEmpty()){
                    List<GC_MCF_API_Utility.AdditionalInfo> additionalErrors = new List<GC_MCF_API_Utility.AdditionalInfo>();
                    for(GC_CA_Web_GetAuthorizations.ErrItem error : webResponse.error.errors){
                        GC_MCF_API_Utility.AdditionalInfo additionalError = new GC_MCF_API_Utility.AdditionalInfo();
                        additionalError.field = error.field;
                        additionalError.message = error.message;
                        additionalError.subCode = error.rejected;
                        additionalErrors.add(additionalError);
                    }
                    errorResponse = new GC_MCF_API_Utility.ApiResponse(webResponse.statusCode, String.valueOf(webResponse.statusCode), webResponse.message, additionalErrors);
                } else{
                    errorResponse = new GC_MCF_API_Utility.ApiResponse(webResponse.statusCode, String.valueOf(webResponse.statusCode), webResponse.message);
                }
                System.enqueueJob(
                            new GC_CA_CatCentralIntegrationLogsQueueable(
                            'PendingTransactionsHandler','GC_CA_CCA_PendingTransactionsHandler',req.httpMethod,req.requestURI,context.accountId, null,'Cat Central',null,JSON.serialize(req.requestURI),JSON.serialize(webResponse.message),null,false,webResponse.message
                    ));
                return errorResponse;
            }
        }

        //Create the success response for FISERV or TSYS and return it
        GC_MCF_API_Utility.ApiResponse apiResponse = new GC_MCF_API_Utility.ApiResponse(responseObj, true);
        System.enqueueJob(
                            new GC_CA_CatCentralIntegrationLogsQueueable(
                            'PendingTransactionsHandler','GC_CA_CCA_PendingTransactionsHandler',req.httpMethod,req.requestURI,context.accountId, null,'Cat Central',null,JSON.serialize(req.requestURI),JSON.serialize(apiResponse),null,true,null
                    ));
        return apiResponse;
    }

    //Transforms the FISERV response into the GC_CA_CCA_AccountManagementApiModels wrappers
    private static GC_CA_CCA_AccountManagementApiModels.PendingTransactionsResponse processFISVResponse(Map<String, Object> fiservRespMap, GC_MCF_API_Utility.UserContext context){
        GC_CA_CCA_AccountManagementApiModels.PendingTransactionsResponse pendingTransactionsResponse = new GC_CA_CCA_AccountManagementApiModels.PendingTransactionsResponse();

        //Grab the transactions from the Fiserv response which are stored in authGrp
        List<Object> authGrpList = (List<Object>) fiservRespMap.get('authGrp');
        
        List<GC_CA_CCA_AccountManagementApiModels.TransactionItem> transactionItems = new List<GC_CA_CCA_AccountManagementApiModels.TransactionItem>();
        // Loop through each item in authGrp and create 
        for(Object authObj : authGrpList) {
            //Create a map of each transaction object so we can grab individual fields 
            Map<String, Object> authMap = (Map<String, Object>) authObj;

            //We need to filter the transactions so we only return the pending ones which have a finalActn of 'A'
            if((String) authMap.get('finalActn') == 'A'){
                GC_CA_CCA_AccountManagementApiModels.TransactionItem transactionItem = new GC_CA_CCA_AccountManagementApiModels.TransactionItem();
                transactionItem.amount = GC_MCF_API_Utility.toDecimal(String.valueOf(authMap.get('authAmt')));
                
                //Transforming the status of 'A' to 'Approved'
                //transactionItem.status = 'Approved';

                String effDateStr = (String) authMap.get('effDate'); //Ex: 2026-01-09
                transactionItem.transactionTime = GC_MCF_API_Utility.toUtcIsoString(effDateStr, true);
                
                transactionItem.currencyCode = context.countryConfig.GP_Currency_Code__c;
                transactionItems.add(transactionItem);
            }
        }
        
        pendingTransactionsResponse.transactions = transactionItems;

        return pendingTransactionsResponse;
    }

    //Transforms the TSYS response into the GC_CA_CCA_AccountManagementApiModels wrappers
    private static GC_CA_CCA_AccountManagementApiModels.PendingTransactionsResponse processTSYSResponse(GC_CA_Web_GetAuthorizations.GetAuthorizationsResp tsysResponse, GC_MCF_API_Utility.UserContext context){
        GC_CA_CCA_AccountManagementApiModels.PendingTransactionsResponse pendingTransactionsResponse = new GC_CA_CCA_AccountManagementApiModels.PendingTransactionsResponse();

        List<GC_CA_CCA_AccountManagementApiModels.TransactionItem> transactionItems = new List<GC_CA_CCA_AccountManagementApiModels.TransactionItem>();
        for(GC_CA_Web_GetAuthorizations.AuthItem authItem : tsysResponse.authorizations){
            if(authItem.status == 'AMOUNT_INCLUDED' || authItem.status == 'REAL_TIME'){
                GC_CA_CCA_AccountManagementApiModels.TransactionItem transactionItem = new GC_CA_CCA_AccountManagementApiModels.TransactionItem();
                transactionItem.amount = GC_MCF_API_Utility.toDecimal(authItem.amount.value);
                transactionItem.currencyCode = context.countryConfig.GP_Currency_Code__c;
                //transactionItem.status = 'Approved';

                transactionItem.transactionTime = GC_MCF_API_Utility.toUtcIsoString(authItem.dateTimev, true);
                transactionItems.add(transactionItem);
            }
        }

        pendingTransactionsResponse.transactions = transactionItems;

        return pendingTransactionsResponse;
    }
}