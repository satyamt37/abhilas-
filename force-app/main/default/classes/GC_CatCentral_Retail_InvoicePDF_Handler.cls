/**
* @description       : Handler for GET /contracts/{contractId}/Invoice.
 *                      US/CA: Get HOV Invoice.
 * 						AU: Get Invoice List
 * @author            : Perficient
 * @date              : Feb 2026 
 */public with sharing class GC_CatCentral_Retail_InvoicePDF_Handler {

    public static GC_MCF_API_Utility.ApiResponse handle(RestRequest req) {
        try {
            Id contractId = GC_MCF_API_Utility.extractContractIdFromUri(req.requestURI);
            if (contractId == null) {
                return GC_MCF_API_Utility.buildMissingFieldError(GC_MCF_API_Constants.FIELD_CONTRACT_ID);
            }
            String invoiceNumber = extractInvoiceNumberFromUri(req.requestURI);
            if (String.isBlank(invoiceNumber)) {
                return GC_MCF_API_Utility.buildMissingFieldError(GC_MCF_API_Constants.FIELD_INVOICE_NUMBER);
            }
            
            // Read query parameters from the URL
            String countryCode = req.params != null ? req.params.get(GC_MCF_API_Constants.FIELD_COUNTRY_CODE) : null;
            if (String.isBlank(countryCode)) {
                return GC_MCF_API_Utility.buildMissingFieldError(GC_MCF_API_Constants.FIELD_COUNTRY_CODE);
            }
            countryCode = countryCode.toUpperCase();
            if (countryCode == null) {
                return new GC_MCF_API_Utility.ApiResponse(
                    GC_MCF_API_Constants.HTTP_500,
                    GC_MCF_API_Constants.ERROR_SUB_CODE_500_001,
                    GC_MCF_API_Constants.MSG_INVALID_COUNTRY_CODE
                );
            }
            // Allowed country codes come from GP_Properties__c custom setting "CatCentral InvoicePDF Countries"
            Set<String> allowedCountryCodes = getAllowedCountryCodesFromSettings();
            if (allowedCountryCodes.isEmpty()) {
                return new GC_MCF_API_Utility.ApiResponse(
                    GC_MCF_API_Constants.HTTP_500,
                    GC_MCF_API_Constants.ERROR_SUB_CODE_500_001,
                    GC_MCF_API_Constants.MSG_ALLOWED_COUNTRY_CODES_NOT_CONFIGURED
                );
            }
            if (!allowedCountryCodes.contains(countryCode)) {
                return GC_MCF_API_Utility.buildInvalidFieldError(
                    GC_MCF_API_Constants.FIELD_COUNTRY_CODE,
                    GC_MCF_API_Constants.MSG_INVALID_COUNTRY_CODE
                );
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
            List<Contract_c__c> contracts = [
                SELECT Id, Name, SOURCE__c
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

            if (allowedCountryCodes.contains(countryCode)) {
                GC_CatCentral_RetailApiModels.AmortizationDocumentResponse responseModel = buildHOVInvoicePDFResponse(contractId,invoiceNumber,countryCode);
                if (responseModel == null || String.isBlank(responseModel.documentContent)) {
                    return GC_MCF_API_Utility.buildInvalidFieldError(
                        GC_MCF_API_Constants.FIELD_COUNTRY_CODE,
                        GC_MCF_API_Constants.MSG_INVOICE_LETTER_NOT_FOUND
                    );
                }
            	GC_MCF_API_Utility.ApiResponse HOVresponse = new GC_MCF_API_Utility.ApiResponse(responseModel);
            	return HOVresponse;
            }
            if (countryCode == 'AU') {
                GC_CatCentral_RetailApiModels.AmortizationDocumentResponse ebsresponseModel = buildEBSInvoicePDFResponse(contractId,invoiceNumber,countryCode);
                if (ebsresponseModel == null || String.isBlank(ebsresponseModel.documentContent)) {
                    return GC_MCF_API_Utility.buildInvalidFieldError(
                        GC_MCF_API_Constants.FIELD_COUNTRY_CODE,
                        GC_MCF_API_Constants.MSG_INVOICE_LETTER_NOT_FOUND
                    );
                }
            	GC_MCF_API_Utility.ApiResponse EBSresponse = new GC_MCF_API_Utility.ApiResponse(ebsresponseModel);
            	return EBSresponse;
            }
            // Default case: unsupported country 
            return new GC_MCF_API_Utility.ApiResponse( 
                GC_MCF_API_Constants.HTTP_400, 
                GC_MCF_API_Constants.ERROR_SUB_CODE_400_001, 
                 GC_MCF_API_Constants.MSG_INVALID_COUNTRY_CODE );
            }
        catch (Exception e) {
            return new GC_MCF_API_Utility.ApiResponse(
                GC_MCF_API_Constants.HTTP_500,
                GC_MCF_API_Constants.ERROR_SUB_CODE_500_001,
                GC_MCF_API_Constants.MSG_UNCAUGHT_ERROR
            );
        }
    }
    //HOV Get Invoice call for 'US' and 'CA' country.
     private static GC_CatCentral_RetailApiModels.AmortizationDocumentResponse buildHOVInvoicePDFResponse(Id contractId, String invoiceNumber, String countryCode){
         GP_hovIntegration.RetailHOVInvoiceResponse hovInvoiceresponse = GP_hovIntegration.getPDFdataForCatCentral(contractId,invoiceNumber,countryCode);

        GC_CatCentral_RetailApiModels.AmortizationDocumentResponse responseModel = new GC_CatCentral_RetailApiModels.AmortizationDocumentResponse();
        responseModel.documentName = hovInvoiceresponse.docName;
        responseModel.documentContent = hovInvoiceresponse.docPdf;

        return responseModel;
     }
     //EBS call for 'AU' country.
     private static GC_CatCentral_RetailApiModels.AmortizationDocumentResponse buildEBSInvoicePDFResponse(Id contractId, String invoiceNumber, String countryCode){
        GC_InvoiceDataController.RetailEBSInvoiceResponse webresponse = GC_InvoiceDataController.generateInvoiceDataPDF(contractId,invoiceNumber,countryCode);

        GC_CatCentral_RetailApiModels.AmortizationDocumentResponse ebsresponseModel = new GC_CatCentral_RetailApiModels.AmortizationDocumentResponse();
        ebsresponseModel.documentName = webresponse.docName;
        ebsresponseModel.documentContent = webresponse.docPdf;

        return ebsresponseModel;
     }
     private static Set<String> getAllowedCountryCodesFromSettings() {
        Set<String> codes = new Set<String>();
        try {
            GP_Properties__c prop = GP_Properties__c.getInstance('CatCentral InvoicePDF Countries');
            if (prop != null && String.isNotBlank(prop.Long_Value__c)) {
                for (String code : prop.Long_Value__c.split(',')) {
                    String trimmed = code != null ? code.trim().toUpperCase() : null;
                    if (!String.isBlank(trimmed)) {
                        codes.add(trimmed);
                    }
                }
                if (!codes.isEmpty()) {
                    return codes;
                }
            }
        } catch (Exception e) {
            System.debug(LoggingLevel.WARN, 'GC_CatCentral_Retail_InvoicePDF_Handler.getAllowedCountryCodesFromSettings: ' + e.getMessage());
        }
        return codes;
    }
     public static String extractInvoiceNumberFromUri(String requestUri) {
        if (String.isBlank(requestUri)) return null;
        String[] segments = requestUri.split('/');
        for (Integer i = 0; i < segments.size() - 1; i++) {
            if (segments[i] == 'invoices' && i + 1 < segments.size()) {
                return segments[i + 1];
            }
        }
        return null;
    }
}