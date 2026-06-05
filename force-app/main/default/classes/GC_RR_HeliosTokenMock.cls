@isTest
global class GC_RR_HeliosTokenMock implements HttpCalloutMock {
    global HTTPResponse respond(HTTPRequest req) {
        HttpResponse res = new HttpResponse();
        res.setHeader('Content-Type', 'application/json');
        res.setBody('{"access_token":"mocked-token","token_type":"Bearer","expires_in":3600}');
        res.setStatusCode(200);
        return res;
    }
}