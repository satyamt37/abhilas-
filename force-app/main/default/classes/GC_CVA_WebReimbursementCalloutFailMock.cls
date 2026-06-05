@IsTest
public with sharing class GC_CVA_WebReimbursementCalloutFailMock implements HttpCalloutMock {
    public String failMessage = 'Callout failed';
	public String failCode = 'TEST';
    public HttpResponse respond(HttpRequest req) {
        System.assertEquals('POST', req.getMethod());
        System.debug('Request body: ' + req.getBody());

        GC_CVA_Web_ReimbursementCallout.reimburseRequestWrapper request = (GC_CVA_Web_ReimbursementCallout.reimburseRequestWrapper)System.JSON.deserialize(req.getBody(), GC_CVA_Web_ReimbursementCallout.reimburseRequestWrapper.class);
        System.debug('Converted request: ' + request);

        HttpResponse res = new HttpResponse();
        res.setHeader('Content-Type', 'application/json');
        res.setBody('{"transactionId": "test", "status": {"statusCode": "E", "subStatusCode": "", "message": "' + failMessage + '"}, "preventativeMaintenanceDetails": [{"sourceId": "' + request.serialRecords[0].sourceId + '", "serviceContractNumber": "", "serialNumber": "", "status": [{"pmIntervalName": "", "status": "E", "statusCode": "' + failCode + '", "statusMessage": "' + failMessage + '"}]}]}');
        res.setStatusCode(400);
        res.setStatus('Failed');
        return res;
    }
}