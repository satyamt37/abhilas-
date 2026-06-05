@isTest
global class GP_HOVInvoiceMock implements HttpCalloutMock{
  
  global HTTPResponse respond(HTTPRequest req) {
        HttpResponse res = new HttpResponse();
    res.setBody('<PDFData>thisisapdf</PDFData>');
    res.setStatusCode(200);
    return res;
    }

}