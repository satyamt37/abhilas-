public class MockHttpResponseGeneratorForNL implements HttpCalloutMock {
    private String mockResponse;
    
    public String transactionId;
    public String ebsResponse;
    public String customerStatementPDF;

    public MockHttpResponseGeneratorForNL(String mockResponse) {
        this.mockResponse = mockResponse;
    }

    public HTTPResponse respond(HTTPRequest req) {
        HTTPResponse res = new HTTPResponse();
        res.setStatusCode(200);
        res.setBody(mockResponse);
        System.debug('res.setBody-->'+res);
        System.debug('mockResponse-->'+mockResponse);
        return res;
    }
}