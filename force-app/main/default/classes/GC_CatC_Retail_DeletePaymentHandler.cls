/**
* @description       : Handler for DELETE /contracts/{contractId}/payments/{paymentId}/Delete a scheduled payment.
 *                      US: Western Union Delete scheduled payment.
 * @author            : Perficient
 * @date              : Feb 2026
 */
public with sharing class GC_CatC_Retail_DeletePaymentHandler {
	public static GC_MCF_API_Utility.ApiResponse handle(RestRequest req) {
        GC_MCF_API_Utility.ApiResponse apiResponse;
        try {
            String contractIdStr = GC_MCF_API_Utility.extractParamIdFromUri('contracts', req.requestURI);
            String paymentIdStr = GC_MCF_API_Utility.extractParamIdFromUri('payments', req.requestURI);
            Id contractId = null;
           
            if (String.isNotBlank(contractIdStr)) { try { contractId = Id.valueOf(contractIdStr); } catch (Exception e) { } }

            if (contractIdStr == null || paymentIdStr == null) {
                return GC_MCF_API_Utility.buildInvalidFieldError(
                    GC_MCF_API_Constants.FIELD_CONTRACT_ID,
                    'Contract and Payment ID is required in the path.'
                );
            }
            
            List<Contract_c__c> contracts = [
                SELECT Id, Name, Account__c, SOURCE__c, Branch__c
                FROM Contract_c__c
                WHERE Id = :contractId
                WITH USER_MODE
                LIMIT 1
            ];
            if (contracts.isEmpty()) {
                return new GC_MCF_API_Utility.ApiResponse(
                    GC_MCF_API_Constants.HTTP_404,
                    GC_MCF_API_Constants.ERROR_SUB_CODE_404_001,
                    GC_MCF_API_Constants.MSG_CONTRACT_NOT_FOUND
                );
            }

            //return handleWesternUnionPaymentDelete(contractId, paymentID); 
            GC_Utility.DetailedResponse webResp = GC_WesternUnion.deletePayment(paymentIdStr, contractId);
        	if(webResp.isSuccess){
              Map<String, Object> responseWrapper = new Map<String, Object>{};
              apiResponse = new GC_MCF_API_Utility.ApiResponse(responseWrapper);
              apiResponse.statusCode = GC_MCF_API_Constants.HTTP_204;
            }
        	return apiResponse;
            
        } catch (Exception e) {
            System.debug(LoggingLevel.ERROR, 'GC_CatC_Retail_DeletePaymentHandler: ' + e.getStackTraceString());
            return new GC_MCF_API_Utility.ApiResponse(
                GC_MCF_API_Constants.HTTP_500,
                GC_MCF_API_Constants.ERROR_SUB_CODE_500_001,
                GC_MCF_API_Constants.MSG_UNCAUGHT_ERROR
            );
        }
    }
}