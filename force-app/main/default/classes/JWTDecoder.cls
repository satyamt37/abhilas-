public class JWTDecoder {
    
    /**
     * @description Decodes a JWT token and returns the payload as a map
     * @param token The JWT token string
     * @return Map<String, Object> containing the decoded payload
     */
    public static Map<String, Object> decodeToken(String token) {
        if (String.isBlank(token)) {
            throw new JWTException('JWT token cannot be null or empty');
        } 
        
        // Split the token into parts
        List<String> parts = token.split('\\.');
        
        if (parts.size() != 3) {
            throw new JWTException('Invalid JWT format. Expected 3 parts separated by dots, got ' + parts.size());
        }
        
        try {
            // Decode header (index 0)
            Map<String, Object> header = (Map<String, Object>) JSON.deserializeUntyped(
                decodeBase64Url(parts[0])
            );
            
            // Decode payload (index 1)
            Map<String, Object> payload = (Map<String, Object>) JSON.deserializeUntyped(
                decodeBase64Url(parts[1])
            );
            
            // Add header info to result for reference
            payload.put('_header', header);
            
            // Validate expiration
            if (payload.containsKey('exp')) {
                Long exp = ((Decimal) payload.get('exp')).longValue();
                Long now = Datetime.now().getTime() / 1000;
                payload.put('_isExpired', now > exp);
                payload.put('_expirationDate', Datetime.newInstance(exp * 1000));
            }
            
            // Add issued at date
            if (payload.containsKey('iat')) {
                Long iat = ((Decimal) payload.get('iat')).longValue();
                payload.put('_issuedAtDate', Datetime.newInstance(iat * 1000));
            }
            
            // Add not before date
            if (payload.containsKey('nbf')) {
                Long nbf = ((Decimal) payload.get('nbf')).longValue();
                payload.put('_notBeforeDate', Datetime.newInstance(nbf * 1000));
            }
            
            return payload;
            
        } catch (Exception e) {
            throw new JWTException('Error decoding JWT: ' + e.getMessage());
        }
    }
    
    /**
     * @description Decodes a JWT token and returns structured claims object
     * @param token The JWT token string
     * @return JWTClaims object containing all decoded claims
     */
    public static JWTClaims decodeTokenToClaims(String token) {
        Map<String, Object> payload = decodeToken(token);
        return new JWTClaims(payload);
    }
    
    /**
     * @description Validates if a JWT token is expired
     * @param token The JWT token string
     * @return Boolean true if expired, false otherwise
     */
    public static Boolean isTokenExpired(String token) {
        Map<String, Object> payload = decodeToken(token);
        if (payload.containsKey('_isExpired')) {
            return (Boolean) payload.get('_isExpired');
        }
        return false;
    }
    
    /**
     * @description Decodes Base64 URL encoded string
     * @param base64Url The Base64 URL encoded string
     * @return Decoded string
     */
    private static String decodeBase64Url(String base64Url) {
        // Replace URL-safe characters with standard Base64 characters
        String base64 = base64Url.replace('-', '+').replace('_', '/');
        
        // Add padding if necessary
        Integer padding = Math.mod(4 - Math.mod(base64.length(), 4), 4);
        for (Integer i = 0; i < padding; i++) {
            base64 += '=';
        }
        
        // Decode from Base64
        Blob decodedBlob = EncodingUtil.base64Decode(base64);
        return decodedBlob.toString();
    }
    
    /**
     * @description Custom exception class for JWT errors
     */
    public class JWTException extends Exception {}
    
    /**
     * @description Wrapper class for JWT Claims/Payload
     */
    public class JWTClaims {
        public String aud { get; set; }                  // Audience
        public String iss { get; set; }                  // Issuer
        public Long exp { get; set; }                    // Expiration time
        public Long nbf { get; set; }                    // Not before
        public String client_id { get; set; }            // Client ID
        public String appcustominfo { get; set; }        // App custom info
        public String catafltnclass { get; set; }        // CAT affiliation class
        public String sub { get; set; }                  // Subject
        public String email_address { get; set; }        // Email
        public String name { get; set; }                 // Full name
        public String given_name { get; set; }           // First name
        public String family_name { get; set; }          // Last name
        public String catrecid { get; set; }             // CAT record ID
        public String catafltncode { get; set; }         // CAT affiliation code
        public String company { get; set; }              // Company
        public String catloginid { get; set; }           // CAT login ID
        public String catcupid { get; set; }             // CAT cup ID
        public String catafltnorgcode { get; set; }      // CAT affiliation org code
        public String country { get; set; }              // Country
        public String preferredLanguage { get; set; }    // Preferred language
        public String telephoneNumber { get; set; }      // Phone number
        public String tid { get; set; }                  // Tenant ID
        public String tfp { get; set; }                  // Trust framework policy
        public String language { get; set; }             // Language
        public String scp { get; set; }                  // Scope
        public String azp { get; set; }                  // Authorized party
        public String ver { get; set; }                  // Version
        public Long iat { get; set; }                    // Issued at
        
        // Additional computed fields
        public Boolean isExpired { get; set; }           // Is token expired
        public Datetime expirationDate { get; set; }     // Expiration datetime
        public Datetime issuedAtDate { get; set; }       // Issued at datetime
        public Datetime notBeforeDate { get; set; }      // Not before datetime
        public Map<String, Object> header { get; set; }  // JWT header
        
        /**
         * @description Constructor to populate claims from decoded payload
         * @param payload Map containing decoded JWT payload
         */
        public JWTClaims(Map<String, Object> payload) {
            this.aud = (String) payload.get('aud');
            this.iss = (String) payload.get('iss');
            this.client_id = (String) payload.get('client_id');
            this.appcustominfo = (String) payload.get('appcustominfo');
            this.catafltnclass = (String) payload.get('catafltnclass');
            this.sub = (String) payload.get('sub');
            this.email_address = (String) payload.get('email_address');
            this.name = (String) payload.get('name');
            this.given_name = (String) payload.get('given_name');
            this.family_name = (String) payload.get('family_name');
            this.catrecid = (String) payload.get('catrecid');
            this.catafltncode = (String) payload.get('catafltncode');
            this.company = (String) payload.get('company');
            this.catloginid = (String) payload.get('catloginid');
            this.catcupid = (String) payload.get('catcupid');
            this.catafltnorgcode = (String) payload.get('catafltnorgcode');
            this.country = (String) payload.get('country');
            this.preferredLanguage = (String) payload.get('preferredLanguage');
            this.telephoneNumber = (String) payload.get('telephoneNumber');
            this.tid = (String) payload.get('tid');
            this.tfp = (String) payload.get('tfp');
            this.language = (String) payload.get('language');
            this.scp = (String) payload.get('scp');
            this.azp = (String) payload.get('azp');
            this.ver = (String) payload.get('ver');
            
            // Handle numeric fields
            if (payload.containsKey('exp')) {
                this.exp = ((Decimal) payload.get('exp')).longValue();
            }
            if (payload.containsKey('nbf')) {
                this.nbf = ((Decimal) payload.get('nbf')).longValue();
            }
            if (payload.containsKey('iat')) {
                this.iat = ((Decimal) payload.get('iat')).longValue();
            }
            
            // Computed fields
            this.isExpired = (Boolean) payload.get('_isExpired');
            this.expirationDate = (Datetime) payload.get('_expirationDate');
            this.issuedAtDate = (Datetime) payload.get('_issuedAtDate');
            this.notBeforeDate = (Datetime) payload.get('_notBeforeDate');
            this.header = (Map<String, Object>) payload.get('_header');
        }
    }
}