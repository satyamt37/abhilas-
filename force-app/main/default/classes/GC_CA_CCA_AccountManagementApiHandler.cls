/**
 * * @description       : Handler class for Cat Commercial Account Management API request processing.
 *                        Validates JWT token from X-Cat-Authorization header, extracts accountId from URI path,
 *                        validates account existence and user access, then routes to appropriate handler.
 * @author              : Rajesh Meda
 * @date                : Feb 2026
 */
public with sharing class GC_CA_CCA_AccountManagementApiHandler {
     
    /**
     * @description       : Main request handler that validates token, account, and routes to appropriate handler.
     * @param req         : RestRequest from API endpoint containing URI, headers, and parameters
     * @param res         : RestResponse to populate with result (statusCode and responseBody)
     * @example           : GC_CA_CCA_AccountManagementApiHandler.handleRequest(RestContext.request, RestContext.response);
     */
     public static void handleRequest(RestRequest req, RestResponse res) {
        try {
            String paymentIdFromPath = getPaymentIdFromPath(req.requestURI);
            String accountIdFromPath = getAccountIdFromPath(req.requestURI);
            System.debug('paymentIdFromPath '+paymentIdFromPath);
            GC_MCF_API_Utility.UserContext context = AssignUserContext(res,accountIdFromPath);
            context.paymentId =paymentIdFromPath;
            GC_MCF_API_Utility.ApiResponse response = GC_CA_CCA_AccountManagementApiRouter.route(req, context);
            res.statusCode = response.statusCode;
            res.responseBody = Blob.valueOf(response.body);
            
        } catch (Exception e) {
            GC_MCF_API_Utility.ApiResponse error = new GC_MCF_API_Utility.ApiResponse(GC_MCF_API_Constants.HTTP_500, GC_MCF_API_Constants.ERROR_SUB_CODE_500_001, GC_MCF_API_Constants.MSG_UNCAUGHT_ERROR);
            res.statusCode = error.statusCode;
            res.responseBody = Blob.valueOf(error.body);
        }
    }
    
     /*public static void handleRequest(RestRequest req, RestResponse res) {
        try {
            // Validate and decode JWT token from X-Cat-Authorization header
            String token = req.headers.get(GC_MCF_API_Constants.FIELD_AUTHORIZATION_HEADER);
            GC_MCF_API_Utility.UserContext context = validateAndDecodeToken(res, token);
            if (context == null) return;
            
            // Extract accountId from URI path (e.g., /accounts/{accountId}/...)
            String accountIdFromPath = getAccountIdFromPath(req.requestURI);
            String paymentIdFromPath = getPaymentIdFromPath(req.requestURI);
            if (String.isNotBlank(accountIdFromPath)) {
                context.accountId = accountIdFromPath;
            }
            if (String.isNotBlank(paymentIdFromPath)) {
                context.paymentId = paymentIdFromPath;
            }
            
            // Validate accountId format and existence
            if (!validateAccountId(res, context.accountId)) return;
            
            // Validate user has access to the account
            if (!validateAccountAccess(res, context.currentUser.Id, context.accountId)) return;
            
            // Route to appropriate handler based on URI pattern
            GC_MCF_API_Utility.ApiResponse response = GC_CA_CCA_AccountManagementApiRouter.route(req, context);
            res.statusCode = response.statusCode;
            res.responseBody = Blob.valueOf(response.body);
            
        } catch (Exception e) {
            GC_MCF_API_Utility.ApiResponse error = new GC_MCF_API_Utility.ApiResponse(GC_MCF_API_Constants.HTTP_500, GC_MCF_API_Constants.ERROR_SUB_CODE_500_001, GC_MCF_API_Constants.MSG_UNCAUGHT_ERROR);
            res.statusCode = error.statusCode;
            res.responseBody = Blob.valueOf(error.body);
        }
    }*/
   
    // ========== Helper Methods ==========
    
    /**
     * @description       : Extracts accountId from URI path by finding 'accounts' segment.
     * @param uri         : Request URI (e.g., /services/apexrest/ca/cca/accounts/001xx000003DGb2AAG/transactions)
     * @return            : Account ID from path or empty string if not found
     * @example           : String accountId = getAccountIdFromPath('/ca/cca/accounts/001xx000003DGb2AAG/transactions');
     */
    private static String getAccountIdFromPath(String uri) {
        if (String.isBlank(uri)) return '';
        
        List<String> parts = uri.split('/');
        for (Integer i = 0; i < parts.size(); i++) {
            if (parts[i].equalsIgnoreCase(GC_MCF_API_Constants.PATH_SEGMENT_ACCOUNTS) && (i + 1) < parts.size()) {
                return parts[i + 1];
            }
        }
        return '';
    }
    
    // ========== Validation Methods ==========
    
    /**
     * @description       : Validates JWT token presence, format (Bearer prefix), and decodes to UserContext.
     * @param res         : RestResponse to populate with error if validation fails
     * @param token       : JWT token string from X-Cat-Authorization header
     * @return            : UserContext if valid, null if validation fails (error set in response)
     * @example           : GC_MCF_API_Utility.UserContext context = validateAndDecodeToken(res, token);
     */
    private static GC_MCF_API_Utility.UserContext validateAndDecodeToken(RestResponse res, String token) {
        // Check if token is present
        if (String.isBlank(token)) {
            GC_MCF_API_Utility.ApiResponse error = GC_MCF_API_Utility.buildMissingFieldError(GC_MCF_API_Constants.FIELD_AUTHORIZATION_HEADER);
            res.statusCode = error.statusCode;
            res.responseBody = Blob.valueOf(error.body);
            return null;
        }
        
        // Check if token has Bearer prefix
        if (!token.startsWith(GC_MCF_API_Constants.BEARER_PREFIX)) {
            GC_MCF_API_Utility.ApiResponse error = new GC_MCF_API_Utility.ApiResponse(GC_MCF_API_Constants.HTTP_401, GC_MCF_API_Constants.ERROR_SUB_CODE_401_001, GC_MCF_API_Constants.MSG_INVALID_ACCESS_TOKEN);
            res.statusCode = error.statusCode;
            res.responseBody = Blob.valueOf(error.body);
            return null;
        }
        
        // Decode JWT token and create UserContext
        try {
            return GC_MCF_API_Utility.decodeToken(token.substring(GC_MCF_API_Constants.BEARER_PREFIX.length()));
        } catch (Exception e) {
            GC_MCF_API_Utility.ApiResponse error = new GC_MCF_API_Utility.ApiResponse(GC_MCF_API_Constants.HTTP_401, GC_MCF_API_Constants.ERROR_SUB_CODE_401_001, GC_MCF_API_Constants.MSG_INVALID_ACCESS_TOKEN);
            res.statusCode = error.statusCode;
            res.responseBody = Blob.valueOf(error.body);
            return null;
        }
    }
    
    
      /**
     * @description       : Validates JWT token presence, format (Bearer prefix), and decodes to UserContext.
     * @param res         : RestResponse to populate with error if validation fails
     * @param token       : JWT token string from X-Cat-Authorization header
     * @return            : UserContext if valid, null if validation fails (error set in response)
     * @example           : GC_MCF_API_Utility.UserContext context = validateAndDecodeToken(res, token);
     */
    private static GC_MCF_API_Utility.UserContext AssignUserContext(RestResponse res,String accountIdpath) {
        List<User> users = [SELECT Id, AccountId, ContactId, Portal_Country__c, Portal_Locale__c, Portal_Language__c, LocaleSidKey, LanguageLocaleKey, ProfileId, Profile.Name 
                           FROM User WHERE IsActive = true AND id=: Userinfo.getUserId() WITH SYSTEM_MODE ORDER BY CreatedDate DESC LIMIT 1];
        if (users.isEmpty()) {
            //throw new Exception('Active user not found');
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
        Id resolvedAccountId = (accountIdPath != null)? accountIdPath : currentUser.AccountId;
        return new GC_MCF_API_Utility.UserContext(currentUser, countryConfig, resolvedAccountId,null);
    }
    
    /**
     * @description       : Validates accountId is present, valid Salesforce ID format, and exists in database.
     * @param res         : RestResponse to populate with error if validation fails
     * @param accountId   : Account ID to validate
     * @return            : True if valid, false if validation fails (error set in response)
     * @example           : if (!validateAccountId(res, context.accountId)) return;
     */
    private static Boolean validateAccountId(RestResponse res, String accountId) {
        // Check if accountId is present
        if (String.isBlank(accountId)) {
            GC_MCF_API_Utility.ApiResponse error = GC_MCF_API_Utility.buildMissingFieldError(GC_MCF_API_Constants.FIELD_ACCOUNT_ID);
            res.statusCode = error.statusCode;
            res.responseBody = Blob.valueOf(error.body);
            return false;
        }
        
        // Validate accountId is valid Salesforce ID and is Account SObjectType
        try {
            Id accId = Id.valueOf(accountId);
            if (accId.getSObjectType() != Account.SObjectType) {
                GC_MCF_API_Utility.ApiResponse error = GC_MCF_API_Utility.buildInvalidFieldError(GC_MCF_API_Constants.FIELD_ACCOUNT_ID, GC_MCF_API_Constants.MSG_INVALID_ACCOUNT_ID);
                res.statusCode = error.statusCode;
                res.responseBody = Blob.valueOf(error.body);
                return false;
            }
        } catch (Exception e) {
            GC_MCF_API_Utility.ApiResponse error = GC_MCF_API_Utility.buildInvalidFieldError(GC_MCF_API_Constants.FIELD_ACCOUNT_ID, GC_MCF_API_Constants.MSG_INVALID_ACCOUNT_ID);
            res.statusCode = error.statusCode;
            res.responseBody = Blob.valueOf(error.body);
            return false;
        }
        
        // Check if account exists in database
        List<Account> accounts = [SELECT Id FROM Account WHERE Id = :accountId LIMIT 1];
        if (accounts.isEmpty()) {
            GC_MCF_API_Utility.ApiResponse error = new GC_MCF_API_Utility.ApiResponse(GC_MCF_API_Constants.HTTP_404, GC_MCF_API_Constants.ERROR_SUB_CODE_404_001, GC_MCF_API_Constants.MSG_ACCOUNT_NOT_FOUND);
            res.statusCode = error.statusCode;
            res.responseBody = Blob.valueOf(error.body);
            return false;
        }
        
        return true;
    }
    
    /**
     * @description       : Validates user has read access to the account using UserRecordAccess.
     * @param res         : RestResponse to populate with error if validation fails
     * @param userId      : User ID from decoded JWT token
     * @param accountId   : Account ID to check access for
     * @return            : True if user has access, false if validation fails (error set in response)
     * @example           : if (!validateAccountAccess(res, context.currentUser.Id, context.accountId)) return;
     */
    private static Boolean validateAccountAccess(RestResponse res, Id userId, String accountId) {
        if (String.isNotBlank(accountId) && String.isNotBlank(userId)) {
            // Check if user has read access to account
            if (!GC_MCF_API_Utility.hasRecordAccess(userId, accountId)) {
                GC_MCF_API_Utility.ApiResponse error = new GC_MCF_API_Utility.ApiResponse(GC_MCF_API_Constants.HTTP_403, GC_MCF_API_Constants.ERROR_SUB_CODE_403_001, GC_MCF_API_Constants.MSG_INSUFFICIENT_ACCESS);
                res.statusCode = error.statusCode;
                res.responseBody = Blob.valueOf(error.body);
                return false;
            }
        }
        return true;
    }
    /**
     * @description       : Extracts paymentId from URI path by finding 'paymentId' segment.
     * @param uri         : Request URI (e.g., /services/apexrest/cca/accounts/0014v00002OzxfVAAR/payments/263-95-26)
     * @return            : Account ID from path or empty string if not found
     * @example           : String paymentId = getAccountIdFromPath('cca/accounts/0014v00002OzxfVAAR/payments/263-95-26');
     */
    private static String getPaymentIdFromPath(String uri) {
        if (String.isBlank(uri)) return '';
        List<String> parts = uri.split('/');
        for (Integer i = 0; i < parts.size() - 1; i++) {
            if (parts[i].equalsIgnoreCase('payments')) {
                return parts[i + 1];
            }
        }
        return '';
    }
}