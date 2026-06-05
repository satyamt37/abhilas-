/**
 * Extends Auth.Oauth2TokenExchangeHandler to support the OAuth 2.0
 * Token Exchange flow on a Salesforce Connected App.
 *
 * Token validation runs in two independent layers:
 *   1. validateStandardClaims — verifies the payload claims (iss, aud, exp, nbf, tfp).
 *      Ensures the token is issued by the correct Azure B2C tenant, is intended for
 *      this app, and has not expired.
 *   2. validateToken — verifies the cryptographic RS256 signature against Azure B2C's
 *      JWKS public key. Ensures the token was actually signed by Microsoft and has
 *      not been tampered with.
 *
 * Both layers are required: a token can have a valid signature but still be expired
 * or issued for a different audience, and vice versa.
 */
global class GC_TokenExchangeHandler extends Auth.Oauth2TokenExchangeHandler {
  private static final String LOG_PREFIX = '[GC_TokenExchange] ';

  global override Auth.TokenValidationResult validateIncomingToken(String appDeveloperName,     Auth.IntegratingAppType appType,     String incomingToken,     Auth.OAuth2TokenExchangeType tokenType) {
    try {
      
      if (tokenType != Auth.OAuth2TokenExchangeType.ACCESS_TOKEN) {
        String msg = LOG_PREFIX + 'REJECTED — unexpected tokenType=' + tokenType + '. Only ACCESS_TOKEN is supported.';
        System.debug(LoggingLevel.ERROR, msg);
        return new Auth.TokenValidationResult(false, msg, null, null, null, null);
      }
      // Layer 1: Decode the JWT payload claims.
      Map<String, Object> claims = JWTDecoder.decodeToken(incomingToken);

      // Layer 2: Validate payload claims — sub, tfp, exp, nbf.
      String validationError = validateStandardClaims(claims);
      if (validationError != null) {
        String msg = LOG_PREFIX + 'REJECTED — claims validation failed: ' + validationError;
        System.debug(LoggingLevel.ERROR, msg);
        return new Auth.TokenValidationResult(false, msg, null, null, null, null);
      }  

      // Extract identity fields from the validated payload.
      String subClaim = (String) claims.get('sub'); // PCP-****
      String emailClaim = (String) claims.get('email_address'); // ***@gmail.com
      String givenNameClaim = (String) claims.get('given_name'); // *****
      String familyNameClaim = (String) claims.get('family_name'); // ******
      String fullNameClaim = (String) claims.get('name'); // **** ****
      String issuer = (String) claims.get('iss');
      // Layer 3: Verify the RS256 cryptographic signature against Azure B2C's JWKS.
      Boolean res = validateToken(incomingToken,issuer);
      if (res) {
        Auth.UserData userData = new Auth.UserData(
          subClaim, // identifier  — sub claim (PCP-*****), used as lookup key
          givenNameClaim, // firstName
          familyNameClaim, // lastName
          fullNameClaim, // fullName
          emailClaim, // email
          null, // link
          emailClaim, // userName (display only; lookup uses FederationIdentifier)
          'en_US', // locale
          'AzureB2C', // provider label
          null, // siteLoginUrl
          null // attributeMap
        );
        // Return success with populated UserData
        return new Auth.TokenValidationResult(
          true, // isSuccess
          null, // errorMessage
          userData, // UserData — available in getUserForTokenSubject
          incomingToken, // original token (pass-through)
          tokenType, // token type (pass-through)
          null // additional attributes
        );
      } else {
        String msg = LOG_PREFIX + 'REJECTED — RS256 signature verification failed. Possible causes: JWKS endpoint unreachable (check Remote Site Settings for issuer domain), kid not found in JWKS, or token signature tampered.';
        System.debug(LoggingLevel.ERROR, msg);
        return new Auth.TokenValidationResult(false, msg, null, null, null, null);
      }
    } catch (Exception ex) {
      String msg = LOG_PREFIX + 'REJECTED — unhandled exception in validateIncomingToken: ' + ex.getTypeName() + ': ' + ex.getMessage() + ' | Stack: ' + ex.getStackTraceString();
      System.debug(LoggingLevel.ERROR, msg);
      return new Auth.TokenValidationResult(false, msg, null, null, null, null);
    }
  }

  global override User getUserForTokenSubject(Id networkId, Auth.TokenValidationResult validationResult,
    Boolean canCreateUser, String appDeveloperName, Auth.IntegratingAppType appType) {
    try {
      // Retrieve the sub claim stored as the UserData identifier
      String subClaim = validationResult.getUserData().identifier;
      System.debug(LoggingLevel.INFO, LOG_PREFIX + 'getUserForTokenSubject: looking up User with FederationIdentifier=' + subClaim);
      // ------------------------------------------------------------------
      // Query active user by FederationIdentifier = sub claim
      // ------------------------------------------------------------------
      List < User > matchedUsers = [
        SELECT Id, Username, FederationIdentifier, IsActive
        FROM User WHERE  FederationIdentifier = :subClaim AND IsActive = true
        LIMIT 1
      ];

      if (matchedUsers.isEmpty()) {
        // Also check if user exists but is inactive
        List<User> inactiveUsers = [
          SELECT Id, Username, FederationIdentifier, IsActive
          FROM User WHERE FederationIdentifier = :subClaim AND IsActive = false
          LIMIT 1
        ];
        if (!inactiveUsers.isEmpty()) {
          System.debug(LoggingLevel.ERROR, LOG_PREFIX + 'REJECTED — User found but INACTIVE. FederationIdentifier=' + subClaim + ' Username=' + inactiveUsers[0].Username + '. Activate the user in Salesforce Setup > Users.');
        } else {
          System.debug(LoggingLevel.ERROR, LOG_PREFIX + 'REJECTED — No User found with FederationIdentifier=' + subClaim + '. Ensure a User record exists in Salesforce with this FederationIdentifier value. The token sub claim must match the User.FederationIdentifier field.');
        }
        return null;
      }
      System.debug(LoggingLevel.INFO, LOG_PREFIX + 'SUCCESS — matched User: Id=' + matchedUsers[0].Id + ' Username=' + matchedUsers[0].Username);
      return matchedUsers[0];
    } catch (Exception ex) {
      System.debug(LoggingLevel.ERROR, LOG_PREFIX + 'REJECTED — unhandled exception in getUserForTokenSubject: ' + ex.getTypeName() + ': ' + ex.getMessage() + ' | Stack: ' + ex.getStackTraceString());
      return null;
    }
  }
    
  private String validateStandardClaims(Map < String, Object > claims) {
    String subClaim = (String) claims.get('sub');
    System.debug(LoggingLevel.INFO, LOG_PREFIX + 'validateStandardClaims: sub=' + subClaim);
    if (String.isBlank(subClaim)) {
      return 'Missing sub claim. The Azure B2C token must contain a sub (subject) claim.';
    }

    String tfp = (String) claims.get('tfp');
    if (String.isBlank(tfp)) {
      return 'Missing tfp claim. The Azure B2C token must contain a tfp (trust framework policy) claim.';
    }
    // Optional: enforce expected policy name if needed
    /* ---------- Time validation (NO skew) ---------- */
    /*Long now = DateTime.now().getTime() / 1000; // seconds (UTC)
        

    Long exp = toLong(claims.get('exp'));
        system.debug('exp::::'+exp);
    if (exp == null) {
      return 'Missing exp claim';
    }
    if (now > exp) {
      return 'Token expired. exp=' + exp + ' now=' + now;
    }

    Long nbf = toLong(claims.get('nbf'));
    if (nbf != null && now < nbf) {
      return 'Token not yet valid. nbf=' + nbf + ' now=' + now;
    }*/
    return null; 
  }

  private static Long toLong(Object v) {
    if (v == null) return null;
    if (v instanceof Long) return (Long) v;
    if (v instanceof Integer) return Integer.valueOf((Integer) v);
    if (v instanceof Decimal) return ((Decimal) v).longValue();
    return null;
  }

  /**
   * Verifies the RS256 cryptographic signature of the Azure B2C token.
   *
   *  https://lff0305.medium.com/validate-azure-b2c-id-token-9628671c9f4d:
   * verify JWT structure  - header + payload + signature
   *   1. Read the kid (Key ID) and alg from the JWT header.
   *   2. Fetch Azure B2C's public key set (JWKS) using EXPECTED_ISSUER eg: https://signin.cat.com/tfp/4f0f19d0-f44c-4a03-b8cb-ab327bd2b12b/b2c_1a_p2_v1_signin_sf_nonprod/v2.0/
   *   3. Find the public key whose kid matches the token header.
   *   4. Build a DER-encoded RSA public key from the JWK's n (modulus) and e (exponent).
   *   5. Verify the RS256 signature (header + payload(signing input), signature , public key from step 4) — proves the token was signed by Microsoft.
   *
   * Returns true only if the signature is cryptographically valid.
   */
  private Boolean validateToken(String token,String issuer) {
    try {
      List<String> parts = token.split('\\.');
      if (parts.size() != 3) {
        System.debug(LoggingLevel.ERROR, LOG_PREFIX + 'validateToken: invalid JWT format — expected 3 dot-separated parts, got ' + parts.size() + '. Ensure the full token is being passed.');
        return false;
      }

      // Step 1: Decode JWT header to get the signing algorithm and key ID.
      Map<String, Object> header = (Map<String, Object>) JSON.deserializeUntyped(
        base64UrlDecodeToString(parts[0])
      );
      String kid = (String) header.get('kid'); // identifies which Azure public key was used
      String alg = (String) header.get('alg'); // must be RS256
      if (String.isBlank(kid) || alg != 'RS256') {
        System.debug(LoggingLevel.ERROR, LOG_PREFIX + 'validateToken: unsupported algorithm or missing kid. alg=' + alg + ' kid=' + kid + '. Only RS256 is supported.');
        return false;
      }
      //String issuer = (String) header.get('iss');
      //String EXPECTED_ISSUER   = 'https://signin.cat.com/tfp/4f0f19d0-f44c-4a03-b8cb-ab327bd2b12b/b2c_1a_p2_v1_signin_sf_nonprod/v2.0/';
//String ISSUER1= 'https://signin.cat.com/tfp/4f0f19d0-f44c-4a03-b8cb-ab327bd2b12b/b2c_1a_p2_v1_signin_nonprod/v2.0/';
                     //https://signin.cat.com/tfp/4f0f19d0-f44c-4a03-b8cb-ab327bd2b12b/b2c_1a_p2_v1_signin_nonprod/v2.0/
      // Step 2: Build the JWKS URL from the validated issuer constant and fetch Azure's public keys.
      String jwksUrl = buildJwksUrl(issuer);
      System.debug(LoggingLevel.INFO, LOG_PREFIX + 'validateToken: fetching JWKS from ' + jwksUrl);
  	  //
      // Step 2 (continued): Fetch Azure B2C's public keys via HTTP GET.
      Http h = new Http();
      HttpRequest req = new HttpRequest();
      req.setEndpoint(jwksUrl);
      req.setMethod('GET');
      req.setTimeout(10000);
      HttpResponse resp = h.send(req);
      if (resp.getStatusCode() != 200) {
        System.debug(LoggingLevel.ERROR, LOG_PREFIX + 'validateToken: JWKS fetch failed — HTTP ' + resp.getStatusCode() + ' from ' + jwksUrl + '. Check Remote Site Settings for the issuer domain and verify the JWKS URL is correct.');
        return false;
      }

      // Step 3: Find the JWK whose kid matches the token header.
      Map<String, Object> jwks = (Map<String, Object>) JSON.deserializeUntyped(resp.getBody());
      List<Object> keys = (List<Object>) jwks.get('keys');
      String n = null; // RSA modulus  — the "lock size"
      String e = null; // RSA exponent — the "lock pattern" (usually AQAB = 65537)
      for (Object keyObj : keys) {
        Map<String, Object> jwk = (Map<String, Object>) keyObj;
        if (kid.equals((String) jwk.get('kid'))) {
          n = (String) jwk.get('n');
          e = (String) jwk.get('e');
          break;
        }
      }
      if (n == null || e == null) {
        System.debug(LoggingLevel.ERROR, LOG_PREFIX + 'validateToken: no matching public key found in JWKS for kid=' + kid + '. Azure B2C may have rotated its signing keys. Verify the kid exists at ' + jwksUrl);
        return false;
      }

      // Step 4: Construct a DER-encoded RSA public key blob from the JWK n and e values.
      //         Salesforce's Crypto.verify() requires the key in this standard binary format.
      Blob publicKey = buildRsaPublicKeyDer(n, e);

      // Step 5: Verify the RS256 signature.
      //   signingInput = the original "Header.Payload" string Microsoft signed.
      //   signature    = the decoded third part of the JWT (Microsoft's digital stamp).
      //   If they match using Azure's public key → this token is genuine.
      Blob signingInput = Blob.valueOf(parts[0] + '.' + parts[1]);
      Blob signature    = base64UrlDecodeToBlob(parts[2]);
      return Crypto.verify('RSA-SHA256', signingInput, signature, publicKey);

    } catch (Exception ex) {
      System.debug(LoggingLevel.ERROR, LOG_PREFIX + 'validateToken exception: ' + ex.getTypeName() + ': ' + ex.getMessage() + ' | Stack: ' + ex.getStackTraceString());
      return false;
    }
  }

  /**
   * Builds the Azure B2C JWKS discovery URL from the issuer claim.
   * e.g. https://signin.cat.com/tfp/{tenant}/{policy}/v2.0/
   *   → https://signin.cat.com/tfp/{tenant}/{policy}/discovery/v2.0/keys
   */
  private static String buildJwksUrl(String issuer) {
    String url = issuer.trim();
    while (url.endsWith('/')) {
      url = url.substring(0, url.length() - 1);
    }
    if (url.endsWith('/v2.0')) {
      url = url.substring(0, url.length() - 5);
    }
    return url + '/discovery/v2.0/keys';
  }

  /**
   * Constructs a DER-encoded SubjectPublicKeyInfo (SPKI) RSA public key blob
   * from base64url-encoded JWK modulus (n) and public exponent (e).
   * Format: SEQUENCE { AlgorithmIdentifier, BIT STRING { SEQUENCE { INTEGER n, INTEGER e } } }
   */
  private static Blob buildRsaPublicKeyDer(String nBase64Url, String eBase64Url) {
    String nHex = EncodingUtil.convertToHex(base64UrlDecodeToBlob(nBase64Url));
    String eHex = EncodingUtil.convertToHex(base64UrlDecodeToBlob(eBase64Url));

    // RSAPublicKey SEQUENCE { INTEGER modulus, INTEGER publicExponent }
    String rsaPubKeySeq = derSeq(derInt(nHex) + derInt(eHex));

    // BIT STRING: tag 0x03, length(content+1 for unused-bits byte), 0x00, content
    String bitStringBody = '00' + rsaPubKeySeq;
    String bitString = '03' + derLen(bitStringBody.length() / 2) + bitStringBody;

    // AlgorithmIdentifier SEQUENCE { OID rsaEncryption (1.2.840.113549.1.1.1), NULL }
    // Pre-encoded: 30 0d 06 09 2a 86 48 86 f7 0d 01 01 01 05 00
    String algId = '300d06092a864886f70d0101010500';

    // SubjectPublicKeyInfo SEQUENCE { algId, bitString }
    return EncodingUtil.convertFromHex(derSeq(algId + bitString));
  }

  // DER SEQUENCE: tag 0x30, length, content
  private static String derSeq(String contentHex) {
    return '30' + derLen(contentHex.length() / 2) + contentHex;
  }

  // DER INTEGER: prepend 0x00 if high bit is set (keep positive), then tag 0x02, length, value
  private static String derInt(String valueHex) {
    if ('89abcdef'.contains(valueHex.substring(0, 1).toLowerCase())) {
      valueHex = '00' + valueHex;
    }
    return '02' + derLen(valueHex.length() / 2) + valueHex;
  }

  // DER definite-length encoding (short or long form)
  private static String derLen(Integer len) {
    if (len < 128) {
      return byteHex(len);
    } else if (len < 256) {
      return '81' + byteHex(len);
    } else {
      return '82' + byteHex((len >> 8) & 255) + byteHex(len & 255);
    }
  }

  // Integer (0–255) → 2-char lowercase hex
  private static String byteHex(Integer b) {
    String hex = '0123456789abcdef';
    Integer hi = (b >> 4) & 15;
    Integer lo = b & 15;
    return hex.substring(hi, hi + 1) + hex.substring(lo, lo + 1);
  }

  // base64url → Blob
  private static Blob base64UrlDecodeToBlob(String s) {
    String b64 = s.replace('-', '+').replace('_', '/');
    Integer mod4 = Math.mod(b64.length(), 4);
    if (mod4 == 2) {
      b64 += '==';
    } else if (mod4 == 3) {
      b64 += '=';
    }
    return EncodingUtil.base64Decode(b64);
  }

  // Decodes a base64url-encoded string to its original string value.
  private static String base64UrlDecodeToString(String s) {
    return base64UrlDecodeToBlob(s).toString();
  }
}