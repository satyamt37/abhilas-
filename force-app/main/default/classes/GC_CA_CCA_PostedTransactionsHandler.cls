/**
* @description: REST Resource for posted transactions.
* @author: Dimpy Rangari (Perficient)
* @date: Feb 2026
*/

public with sharing class GC_CA_CCA_PostedTransactionsHandler {
    public static Boolean isAPIRequest = false;
    public static TA_Country__c userContextCountryConfigs;
    public static GC_MCF_API_Utility.ApiResponse handle(RestRequest req, GC_MCF_API_Utility.UserContext context) {
        try{
            String accountId = context.accountId;
            Id currentUser = context.currentUser.Id;
            Object responseObj;
            
            List<Account> accounts = [
                SELECT Id, CCAN__c, SOURCE__C 
                FROM Account 
                WHERE Id = :accountId 
                WITH USER_MODE
                LIMIT 1
            ];
            
            if(!GC_MCF_API_Utility.hasRecordAccess(currentUser, accountId)) {
                return new GC_MCF_API_Utility.ApiResponse(GC_MCF_API_Constants.HTTP_403, GC_MCF_API_Constants.ERROR_SUB_CODE_403_001, GC_MCF_API_Constants.MSG_INSUFFICIENT_ACCESS);
            } else {
                Map<String, Object> dateParams = new Map<String, Object>();
                dateParams.put('startDate', Date.today().addDays(-60));
                dateParams.put('endDate', Date.today());
                String filterDates = JSON.serialize(dateParams);
                String dateFilterString = 'custom'; //Last 60 Days
                
                isAPIRequest = true;
                userContextCountryConfigs = context.countryConfig;
                GC_CA_TransactionsController.WebApiRespWrapper webRes = GC_CA_TransactionsController.getTransactionsData(accountId, filterDates, dateFilterString);
               // System.debug('webRes >>' + webRes);
                GC_CA_Web_GetTransactions.WebResponse webResponse = webRes.transactionRespData;
                GC_CA_Web_GetTransactions.GetTransactionsResp trxResponse = webResponse?.resp;
                if(webResponse?.isSuccess == true){
                    responseObj = processResponse(trxResponse, context);
                }
                else{
                    GC_MCF_API_Utility.ApiResponse errorResponse;
                    if(webResponse?.error != null && webResponse?.error?.DWHResponse != null){
                        List<GC_MCF_API_Utility.AdditionalInfo> additionalErrors = new List<GC_MCF_API_Utility.AdditionalInfo>();
                        GC_CA_Web_GetTransactions.DWHErrItem err = webResponse.error.DWHResponse;
                        GC_MCF_API_Utility.AdditionalInfo additionalError = new GC_MCF_API_Utility.AdditionalInfo();
                        additionalError.field = err.errorSeverity;
                        additionalError.message = err.errorMessage;
                        additionalError.subCode = err.errorCode;
                        additionalErrors.add(additionalError);
                        errorResponse = new GC_MCF_API_Utility.ApiResponse(webResponse.statusCode, String.valueOf(webResponse.statusCode), webResponse.message, additionalErrors);
                    } else{
                        errorResponse = new GC_MCF_API_Utility.ApiResponse(webResponse.statusCode, String.valueOf(webResponse.statusCode), webResponse.message);
                    }
                    System.enqueueJob(
                            new GC_CA_CatCentralIntegrationLogsQueueable(
                            'PostedTransactionsHandler','GC_CA_CCA_PostedTransactionsHandler',req.httpMethod,req.requestURI,context.accountId, null,'Cat Central',null,JSON.serialize(req.requestURI),JSON.serialize(webResponse.message),null,false,webResponse.message
                    ));
                    return errorResponse;
                }
                System.enqueueJob(
                            new GC_CA_CatCentralIntegrationLogsQueueable(
                            'PostedTransactionsHandler','GC_CA_CCA_PostedTransactionsHandler',req.httpMethod,req.requestURI,context.accountId, null,'Cat Central',null,JSON.serialize(req.requestURI),JSON.serialize(webResponse.message),null,true,webResponse.message
                    ));
                //Create the success response for FISERV or TSYS and return it
                return new GC_MCF_API_Utility.ApiResponse(responseObj);
                
            }
            
        } catch (Exception e) {
            System.enqueueJob(
                        new GC_CA_CatCentralIntegrationLogsQueueable(
                        'PostedTransactionsHandler','GC_CA_CCA_PostedTransactionsHandler',req.httpMethod,req.requestURI,context.accountId, null,'Cat Central',null,JSON.serialize(req.requestURI),JSON.serialize(e),null,false,e.getMessage()
                    ));
            return new GC_MCF_API_Utility.ApiResponse(GC_MCF_API_Constants.HTTP_500, GC_MCF_API_Constants.ERROR_SUB_CODE_500_001, GC_MCF_API_Constants.MSG_UNCAUGHT_ERROR);
        }
        
    }
    
    private static GC_CA_CCA_AccountManagementApiModels.PostedTransactionsResponse processResponse(GC_CA_Web_GetTransactions.GetTransactionsResp webResp, GC_MCF_API_Utility.UserContext context) {
        GC_CA_CCA_AccountManagementApiModels.PostedTransactionsResponse postedTransactionsResponse = new GC_CA_CCA_AccountManagementApiModels.PostedTransactionsResponse();
        List<GC_CA_CCA_AccountManagementApiModels.TransactionItem> transactionItems = new List<GC_CA_CCA_AccountManagementApiModels.TransactionItem>();
        if(webResp?.TransactionsByRangeList?.results != null){
            for(GC_CA_Web_GetTransactions.TrxItem listItem : webResp.TransactionsByRangeList.results){
                GC_CA_CCA_AccountManagementApiModels.TransactionItem transactionItem = new GC_CA_CCA_AccountManagementApiModels.TransactionItem();
                transactionItem.amount = GC_MCF_API_Utility.toDecimal(listItem.amount);
                //transactionItem.status = 'Approved';
                transactionItem.transactionTime = GC_MCF_API_Utility.toUtcIsoString(listItem.transactionDate, true);
                transactionItem.currencyCode =context.countryConfig.GP_Currency_Code__c;
                transactionItem.serviceName = listItem.creditTransTypeDesc;
                transactionItem.referenceNumber = listItem.invoiceNumber;
                transactionItem.serviceDescription = listItem.payments;
                transactionItem.accountName = listItem.accountName;
                transactionItem.catCardLastFourDigits = listItem.accountNumber.right(4);
                transactionItems.add(transactionItem);        
            }
        }
        postedTransactionsResponse.transactions = transactionItems;     
        return postedTransactionsResponse;  
    } 
}