/**
 *  Created By      :   Clay Phillips
 *  Created Date    :   02-19-2026
 *  @description    :   This class grabs the list of statements/invoices returns them for use in the mobile app.
 ******************************************************************************
 * Date             Developer                               Description       
 ******************************************************************************
 * FEB 19 2026      CAT FI Perficient (Clay Phillips)       Initial Creation
**/

public with sharing class GC_CA_CCA_AccountDocumentsHandler {
    public static GC_MCF_API_Utility.ApiResponse handle(RestRequest req, GC_MCF_API_Utility.UserContext context){
        //Get the country API configuration so we can determine whether to call TSYS for Fiserv
        GC_CA_Country_API_Configuration__mdt countryConfig = API_POS_Utility.getCountryAPIConfigs(context.countryConfig.Country_Code__c);

        //Object to store FISERV or TSYS response
        Object responseObj;

        //Instantiate error response to return if there's an error
        GC_MCF_API_Utility.ApiResponse errorResponse;

        //Conditional for FISERV
        if(countryConfig?.API_Service_Name__c == API_POS_Constants.FISV_SERVICE){
            //Date filter param map 
            Map<String, Object> paramMap = new Map<String, Object>{
                'fromDate' => Date.today().addDays(-60),
                'toDate' => Date.today()
            };

            GC_CA_Web_FISV_GetStatements.WebResponse fiservResponse = GC_CA_Web_FISV_GetStatements.getDWHFisvAccountStatementsList(context.accountId, JSON.serialize(paramMap));
            if(fiservResponse?.isSuccess){
                //Process FISV Response
                responseObj = processFISVStatements(fiservResponse.statementDates);
            } else {
                //Process FISV Error
                errorResponse = new GC_MCF_API_Utility.ApiResponse(GC_MCF_API_Constants.HTTP_400, String.valueOf(GC_MCF_API_Constants.HTTP_400), fiservResponse.message);
                return errorResponse;
            }
        } else {
            //TSYS

            //Date filter param map 
            Map<String, Object> paramMap = new Map<String, Object>{
                'startDate' => Date.today().addDays(-60),
                'endDate' => Date.today()
            };

            GC_CA_StatementBillController.StatementWebApiRespWrapper tsysResponse = GC_CA_StatementBillController.getAccountAndStatementsBillData(context.accountId, JSON.serialize(paramMap));
            if(tsysResponse?.statementsResp?.isSuccess){
                //Process Success response
                if(tsysResponse?.statementsResp?.resp?.statements?.monthlyStatements != null && !tsysResponse?.statementsResp?.resp?.statements?.monthlyStatements?.isEmpty()){
                    responseObj = processTSYSStatements(tsysResponse.statementsResp.resp.statements.monthlyStatements);
                }
            } else {
                //Process TSYS error(s)
                if(tsysResponse?.statementsResp?.error?.errors != null && !tsysResponse?.statementsResp?.error?.errors?.isEmpty()){
                    List<GC_MCF_API_Utility.AdditionalInfo> additionalErrors = new List<GC_MCF_API_Utility.AdditionalInfo>();
                    for(GC_CA_Web_GetStmtDocIds.ErrItem error : tsysResponse.statementsResp.error.errors){
                        GC_MCF_API_Utility.AdditionalInfo additionalError = new GC_MCF_API_Utility.AdditionalInfo();
                        additionalError.field = error.field;
                        additionalError.message = error.message;
                        additionalError.subCode = error.rejected;
                        additionalErrors.add(additionalError);
                    }
                    errorResponse = new GC_MCF_API_Utility.ApiResponse(tsysResponse.statementsResp.error?.status, String.valueOf(tsysResponse.statementsResp.error?.status), tsysResponse.statementsResp.error?.detail, additionalErrors);
                } else{
                    errorResponse = new GC_MCF_API_Utility.ApiResponse(tsysResponse.statementsResp.error?.status, String.valueOf(tsysResponse.statementsResp.error?.status), tsysResponse.statementsResp.error?.detail);
                }
                System.enqueueJob(
                    new GC_CA_CatCentralIntegrationLogsQueueable(
                        'AccountDocumentsHandler','GC_CA_CCA_AccountDocumentsHandler',req.httpMethod,req.requestURI,context.accountId, null,'Cat Central',null,JSON.serialize(req.requestURI),JSON.serialize(errorResponse),null,false,tsysResponse.statementsResp.error?.detail
                    ));
                return errorResponse;
            }
        }
        System.enqueueJob(
                    new GC_CA_CatCentralIntegrationLogsQueueable(
                        'AccountDocumentsHandler','GC_CA_CCA_AccountDocumentsHandler',req.httpMethod,req.requestURI,context.accountId, null,'Cat Central',null,JSON.serialize(req.requestURI),JSON.serialize(responseObj),null,true,null
                    ));
        return new GC_MCF_API_Utility.ApiResponse(responseObj);
    }

    private static GC_CA_CCA_AccountManagementApiModels.AccountDocumentsResponse processFISVStatements(List<String> statementDates){
        GC_CA_CCA_AccountManagementApiModels.AccountDocumentsResponse accountDocumentsResponse = new GC_CA_CCA_AccountManagementApiModels.AccountDocumentsResponse();
        List<GC_CA_CCA_AccountManagementApiModels.DocumentInfo> documents = new List<GC_CA_CCA_AccountManagementApiModels.DocumentInfo>();
        for(String statementDate: statementDates){
            GC_CA_CCA_AccountManagementApiModels.DocumentInfo docInfo = new GC_CA_CCA_AccountManagementApiModels.DocumentInfo();
            docInfo.documentId = String.valueOf(Math.Random());
            docInfo.documentDate = Date.valueOf(statementDate);
            documents.add(docInfo);
        }
        accountDocumentsResponse.documents = documents;
        return accountDocumentsResponse;
    }

    private static GC_CA_CCA_AccountManagementApiModels.AccountDocumentsResponse processTSYSStatements(List<GC_CA_Web_GetStmtDocIds.StmtItem> statements){
        GC_CA_CCA_AccountManagementApiModels.AccountDocumentsResponse accountDocumentsResponse = new GC_CA_CCA_AccountManagementApiModels.AccountDocumentsResponse();
        List<GC_CA_CCA_AccountManagementApiModels.DocumentInfo> documents = new List<GC_CA_CCA_AccountManagementApiModels.DocumentInfo>();
        for(GC_CA_Web_GetStmtDocIds.StmtItem statement: statements){
            GC_CA_CCA_AccountManagementApiModels.DocumentInfo docInfo = new GC_CA_CCA_AccountManagementApiModels.DocumentInfo();
            docInfo.documentId = statement.statementId;
            docInfo.documentDate = Date.valueOf(statement.statementDate);
            documents.add(docInfo);
        }
        accountDocumentsResponse.documents = documents;
        return accountDocumentsResponse;
    }
}