@IsTest
global class MyCalloutMock implements HttpCalloutMock {
    global HttpResponse respond(HttpRequest req) {
        // Create a new HTTP response
        HttpResponse res = new HttpResponse();
        res.setHeader('Content-Type', 'application/json');
        res.setBody('{ "transactionId": "OCA-000174315", "isSuccess": "true", "envelopeSummary": { "envelopeId": "078d21a9-790c-43ad-ad09-6b5d4e7a9dd9", "status": "sent", "uri": "\\/envelopes\\/078d21a9-790c-43ad-ad09-6b5d4e7a9dd9" }, "status": { "statusCode": "200", "message": "SUCCESS", "statusDateTime": "2024-08-12 10:18:06" } }');
        res.setStatusCode(200);
        return res;
    }
}