public with sharing class GC_CatCentral_OpenItemsHandler {
    public static GC_MCF_API_Utility.ApiResponse handle(RestRequest req) {
        try {
            Id contractId = extractContractIdFromUri(req.requestURI);
            if (contractId == null) {
                return GC_MCF_API_Utility.buildMissingFieldError(GC_MCF_API_Constants.FIELD_CONTRACT_ID);
            }
            GC_CatCentral_RetailApiModels.OpenItemHistoryResponse responseModel = buildOpenItemHistoryResponse(contractId);
            GC_MCF_API_Utility.ApiResponse response = new GC_MCF_API_Utility.ApiResponse(responseModel);
            return response;
        }
        catch (Exception e) {
            return new GC_MCF_API_Utility.ApiResponse(
                GC_MCF_API_Constants.HTTP_500,
                GC_MCF_API_Constants.ERROR_SUB_CODE_500_001,
                GC_MCF_API_Constants.MSG_UNCAUGHT_ERROR
            );
        }
    }
    private static Id extractContractIdFromUri(String requestUri) {
        if (String.isBlank(requestUri)) return null;
        String[] segments = requestUri.split('/');
        for (Integer i = 0; i < segments.size() - 1; i++) {
            if (segments[i] == 'contracts' && i + 1 < segments.size()) {
                return segments[i + 1];
            }
        }
        return null;
    }
    private static GC_CatCentral_RetailApiModels.OpenItemHistoryResponse buildOpenItemHistoryResponse (Id contractId){
        contract_c__c contract = [SELECT Id, Name, currencyISOCode FROM contract_c__c WHERE Id = :contractId WITH USER_MODE LIMIT 1];
        list<GC_OpenItemDetailsController.DecimalOpenItem> openItems = GC_OpenItemDetailsController.getOpenItemsHistory(contractId);
        GC_CatCentral_RetailApiModels.OpenItemHistoryResponse responseModel = new GC_CatCentral_RetailApiModels.OpenItemHistoryResponse();
        responseModel.openItems = new list<GC_CatCentral_RetailApiModels.OpenItem>();
        for(GC_OpenItemDetailsController.DecimalOpenItem doi : openItems) {
            GC_CatCentral_RetailApiModels.OpenItem oi = new GC_CatCentral_RetailApiModels.OpenItem();
            oi.invoices = new List<GC_CatCentral_RetailApiModels.Invoice>();
            for(String invoiceNumber : doi.invoiceNumbers.split(',')) {
                GC_CatCentral_RetailApiModels.Invoice inv = new GC_CatCentral_RetailApiModels.Invoice();
                inv.invoiceNumber = invoiceNumber.substringBefore(':');
                inv.invoiceAmount = Decimal.valueOf(invoiceNumber.substringAfter(':'));
                oi.invoices.add(inv);
            }
            oi.dueDate = DateTime.newInstance(doi.dueDate).date().format();
            oi.openItemAmount = doi.lineAmount;
            oi.openItemTaxAmount = doi.lineTaxAmount;
            oi.totalDueAmount = doi.totalDueAmount;
            oi.amountApplied = doi.lineAmountApplied;
            oi.amountRemaining = doi.remainingAmount;
            oi.streamGroupName = doi.invoiceLineType;
            oi.streamGroupNameLocal = doi.streamGroupNameLocal;
            oi.currencyCode = contract.currencyISOCode;
            oi.contractNumber = contract.Name;
            responseModel.openItems.add(oi);
        }
        return responseModel;
    }
}