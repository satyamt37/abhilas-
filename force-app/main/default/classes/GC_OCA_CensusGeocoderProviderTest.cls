@isTest
private class GC_OCA_CensusGeocoderProviderTest {
    @isTest
    static void testVerifyAddress_Success() {
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());
        Test.startTest();
        GC_OCA_IGeocodingProvider provider = new GC_OCA_CensusGeocoderProvider();
        GC_OCA_GeocodingResult result = provider.verifyAddress('123 Main St', 'Irvine', 'CA', '');
        Test.stopTest();
        System.assertNotEquals(null, result);
    }
    @IsTest
    static void testVerifyAddress_ErrorStatusCode() { 
        Test.setMock(HttpCalloutMock.class, new MockHttpErrorResponseGenerator());
        Test.startTest();
        GC_OCA_IGeocodingProvider provider = new GC_OCA_CensusGeocoderProvider();
        try {
            provider.verifyAddress('123 Main St', 'Nowhere', 'ZZ', '');
            System.assert(false, 'Expected exception was not thrown');
        } catch (CalloutException ex) {
            System.assert(ex.getMessage().contains('Geocoding API error'));
        }
        Test.stopTest();
    }
    // Mock HTTP Response Generator
    private class MockHttpResponseGenerator implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HTTPResponse res = new HTTPResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setBody('{' +
                '"result": {' +
                    '"addressMatches": [' +
                        '{' +
                            '"geographies": {' +
                                '"Counties": [' +
                                    '{ "BASENAME": "Orange County", "COUNTY": "06059" }' +
                                ']' +
                            '}' +
                        '}' +
                    ']' +
                '}' +
            '}');
            res.setStatusCode(200);
            return res;
        }
    }
    // Mock for failed callout (status != 200)
    private class MockHttpErrorResponseGenerator implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HTTPResponse res = new HTTPResponse();
            res.setStatusCode(500);
            res.setBody('{"error":"Internal Server Error"}');
            return res;
        }
    }
}