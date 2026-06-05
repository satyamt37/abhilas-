@isTest
global class SetupAuditTrailBatch_Mock implements HttpCalloutMock{
    global HTTPResponse respond(HTTPRequest req){
        system.assertEquals('callout:Dynatrace', req.getEndpoint());
        	System.assertEquals('POST', req.getMethod());
        	HttpResponse res = new HttpResponse();
        	res.setHeader('Content-Type', 'application/json;charset=UTF-8');        
        	res.setBody('SetupAuditTrailBatch Mock test');
        	res.setStatusCode(200);
        	return res;
    }
}