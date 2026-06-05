@isTest
global class ExpiringLeases_Batch_Mock implements HttpCalloutMock {
global HTTPResponse respond(HTTPRequest req) {  
     System.assertEquals('callout:GISDataPower_FPDMiddleware_ExpiringLeases', req.getEndpoint());
        System.assertEquals('POST', req.getMethod());
        HttpResponse res = new HttpResponse();
        res.setHeader('Content-Type', 'application/xml');        
        res.setBody('<catused-conformation>stage95hkjb5-Y910-CU_API_CatFin_Services_Corp_cc_client-16022722708842558</catused-conformation>');
        res.setStatusCode(200);
        return res;
}
}