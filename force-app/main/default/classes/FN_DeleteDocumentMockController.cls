@isTest
global class FN_DeleteDocumentMockController implements HttpCalloutMock {

 global HTTPResponse respond(HTTPRequest req) {


        System.assertEquals('callout:GISDataPower_FPDMiddleware_FN_DeleteDocument', req.getEndpoint());

        System.assertEquals('POST', req.getMethod());

        HttpResponse res = new HttpResponse();

		res.setHeader('Content-Type', 'application/xml');
       res.setBody('<DeleteDocumentResponse><RESPONSE_STATUS><RESPONSE_CODE>FNI-399999</RESPONSE_CODE><RESPONSE_MESSAGE>SUCCESS</RESPONSE_MESSAGE><RESPONSE_SEVERITY>INFO</RESPONSE_SEVERITY></RESPONSE_STATUS></DeleteDocumentResponse>');

        res.setStatusCode(200); 

        return res;

    }


}