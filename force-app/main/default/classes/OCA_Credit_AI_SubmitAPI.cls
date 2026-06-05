/**
 * @description REST Resource class for the OCA Submit API.
 *              Exposes the POST /onlineCreditApplications/submit endpoint.
 *              Delegates all business logic to OCA_Credit_AI_SubmitService.
 *              Handles HTTP request/response concerns only.
 * @author Auto-generated
 * @date 2026-02-15
 */
@RestResource(urlMapping='/onlineCreditApplications/submit')
global with sharing class OCA_Credit_AI_SubmitAPI {

    /**
     * @description Handles POST requests to submit an Online Credit Application.
     *              Validates content type, delegates to service layer, and sets response via RestContext.
     */
    @HttpPost
    global static void doPost() {
        RestRequest req = RestContext.request;
        RestResponse res = RestContext.response;

        try {
            // Validate Content-Type
            String contentType = req.headers.get('Content-Type');
            if (String.isBlank(contentType) || !contentType.containsIgnoreCase('application/json')) {
                res.statusCode = 415;
                res.responseBody = Blob.valueOf(JSON.serialize(
                    OCA_Credit_AI_SubmitResponseWrapper.createError('415.001', 'Unsupported Media Type. Expected application/json.')
                ));
                return;
            }

            // Validate request body is present
            if (req.requestBody == null || req.requestBody.size() == 0) {
                res.statusCode = 400;
                res.responseBody = Blob.valueOf(JSON.serialize(
                    OCA_Credit_AI_SubmitResponseWrapper.createError('400.001', 'Request body is required.')
                ));
                return;
            }

            // Delegate to service layer
            String requestBody = req.requestBody.toString();
            OCA_Credit_AI_SubmitResponseWrapper response = OCA_Credit_AI_SubmitService.processSubmission(requestBody);

            // Set appropriate HTTP status code
            if (response.isError()) {
                res.statusCode = getHttpStatusCode(response.code);
            } else {
                res.statusCode = 200;
            }

            res.addHeader('Content-Type', 'application/json');
            res.responseBody = Blob.valueOf(JSON.serialize(response));

        } catch (Exception ex) {
            res.statusCode = 500;
            res.responseBody = Blob.valueOf(JSON.serialize(
                OCA_Credit_AI_SubmitResponseWrapper.createError('500.001', 'Internal server error: ' + ex.getMessage())
            ));
        }
    }

    /**
     * @description Derives HTTP status code from the error code string (e.g., '400.001' -> 400)
     * @param errorCode The error code string
     * @return Integer HTTP status code
     */
    private static Integer getHttpStatusCode(String errorCode) {
        if (String.isBlank(errorCode)) {
            return 500;
        }
        try {
            String statusPart = errorCode.substringBefore('.');
            return Integer.valueOf(statusPart);
        } catch (Exception e) {
            return 500;
        }
    }
}