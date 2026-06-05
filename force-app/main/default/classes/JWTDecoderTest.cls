@isTest
private class JWTDecoderTest {
    
 /*   // Sample JWT token for testing (using your example)
    private static final String SAMPLE_TOKEN = 'eyJhbGciOiJSUzI1NiIsImtpZCI6IjREWFlYTk9BbThmeC0zU2w2UUxEbTlFbGZ2R0c3amd3U0ZheDdyOWVLY2siLCJ0eXAiOiJKV1QifQ.eyJhdWQiOiIwZWVmYzIxZC1hM2U5LTQ0ZTItOGNiNy00YzAyMzRjMTBhMDYiLCJpc3MiOiJodHRwczovL3NpZ25pbi5jYXQuY29tL3RmcC80ZjBmMTlkMC1mNDRjLTRhMDMtYjhjYi1hYjMyN2JkMmIxMmIvYjJjXzFhX3AyX3YxX3NpZ25pbl9ub25wcm9kL3YyLjAvIiwiZXhwIjoxNzY4NTc3ODIzLCJuYmYiOjE3Njg1NzQyMjMsImNsaWVudF9pZCI6IjBlZWZjMjFkLWEzZTktNDRlMi04Y2I3LTRjMDIzNGMxMGEwNiIsImFwcGN1c3RvbWluZm8iOiIiLCJjYXRhZmx0bmNsYXNzIjoiRU1QIiwic3ViIjoiZGRkN2JjN2QtZDg3NS00NWEyLWFhOGMtMDQwNmM2MmExNGMyIiwiZW1haWxfYWRkcmVzcyI6Ikpvc2h1YS5OZWFsQGNhdC5jb20iLCJuYW1lIjoiSm9zaHVhIE5lYWwiLCJnaXZlbl9uYW1lIjoiSm9zaHVhIiwiZmFtaWx5X25hbWUiOiJOZWFsIiwiY2F0cmVjaWQiOiJQUFMtMDAwNzJBNkYiLCJjYXRhZmx0bmNvZGUiOiIwMDEiLCJjb21wYW55IjoiQ0FUIEZJTkFOQ0lBTCBTRVJWSUNFUyBDT1JQLiIsImNhdGxvZ2luaWQiOiJORUFMSlcxIiwiY2F0Y3VwaWQiOiIzMTA0MDMzNTE0IiwiY2F0YWZsdG5vcmdjb2RlIjoiUDMiLCJjb3VudHJ5IjoiVVMiLCJwcmVmZXJyZWRMYW5ndWFnZSI6ImVuIiwidGVsZXBob25lTnVtYmVyIjoiKzEgNjE1IDM0MSA4MzUxIiwidGlkIjoiNGYwZjE5ZDAtZjQ0Yy00YTAzLWI4Y2ItYWIzMjdiZDJiMTJiIiwidGZwIjoiQjJDXzFBX1AyX1YxX1NpZ25Jbl9Ob25Qcm9kIiwibGFuZ3VhZ2UiOiJlbiIsInNjcCI6InJlYWQiLCJhenAiOiIwZWVmYzIxZC1hM2U5LTQ0ZTItOGNiNy00YzAyMzRjMTBhMDYiLCJ2ZXIiOiIxLjAiLCJpYXQiOjE3Njg1NzQyMjN9.xfOTJMZq3xhTZuC95fdDWMZ5vWjg-kBjMlalWDbSakx1sqIxsrKE-DRlmtGo3AfQcJnbtLZQrwTLP0NoPV6RIoaaTj9g1T_IToDFv3ST7qQuG6iXC6toAcJeiqaCuV8W-3Tmi65ij6wdNhuTMK_WZ2tvbwJ20QpejIF6suSMStFtRp3MurI_pG4tLIXlJ7Z05bZA04HRuMCCNH2GP7LHCuZzRG0XItzHrVBxQhGQ_zb0Nsd5qTb1uxpn_RyuLn7MMu1zd0FblWB81BN2SifAZLV3pi51XML33ySv0fYeg5dpRL-DR9m3paLo30Vjgvu2va_tquI-fypWmkT_JNl4EA';
    
    @isTest
    static void testDecodeToken_Success() {
        Test.startTest();
        Map<String, Object> payload = JWTDecoder.decodeToken(SAMPLE_TOKEN);
        Test.stopTest();
        
        // Verify payload contains expected fields
        System.assertNotEquals(null, payload, 'Payload should not be null');
        System.assertEquals('0eefc21d-a3e9-44e2-8cb7-4c0234c10a06', payload.get('aud'), 'Audience should match');
        System.assertEquals('Joshua.Neal@cat.com', payload.get('email_address'), 'Email should match');
        System.assertEquals('Joshua Neal', payload.get('name'), 'Name should match');
        System.assertEquals('NEALJW1', payload.get('catloginid'), 'Login ID should match');
        System.assertEquals('CAT FINANCIAL SERVICES CORP.', payload.get('company'), 'Company should match');
        
        // Verify computed fields
        System.assert(payload.containsKey('_isExpired'), 'Should contain expiration flag');
        System.assert(payload.containsKey('_expirationDate'), 'Should contain expiration date');
        System.assert(payload.containsKey('_header'), 'Should contain header info');
    }
    
    @isTest
    static void testDecodeTokenToClaims_Success() {
        Test.startTest();
        JWTDecoder.JWTClaims claims = JWTDecoder.decodeTokenToClaims(SAMPLE_TOKEN);
        Test.stopTest();
        
        // Verify claims object
        System.assertNotEquals(null, claims, 'Claims should not be null');
        System.assertEquals('Joshua.Neal@cat.com', claims.email_address, 'Email should match');
        System.assertEquals('Joshua', claims.given_name, 'Given name should match');
        System.assertEquals('Neal', claims.family_name, 'Family name should match');
        System.assertEquals('NEALJW1', claims.catloginid, 'Login ID should match');
        System.assertEquals('3104033514', claims.catcupid, 'Cup ID should match');
        System.assertEquals('US', claims.country, 'Country should match');
        System.assertEquals('en', claims.preferredLanguage, 'Language should match');
        System.assertEquals('+1 615 341 8351', claims.telephoneNumber, 'Phone should match');
        System.assertNotEquals(null, claims.expirationDate, 'Expiration date should be set');
    }
    
    @isTest
    static void testDecodeToken_NullToken() {
        Boolean exceptionThrown = false;
        
        Test.startTest();
        try {
            JWTDecoder.decodeToken(null);
        } catch (JWTDecoder.JWTException e) {
            exceptionThrown = true;
            System.assert(e.getMessage().contains('cannot be null'), 'Error message should mention null');
        }
        Test.stopTest();
        
        System.assert(exceptionThrown, 'Exception should be thrown for null token');
    }
    
    @isTest
    static void testDecodeToken_InvalidFormat() {
        Boolean exceptionThrown = false;
        
        Test.startTest();
        try {
            JWTDecoder.decodeToken('invalid.token');
        } catch (JWTDecoder.JWTException e) {
            exceptionThrown = true;
            System.assert(e.getMessage().contains('Invalid JWT format'), 'Error message should mention invalid format');
        }
        Test.stopTest();
        
        System.assert(exceptionThrown, 'Exception should be thrown for invalid format');
    }
    
    @isTest
    static void testIsTokenExpired() {
        Test.startTest();
        Boolean isExpired = JWTDecoder.isTokenExpired(SAMPLE_TOKEN);
        Test.stopTest();
        
        // Note: This token's expiration is 1768577823 (year 2026), so it might be expired or not
        // depending on when the test runs
        System.assertNotEquals(null, isExpired, 'Expiration check should return a value');
    }
    
    @isTest
    static void testJWTDecoderAPI_POST_Success() {
        // Setup request
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();
        req.requestURI = '/services/apexrest/jwt/decode';
        req.httpMethod = 'POST';
        req.requestBody = Blob.valueOf('{"token":"' + SAMPLE_TOKEN + '"}');
        
        RestContext.request = req;
        RestContext.response = res;
        
        Test.startTest();
        JWTDecoderAPI.JWTResponse response = JWTDecoderAPI.decodeToken();
        Test.stopTest();
        
        // Verify response
        System.assertEquals(true, response.success, 'Response should be successful');
        System.assertNotEquals(null, response.claims, 'Claims should not be null');
        System.assertEquals('Joshua.Neal@cat.com', response.claims.email_address, 'Email should match');
        System.assertEquals(200, RestContext.response.statusCode, 'Status code should be 200');
    }
    
    @isTest
    static void testJWTDecoderAPI_POST_MissingToken() {
        // Setup request without token
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();
        req.requestURI = '/services/apexrest/jwt/decode';
        req.httpMethod = 'POST';
        req.requestBody = Blob.valueOf('{}');
        
        RestContext.request = req;
        RestContext.response = res;
        
        Test.startTest();
        JWTDecoderAPI.JWTResponse response = JWTDecoderAPI.decodeToken();
        Test.stopTest();
        
        // Verify error response
        System.assertEquals(false, response.success, 'Response should not be successful');
        System.assertNotEquals(null, response.errorMessage, 'Error message should be present');
        System.assertEquals(400, RestContext.response.statusCode, 'Status code should be 400');
    }
    
    @isTest
    static void testJWTDecoderAPI_GET_Success() {
        // Setup request
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();
        req.requestURI = '/services/apexrest/jwt/decode';
        req.httpMethod = 'GET';
        req.addParameter('token', SAMPLE_TOKEN);
        
        RestContext.request = req;
        RestContext.response = res;
        
        Test.startTest();
        JWTDecoderAPI.JWTValidationResponse response = JWTDecoderAPI.validateToken();
        Test.stopTest();
        
        // Verify response
        System.assertEquals(true, response.success, 'Response should be successful');
        System.assertNotEquals(null, response.isExpired, 'Expiration flag should be set');
        System.assertEquals('Joshua.Neal@cat.com', response.email, 'Email should match');
        System.assertEquals(200, RestContext.response.statusCode, 'Status code should be 200');
    }
    
    @isTest
    static void testJWTDecoderAPI_GET_WithAuthorizationHeader() {
        // Setup request with Authorization header
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();
        req.requestURI = '/services/apexrest/jwt/decode';
        req.httpMethod = 'GET';
        req.headers.put('Authorization', 'Bearer ' + SAMPLE_TOKEN);
        
        RestContext.request = req;
        RestContext.response = res;
        
        Test.startTest();
        JWTDecoderAPI.JWTValidationResponse response = JWTDecoderAPI.validateToken();
        Test.stopTest();
        
        // Verify response
        System.assertEquals(true, response.success, 'Response should be successful');
        System.assertEquals(200, RestContext.response.statusCode, 'Status code should be 200');
    }
    
    @isTest
    static void testJWTDecoderAPI_GET_MissingToken() {
        // Setup request without token
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();
        req.requestURI = '/services/apexrest/jwt/decode';
        req.httpMethod = 'GET';
        
        RestContext.request = req;
        RestContext.response = res;
        
        Test.startTest();
        JWTDecoderAPI.JWTValidationResponse response = JWTDecoderAPI.validateToken();
        Test.stopTest();
        
        // Verify error response
        System.assertEquals(false, response.success, 'Response should not be successful');
        System.assertNotEquals(null, response.errorMessage, 'Error message should be present');
        System.assertEquals(400, RestContext.response.statusCode, 'Status code should be 400');
    }*/
}