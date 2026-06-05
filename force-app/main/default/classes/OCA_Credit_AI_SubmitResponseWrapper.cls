/**
 * @description Response wrapper for the OCA Submit API.
 *              Handles both success and error responses per the OAS specification.
 * @author Auto-generated
 * @date 2026-02-15
 */
public with sharing class OCA_Credit_AI_SubmitResponseWrapper {

    // ─── Success fields ──────────────────────────────────────────────
    public String ocaId;
    public String applicationId;

    // ─── Error fields ────────────────────────────────────────────────
    public String code;
    public String description;

    /**
     * @description Private constructor for success response
     * @param ocaId The Salesforce OCA record Id
     * @param applicationId The generated unique application identifier
     * @param isSuccess Flag to indicate this is a success response
     */
    private OCA_Credit_AI_SubmitResponseWrapper(String ocaId, String applicationId, Boolean isSuccess) {
        if (isSuccess) {
            this.ocaId = ocaId;
            this.applicationId = applicationId;
        }
    }

    /**
     * @description Private constructor for error response
     * @param code Error code (e.g., '400.001', '500.001')
     * @param description Human-readable error message
     */
    private OCA_Credit_AI_SubmitResponseWrapper(String code, String description) {
        this.code = code;
        this.description = description;
    }

    /**
     * @description Static factory method for creating success responses
     * @param ocaId The Salesforce OCA record Id
     * @param applicationId The generated unique application identifier
     * @return Success response wrapper
     */
    public static OCA_Credit_AI_SubmitResponseWrapper createSuccess(String ocaId, String applicationId) {
        return new OCA_Credit_AI_SubmitResponseWrapper(ocaId, applicationId, true);
    }

    /**
     * @description Static factory method for creating error responses
     * @param code Error code (e.g., '400.001', '500.001')
     * @param description Human-readable error message
     * @return Error response wrapper
     */
    public static OCA_Credit_AI_SubmitResponseWrapper createError(String code, String description) {
        return new OCA_Credit_AI_SubmitResponseWrapper(code, description);
    }

    /**
     * @description Checks if this response represents an error
     * @return True if this is an error response
     */
    public Boolean isError() {
        return String.isNotBlank(this.code);
    }
}