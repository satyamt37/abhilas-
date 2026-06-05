/**
 * @description       : Handler for GET /contracts/{contractId}/invoices - returns list of invoices for a contract.
 *                      Uses GC_InvoiceController.getInvoicesData with contract Id and invoiceView from
 *                      getCountrySettingForContract (GC_Invoice_View__c). Maps to Cat Central InvoiceList schema.
 * @author            : rodrigo.tornielli@perficient.com
 * @date              : Feb 2026
 */
public with sharing class GC_CatC_Retail_ContractInvoicesHandler {

    public static GC_MCF_API_Utility.ApiResponse handle(RestRequest req) {
        try {
            /*String accountId = context.accountId;
            if (String.isBlank(accountId)) {
                return GC_MCF_API_Utility.buildMissingFieldError(GC_MCF_API_Constants.FIELD_ACCOUNT_ID);
            }*/

            String contractId = GC_MCF_API_Utility.extractParamIdFromUri('contracts', req.requestURI);
            if (String.isBlank(contractId)) {
                return GC_MCF_API_Utility.buildMissingFieldError(GC_MCF_API_Constants.FIELD_CONTRACT_ID);
            }

            // Validate contractId is valid Salesforce Id and type Contract_c__c
            try {
                Id cId = Id.valueOf(contractId);
                if (cId.getSObjectType() != Contract_c__c.SObjectType) {
                    return new GC_MCF_API_Utility.ApiResponse(
                        GC_MCF_API_Constants.HTTP_404,
                        GC_MCF_API_Constants.ERROR_SUB_CODE_404_001,
                        GC_MCF_API_Constants.MSG_CONTRACT_NOT_FOUND
                    );
                }
            } catch (Exception e) {
                return new GC_MCF_API_Utility.ApiResponse(
                    GC_MCF_API_Constants.HTTP_404,
                    GC_MCF_API_Constants.ERROR_SUB_CODE_404_001,
                    GC_MCF_API_Constants.MSG_CONTRACT_NOT_FOUND
                );
            }

            // User must have access to the contract and contract must belong to user's account
            if (!GC_MCF_API_Utility.hasRecordAccess(UserInfo.getUserId(), contractId)) {
                return new GC_MCF_API_Utility.ApiResponse(
                    GC_MCF_API_Constants.HTTP_403,
                    GC_MCF_API_Constants.ERROR_SUB_CODE_403_001,
                    GC_MCF_API_Constants.MSG_INSUFFICIENT_ACCESS
                );
            }

            // Ensure contract belongs to the account from context
            List<Contract_c__c> contracts = [
                SELECT Id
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

            // Invoice view from country settings for contract (US, CA, MX, AU - Invoice View)
            TA_Country__c country = GC_InvoiceController.getCountrySettingForContract(Id.valueOf(contractId));
            String invoiceView = (country != null && String.isNotBlank(country.GC_Invoice_View__c))
                ? country.GC_Invoice_View__c
                : null;

            // Get invoices via EBS - Get Invoice List (getInvoicesData)
            List<GC_Web_GetInvoices.InvoiceDetails> invoiceDetailsList;
            List<GP_hovIntegration.hovDocument> hovDocumentList;
            try {
                switch on invoiceView {
                    when 'getFrInvoices'{
                        invoiceDetailsList = GC_InvoiceController.getInvoicesData(Id.valueOf(contractId), invoiceView);
                    }                        
                    when 'getInvoicesData'{
                        invoiceDetailsList = GC_InvoiceController.getInvoicesData(Id.valueOf(contractId), invoiceView);
                    }
                    when 'getInvoices'{
                        hovDocumentList = GC_InvoiceController.getInvoices(Id.valueOf(contractId));
                    }
                    when else {
                        hovDocumentList = GC_InvoiceController.getInvoices(Id.valueOf(contractId));
                    }
                }
                //invoiceDetailsList = GC_InvoiceController.getInvoicesData(Id.valueOf(contractId), invoiceView);
            } catch (Exception e) {
                System.debug(LoggingLevel.ERROR, 'getInvoicesData failed: ' + e.getMessage());
                return new GC_MCF_API_Utility.ApiResponse(
                    GC_MCF_API_Constants.HTTP_500,
                    GC_MCF_API_Constants.ERROR_SUB_CODE_500_001,
                    GC_MCF_API_Constants.MSG_UNCAUGHT_ERROR
                );
            }

            GC_CatCentral_RetailApiModels.InvoiceListResponse response = new GC_CatCentral_RetailApiModels.InvoiceListResponse();
            response.invoices = new List<GC_CatCentral_RetailApiModels.InvoiceListItem>();
            if (hovDocumentList != null && !hovDocumentList.isEmpty()) {
                for (GP_hovIntegration.hovDocument doc : hovDocumentList) {
                    GC_CatCentral_RetailApiModels.InvoiceListItem item = new GC_CatCentral_RetailApiModels.InvoiceListItem();
                    item.invoiceNumber = doc.CA_GIN;
                    item.accountName = doc.CA_GNM;
                    item.dueDate = formatDateYMD(Date.valueOf(doc.CA_GDT));
                    item.invoiceAmount = doc.CA_GAMT;
                    response.invoices.add(item);
                }
            } else if (invoiceDetailsList != null && !invoiceDetailsList.isEmpty()) {
                for (GC_Web_GetInvoices.InvoiceDetails inv : invoiceDetailsList) {
                    GC_CatCentral_RetailApiModels.InvoiceListItem item = new GC_CatCentral_RetailApiModels.InvoiceListItem();
                    item.invoiceNumber = inv.invoiceNumber;
                    item.accountName = inv.customerName;
                    item.dueDate = formatDateYMD(inv.dueDate);
                    item.invoiceAmount = inv.amount;
                    response.invoices.add(item);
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

    /**
     * @description       : Date as YYYY-MM-DD per API spec (RFC 3339 date).
     */
    private static String formatDateYMD(Date d) {
        if (d == null) return null;
        return String.valueOf(d.year()) + '-' +
               String.valueOf(d.month()).leftPad(2, '0') + '-' +
               String.valueOf(d.day()).leftPad(2, '0');
    }
}