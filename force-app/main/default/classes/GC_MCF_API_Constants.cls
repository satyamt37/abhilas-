/**
 * @description: Constants class for MyCatFinancial (MCF) APIs containing error codes, messages, and field names.
 * @author: Rajesh Meda
 * @date: Feb 2026
 */
public class GC_MCF_API_Constants {
    
    // ========== HTTP Status Codes ==========
    public static final Integer HTTP_400 = 400;
    public static final Integer HTTP_401 = 401;
    public static final Integer HTTP_403 = 403;
    public static final Integer HTTP_404 = 404;
    public static final Integer HTTP_413 = 413;
    public static final Integer HTTP_415 = 415;
    public static final Integer HTTP_500 = 500;
    public static final Integer HTTP_501 = 501;
    public static final Integer HTTP_204 = 204;
    
    // ========== Error Sub Codes ==========
    public static final String ERROR_SUB_CODE_400_001 = '400.001';
    public static final String ERROR_SUB_CODE_400_002 = '400.002';
    public static final String ERROR_SUB_CODE_401_001 = '401.001';
    public static final String ERROR_SUB_CODE_403_001 = '403.001';
    public static final String ERROR_SUB_CODE_404_001 = '404.001';
    public static final String ERROR_SUB_CODE_413_001 = '413.001';
    public static final String ERROR_SUB_CODE_415_001 = '415.001';
    public static final String ERROR_SUB_CODE_500_001 = '500.001';
    public static final String ERROR_SUB_CODE_501_001 = '501.001';
    
    // ========== Error Messages ==========
    public static final String MSG_MISSING_REQUIRED_FIELDS = 'Missing required fields';
    public static final String MSG_INVALID_FIELD_VALUE = 'Invalid field value';
    public static final String MSG_INVALID_ACCESS_TOKEN = 'Invalid Access Token';
    public static final String MSG_INSUFFICIENT_ACCESS = 'Insufficient access to requested account';
    public static final String MSG_INSUFFICIENT_FIELD_ACCESS = 'Insufficient field-level read access';
    public static final String MSG_ACCOUNT_NOT_FOUND = 'Account not found';
    public static final String MSG_CONTRACT_NOT_FOUND = 'Contract not found';
    public static final String MSG_COUNTRY_CONFIG_NOT_FOUND = 'Country Config not found';
    public static final String MSG_INVALID_ACCOUNT_ID = 'Invalid Account ID';
    public static final String MSG_UNCAUGHT_ERROR = 'Uncaught server error';
    public static final String MSG_UNSUPPORTED_MEDIA_TYPE = 'Unsupported Media Type. Request payload format must be application/json';
    public static final String MSG_NOT_IMPLEMENTED = 'Not implemented';
    public static final String MSG_FIELD_REQUIRED = ' is required';
    public static final String MSG_RESOURCE_NOT_FOUND = 'Resource not found.';
    public static final String MSG_INVALID_CONFIRMATION_NUMBER = 'Invalid Confirmation Number';
    public static final String MSG_INVALID_DOCUMENT_ID = 'Invalid Document Id';
    public static final String MSG_INVALID_DOCUMENT_DATE = 'Invalid Document Date';
    
    // ========== Field Names ==========
    public static final String FIELD_AUTHORIZATION_HEADER = 'X-Cat-Authorization';
    public static final String FIELD_ACCOUNT_ID = 'accountId';
    public static final String FIELD_CONTRACT_ID = 'contractId';
    public static final String FIELD_COUNTRY_CODE = 'countryCode';
    public static final String FIELD_TRANSACTION_TYPE = 'transactionType';
    public static final String FIELD_INVOICE_NUMBER = 'invoiceNumber';
    
    // ========== Amortization API ==========
    public static final String MSG_INVALID_COUNTRY_CODE = 'Invalid countryCode';
    public static final String MSG_AMORTIZATION_LETTER_NOT_FOUND = 'Letter configuration not found for country';
    public static final String MSG_ALLOWED_COUNTRY_CODES_NOT_CONFIGURED = 'Allowed country codes are not configured';
    
    // ========== Sub Codes ==========
    public static final String SUBCODE_MISSING_FIELD = 'MISSING_FIELD';
    public static final String SUBCODE_INVALID_FIELD = 'INVALID_FIELD';
    public static final String SUBCODE_INSUFFICIENT_FIELD_ACCESS = 'INSUFFICIENT_FIELD_ACCESS';
    
    // ========== Other Constants ==========
    public static final String BEARER_PREFIX = 'Bearer ';
    public static final String PATH_SEGMENT_ACCOUNTS = 'accounts';
    public static final String TRANSACTION_TYPE_PENDING = 'pending';
    public static final String TRANSACTION_TYPE_POSTED = 'posted';

     //========== InvoicePDF API =============
    public static final String MSG_INVOICE_LETTER_NOT_FOUND = 'Letter configuration not found for country';

}