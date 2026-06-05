public with sharing class CINS_GetInvoiceService {
    
private Http http;
private HttpRequest request;
final private static String ENDPOINT_INVOICES_API = 'callout:GISDataPower_FPDMiddleware_CINS_Invoice';                                                           
private static String ENDPOINT_URL;
public class CalloutException extends Exception {}

public CINS_GetInvoiceService(){
    request = new HttpRequest();
    ENDPOINT_URL = ENDPOINT_INVOICES_API;
request.setHeader('Content-Type', 'application/xml');
        request.setHeader('Accept', 'application/xml');

http = new Http();
}

public String postInvoice(String requestBody){
    this.request.setTimeout(120000);
    this.request.setEndpoint(ENDPOINT_URL);
    this.request.setMethod('POST');
    this.request.setBody(requestBody);
try{
HTTPResponse response = this.http.send(this.request);
if(response.getStatusCode() == 200 || response.getStatusCode() == 201){
    system.debug('ResonseCode'+response.getStatusCode());
    system.debug('ResponseBody'+response.getBody());
    return response.getBody();
}
else{
    if(response.getStatusCode() == 500){
        System.debug(LoggingLevel.ERROR,'Response status code: ' + response.getStatusCode());
        throw new CalloutException(' No record found for specified search criteria.');
    }
    else{
        System.debug(LoggingLevel.ERROR,'Response status code: ' + response.getStatusCode());
        throw new CalloutException('Callout error with status code: ' + response.getStatusCode());
    }
}
}
catch(Exception ex){
    System.debug(LoggingLevel.ERROR,ex);
throw ex;
}
}

}