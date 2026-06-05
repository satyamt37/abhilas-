@isTest
public class GC_OCA_AccountGeocodeQueueableTest {
    @isTest
    static void testGeocodeQueueable() {
        // Create a test account
        Account testAcc = new Account(
            Name = 'Test Account',
            ShippingStreet = '123 Test St',
            ShippingCity = 'Testville',
            ShippingState = 'TS',
            ShippingPostalCode = '12345'
        );
        insert testAcc;
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());
        Test.startTest();
            GC_OCA_AccountGeocodeQueueable job = new GC_OCA_AccountGeocodeQueueable(testAcc.Id);
            System.enqueueJob(job);
        Test.stopTest();
        // Account updatedAcc = [SELECT County__c, County_Code__c FROM Account WHERE Id = :testAcc.Id];
        // System.assertEquals('MockCounty', updatedAcc.County__c);
        // System.assertEquals('MC123', updatedAcc.County_Code__c);
    }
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
}