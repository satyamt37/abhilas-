/**
* @description: REST Resource to retrieve scheduled payments for a specific account.
* @author: Anupam Shrivastava (Perficient)
* @date: Feb 2026
*/
public with sharing class GC_CA_CCA_ScheduledPaymentsHandler {

    public static String accountId;
    public static String currentUser;
    
    /**
* @description: Retrieves scheduled payments for the specified account.
* @param req: RestRequest from API endpoint
* @param context: UserContext with authenticated user and account information
* @return: ApiResponse with scheduled payments or error
* @example: GC_MCF_API_Utility.ApiResponse response = GC_CA_CCA_ScheduledPaymentsHandler.handle(req, context);
*/
    public static GC_MCF_API_Utility.ApiResponse handle(RestRequest req, GC_MCF_API_Utility.UserContext context) {
        try {
            accountId = context.accountId;
            currentUser = context.currentUser.Id;
            List<Account> accounts = [
                SELECT Id, CCAN__c, SOURCE__C 
                FROM Account 
                WHERE Id = :accountId 
                WITH USER_MODE
                LIMIT 1
            ];
            
            //Invoking this method to confirm if the user has required access to the record or not
            if(!GC_MCF_API_Utility.hasRecordAccess(currentUser, accountId)) {
                return new GC_MCF_API_Utility.ApiResponse(GC_MCF_API_Constants.HTTP_403, GC_MCF_API_Constants.ERROR_SUB_CODE_403_001, GC_MCF_API_Constants.MSG_INSUFFICIENT_ACCESS);
            } else {
                Account targetAccount = accounts[0];
                
                Map<String, Object> requestBody = new Map<String, Object>{
                    'cardNumber' => targetAccount.CCAN__c
                        };
                            GC_CA_Web_GetPaymentHistory.WebResponse webResp = 
                            GC_CA_Web_GetPaymentHistory.getFuturePaymentsByCard(
                                requestBody, 
                                targetAccount.SOURCE__C
                            );
                if(webResp.isSuccess) {
                    GC_CA_CCA_AccountManagementApiModels.ScheduledPaymentsResponse scheduledPaymentsResp = GC_CA_CCA_ScheduledPaymentsHandler.handleScheduledPaymentResponse(webResp);
                    System.enqueueJob(
                    new GC_CA_CatCentralIntegrationLogsQueueable(
                        'GetScheduledPayments',
                        'GC_CA_CCA_ScheduledPaymentsHandler',
                        req.httpMethod,
                        req.requestURI,
                        accountId,
                        null,
                        'Cat Central',
                        null,
                        JSON.serialize(req.requestURI),
                        JSON.serialize(scheduledPaymentsResp),
                        null,
                        webResp.isSuccess,
                        webResp.message
                    ));
                    return new GC_MCF_API_Utility.ApiResponse(scheduledPaymentsResp);
                } else {
                    System.enqueueJob(
                    new GC_CA_CatCentralIntegrationLogsQueueable(
                        'GetScheduledPayments',
                        'GC_CA_CCA_ScheduledPaymentsHandler',
                        req.httpMethod,
                        req.requestURI,
                        accountId,
                        null,
                        'Cat Central',
                        null,
                        JSON.serialize(req.requestURI),
                        JSON.serialize(webResp),
                        null,
                        webResp.isSuccess,
                        webResp.message
                    ));
                    return new GC_MCF_API_Utility.ApiResponse(webResp.statusCode, String.valueOf(webResp.statusCode), webResp.message);
                }
            }
        } catch (Exception e) {
            GC_CA_CatCentralIntegrationLogsQueueable logJob =
                    new GC_CA_CatCentralIntegrationLogsQueueable(
                        'GetScheduledPayments',
                        'GC_CA_CCA_ScheduledPaymentsHandler',
                        'POST',
                        'GC_CA_Web_GetPaymentHistory.getFuturePaymentsByCard',
                        accountId,
                        null,
                        'Test',
                        null,
                        null,
                        null,
                        null,
                        false,
                        e,
                        e.getMessage()
                    );
                System.enqueueJob(logJob);
            return new GC_MCF_API_Utility.ApiResponse(GC_MCF_API_Constants.HTTP_500, GC_MCF_API_Constants.ERROR_SUB_CODE_500_001, GC_MCF_API_Constants.MSG_UNCAUGHT_ERROR);
        }
    }

    private static GC_CA_CCA_AccountManagementApiModels.ScheduledPaymentsResponse handleScheduledPaymentResponse(GC_CA_Web_GetPaymentHistory.WebResponse webResp) {
        GC_CA_CCA_AccountManagementApiModels.ScheduledPaymentsResponse resp = new GC_CA_CCA_AccountManagementApiModels.ScheduledPaymentsResponse();
        List<GC_CA_CCA_AccountManagementApiModels.payments> payments = new List<GC_CA_CCA_AccountManagementApiModels.payments>();
        if (webResp?.resp?.paymentHistory == null || webResp.resp.paymentHistory.isEmpty()) {
            resp.payments = payments; 
            return resp;
        }
        for (GC_CA_Web_GetPaymentHistory.PmtHistoryItem item : webResp.resp.paymentHistory) {
            if (item == null) {
                continue; 
            }
            GC_CA_CCA_AccountManagementApiModels.payments payment = new GC_CA_CCA_AccountManagementApiModels.payments();
            payment.scheduledDate = GC_MCF_API_Utility.toUtcIsoString(item.datev, false);
            payment.paymentId = item.confirmationNumber;
            //payment.paymentType = item.paymentType;
            payment.amount = GC_MCF_API_Utility.toDecimal(item?.amount?.value);
            payments.add(payment);
            resp.payments = payments; 
        }
        return resp;
    }
}