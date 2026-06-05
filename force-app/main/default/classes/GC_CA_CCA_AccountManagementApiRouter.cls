/**
 * @description       : Router - Maps URLs to handler classes
 * @author            : Rajesh Meda
 * @date              : Feb 2026
 */
public with sharing class GC_CA_CCA_AccountManagementApiRouter {
    
    /**
     * @description: Routes incoming REST requests to appropriate handler based on URI pattern and HTTP method.
     * @param req: RestRequest containing URI and HTTP method
     * @param context: UserContext with authenticated user and account information
     * @return: ApiResponse from the routed handler or 404 if no route matches
     * @example: GC_MCF_API_Utility.ApiResponse response = GC_CA_CCA_AccountManagementApiRouter.route(req, context);
     */
    public static GC_MCF_API_Utility.ApiResponse route(RestRequest req, GC_MCF_API_Utility.UserContext context) {
        String uri = req.requestURI;
        String method = req.httpMethod;
        
        // ========== Accounts & Transactions ==========

        // GET /accounts/{accountId} - Account details
        if (method == 'GET' && matches(uri, '.*/accounts/[^/]+$')) {
             return GC_CA_CCA_AccountDetailsHandler.handle(req, context);
        }
        
        // GET /accounts/{accountId}/relatedAccounts - Account hierarchy
        if (method == 'GET' && matches(uri, '.*/accounts/[^/]+/relatedAccounts$')) {
            return GC_CA_CCA_AccountHierarchyHandler.handle(req, context);
        }
        
        // GET /accounts/{accountId}/transactions
        if (method == 'GET' && matches(uri, '.*/accounts/[^/]+/transactions$')) {
            return GC_CA_CCA_TransactionsHandler.handle(req, context);
        }

        // ========== Account Payments ==========
        
        // GET /accounts/{accountId}/paymentAccounts - Bank accounts
        if (method == 'GET' && matches(uri, '.*/accounts/[^/]+/paymentAccounts$')) {
            return GC_CA_CCA_BankAccountsHandler.handle(req, context);
        }
        
        // GET /accounts/{accountId}/payments/scheduled - Scheduled payments
        if (method == 'GET' && matches(uri, '.*/accounts/[^/]+/payments$')) {
            return GC_CA_CCA_ScheduledPaymentsHandler.handle(req, context);
        }
        // DELETE /accounts/{accountId}/payments/scheduled/{confirmationNumber} - Cancel payment
        if (method == 'DELETE' && matches(uri, '.*/accounts/[^/]+/payments/[^/]+$')) {
            return GC_CA_CCA_CancelPaymentHandler.handle(req, context);
        }
        
        // GET /accounts/{accountId}/openItems - Invoice open items data
        if (method == 'GET' && matches(uri, '.*/accounts/[^/]+/openItems$')) {
            return GC_CA_CCA_InvoiceOpenItemDataHandler.handle(req, context);
        }
        
        // POST /accounts/{accountId}/payments - Make payment
        if (method == 'POST' && matches(uri, '.*/accounts/[^/]+/payments$')) {
              return GC_CA_CCA_MakePaymentHandler.handle(req, context);
        }

        // ========== Account Documents ==========

        // GET /accounts/{accountId}/documents - Account documents
        if (method == 'GET' && matches(uri, '.*/accounts/[^/]+/documents$')) {
            return GC_CA_CCA_AccountDocumentsHandler.handle(req, context);
        }
        
        // GET /accounts/{accountId}/documents/{documentId} - Document content
        if (method == 'GET' && matches(uri, '.*/accounts/[^/]+/documents/content$')) {
            return GC_CA_CCA_DocumentContentHandler.handle(req, context);
        }
        
        // GET /accounts/{accountId}/taxLetter - Tax letter
        if (method == 'GET' && matches(uri, '.*/accounts/[^/]+/taxLetter$')) {
            return GC_CA_CCA_TaxLetterHandler.handle(req, context);
        }
        
        return new GC_MCF_API_Utility.ApiResponse(GC_MCF_API_Constants.HTTP_404, GC_MCF_API_Constants.ERROR_SUB_CODE_404_001, GC_MCF_API_Constants.MSG_RESOURCE_NOT_FOUND);
    }
    
    private static Boolean matches(String uri, String pattern) {
        try {
            System.Pattern p = System.Pattern.compile(pattern);
            System.Matcher m = p.matcher(uri);
            return m.matches();
        } catch (Exception e) {
            return false;
        }
    }
}