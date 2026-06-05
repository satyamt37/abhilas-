/**
 * Extends Auth.Oauth2TokenExchangeHandler to support the OAuth 2.0
 * Token Exchange flow on a Salesforce Connected App.
 */
global class MyTokenHandler extends Auth.Oauth2TokenExchangeHandler {
    /** Azure B2C token issuer and client key. */
    private static final String EXPECTED_ISSUER ='https://signin.cat.com/tfp/4f0f19d0-f44c-4a03-b8cb-ab327bd2b12b/b2c_1a_p2_v1_signin_sf_nonprod/v2.0/';
    private static final String EXPECTED_AUDIENCE = '0f1af9d7-c496-46aa-9dc2-54e3ed8e4c54';
   
    global override Auth.TokenValidationResult validateIncomingToken(String appDeveloperName,
        Auth.IntegratingAppType       appType,
        String                        incomingToken,
        Auth.OAuth2TokenExchangeType  tokenType) {
        try {
            if (tokenType != Auth.OAuth2TokenExchangeType.ACCESS_TOKEN) {
                System.debug(LoggingLevel.WARN,'MyTokenHandler.validateIncomingToken: unexpected tokenType=' + tokenType);
                return new Auth.TokenValidationResult(false);
            }
            Map<String, Object> claims = JWTDecoder.decodeToken(incomingToken);
   
            // Validate standard JWT claims (issuer, audience)
            /*String validationError = validateStandardClaims(claims);
            if (validationError != null) {
                System.debug('MyTokenHandler validateIncomingToken: ' + validationError);
                return new Auth.TokenValidationResult(false);
            }*/
            Boolean res = true;//validateToken(incomingToken);
            if(res ){
                String subClaim        = (String) claims.get('sub');           // PCP-****
                String emailClaim      = (String) claims.get('email_address'); // ***@gmail.com
                String givenNameClaim  = (String) claims.get('given_name');    // *****
                String familyNameClaim = (String) claims.get('family_name');   // ******
                String fullNameClaim   = (String) claims.get('name');          // **** ****
                String issuer   = (String) claims.get('iss');          // **** ****
            
            system.debug('Issuer:::'+issuer);
            if (String.isBlank(subClaim)) {
                System.debug(LoggingLevel.WARN, 'MyTokenHandler.validateIncomingToken: missing sub claim');
                return new Auth.TokenValidationResult(false);
            }
            // Build Auth.UserData             // This is passed to getUserForTokenSubject via result.getUserData()
            // Constructor signature:   Auth.UserData(identifier, firstName, lastName, fullName, email,link, userName, locale, provider, siteLoginUrl, attributeMap)
            Auth.UserData userData = new Auth.UserData(
                subClaim,         // identifier  — sub claim (PCP-*****), used as lookup key
                givenNameClaim,   // firstName
                familyNameClaim,  // lastName
                fullNameClaim,    // fullName
                emailClaim,       // email
                null,             // link
                emailClaim,       // userName (display only; lookup uses FederationIdentifier)
                'en_US',          // locale
                'AzureB2C',       // provider label
                null,             // siteLoginUrl
                null              // attributeMap
            );
            // Return success with populated UserData
            return new Auth.TokenValidationResult(
                true,            // isSuccess
                null,            // errorMessage
                userData,        // UserData — available in getUserForTokenSubject
                incomingToken,   // original token (pass-through)
                tokenType,       // token type (pass-through)
                null             // additional attributes
            );
            }
            else{
                 return new Auth.TokenValidationResult(false);
            }
        } catch (Exception ex) {
            return new Auth.TokenValidationResult(false);
        }
    }
 
    global override User getUserForTokenSubject(Id networkId,Auth.TokenValidationResult validationResult,
        Boolean canCreateUser,String appDeveloperName, Auth.IntegratingAppType    appType) {
        try {
            // Retrieve the sub claim stored as the UserData identifier
            String subClaim = validationResult.getUserData().identifier;
            // ------------------------------------------------------------------
            // Query active user by FederationIdentifier = sub claim
            // ------------------------------------------------------------------
            List<User> matchedUsers = [
                SELECT Id, Username, FederationIdentifier, IsActive
                FROM   User WHERE  FederationIdentifier = :subClaim
                AND    IsActive             = true
                LIMIT  1
            ];

            if (matchedUsers.isEmpty()) {
                // Per requirements: reject — do NOT auto-create
                return null; // Salesforce returns an OAuth error to the mobile app
            }
            return matchedUsers[0];
        } catch (Exception ex) {
            return null;
        }
    }
 
     private Boolean validateToken(String token) {   
        Map<String, Object> res = null;
        Http h = new Http();
        HttpRequest request = new HttpRequest();
		//https://signin.cat.com/tfp/4f0f19d0-f44c-4a03-b8cb-ab327bd2b12b/b2c_1a_p2_v1_signin_sf_nonprod/v2.0/
		//https://signin.cat.com/tfp/4f0f19d0-f44c-4a03-b8cb-ab327bd2b12b//openid/v2.0/userinfo?p=b2c_1a_p2_v1_signin_sf_nonprod/v2.0/
		//https://signin.cat.com/tfp/4f0f19d0-f44c-4a03-b8cb-ab327bd2b12b/openid/v2.0/userinfo?p=b2c_1a_p2_v1_signin_sf_nonprod/v2.0/
        request.setEndpoint('https://signin.cat.com/tfp/4f0f19d0-f44c-4a03-b8cb-ab327bd2b12b/openid/v2.0/userinfo?p=b2c_1a_p2_v1_signin_sf_nonprod');
        request.setMethod('GET');
        request.setHeader('Content-Type', 'application/json');
        request.setHeader('Authorization', 'Bearer '+token);
        HttpResponse response = h.send(request);    
        if(response.getStatusCode() == 200) {            
            return true;
        }
        return false;
    }

    
    private String validateStandardClaims(Map<String, Object> claims) {

        String iss = (String) claims.get('iss');
        if (String.isBlank(iss)) {
            return 'Missing iss claim';
        }

        if (iss != EXPECTED_ISSUER) {
            return 'Issuer mismatch. Expected=' + EXPECTED_ISSUER + ' Received=' + iss;
        }

        // --- Audience (String or Array) ---
        Object  audRaw = claims.get('aud');
        Boolean audOk  = false;

        if (audRaw instanceof String) {
            audOk = ((String) audRaw == EXPECTED_AUDIENCE);
        } else if (audRaw instanceof List<Object>) {
            for (Object entry : (List<Object>) audRaw) {
                if ((String) entry == EXPECTED_AUDIENCE) { audOk = true; break; }
            }
        }

        if (!audOk) {
            return 'Audience mismatch. Expected=' + EXPECTED_AUDIENCE + ' Received=' + audRaw;
        }

        // --- Token Expiration (exp claim) ---
        Object expRaw = claims.get('exp');
        if (expRaw == null) {
            return 'Missing exp claim';
        }
        
        // exp is a Unix timestamp (seconds since epoch)
        Long expTimestamp;
        /*if (expRaw instanceof Integer) {
            expTimestamp = ((Integer) expRaw).longValue();
        } else*/ if (expRaw instanceof Long) {
            expTimestamp = (Long) expRaw;
        } else if (expRaw instanceof Decimal) {
            expTimestamp = ((Decimal) expRaw).longValue();
        } else {
            return 'Invalid exp claim format: ' + expRaw;
        }
        
        // Convert Unix timestamp to DateTime and compare with current time
        DateTime expirationTime = DateTime.newInstance(expTimestamp * 1000); // Convert seconds to milliseconds
        DateTime currentTime = DateTime.now();
        
        // Log token expiry information for debugging
        System.debug(LoggingLevel.INFO, 'Token Expiration Details:');
        System.debug(LoggingLevel.INFO, '  Expiration Time: ' + expirationTime.format());
        System.debug(LoggingLevel.INFO, '  Current Time: ' + currentTime.format());
        System.debug(LoggingLevel.INFO, '  Time Remaining: ' + (expirationTime.getTime() - currentTime.getTime()) + ' ms');
        
       /* if (currentTime > expirationTime) {
            return 'Token expired. Expiration=' + expirationTime.format() + ' Current=' + currentTime.format();
        }*/

        return null; // all checks passed
    } 
}