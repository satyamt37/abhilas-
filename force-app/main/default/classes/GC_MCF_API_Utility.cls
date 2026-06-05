/**
 * @description       : Utility class for MyCatFinancial (MCF) Community APIs.
 *                      Provides common JWT token handling, user context creation, and API response builders.
 * @author            : Rajesh Meda
 * @date              : Feb 2026
 */
public with sharing class GC_MCF_API_Utility {
    
    // ========== JWT Token Decoded - MCF User Wrapper with Country Configs ==========
    /**
     * @description       : User context container that holds authenticated user information, country configuration,
     *                      account details, and JWT claims for API operations. Contains single user record (federationIdentifier
     *                      is unique) and single country configuration based on user's Portal_Country__c or LocaleSidKey.
     */
    public class UserContext {
        public User currentUser;
        public TA_Country__c countryConfig;
        public String accountId;
        public JWTDecoder.JWTClaims jwtClaims;
        public String userProfileId;
        public String paymentId;
        
        /**
         * @description             : Constructor to initialize user context with all required data.
         * @param currentUser       : User record (federationIdentifier is unique)
         * @param countryConfig     : TA_Country__c record based on user's Portal_Country__c or LocaleSidKey
         * @param accountId         : Account ID associated with the user
         * @param jwtClaims         : Decoded JWT token claims from X-CAT_Authorization header
         */
        public UserContext(User currentUser, TA_Country__c countryConfig, String accountId, JWTDecoder.JWTClaims jwtClaims) {
            this.currentUser = currentUser;
            this.countryConfig = countryConfig;
            this.accountId = accountId;
            this.jwtClaims = jwtClaims;
            this.userProfileId = currentUser?.ProfileId;
        }

        public UserContext() { 
        }
    }

    /**
     * @description       : Gets field-level access map for user based on profile permissions
     * @param context     : UserContext containing user data and country configuration
     * @param sObjectName : API name of the sObject to check field-level access for
     * @param fields      : List of field API names to check access for (without sObject prefix)    
     * @return            : Map of field API name to boolean indicating if user has read access to that field
     */
    public static Map<String,Boolean> getUserFieldAccessMap(GC_MCF_API_Utility.UserContext context, String sObjectName, List<String> fields) {
        List<String> fieldList = new List<String>();
        for (String field : fields) {
            fieldList.add(sObjectName + '.' + field);
        }
        List<FieldPermissions> fieldPermissions = [SELECT SObjectType, Field, PermissionsRead FROM FieldPermissions 
                                                        WHERE Parent.ProfileId = :context.currentUser.ProfileId AND SObjectType =: sObjectName 
                                                        AND Field IN: fieldList];
        Map<String, Boolean> fieldAccessMap = new Map<String, Boolean>();
        for (FieldPermissions fp : fieldPermissions) {
            fieldAccessMap.put(fp.Field.substringAfter('.'), fp.PermissionsRead);
        }
        return fieldAccessMap;
    }

    /**
     * @description       : Decodes JWT token and creates user context with country settings
     * @param token       : JWT token string
     * @return            : UserContext with user data and country configuration
     * @example           : GC_MCF_API_Utility.UserContext context = GC_MCF_API_Utility.decodeToken(token.substring(7));
     */
    public static UserContext decodeToken(String token) {
        JWTDecoder.JWTClaims claims = JWTDecoder.decodeTokenToClaims(token);
        
        // Validate token expiry
        if (claims?.isExpired != false) {
            throw new TokenException('Token expired or invalid');
        }
        
        // Query active user by federationIdentifier (claims.catrecid) or CWS_Id__c (claims.catloginid)
        //Updated to SYSTEM_MODE as it is causing FLS Access issue for ContactId field on User object. Once the PermissionSet work is done and all the FLS access is restored, we can update it back to USER_MODE
        List<User> users = [SELECT Id, AccountId, ContactId, Portal_Country__c, Portal_Locale__c, Portal_Language__c, LocaleSidKey, LanguageLocaleKey, ProfileId, Profile.Name 
                           FROM User WHERE IsActive = true AND (federationIdentifier = :claims.catrecid OR CWS_Id__c = :claims.catloginid) WITH SYSTEM_MODE ORDER BY CreatedDate DESC LIMIT 1];
        
        if (users.isEmpty()) {
            throw new TokenException('Active user not found');
        }
        
        User currentUser = users[0];
        
        // Get country configuration based on user's portal country or locale
        TA_Country__c countryConfig = null;
        String countryCode = String.isNotBlank(currentUser.Portal_Country__c) ? 
            currentUser.Portal_Country__c : GC_Utility.getCountryCode(currentUser.LocaleSidKey);
        
        if (String.isNotBlank(countryCode)) {
            countryConfig = GC_Utility.getCountrySettings(countryCode);
            if (GC_MCF_API_Utility.hasRecordAccess(currentUser.Id, countryConfig.Id) == false) {
                countryConfig = null;
            }
        }
        
        return new UserContext(currentUser, countryConfig, currentUser.AccountId, claims);
    }
    
    /**
     * @description       : Builds a 204 No Content response (empty body).
     * @return            : ApiResponse with statusCode 204 and empty body
     */
    public static ApiResponse buildNoContentResponse() {
        ApiResponse r = new ApiResponse(new Map<String,String>());
        r.statusCode = GC_MCF_API_Constants.HTTP_204;
        r.body = '';
        return r;
    }

    /**
     * @description       : Checks if user has edit access to specific record
     * @param userId      : UserId from decoded token
     * @param recordId    : Record ID to check access for
     * @return            : True if user has edit access
     */
    public static Boolean hasRecordEditAccess(Id userId, Id recordId) {
        if (String.isBlank(userId) || String.isBlank(recordId)) return false;
        List<UserRecordAccess> access = [
            SELECT RecordId, HasEditAccess
            FROM UserRecordAccess
            WHERE UserId = :userId AND RecordId = :recordId
            LIMIT 1
        ];
        return !access.isEmpty() && access[0].HasEditAccess;
    }

    /**
     * @description       : Checks if decoded user has read access to specific record
     * @param userId      : UserId from decoded token
     * @param recordId    : Record ID to check access for
     * @return            : True if user has read access
     * @example           : if (!GC_MCF_API_Utility.hasRecordAccess(context.currentUser.Id, accountId)) { return error; }
     */
    public static Boolean hasRecordAccess(Id userId, Id recordId) {
        if (String.isBlank(userId) || String.isBlank(recordId)) return false;
        
        List<UserRecordAccess> access = [
            SELECT RecordId, HasReadAccess 
            FROM UserRecordAccess 
            WHERE UserId = :userId AND RecordId = :recordId
            LIMIT 1
        ];
        return !access.isEmpty() && access[0].HasReadAccess;
    }
    
    /**
     * @description       : Gets list of available account Ids for the user
     * @param userId      : User ID to get accounts for
     * @return            : List of Account Ids accessible to the user
     * @example           : List<Id> accountIds = GC_MCF_API_Utility.getAvailableAccounts(userId);
     */
    public static List<Id> getAvailableAccounts(Id userId) {
        if (String.isBlank(userId)) return new List<Id>();

        List<Id> accountIds = new List<Id>();
        for (AccountShare share : [SELECT AccountId FROM AccountShare WHERE UserOrGroupId = :userId]) {
            accountIds.add(share.AccountId);
        }

        return accountIds;
    }

    /**
     * @description       : Extracts contractId from request URI for Retail API paths.
     *                      Works for .../contracts/{contractId} and .../contracts/{contractId}/invoices (or any sub-path).
     * @param requestUri  : Full request URI (e.g. /services/apexrest/retail/contracts/a0A4v000018s8beEAA/invoices)
     * @return            : The contract Id segment, or null if not found or URI blank
     * @example           : String contractId = GC_MCF_API_Utility.extractContractIdFromUri(req.requestURI);
     */
    public static String extractContractIdFromUri(String requestUri) {
        if (String.isBlank(requestUri)) return null;
        String[] segments = requestUri.split('/');
        for (Integer i = 0; i < segments.size() - 1; i++) {
            if (segments[i] == 'contracts' && i + 1 < segments.size()) {
                return segments[i + 1];
            }
        }
        return null;
    }

    /**
     * @description       : Extracts parameter Id from request URI for Retail API paths.
     *                      Works for .../{param}/{paramId} and .../{param}/{paramId}/sub-path (or any sub-path).
     * @param param       : The parameter name to look for (e.g. 'contracts')
     * @param requestUri  : Full request URI (e.g. /services/apexrest/retail/contracts/a0A4v000018s8beEAA/invoices)
     * @return            : The parameter Id segment, or null if not found or URI blank
     * @example           : String contractId = GC_MCF_API_Utility.extractParamIdFromUri('contracts', req.requestURI);
     */
    public static String extractParamIdFromUri(String param, String requestUri) {
        if (String.isBlank(requestUri)) return null;
        String[] segments = requestUri.split('/');
        for (Integer i = 0; i < segments.size() - 1; i++) {
            if (segments[i] == param && i + 1 < segments.size()) {
                return segments[i + 1];
            }
        }
        return null;
    }

    /**
     * @description       : Converts Date, DateTime, or String to UTC ISO formatted string.
     *                      Returns date-only format (YYYY-MM-DD) or datetime format (YYYY-MM-DDTHH:mm:ssZ).
     * @param value       : Date, DateTime, or String to convert
     * @param includeTime : If true, returns datetime format; if false, returns date-only format
     * @return            : UTC ISO formatted string (date or datetime)
     * @example           : String isoDate = GC_MCF_API_Utility.toUtcIsoString(Date.today(), false); // '2026-02-28'
     * @example           : String isoDateTime = GC_MCF_API_Utility.toUtcIsoString('2026-01-14T18:03:32-05:00', true); // '2026-01-14T23:03:32Z'
     */
    public static String toUtcIsoString(Object value, Boolean includeTime) {
        if (value == null) return null;
        
        Datetime dt;
        
        if (value instanceof Date) {
            Date d = (Date)value;
            dt = Datetime.newInstanceGmt(d.year(), d.month(), d.day(), 0, 0, 0);
        } else if (value instanceof Datetime) {
            dt = (Datetime)value;
        } else if (value instanceof String) {
            String normalized = ((String)value).trim();
            if (String.isBlank(normalized)) return null;
            
            try {
                // Ex: 20260228
                if (normalized.length() == 8 && normalized.isNumeric()) {
                    dt = Datetime.newInstanceGmt(
                        Integer.valueOf(normalized.substring(0, 4)),
                        Integer.valueOf(normalized.substring(4, 6)),
                        Integer.valueOf(normalized.substring(6, 8)), 0, 0, 0
                    );
                } 
                // Ex: 2026-02-28
                else if (normalized.length() == 10 && normalized.substring(4, 5) == '-' && normalized.substring(7, 8) == '-') {
                    Date d = Date.valueOf(normalized);
                    dt = Datetime.newInstanceGmt(d.year(), d.month(), d.day(), 0, 0, 0);
                } 
                // Ex: 2026-01-14T18:03:32-05:00 or 2026-01-14T23:03:32Z
                else if (normalized.contains('T') && (normalized.contains('-') || normalized.contains('+') || normalized.endsWith('Z'))) {
                    dt = (Datetime)JSON.deserialize('"' + normalized + '"', Datetime.class);
                } 
                // Ex: 2026-01-14 18:03:32
                else if (normalized.contains(' ')) {
                    dt = Datetime.valueOfGmt(normalized);
                } 
                // Ex: 2026-01-14T18:03:32
                else if (normalized.contains('T')) {
                    dt = Datetime.valueOfGmt(normalized.replace('T', ' '));
                } else {
                    return null;
                }
            } catch (Exception e) {
                System.debug('toUtcIsoString failed for: ' + value + ' - ' + e.getMessage());
                return null;
            }
        } else {
            return null;
        }
        
        return dt != null ? dt.formatGmt(includeTime ? 'yyyy-MM-dd\'T\'HH:mm:ss\'Z\'' : 'yyyy-MM-dd') : null;
    }

    /**
     * @description       : Converts various numeric types to Decimal with 2 decimal places for API amount fields.
     *                      Uses API-standards: single separator + 3 digits = thousands separator.
     *                      Handles US format ($1,234.56), European format (€1.234,56), and ambiguous cases.
     * @param value       : Value to convert (String, Decimal, Integer, Double, Long)
     * @return            : Decimal value rounded to 2 decimal places or null if conversion fails
     * @example           : Decimal amount = GC_MCF_API_Utility.toDecimal('$1,234.56'); // 1234.56
     * @example           : Decimal amount = GC_MCF_API_Utility.toDecimal('€1.234,56'); // 1234.56
     * @example           : Decimal amount = GC_MCF_API_Utility.toDecimal('1,234'); // 1234.00 (API standard: 3 digits = thousands)
     * @example           : Decimal amount = GC_MCF_API_Utility.toDecimal('1.23'); // 1.23 (not 3 digits = decimal)
     */
    public static Decimal toDecimal(Object value) {
        if (value == null) return null;
        
        Decimal result;
        
        // Handle numeric types directly
        if (value instanceof Decimal) {
            result = (Decimal)value;
        } else if (value instanceof Integer) {
            result = Decimal.valueOf((Integer)value);
        } else if (value instanceof Double) {
            result = Decimal.valueOf((Double)value);
        } else if (value instanceof Long) {
            result = Decimal.valueOf((Long)value);
        } else if (value instanceof String) {
            String strValue = (String)value;
            if (String.isBlank(strValue)) return null;
            
            try {
                // Remove currency symbols and whitespace, keep only digits and separators
                String normalized = strValue.trim().replaceAll('[^0-9.,]', '');
                if (String.isBlank(normalized)) return null;
                
                // Count occurrences of separators
                Integer commaCount = normalized.countMatches(',');
                Integer dotCount = normalized.countMatches('.');
                Integer lastComma = normalized.lastIndexOf(',');
                Integer lastDot = normalized.lastIndexOf('.');
                
                // Frequency Rule: Multiple occurrences = thousand separator
                if (commaCount > 1 && dotCount > 1) {
                    // Ex: 1,234,567.89 or 1.234.567,89 - invalid format
                    return null;
                } else if (commaCount > 1) {
                    // Ex: 1,234,567.89 - commas are thousand separators, dot is decimal
                    normalized = normalized.replace(',', '');
                } else if (dotCount > 1) {
                    // Ex: 1.234.567,89 - dots are thousand separators, comma is decimal
                    normalized = normalized.replace('.', '').replace(',', '.');
                }
                // Both separators present once - last one is decimal
                else if (commaCount == 1 && dotCount == 1) {
                    // Ex: 1,234.56 (US) or 1.234,56 (EU)
                    if (lastComma > lastDot) {
                        normalized = normalized.replace('.', '').replace(',', '.');
                    } else {
                        normalized = normalized.replace(',', '');
                    }
                }
                // Single separator - Position Rule: check digits after separator
                else if (commaCount == 1 || dotCount == 1) {
                    Integer separatorPos = Math.max(lastComma, lastDot);
                    Integer digitsAfter = normalized.length() - separatorPos - 1;
                    
                    // Ex: 1,23 or 1.5 (NOT 3 digits = decimal separator)
                    if (digitsAfter != 3) {
                        normalized = normalized.replace(',', '.');
                    }
                    // Ex: 1,234 or 1.234 (exactly 3 digits = API standard thousands separator)
                    else {
                        normalized = normalized.replace(',', '').replace('.', '');
                    }
                }
                // No separators - already clean
                
                if (String.isBlank(normalized)) return null;
                result = Decimal.valueOf(normalized);
            } catch (Exception e) {
                System.debug('toDecimal failed for: ' + value + ' - ' + e.getMessage());
                return null;
            }
        } else {
            return null;
        }
        
        // Round to 2 decimal places using HALF_UP rounding mode (0.5 rounds up)
        return result?.setScale(2);
    }

    // ========== Error Response Builders ==========

    /**
     * @description       : Builds a standardized missing field error response
     * @param fieldName   : Name of the missing required field
     * @return            : ApiResponse with 400 status and missing field details
     * @example           : return GC_MCF_API_Utility.buildMissingFieldError(GC_MCF_API_Constants.FIELD_ACCOUNT_ID);
     */
    public static ApiResponse buildMissingFieldError(String fieldName) {
        if (String.isBlank(fieldName)) return null;
        AdditionalInfo detail = buildAdditionalInfo(GC_MCF_API_Constants.SUBCODE_MISSING_FIELD, fieldName, fieldName + GC_MCF_API_Constants.MSG_FIELD_REQUIRED);
        return new ApiResponse(GC_MCF_API_Constants.HTTP_400, GC_MCF_API_Constants.ERROR_SUB_CODE_400_001, GC_MCF_API_Constants.MSG_MISSING_REQUIRED_FIELDS, new List<AdditionalInfo>{detail});
    }
    
    /**
     * @description       : Builds a standardized invalid field error response
     * @param fieldName   : Name of the invalid field
     * @param errorMessage: Specific error message describing the validation failure
     * @return            : ApiResponse with 400 status and invalid field details
     * @example           : ApiResponse error = GC_MCF_API_Utility.buildInvalidFieldError(GC_MCF_API_Constants.FIELD_ACCOUNT_ID, GC_MCF_API_Constants.MSG_INVALID_ACCOUNT_ID);
     */
    public static ApiResponse buildInvalidFieldError(String fieldName, String errorMessage) {
        if (String.isBlank(fieldName)) return null;
        String message = String.isNotBlank(errorMessage) ? errorMessage : GC_MCF_API_Constants.MSG_INVALID_FIELD_VALUE;
        AdditionalInfo detail = buildAdditionalInfo(GC_MCF_API_Constants.SUBCODE_INVALID_FIELD, fieldName, message);
        return new ApiResponse(GC_MCF_API_Constants.HTTP_400, GC_MCF_API_Constants.ERROR_SUB_CODE_400_002, GC_MCF_API_Constants.MSG_INVALID_FIELD_VALUE, new List<AdditionalInfo>{detail});
    }

    /**
     * @description       : Builds a 403 response listing fields without FLS read access (for debugging/support).
     *                      Returns only fields that FAILED access; does not expose which fields the user can access.
     * @param sObjectName : API name of the sObject (e.g. Contract_c__c)
     * @param fieldsWithoutAccess : List of field API names that the user does not have read access to
     * @return            : ApiResponse with 403 and details per field
     */
    public static ApiResponse buildInsufficientFieldAccessError(String sObjectName, List<String> fieldsWithoutAccess) {
        if (String.isBlank(sObjectName) || fieldsWithoutAccess == null || fieldsWithoutAccess.isEmpty()) {
            return new ApiResponse(GC_MCF_API_Constants.HTTP_403, GC_MCF_API_Constants.ERROR_SUB_CODE_403_001, GC_MCF_API_Constants.MSG_INSUFFICIENT_ACCESS);
        }
        List<AdditionalInfo> details = new List<AdditionalInfo>();
        for (String fieldName : fieldsWithoutAccess) {
            String qualifiedField = sObjectName + '.' + fieldName;
            details.add(buildAdditionalInfo(GC_MCF_API_Constants.SUBCODE_INSUFFICIENT_FIELD_ACCESS, qualifiedField, GC_MCF_API_Constants.MSG_INSUFFICIENT_FIELD_ACCESS));
        }
        return new ApiResponse(GC_MCF_API_Constants.HTTP_403, GC_MCF_API_Constants.ERROR_SUB_CODE_403_001, GC_MCF_API_Constants.MSG_INSUFFICIENT_FIELD_ACCESS, details);
    }

    public static String getCountryCode() {
        TA_Country__c countryConfig = GC_Utility.getCountrySettings();
        if (countryConfig != null && String.isNotBlank(countryConfig.Country_Code__c)) {
            return countryConfig.Country_Code__c;
        }
        User currentUser = [SELECT Portal_Country__c, LocaleSidKey FROM User WHERE Id = :UserInfo.getUserId() LIMIT 1];
        if (currentUser != null) {
            if (String.isNotBlank(currentUser.Portal_Country__c)) {
                return currentUser.Portal_Country__c;
            }
            if (String.isNotBlank(currentUser.LocaleSidKey)) {
                return GC_Utility.getCountryCode(currentUser.LocaleSidKey);
            }
        }
        return 'US';
    }

    /**
     * @description       : Helper method to build AdditionalInfo object
     * @param subCode     : Error sub-code for categorization
     * @param field       : Field name that caused the error
     * @param message     : Detailed error message
     * @return            : Populated AdditionalInfo object
     */
    private static AdditionalInfo buildAdditionalInfo(String subCode, String field, String message) {
        AdditionalInfo detail = new AdditionalInfo();
        detail.subCode = subCode;
        detail.field = field;
        detail.message = message;
        return detail;
    }

    // ========== API Response Wrapper ==========

    /**
     * @description       : Standard API response wrapper that handles both success and error responses
     *                      with appropriate HTTP status codes and JSON serialization.
     */
    public class ApiResponse {
        public Integer statusCode = 200;
        public String body;
        
        /**
         * @description       : Constructor for success responses with data payload.
         * @param data        : Object to be serialized as JSON response body
         */
        public ApiResponse(Object data) {
            this.body = JSON.serialize(data);
        }

         /**
         * @description       : Constructor for success responses with data payload and control to suppress nulls in JSON.
         * @param data        : Object to be serialized as JSON response body
         * @param suppressNulls : When true, null fields are omitted from the JSON
         */
        public ApiResponse(Object data, Boolean suppressNulls) {
            this.body = JSON.serialize(data, suppressNulls);
        }
        
        /**
         * @description       : Constructor for error responses with status code and error details.
         * @param code        : HTTP status code
         * @param errorCode   : Application-specific error code
         * @param message     : Error description message
         */
        public ApiResponse(Integer code, String errorCode, String message) {
            this.statusCode = code;
            ErrorResponse error = new ErrorResponse();
            error.code = errorCode;
            error.description = message;
            this.body = JSON.serialize(error);
        }
        
        /**
         * @description       : Constructor for detailed error responses with additional information.
         * @param code        : HTTP status code
         * @param errorCode   : Application-specific error code
         * @param message     : Error description message
         * @param details     : List of additional error details
         */
        public ApiResponse(Integer code, String errorCode, String message, List<AdditionalInfo> details) {
            this.statusCode = code;
            ErrorResponse error = new ErrorResponse();
            error.code = errorCode;
            error.description = message;
            error.details = details;
            this.body = JSON.serialize(error);
        }
    }
    
    /**
     * @description       : Error response structure for API failures.
     */
    public class ErrorResponse {
        public String code;
        public String description;
        public List<AdditionalInfo> details;
    }
    
    /**
     * @description       : Additional error information for detailed error responses.
     */
    public class AdditionalInfo {
        public String subCode;
        public String field;
        public String message;
    }

    /**
     * @description       : Custom exception for token-related errors
     */
    public class TokenException extends Exception {}
}