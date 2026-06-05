@isTest
public class GC_RR_Web_HeliosAPIMockTest implements HttpCalloutMock {
    public HttpResponse respond(HttpRequest req){
        HttpResponse res = new HttpResponse();
        
        res.setHeader('Content-Type', 'application/json');
        
        if(req.getEndpoint().contains('RR_Fedlogin_URL_API_Endpoint')){
            res.setStatusCode(200);
            res.setBody('{"access_token":"mocked_token", "token_type": "Bearer","expires_in": 3600}');
            
        }else{
         
            res.setStatusCode(400);
            res.setBody('{"error":"Invalid_request"}');
        }
        //res.setBody('{"access_token":"mocked_token", "token_type": "Bearer","expires_in": 3600}');
        //system.debug('Mocked Response sent:' + res.getBody());
        return res;
    }

}