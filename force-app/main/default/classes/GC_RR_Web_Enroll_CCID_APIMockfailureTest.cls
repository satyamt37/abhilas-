global with sharing class GC_RR_Web_Enroll_CCID_APIMockfailureTest implements HttpCalloutMock {
    global HTTPResponse respond(HTTPRequest req) {
        HttpResponse res = new HttpResponse(); 
        res.setHeader('Content-Type', 'application/json');
        res.setBody('{"access_token":"", "token_type":"", "expires_in":0}');
        //res.setBody('Exception message');
        res.setStatusCode(500);
        return res;
    }
}