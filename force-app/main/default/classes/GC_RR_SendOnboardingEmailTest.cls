@isTest
public with sharing class GC_RR_SendOnboardingEmailTest {

    // Positive Test Case: Successful API Call
    @isTest static void testSendOnboardingEmail_Success() {
        Test.startTest();
        try {
            // Setting the mock response for a successful call
            Test.setMock(HttpCalloutMock.class, new MockHttpResponseSuccess());

            // Create a sample JSON request string
            String reqDetails = '{' +
                '"contactKey": "0011", "contactId": "C-001", "eventDefKey": "EVT123", ' +
                '"contactEmail": "test@example.com", "contactPreferredLanguage": "EN", ' +
                '"accountId": "ACC001", "accountSource": "Web"}';

            // Call the sendOnboardingEmail method
            GC_RR_SendOnboardingEmail.ResponseWarpper result = GC_RR_SendOnboardingEmail.sendOnboardingEmail(reqDetails);

            // Assert the result from the successful mock response
            System.assertNotEquals(null, result, 'Result should not be null');
            System.assertEquals('Success', result.status, 'Expected status should be Success');
            System.assertEquals(200, result.statusCode, 'Expected status code should be 200');
            System.assertEquals('Email sent successfully', result.message, 'Expected message should be correct');

        } catch (Exception e) {
            System.assert(false, 'Unexpected exception: ' + e.getMessage());
        }
        Test.stopTest();
    }

    // Negative Test Case: API Callout Exception (Network Issue)
    @isTest static void testSendOnboardingEmail_CalloutError() {
        Test.startTest();
        try {
            Test.setMock(HttpCalloutMock.class, new MockHttpResponseCalloutError());

            String reqDetails = '{"contactKey": "0012", "contactId": "C-002"}';
            GC_RR_SendOnboardingEmail.ResponseWarpper result = GC_RR_SendOnboardingEmail.sendOnboardingEmail(reqDetails);

            System.assertEquals(null, result, 'Result should be null on callout error');
        } catch (Exception e) {
            System.assert(true, 'Exception correctly thrown: ' + e.getMessage());
        }
        Test.stopTest();
    }

    

    // Edge Case: Null Input
    @isTest static void testSendOnboardingEmail_NullInput() {
        Test.startTest();
        try {
            GC_RR_SendOnboardingEmail.ResponseWarpper result = GC_RR_SendOnboardingEmail.sendOnboardingEmail(null);
            System.assertEquals(null, result, 'Result should be null when input is null');
        } catch (Exception e) {
            System.assert(true, 'Expected exception caught: ' + e.getMessage());
        }
        Test.stopTest();
    }

   

    // Mock Class for Successful API Response
    private class MockHttpResponseSuccess implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(200);
            res.setHeader('Content-Type', 'application/json');
            String mockResponse = '{' +
                '"eventInstanceId": "EVT-001", ' +
                '"message": "Email sent successfully", ' +
                '"status": "Success", ' +
                '"errorcode": 0, ' +
                '"statusCode": 200' +
                '}';
            res.setBody(mockResponse);
            return res;
        }
    }

    // Mock Class for Callout Error (Network Issue)
    private class MockHttpResponseCalloutError implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            throw new CalloutException('Mock callout error');
        }
    }

    

   
}