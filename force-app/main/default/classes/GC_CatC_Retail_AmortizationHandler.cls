/**
 * @description       : Handler for GET /contracts/{contractId}/amortization - returns amortization
 *                      document (PDF) for a contract. Calls Docs - Get Amort Letter (SFDC) SOAP service
 *                      and returns docName and docPdf (base64) for Cat Central / Apigee.
 * @author            : Cat Central - Retail API
 * @date              : Feb 2026
 */
public with sharing class GC_CatC_Retail_AmortizationHandler {

   
    public static GC_MCF_API_Utility.ApiResponse handleDocument(RestRequest req) {
        try {

            String contractId = GC_MCF_API_Utility.extractContractIdFromUri(req.requestURI);
            if (String.isBlank(contractId)) {
                return GC_MCF_API_Utility.buildMissingFieldError(GC_MCF_API_Constants.FIELD_CONTRACT_ID);
            }

            String countryCode = req.params != null ? req.params.get(GC_MCF_API_Constants.FIELD_COUNTRY_CODE) : null;
            if (String.isBlank(countryCode)) {
                return GC_MCF_API_Utility.buildMissingFieldError(GC_MCF_API_Constants.FIELD_COUNTRY_CODE);
            }
            countryCode = countryCode.toUpperCase();

            // Allowed country codes come from GP_Properties__c custom setting "EBS Amort Countries"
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

            GP_AmortizationController.RetailAmortizationResponse serviceResult =
                GP_AmortizationController.getRetailAmortizationForApi(contract, countryCode);

            if (serviceResult == null || String.isBlank(serviceResult.docPdf)) {
                if (serviceResult != null && serviceResult.errorMessage == 'LETTER_NOT_FOUND') {
                    return GC_MCF_API_Utility.buildInvalidFieldError(
                        GC_MCF_API_Constants.FIELD_COUNTRY_CODE,
                        GC_MCF_API_Constants.MSG_AMORTIZATION_LETTER_NOT_FOUND
                    );
                }

                String errMsg = (serviceResult != null && String.isNotBlank(serviceResult.errorMessage))
                    ? serviceResult.errorMessage
                    : GC_MCF_API_Constants.MSG_UNCAUGHT_ERROR;

                return new GC_MCF_API_Utility.ApiResponse(
                    GC_MCF_API_Constants.HTTP_500,
                    GC_MCF_API_Constants.ERROR_SUB_CODE_500_001,
                    errMsg
                );
            }

            GC_CatCentral_RetailApiModels.AmortizationDocumentResponse response = new GC_CatCentral_RetailApiModels.AmortizationDocumentResponse();
            response.documentName = serviceResult.docName;
            response.documentContent = serviceResult.docPdf;

            return new GC_MCF_API_Utility.ApiResponse(response);

        } catch (Exception e) {
            return new GC_MCF_API_Utility.ApiResponse(
                GC_MCF_API_Constants.HTTP_500,
                GC_MCF_API_Constants.ERROR_SUB_CODE_500_001,
                GC_MCF_API_Constants.MSG_UNCAUGHT_ERROR
            );
        }
    }

    private static Set<String> getAllowedCountryCodesFromSettings() {
        Set<String> codes = new Set<String>();
        try {
            GP_Properties__c prop = GP_Properties__c.getInstance('EBS Amort Countries');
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
            System.debug(LoggingLevel.WARN, 'GC_CatC_Retail_AmortizationHandler.getAllowedCountryCodesFromSettings: ' + e.getMessage());
        }
        return codes;
    }
}