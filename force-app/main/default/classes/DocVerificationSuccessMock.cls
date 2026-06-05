@IsTest
 public class DocVerificationSuccessMock implements HttpCalloutMock {

    public HTTPResponse respond(HTTPRequest req) {
        HttpResponse res = new HttpResponse();
        res.setStatusCode(200);
        res.setBody('{"status":"SUCCESS"}');
        return res;
    }
}