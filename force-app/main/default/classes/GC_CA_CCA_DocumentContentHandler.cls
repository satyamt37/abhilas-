public with sharing class GC_CA_CCA_DocumentContentHandler {
    /**
* @description: Retrieves the data to download statement or invoice
* @param req: RestRequest from API endpoint
* @param context: UserContext with authenticated user and account information
* @return: ApiResponse with account details or error
* @example: GC_MCF_API_Utility.ApiResponse response = GC_CA_CCA_DocumentContentHandler.handle(req, context);
* @author: Sanfiya Begum (Perficient)
* @date: Feb 2026
*/
    public static GC_MCF_API_Utility.ApiResponse handle(RestRequest req, GC_MCF_API_Utility.UserContext context) {
        List<Account> accountList = New List<Account>();
        String accountId = context.accountId;
        String currentUserid = context.currentUser.Id;
        GC_CA_CCA_AccountManagementApiModels.DocumentContentResponse documentResponse = new GC_CA_CCA_AccountManagementApiModels.DocumentContentResponse();
        try{
            if(!GC_MCF_API_Utility.hasRecordAccess(currentUserid, accountId)) {
                return new GC_MCF_API_Utility.ApiResponse(GC_MCF_API_Constants.HTTP_403, GC_MCF_API_Constants.ERROR_SUB_CODE_403_001, GC_MCF_API_Constants.MSG_INSUFFICIENT_ACCESS);
            } else {
                String documentDate='documentDate';
                /*String documentId;
                for(String part : req.requestURI.split('/')){
                    if(String.isNotBlank(part)){
                        documentId = part; // grab the last part that isn't blank (in case of a trailing '/')
                    }
                }*/
                String documentId='documentId';
                Map<String, String> params = req.params;
                
                //Validate DocumentId
                if(! params.containsKey(documentId)) {
                    //return missing required fields documentId error
                    GC_MCF_API_Utility.ApiResponse resp= GC_MCF_API_Utility.buildMissingFieldError(documentId);
                    return resp;
                }
                else { //documentId is present now check if it is blank or not.
                    if(String.isBlank(params.get(documentId))) {
                        //param documentId is present but its blank. so return error invalid documentId error
                        GC_MCF_API_Utility.ApiResponse blankResponse= GC_MCF_API_Utility.buildInvalidFieldError(documentId,GC_MCF_API_Constants.MSG_INVALID_DOCUMENT_DATE);
                        return blankResponse;
                    }
                    else{
                        documentId= params.get(documentId);
                    }
                }
                /*if(String.isBlank(documentId)) {
                    //return missing required fields documentId error
                    GC_MCF_API_Utility.ApiResponse blankResponse= GC_MCF_API_Utility.buildInvalidFieldError(documentId,GC_MCF_API_Constants.MSG_INVALID_DOCUMENT_ID);
                    return blankResponse;
                }*/
                
                //Validate DocumentDate
                if(! params.containsKey(documentDate)) {
                    //return missing required fields documentDate error
                    GC_MCF_API_Utility.ApiResponse resp= GC_MCF_API_Utility.buildMissingFieldError(documentDate);
                    return resp;
                }
                else { //documentDate is present now check if it is blank or not.
                    if(String.isBlank(params.get(documentDate))) {
                        //param documentDate is present but its blank. so return error invalid documentDate error
                        GC_MCF_API_Utility.ApiResponse blankResponse= GC_MCF_API_Utility.buildInvalidFieldError(documentDate,GC_MCF_API_Constants.MSG_INVALID_DOCUMENT_DATE);
                        return blankResponse;
                    }
                    else{
                        documentDate= params.get(documentDate);
                    }
                }
                
                //Get Card Number from AccountId received in API request
                Account acc = [SELECT Id, CCAN__C from Account WHERE Id =:accountId WITH User_Mode];
                
                //Once above both validations are passed meaning documentId and documentDate are present and valid. then call
                
                
                //Get the country API configuration so we can determine whether to call TSYS for Fiserv
                GC_CA_Country_API_Configuration__mdt countryConfig = API_POS_Utility.getCountryAPIConfigs(context.countryConfig.Country_Code__c);
                
                //Conditional for FISERV
                if(countryConfig?.API_Service_Name__c == API_POS_Constants.FISV_SERVICE){
                    //Call existing api to get pdf base64 encoded doc data
                    GC_CA_Web_FISV_GetStatements.WebResponse resp = GC_CA_Web_FISV_GetStatements.getDWHFisvAccountStatementPDFLetter(context.accountId, documentDate);
                    if(resp.isSuccess){
                        documentResponse.content = resp.base64EncodedPdfStatementLetter;
                        System.enqueueJob(
                            new GC_CA_CatCentralIntegrationLogsQueueable(
                            'DocumentContentHandler','GC_CA_CCA_DocumentContentHandler',req.httpMethod,req.requestURI,context.accountId, null,'Cat Central',null,JSON.serialize(req.requestURI),JSON.serialize(documentResponse),null,true,null
                    ));
                        return new GC_MCF_API_Utility.ApiResponse(documentResponse);
                        
                    } else {
                        System.enqueueJob(
                            new GC_CA_CatCentralIntegrationLogsQueueable(
                            'DocumentContentHandler','GC_CA_CCA_DocumentContentHandler',req.httpMethod,req.requestURI,context.accountId, null,'Cat Central',null,JSON.serialize(req.requestURI),JSON.serialize(documentResponse),null,false,resp.message
                    ));
                        return new GC_MCF_API_Utility.ApiResponse(GC_MCF_API_Constants.HTTP_403, GC_MCF_API_Constants.ERROR_SUB_CODE_403_001,resp.message);
                    }
                } else {
                    //Param Map for TSYS
                    Map<String, Object> paramMap=new Map<String, Object>();
                    paramMap.put('cardNumber', acc.CCAN__c);
                    paramMap.put('statementId', documentId);
                    
                    //Call existing api to get pdf base64 encoded doc data
                    String pdfBase64 = GC_CA_Web_GetStmtDocData.getStmtDocDataById(paramMap);
                    documentResponse.content = pdfBase64;
                    System.enqueueJob(
                            new GC_CA_CatCentralIntegrationLogsQueueable(
                            'DocumentContentHandler','GC_CA_CCA_DocumentContentHandler',req.httpMethod,req.requestURI,context.accountId, null,'Cat Central',null,JSON.serialize(req.requestURI),JSON.serialize(documentResponse),null,true,null
                    ));
                    return new GC_MCF_API_Utility.ApiResponse(documentResponse);
                }
            }
            
        }catch (Exception e) {
            new GC_CA_CatCentralIntegrationLogsQueueable(
                'DocumentContentHandler','GC_CA_CCA_DocumentContentHandler',req.httpMethod,req.requestURI,accountId, null,'Cat Central',null,JSON.serialize(req.requestURI),null,null,false,e,e.getMessage()
            );
            return new GC_MCF_API_Utility.ApiResponse(GC_MCF_API_Constants.HTTP_500, GC_MCF_API_Constants.ERROR_SUB_CODE_500_001, GC_MCF_API_Constants.MSG_UNCAUGHT_ERROR);
        }
    }
    
}