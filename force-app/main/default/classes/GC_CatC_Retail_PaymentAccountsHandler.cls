/**
 * @description       : Handler for GET /contracts/{contractId}/paymentAccounts.
 *                      For US: calls Western Union GetWalletInfo (Speedpay) and maps wallets to Cat Central schema.
 *                      Other countries: not implemented at this time.
 * @author            : rodrigo.tornielli@perficient.com
 * @date              : Feb 2026
 */
public with sharing class GC_CatC_Retail_PaymentAccountsHandler {

    public static GC_MCF_API_Utility.ApiResponse handle(RestRequest req) {
        try {
            String contractId = GC_MCF_API_Utility.extractParamIdFromUri('contracts', req.requestURI);
            if (String.isBlank(contractId)) {
                return GC_MCF_API_Utility.buildMissingFieldError(GC_MCF_API_Constants.FIELD_CONTRACT_ID);
            }

            List<Contract_c__c> contracts = [
                SELECT Id, Account__c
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

            String countryCode = GC_MCF_API_Utility.getCountryCode();
            if (countryCode != 'US') {
                return new GC_MCF_API_Utility.ApiResponse(
                    GC_MCF_API_Constants.HTTP_501,
                    GC_MCF_API_Constants.ERROR_SUB_CODE_501_001,
                    GC_MCF_API_Constants.MSG_NOT_IMPLEMENTED
                );
            }

            // US: use Western Union wallet info
            List<GC_WesternUnion.WalletRecord> wallets;
            try {
                wallets = GC_WesternUnion.getWalletInfo(contractId);
            } catch (Exception e) {
                return new GC_MCF_API_Utility.ApiResponse(
                    GC_MCF_API_Constants.HTTP_500,
                    GC_MCF_API_Constants.ERROR_SUB_CODE_500_001,
                    GC_MCF_API_Constants.MSG_UNCAUGHT_ERROR
                );
            }

            GC_CatCentral_RetailApiModels.GetPaymentAccountsResponse response =
                new GC_CatCentral_RetailApiModels.GetPaymentAccountsResponse();
            response.paymentAccounts = new List<GC_CatCentral_RetailApiModels.PaymentAccount>();

            if (wallets != null) {
                for (GC_WesternUnion.WalletRecord w : wallets) {
                    GC_CatCentral_RetailApiModels.PaymentAccount pa =
                        new GC_CatCentral_RetailApiModels.PaymentAccount();
                    pa.paymentAccountId = w.walletId;
                    pa.accountNumber = w.accountNumber;
                    pa.routingNumber = w.routingNumber;
                    // Western Union wallets used here are ACH bank accounts
                    pa.paymentAccountType = 'ACH';
                    pa.nickname = w.nickName;
                    response.paymentAccounts.add(pa);
                }
            }

            return new GC_MCF_API_Utility.ApiResponse(response);

        } catch (Exception e) {
            return new GC_MCF_API_Utility.ApiResponse(
                GC_MCF_API_Constants.HTTP_500,
                GC_MCF_API_Constants.ERROR_SUB_CODE_500_001,
                GC_MCF_API_Constants.MSG_UNCAUGHT_ERROR
            );
        }
    }
}