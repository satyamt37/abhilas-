@isTest
global class FN_AttchDocumentController_Mock implements HttpCalloutMock{
    global HTTPResponse respond(HTTPRequest req) {  
        System.assertEquals('callout:GISDataPower_FPDMiddleware_FN_SaveDocument', req.getEndpoint());
        System.assertEquals('POST', req.getMethod());
        HttpResponse res = new HttpResponse();
        res.setHeader('Content-Type', 'application/xml');        
        res.setBody('<SaveDocumentResponse><Id>71BABC64-EA81-47E6-884B-E9DA1EBB458F</Id><RESPONSE_STATUS><RESPONSE_CODE>FNI-300000</RESPONSE_CODE><RESPONSE_MESSAGE>SUCCESS</RESPONSE_MESSAGE><RESPONSE_SEVERITY>INFO</RESPONSE_SEVERITY></RESPONSE_STATUS></SaveDocumentResponse>');
        res.setStatusCode(200);
        return res;
    }  
}