public class GC_PaymentInFullControllerMock implements HttpCalloutMock {
    static String lastResponse;
    
    public HttpResponse respond(HttpRequest req) {
        // Create a mock HTTP response
        HttpResponse res = new HttpResponse();
        res.setBody('<doc><Body><DocDNAExtractResponse><Result><Documents><FileAttachmentList><Attachment><PDFData>11111111111</PDFData></Attachment></FileAttachmentList></Documents></Result></DocDNAExtractResponse></Body></doc>');
        res.setStatusCode(200);
        
        lastResponse = res.getBody();
        return res;
    }
}