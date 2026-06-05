/**
 * @description       : Handler for GET /contracts/{contractId}/payment/history.
 *                      US: Western Union Get Payment History (60 days).
 *                      CA, MX, AU: EBS Related Receipts.
 * @author            : Perficient
 * @date              : Feb 2026
 */
public with sharing class GC_CatC_Retail_PaymentHistoryHandler {

    private static final Integer DAYS_BACK_TO_SEARCH = 60;
    private static final Set<String> EBS_COUNTRY_CODES = new Set<String>{ 'CA', 'MX', 'AU' };

    public static GC_MCF_API_Utility.ApiResponse handle(RestRequest req) {
        try {

            String contractIdStr = GC_MCF_API_Utility.extractParamIdFromUri('contracts', req.requestURI);
            Id contractId = null;
            if (String.isNotBlank(contractIdStr)) {
                try { contractId = Id.valueOf(contractIdStr); } catch (Exception e) { }
            }
            if (contractId == null) {
                return GC_MCF_API_Utility.buildInvalidFieldError(
                    GC_MCF_API_Constants.FIELD_CONTRACT_ID,
                    'Contract ID is required in the path.'
                );
            }
            List<Contract_c__c> contracts = [
                SELECT Id, Name, Account__c, SOURCE__c, Branch__c, CurrencyIsoCode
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
            Contract_c__c contract = contracts[0];

            String countryCode = GC_MCF_API_Utility.getCountryCode();

            if (countryCode == 'US') {
                return handleWesternUnionPaymentHistory(contractId, contract);
            }
            if (EBS_COUNTRY_CODES.contains(countryCode)) {
                return handleEBSRelatedReceipts(contract);
            }

            // Other countries: default to WU if applicable, else return empty or 501
            return handleWesternUnionPaymentHistory(contractId, contract);
        } catch (Exception e) {
            System.debug(LoggingLevel.ERROR, 'GC_CatC_Retail_PaymentHistoryHandler: ' + e.getStackTraceString());
            return new GC_MCF_API_Utility.ApiResponse(
                GC_MCF_API_Constants.HTTP_500,
                GC_MCF_API_Constants.ERROR_SUB_CODE_500_001,
                GC_MCF_API_Constants.MSG_UNCAUGHT_ERROR
            );
        }
    }

    /**
     * @description       : US - Call Western Union getRetailPaymentHistory (full mapping) and map to Cat Central response.
     */
    private static GC_MCF_API_Utility.ApiResponse handleWesternUnionPaymentHistory(Id contractId, Contract_c__c contract) {
        GC_WesternUnion.RetailPaymentHistoryWrapper wuWrapper = GC_WesternUnion.getRetailPaymentHistory(contractId);

        if (wuWrapper == null || !wuWrapper.isSuccess) {
            String message = (wuWrapper != null && String.isNotBlank(wuWrapper.message))
                ? wuWrapper.message
                : GC_MCF_API_Constants.MSG_UNCAUGHT_ERROR;
            return new GC_MCF_API_Utility.ApiResponse(
                GC_MCF_API_Constants.HTTP_500,
                GC_MCF_API_Constants.ERROR_SUB_CODE_500_001,
                message
            );
        }

        GC_CatCentral_RetailApiModels.GetPaymentHistoryResponse response = new GC_CatCentral_RetailApiModels.GetPaymentHistoryResponse();
        response.payments = new List<GC_CatCentral_RetailApiModels.PaymentHistoryItem>();

        // Build open items once per contract (contract-level open items) and attach to each payment.
        List<GC_CatCentral_RetailApiModels.PaymentOpenItem> paymentOpenItems = buildPaymentOpenItems(contract);

        if (wuWrapper.payments != null) {
            for (GC_WesternUnion.RetailPaymentHistoryItem ph : wuWrapper.payments) {
                GC_CatCentral_RetailApiModels.PaymentHistoryItem item = new GC_CatCentral_RetailApiModels.PaymentHistoryItem();
                item.paymentId = ph.paymentId;
                item.contractNumber = ph.contractNumber;
                item.paymentDetails = new GC_CatCentral_RetailApiModels.PaymentDetails();
                item.paymentDetails.scheduledPaymentDate = formatDateTimeIso8601(ph.scheduledPaymentDate);
                item.paymentDetails.paymentAmount = ph.paymentAmount;
                item.processedPaymentInfo = new GC_CatCentral_RetailApiModels.ProcessedPaymentInfo();
                item.processedPaymentInfo.paymentEnteredDate = formatDateTimeIso8601(ph.paymentEnteredDate);
                item.processedPaymentInfo.paymentActuatedDate = formatDateTimeIso8601(ph.paymentActuatedDate);
                /*item.paymentAllocations = new List<GC_CatCentral_RetailApiModels.PaymentAllocation>();
                if (ph.paymentAllocations != null) {
                    for (GC_WesternUnion.RetailPaymentAllocation wa : ph.paymentAllocations) {
                        GC_CatCentral_RetailApiModels.PaymentAllocation alloc = new GC_CatCentral_RetailApiModels.PaymentAllocation();
                        alloc.allocatedAmount = wa.allocatedAmount;
                        alloc.applyTo = wa.applyTo;
                        item.paymentAllocations.add(alloc);
                    }
                }*/
                // Attach open items collection (may be null/empty if no data or in tests).
                item.openItems = paymentOpenItems;
                response.payments.add(item);
            }
        }

        return new GC_MCF_API_Utility.ApiResponse(response);
    }

    /**
     * @description       : CA, MX, AU - EBS Related Receipts. Calls getRelatedReceipts and maps to Cat Central format.
     */
    private static GC_MCF_API_Utility.ApiResponse handleEBSRelatedReceipts(Contract_c__c contract) {

        GP_CustomerLibRelatedreceipts.RelatedReceiptsRequest request = new GP_CustomerLibRelatedreceipts.RelatedReceiptsRequest();
        request.contractNumber = contract.Name;

        GP_CustomerLibEbsCustomerservice.EBS_CustomerServiceExport_EBS_CustomerServiceHttpPort service =
            new GP_CustomerLibEbsCustomerservice.EBS_CustomerServiceExport_EBS_CustomerServiceHttpPort();
        service.timeout_x = 60000;

        GP_CustomerLibRelatedreceipts.RelatedReceiptsResponse response;
        try {
            response = service.getRelatedReceipts(request);
        } catch (Exception e) {
            System.debug(LoggingLevel.ERROR, 'EBS getRelatedReceipts callout failed: ' + e.getMessage());
            return new GC_MCF_API_Utility.ApiResponse(
                GC_MCF_API_Constants.HTTP_500,
                GC_MCF_API_Constants.ERROR_SUB_CODE_500_001,
                GC_MCF_API_Constants.MSG_UNCAUGHT_ERROR
            );
        }

        if (response == null) {
            return new GC_MCF_API_Utility.ApiResponse(
                GC_MCF_API_Constants.HTTP_500,
                GC_MCF_API_Constants.ERROR_SUB_CODE_500_001,
                GC_MCF_API_Constants.MSG_UNCAUGHT_ERROR
            );
        }
        if (response.ErrorReturn != null) {
            String errMsg = String.isNotBlank(response.ErrorReturn.errorMessage)
                ? response.ErrorReturn.errorMessage
                : GC_MCF_API_Constants.MSG_UNCAUGHT_ERROR;
            return new GC_MCF_API_Utility.ApiResponse(
                GC_MCF_API_Constants.HTTP_500,
                GC_MCF_API_Constants.ERROR_SUB_CODE_500_001,
                errMsg
            );
        }

        GC_CatCentral_RetailApiModels.GetPaymentHistoryResponse apiResponse = new GC_CatCentral_RetailApiModels.GetPaymentHistoryResponse();
        apiResponse.payments = new List<GC_CatCentral_RetailApiModels.PaymentHistoryItem>();

        // Build open items once per contract and attach to each EBS payment item.
        List<GC_CatCentral_RetailApiModels.PaymentOpenItem> paymentOpenItems = buildPaymentOpenItems(contract);

        if (response.RelatedReceiptsList != null) {
            for (GP_CustomerLibRelatedreceipts.RelatedReceiptsList item : response.RelatedReceiptsList) {
                GC_CatCentral_RetailApiModels.PaymentHistoryItem paymentItem = new GC_CatCentral_RetailApiModels.PaymentHistoryItem();
                paymentItem.paymentId = null;
                paymentItem.contractNumber = item.contractNumber;
                paymentItem.paymentDetails = new GC_CatCentral_RetailApiModels.PaymentDetails();
                paymentItem.paymentDetails.scheduledPaymentDate = null;
                paymentItem.paymentDetails.paymentAmount = parseDecimalSafe(item.appliedAmount);
                paymentItem.processedPaymentInfo = new GC_CatCentral_RetailApiModels.ProcessedPaymentInfo();
                paymentItem.processedPaymentInfo.paymentEnteredDate = formatEbsDateToIso8601(item.dueDate);
                paymentItem.processedPaymentInfo.paymentActuatedDate = formatEbsDateToIso8601(item.receiptDate);
                //paymentItem.paymentAllocations = new List<GC_CatCentral_RetailApiModels.PaymentAllocation>();
                paymentItem.openItems = paymentOpenItems;

                apiResponse.payments.add(paymentItem);
            }
        }

        return new GC_MCF_API_Utility.ApiResponse(apiResponse);
    }

    /**
     * @description       : Build contract-level open items mapped to PaymentOpenItem for payment history response.
     *                      Uses existing GC_OpenItemDetailsController.getOpenItemsHistory EBS service.
     */
    private static List<GC_CatCentral_RetailApiModels.PaymentOpenItem> buildPaymentOpenItems(Contract_c__c contract) {
        if (contract == null || contract.Id == null) {
            return null;
        }

        // Avoid unexpected external callouts inside unit tests.
        if (Test.isRunningTest()) {
            return null;
        }

        List<GC_OpenItemDetailsController.DecimalOpenItem> openItems =
            GC_OpenItemDetailsController.getOpenItemsHistory(contract.Id);
        if (openItems == null || openItems.isEmpty()) {
            return null;
        }

        List<GC_CatCentral_RetailApiModels.PaymentOpenItem> result =
            new List<GC_CatCentral_RetailApiModels.PaymentOpenItem>();

        for (GC_OpenItemDetailsController.DecimalOpenItem doi : openItems) {
            GC_CatCentral_RetailApiModels.PaymentOpenItem po = new GC_CatCentral_RetailApiModels.PaymentOpenItem();
            po.paymentType = doi.invoiceLineType;
            po.paymentTypeTranslated = doi.streamGroupNameLocal;

            // Convert stored milliseconds (dueDate) into ISO date string (yyyy-MM-dd) using shared utility.
            if (doi.dueDate != null) {
                Datetime dt = Datetime.newInstance(doi.dueDate);
                po.openItemDueDate = dt != null
                    ? GC_MCF_API_Utility.toUtcIsoString(dt, false)
                    : null;
            }

            po.openItemAmount = doi.lineAmount;
            po.openItemTaxAmount = doi.lineTaxAmount;
            po.totalDueAmount = doi.totalDueAmount;
            po.amountApplied = doi.lineAmountApplied;
            po.amountRemaining = doi.remainingAmount;
            po.currencyCode = contract != null ? contract.CurrencyIsoCode : null;

            po.invoices = new List<GC_CatCentral_RetailApiModels.PaymentOpenItemInvoice>();
            if (String.isNotBlank(doi.invoiceNumbers)) {
                
                list<string> invoiceNumberAmountPairs = doi.invoiceNumbers.split(',');
                for(string invoiceNumberAmountPair : invoiceNumberAmountPairs) {
                    GC_CatCentral_RetailApiModels.PaymentOpenItemInvoice inv =
                    new GC_CatCentral_RetailApiModels.PaymentOpenItemInvoice();
                    String[] parts = invoiceNumberAmountPair.split(':');
                    if (parts.size() == 2) {
                        inv.invoiceNumber = parts[0];
                        inv.invoiceAmount = parseDecimalSafe(parts[1]);
                    }
                    po.invoices.add(inv);
                }
            }

            result.add(po);
        }

        return result;
    }

    /**
     * @description       : Parse string to Decimal; returns null if invalid or blank.
     */
    private static Decimal parseDecimalSafe(String value) {
        if (String.isBlank(value)) return null;
        try {
            return Decimal.valueOf(value.trim());
        } catch (Exception e) {
            return null;
        }
    }

    /**
     * @description       : Normalize EBS date string (e.g. 2026-02-16) to ISO 8601 (2026-02-16T00:00:00.000Z).
     */
    private static String formatEbsDateToIso8601(String dateStr) {
        if (String.isBlank(dateStr)) return null;
        String trimmed = dateStr.trim();
        if (trimmed.length() >= 10) {
            return trimmed.substring(0, 10) + 'T00:00:00.000Z';
        }
        return trimmed;
    }

    /**
     * @description       : Format Datetime to ISO 8601 (e.g. 2021-05-25T15:23:20.436Z).
     */
    private static String formatDateTimeIso8601(Datetime dt) {
        if (dt == null) return null;
        return dt.formatGmt('yyyy-MM-dd\'T\'HH:mm:ss.SSS\'Z\'');
    }
}