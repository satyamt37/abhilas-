/*<!--
- @author  CAT FI Perficient
- @date    21 JAN 2021
- @group
-
- @description
- This is test class used for GC_CA_PaymentHistoryController 
- @log
- =======================================================================================
- Date            Developer                               Description      
- =======================================================================================
- 21 JAN 2021     CAT FI Perficient(Prajakta)          Initial Creation
-->*/

@isTest
global class GC_CA_MockHttpResponseGenerator implements HttpCalloutMock {
    private String testResponse;
    private Integer testStatusCode;
   
    public GC_CA_MockHttpResponseGenerator(String testResponse, Integer testStatusCode){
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