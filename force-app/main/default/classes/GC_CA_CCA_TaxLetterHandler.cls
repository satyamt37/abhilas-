public class GC_CA_CCA_TaxLetterHandler {
    public static GC_MCF_API_Utility.ApiResponse handle(RestRequest req, GC_MCF_API_Utility.UserContext context) {
        
        String accountId = context.accountId;
        User currentUser = context.currentUser;
        
        // Access check
        if (!GC_MCF_API_Utility.hasRecordAccess(currentUser != null ? currentUser.Id : null, accountId)) {
            return new GC_MCF_API_Utility.ApiResponse(
                GC_MCF_API_Constants.HTTP_403,
                GC_MCF_API_Constants.ERROR_SUB_CODE_403_001,
                GC_MCF_API_Constants.MSG_INSUFFICIENT_ACCESS
            );
        } 
        else{
            
            GC_CA_CCA_AccountManagementApiModels.DocumentContentResponse pdfContent = new GC_CA_CCA_AccountManagementApiModels.DocumentContentResponse();
            pdfContent.content = GC_CA_TaxInformation.getTaxLetter(accountId);
            System.enqueueJob(
                            new GC_CA_CatCentralIntegrationLogsQueueable(
                            'TaxLetterHandler','GC_CA_CCA_TaxLetterHandler',req.httpMethod,req.requestURI,context.accountId, null,'Cat Central',null,JSON.serialize(req.requestURI),JSON.serialize(pdfContent),null,true,null
                    ));
            return new GC_MCF_API_Utility.ApiResponse(pdfContent);
            // return new GC_MCF_API_Utility.ApiResponse(JSON.serialize(accHierarchy, true));
        }
    }
    
}