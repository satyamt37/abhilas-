@isTest
global class GC_OCA_GBL_FileDocExp_Mock implements HttpCalloutMock {
    private String testResponse;
    private Integer testStatusCode;
   
    public GC_OCA_GBL_FileDocExp_Mock(String testResponse, Integer testStatusCode){
        this.testResponse = testResponse;
        this.testStatusCode = testStatusCode;
    }
   
    global HTTPResponse respond(HTTPRequest req) {
        HttpResponse res = new HttpResponse();
        res.setBody(testResponse);
        res.setStatusCode(testStatusCode);
        return res;
    }
}