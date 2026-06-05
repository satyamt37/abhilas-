/**
 * @description: REST Resource to retrieve payments accounts for a specific account.
 * @author: Anupam Shrivastava (Perficient)
 * @date: Feb 2026
 */
public with sharing class GC_CA_CCA_BankAccountsHandler {
    public static Boolean isAPIRequest = false;
    public static String currentUser;
    /**
   * @description: Retrieves  payment accounts for the specified account.
   * @param req: RestRequest from API endpoint
   * @param context: UserContext with authenticated user and account information
   * @return: ApiResponse with scheduled payments or error
   * @example: GC_MCF_API_Utility.ApiResponse response = GC_CA_CCA_BankAccountsHandler.handle(req, context);
   */
    public static GC_MCF_API_Utility.ApiResponse handle(RestRequest req,  GC_MCF_API_Utility.UserContext context) {
        try {
            String accountId = context.accountId;
            currentUser = context.currentUser.Id;
      
            //Invoking this method to confirm if the user has required access to the record or not
            if(!GC_MCF_API_Utility.hasRecordAccess(currentUser, accountId)) {
                return new GC_MCF_API_Utility.ApiResponse(GC_MCF_API_Constants.HTTP_403, GC_MCF_API_Constants.ERROR_SUB_CODE_403_001, GC_MCF_API_Constants.MSG_INSUFFICIENT_ACCESS);
            } else {
                Account account = [SELECT Id, SOURCE__C FROM Account WHERE Id = :context.accountId WITH USER_MODE];
                if(account == null) {
                    return new GC_MCF_API_Utility.ApiResponse(GC_MCF_API_Constants.HTTP_404, GC_MCF_API_Constants.ERROR_SUB_CODE_404_001, GC_MCF_API_Constants.MSG_ACCOUNT_NOT_FOUND);
                } else {
                    // Map<String, Object > params = GC_CA_CCA_BankAccountsHandler.buildParams(account.Id); //building this param

                    isAPIRequest = true;
                    GC_CA_Web_GetPayors.WebResponse response = GC_CA_BankInfoController.showBankAccounts(account.Id);
                        if(response != null) {
                            List< GC_CA_CCA_AccountManagementApiModels.PaymentAccount> paymentAccounts = new List<GC_CA_CCA_AccountManagementApiModels.PaymentAccount>();
                            paymentAccounts = GC_CA_CCA_BankAccountsHandler.handlePaymentAccountsResponse(response);
                            if(!paymentAccounts.isEmpty()) {
                                Map<String, Object> responseWrapper = new Map<String, Object>{
                                  //  'paymentAccounts' => new List<Object>{ paymentAccounts }
                                    'paymentAccounts' => paymentAccounts 
                                  };
                                  System.enqueueJob(
                                    new GC_CA_CatCentralIntegrationLogsQueueable(
                                     'BankAccountsHandler','GC_CA_CCA_BankAccountsHandler',req.httpMethod,req.requestURI,accountId, null,'Cat Central',null,JSON.serialize(req.requestURI),JSON.serialize(responseWrapper),null,true,null
                                    ));
                                  return new GC_MCF_API_Utility.ApiResponse(responseWrapper);
                            } else {
                                System.enqueueJob(
                                    new GC_CA_CatCentralIntegrationLogsQueueable(
                                     'BankAccountsHandler','GC_CA_CCA_BankAccountsHandler',req.httpMethod,req.requestURI,accountId, null,'Cat Central',null,JSON.serialize(req.requestURI),JSON.serialize('Payment Accounts Not Found'),null,true,null
                                    ));
                                return new GC_MCF_API_Utility.ApiResponse(GC_MCF_API_Constants.HTTP_404, GC_MCF_API_Constants.ERROR_SUB_CODE_404_001, 'Payment Accounts Not Found');
                            }
                        }
                    }
                }
                return new GC_MCF_API_Utility.ApiResponse(GC_MCF_API_Constants.HTTP_500, GC_MCF_API_Constants.ERROR_SUB_CODE_500_001, GC_MCF_API_Constants.MSG_UNCAUGHT_ERROR);
            
        } catch(Exception e) {
            System.enqueueJob(new GC_CA_CatCentralIntegrationLogsQueueable(
                                    'BankAccountsHandler','GC_CA_CCA_BankAccountsHandler',req.httpMethod,req.requestURI,context.accountId, null,'Cat Central',null,JSON.serialize(req.requestURI),null,null,false,e,e.getMessage()
                             ));
            return new GC_MCF_API_Utility.ApiResponse(GC_MCF_API_Constants.HTTP_500, GC_MCF_API_Constants.ERROR_SUB_CODE_500_001, GC_MCF_API_Constants.MSG_UNCAUGHT_ERROR);
        }
    }
    
    public static List<GC_CA_CCA_AccountManagementApiModels.PaymentAccount> handlePaymentAccountsResponse(GC_CA_Web_GetPayors.WebResponse response) {
        List<GC_CA_CCA_AccountManagementApiModels.PaymentAccount> paymentAccounts = new List<GC_CA_CCA_AccountManagementApiModels.PaymentAccount>();
        
        if(response == null || response.resp == null || response.resp.payors == null || response.resp.payors.isEmpty()) {
            return paymentAccounts;
        }
        
        for(GC_CA_Web_GetPayors.PayorItem payorItem : response.resp.payors) {
            if(payorItem == null) {
                continue;
            }
            
            GC_CA_CCA_AccountManagementApiModels.PaymentAccount paymentAccount = new GC_CA_CCA_AccountManagementApiModels.PaymentAccount();
            
            paymentAccount.accountNumber = payorItem.accountNumber != null ? payorItem.accountNumber : null;
            paymentAccount.bankName = payorItem.bankName != null ? payorItem.bankName : null;
            paymentAccount.routingNumber = payorItem.routingNumber != null ? payorItem.routingNumber : null;
            paymentAccount.accountType = payorItem.accountType != null ? payorItem.accountType : null;
            paymentAccount.accountTitle = payorItem.accountTitle != null ? payorItem.accountTitle : null;
            paymentAccount.accountHolderName = payorItem.name != null ? payorItem.name : null;
            
            // Map isBusinessAccount - handle string "true"/"false" or boolean
            if(payorItem.isBusinessAccount != null) {
                String boolStr = String.valueOf(payorItem.isBusinessAccount).toLowerCase();
                    paymentAccount.isBusinessAccount = (boolStr == 'true');
                } else {
                    paymentAccount.isBusinessAccount = (Boolean)payorItem.isBusinessAccount;
                }
            
            // Map address
            if(payorItem.address != null) {
                GC_CA_CCA_AccountManagementApiModels.Address address = new GC_CA_CCA_AccountManagementApiModels.Address();
                address.line1 = payorItem.address.line1 != null ? payorItem.address.line1 : null;
                address.line2 = payorItem.address.line2 != null ? payorItem.address.line2 : null;
                address.line3 = payorItem.address.line3 != null ? payorItem.address.line3 : null;
                address.city = payorItem.address.city != null ? payorItem.address.city : null;
                address.state = payorItem.address.stateProvince != null ? payorItem.address.stateProvince : null;
                address.zipCode = payorItem.address.postalCode != null ? payorItem.address.postalCode : null;
                paymentAccount.address = address;
            }
            
            paymentAccounts.add(paymentAccount);
        }
        
        return paymentAccounts;
    }
}