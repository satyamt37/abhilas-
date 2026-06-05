/**
 * @description       : Handler for PATCH /contracts/{contractId} - updates contract nickname.
 *                      Request body: { "nickname": "Contract - 5678" }
 *                      Maps to Contract_c__c.MCF_Custom_Contract_Title__c.
 *                      Returns 204 No Content on success.
 * @author            : rodrigo.tornielli@perficient.com
 * @date              : Feb 2026
 */
public with sharing class GC_CatC_Retail_ContractPatchHandler {

    private static final String FIELD_NICKNAME = 'nickname';
    private static final Integer NICKNAME_MAX_LENGTH = 100;

    public static GC_MCF_API_Utility.ApiResponse handle(RestRequest req) {
        try {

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

            // Validate Content-Type is application/json
            String contentType = req.headers != null ? req.headers.get('Content-Type') : null;
            if (String.isBlank(contentType) || !contentType.toLowerCase().contains('application/json')) {
                return new GC_MCF_API_Utility.ApiResponse(
                    GC_MCF_API_Constants.HTTP_415,
                    GC_MCF_API_Constants.ERROR_SUB_CODE_415_001,
                    GC_MCF_API_Constants.MSG_UNSUPPORTED_MEDIA_TYPE
                );
            }

            // Parse request body
            GC_CatCentral_RetailApiModels.PatchContractRequest body = parseRequestBody(req.requestBody);
            if (body == null || String.isBlank(body.nickname)) {
                return GC_MCF_API_Utility.buildMissingFieldError(FIELD_NICKNAME);
            }

            if (body.nickname.length() > NICKNAME_MAX_LENGTH) {
                return GC_MCF_API_Utility.buildInvalidFieldError(
                    FIELD_NICKNAME,
                    'Nickname must not exceed ' + NICKNAME_MAX_LENGTH + ' characters'
                );
            }

            // Query contract - must belong to user's account
            List<Contract_c__c> contracts = [
                SELECT Id, MCF_Custom_Contract_Title__c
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
            contract.MCF_Custom_Contract_Title__c = body.nickname;
            update contract;

            return GC_MCF_API_Utility.buildNoContentResponse();

        } catch (JSONException e) {
            return new GC_MCF_API_Utility.ApiResponse(
                GC_MCF_API_Constants.HTTP_400,
                GC_MCF_API_Constants.ERROR_SUB_CODE_400_002,
                'Invalid request body. Expected JSON with nickname field.'
            );
        } catch (Exception e) {
            return new GC_MCF_API_Utility.ApiResponse(
                GC_MCF_API_Constants.HTTP_500,
                GC_MCF_API_Constants.ERROR_SUB_CODE_500_001,
                GC_MCF_API_Constants.MSG_UNCAUGHT_ERROR
            );
        }
    }

    /**
     * @description       : Parses JSON request body into PatchContractRequest.
     */
    private static GC_CatCentral_RetailApiModels.PatchContractRequest parseRequestBody(Blob requestBody) {
        if (requestBody == null || requestBody.size() == 0) return null;
        String bodyStr = requestBody.toString();
        if (String.isBlank(bodyStr)) return null;
        return (GC_CatCentral_RetailApiModels.PatchContractRequest) JSON.deserialize(
            bodyStr,
            GC_CatCentral_RetailApiModels.PatchContractRequest.class
        );
    }
}