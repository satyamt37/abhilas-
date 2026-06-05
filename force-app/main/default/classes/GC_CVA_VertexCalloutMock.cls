@IsTest
public with sharing class GC_CVA_VertexCalloutMock implements HttpCalloutMock {
    public HttpResponse respond(HttpRequest req) {
        System.assertEquals('GET', req.getMethod());
        System.debug('Request body: ' + req.getBody());

        GC_CVA_Vertex_Wrapper.vertexRequest request = (GC_CVA_Vertex_Wrapper.vertexRequest)System.JSON.deserialize(req.getBody(), GC_CVA_Vertex_Wrapper.vertexRequest.class);
        System.debug('Converted request: ' + request);

        HttpResponse res = new HttpResponse();
        res.setHeader('Content-Type', 'application/json');
        string body = '{"transactionId": "' + request.transactionId + '", ';
        body = body + '"QuotationResponses": [{"transactionId": "' + request.QuotationRequests[0].transactionId + '","severity": "", ';
        body = body + '"TotalTax": "1000","LineItem": [{"Taxes": [{"jurisdictionLevel": "STATE","CalculatedTax": "100"},{"jurisdictionLevel": "COUNTY","CalculatedTax": "200"},{"jurisdictionLevel": "DISTRICT","CalculatedTax": "300"},{"jurisdictionLevel": "CITY","CalculatedTax": "400"}],"TotalTax": "1000"}]}]}';
        res.setBody(body);
        res.setStatusCode(200);
        res.setStatus('Success');
        return res;
    }
}