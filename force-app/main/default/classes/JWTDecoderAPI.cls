@RestResource(urlMapping='/jwt/decode')
global with sharing class JWTDecoderAPI {
    
    /**
     * @description POST method to decode JWT token
     */
    @HttpPost
    global static void decodeToken() {
        JWTResponse response = new JWTResponse();
        
        try {
            // Get request body
            RestRequest req = RestContext.request;
            String requestBody = req.requestBody.toString();
            
            // Parse request
            Map<String, Object> requestMap = (Map<String, Object>) JSON.deserializeUntyped(requestBody);
            String token = (String) requestMap.get('token');
            
            if (String.isBlank(token)) {
                response.success = false;
                response.errorMessage = 'Token is required in request body';
                RestContext.response.statusCode = 400;
                RestContext.response.responseBody = Blob.valueOf(JSON.serialize(response));
                return;
            }
            
            // Decode the token
            JWTDecoder.JWTClaims claims = JWTDecoder.decodeTokenToClaims(token);
            
            // Populate response
            response.success = true;
            response.claims = claims;
            response.isExpired = claims.isExpired;
            response.expirationDate = claims.expirationDate;
            response.issuedAtDate = claims.issuedAtDate;
            response.notBeforeDate = claims.notBeforeDate;
            
            // Set appropriate status code
            if (claims.isExpired) {
                response.warningMessage = 'Token is expired';
            }
            
            RestContext.response.statusCode = 200;
            RestContext.response.responseBody = Blob.valueOf(JSON.serialize(response));
            
        } catch (JWTDecoder.JWTException e) {
            response.success = false;
            response.errorMessage = 'JWT Decoding Error: ' + e.getMessage();
            RestContext.response.statusCode = 400;
            RestContext.response.responseBody = Blob.valueOf(JSON.serialize(response));
            
        } catch (Exception e) {
            response.success = false;
            response.errorMessage = 'Unexpected Error: ' + e.getMessage();
            RestContext.response.statusCode = 500;
            RestContext.response.responseBody = Blob.valueOf(JSON.serialize(response));
        }
    }
    
    /**
     * @description GET method to validate JWT token expiration
     */
    @HttpGet
    global static void validateToken() {
        JWTValidationResponse response = new JWTValidationResponse();
        
        try {
            // Get token from query parameter or header
            RestRequest req = RestContext.request;
            String token = req.params.get('token');
            
            if (String.isBlank(token)) {
                // Try to get from Authorization header
                String authHeader = req.headers.get('Authorization');
                if (String.isNotBlank(authHeader) && authHeader.startsWith('Bearer ')) {
                    token = authHeader.substring(7);
                }
            }
            
            if (String.isBlank(token)) {
                response.success = false;
                response.errorMessage = 'Token is required as query parameter or Authorization header';
                RestContext.response.statusCode = 400;
                RestContext.response.responseBody = Blob.valueOf(JSON.serialize(response));
                return;
            }
            
            // Decode and validate
            JWTDecoder.JWTClaims claims = JWTDecoder.decodeTokenToClaims(token);
            
            response.success = true;
            response.isValid = !claims.isExpired;
            response.isExpired = claims.isExpired;
            response.expirationDate = claims.expirationDate;
            response.subject = claims.sub;
            response.email = claims.email_address;
            
            RestContext.response.statusCode = 200;
            RestContext.response.responseBody = Blob.valueOf(JSON.serialize(response));
            
        } catch (Exception e) {
            response.success = false;
            response.errorMessage = 'Error: ' + e.getMessage();
            RestContext.response.statusCode = 400;
            RestContext.response.responseBody = Blob.valueOf(JSON.serialize(response));
        }
    }
    
    /**
     * @description Response wrapper for JWT decode operation
     */
    global class JWTResponse {
        public Boolean success { get; set; }
        public String errorMessage { get; set; }
        public String warningMessage { get; set; }
        public JWTDecoder.JWTClaims claims { get; set; }
        public Boolean isExpired { get; set; }
        public Datetime expirationDate { get; set; }
        public Datetime issuedAtDate { get; set; }
        public Datetime notBeforeDate { get; set; }
        
        public JWTResponse() {
            this.success = false;
        }
    }
    
    /**
     * @description Response wrapper for JWT validation operation
     */
    global class JWTValidationResponse {
        public Boolean success { get; set; }
        public String errorMessage { get; set; }
        public Boolean isValid { get; set; }
        public Boolean isExpired { get; set; }
        public Datetime expirationDate { get; set; }
        public String subject { get; set; }
        public String email { get; set; }
        
        public JWTValidationResponse() {
            this.success = false;
            this.isValid = false;
        }
    }
}