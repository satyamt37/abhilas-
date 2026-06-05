/**
 * @description: REST Resource handler to retrieve account transactions (pending or posted).
 * @author: Rajesh Meda
 * @date: Feb 2026
 */
public with sharing class GC_CA_CCA_TransactionsHandler {

    /**
     * @description: Routes transaction requests to appropriate handler based on transactionType parameter.
     * @param req: RestRequest containing transactionType query parameter (pending or posted)
     * @param context: UserContext with authenticated user and account information
     * @return: ApiResponse with transaction data or error details
     * @example: GC_MCF_API_Utility.ApiResponse response = GC_CA_CCA_TransactionsHandler.handle(req, context);
     */
    public static GC_MCF_API_Utility.ApiResponse handle(RestRequest req, GC_MCF_API_Utility.UserContext context){
        // Extract required transactionType query parameter
        String transactionType = req.params.get(GC_MCF_API_Constants.FIELD_TRANSACTION_TYPE);
        
        // Validate transactionType is provided
        if (String.isBlank(transactionType)) {
            return GC_MCF_API_Utility.buildMissingFieldError(GC_MCF_API_Constants.FIELD_TRANSACTION_TYPE);
        }
        
        // Route to pending transactions handler
        if (transactionType.equalsIgnoreCase(GC_MCF_API_Constants.TRANSACTION_TYPE_PENDING)) {
            return GC_CA_CCA_PendingTransactionsHandler.handle(req, context);
        }

        // Route to posted transactions handler (not yet implemented)
        if (transactionType.equalsIgnoreCase(GC_MCF_API_Constants.TRANSACTION_TYPE_POSTED)) {
            return GC_CA_CCA_PostedTransactionsHandler.handle(req, context);
        }
        
        return new GC_MCF_API_Utility.ApiResponse(GC_MCF_API_Constants.HTTP_501, GC_MCF_API_Constants.ERROR_SUB_CODE_501_001, GC_MCF_API_Constants.MSG_NOT_IMPLEMENTED);
    }
}