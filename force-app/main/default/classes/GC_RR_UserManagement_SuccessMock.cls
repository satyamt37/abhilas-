@isTest
public class GC_RR_UserManagement_SuccessMock implements HttpCalloutMock {
    public HTTPResponse respond(HTTPRequest req) {
        HttpResponse res = new HttpResponse();
        res.setHeader('Content-Type', 'application/json');
        res.setStatusCode(200);
        res.setBody(
            '{"catrecid":"1234","customerPartyNumber":"5678","topLevelPartyNumber":"9012","customerPartyName":"Test Name"}'
        );
        return res;
    }
}