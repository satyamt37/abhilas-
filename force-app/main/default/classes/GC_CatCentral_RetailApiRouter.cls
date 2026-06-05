/**
 * @description       : Router - Maps URLs to handler classes for Retail API
 * @author            : rodrigo.tornielli@perficient.com
 * @date              : Feb 2026
 */
public with sharing class GC_CatCentral_RetailApiRouter {
    
    public static GC_MCF_API_Utility.ApiResponse route(RestRequest req) {
        String uri = req.requestURI;
        String method = req.httpMethod;
        
        // GET /retail/contracts/summary
        if (method == 'GET' && matches(uri, '.*/contracts/summary$')) {
            return GC_CatC_Retail_ContractSummaryHandler.handle(req);
        }
        // GET /retail/contracts/{contractId}
        if (method == 'GET' && matches(uri, '.*/contracts/[^/]+$')) {
            return GC_CatC_Retail_ContractDetailsHandler.handle(req);
        }
        // GET /retail/contracts/{contractId}/payments/history
        if (method == 'GET' && matches(uri, '.*/contracts/[^/]+/payments/history$')) {
             return GC_CatC_Retail_PaymentHistoryHandler.handle(req);
        }
        // GET /retail/contracts/{contractId}/paymentAccounts
        if (method == 'GET' && matches(uri, '.*/contracts/[^/]+/paymentAccounts$')) {
             return GC_CatC_Retail_PaymentAccountsHandler.handle(req);
        }
        // POST /retail/contracts/{contractId}/payments
        if (method == 'POST' && matches(uri, '.*/contracts/[^/]+/payments$')) {
            return GC_CatC_Retail_PaymentCreateHandler.handle(req);
        }
        // PATCH /retail/contracts/{contractId} - update contract nickname
        if (method == 'PATCH' && matches(uri, '.*/contracts/[^/]+$')) {
            return GC_CatC_Retail_ContractPatchHandler.handle(req);
        }
        if (method == 'GET' && matches(uri, '.*/contracts/[^/]+/openItems$')) {
             return GC_CatCentral_OpenItemsHandler.handle(req);
        }
        // GET /retail/contracts/{contractId}/amortization/document
        if (method == 'GET' && matches(uri, '.*/contracts/[^/]+/amortization/document$')) {
            return GC_CatC_Retail_AmortizationHandler.handleDocument(req);
        }
        // GET /retail/contracts/{contractId}/invoice
        if (method == 'GET' && matches(uri, '.*/contracts/[^/]+/invoices/[^/]+/document$')) {
            return GC_CatCentral_Retail_InvoicePDF_Handler.handle(req);
        }
        // GET /retail/contracts/{contractId}/invoices
        if (method == 'GET' && matches(uri, '.*/contracts/[^/]+/invoices$')) {
            return GC_CatC_Retail_ContractInvoicesHandler.handle(req);
        }
        if (method == 'DELETE' && matches(uri, '.*/contracts/[^/]+/payments/[^/]+$')) {
             return GC_CatC_Retail_DeletePaymentHandler.handle(req);
        }
        // TODO: Add other endpoints as needed
        // GET /retail/contracts/{contractId}/openItems
        // GET /retail/contracts/{contractId}/payment/history
        
        return new GC_MCF_API_Utility.ApiResponse(
            GC_MCF_API_Constants.HTTP_404,
            GC_MCF_API_Constants.ERROR_SUB_CODE_404_001,
            GC_MCF_API_Constants.MSG_ACCOUNT_NOT_FOUND
        );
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