/*<!--
- @author  CAT FI Perficient
- @date    27 MAR 2023
- @group 
-
- @description
- This class is used to call webservice
- @log
- =======================================================================================
- Date            Developer                               Description       
- =======================================================================================
- 21 MAR 2023     CAT FI Perficient                       Initial Creation 
-->*/

public with sharing class GC_Web_GetInvoiceData implements Database.AllowsCallouts {

public static WebResponse getInvoiceData(Map<String, Object> paramMap){
        WebResponse response = new WebResponse();
        System.debug('testendpoint:'); 
        String namedCred  = 'callout:GISDataPower_FPDMiddleware_OEBS';
        System.debug('namedCred:'+namedCred); 
        String addUri = GP_Properties__c.getInstance('GC_InvoiceData').long_value__c;
        System.debug('addUri:'+addUri); 
        String endpoint = namedCred + addUri;
        System.debug('endpoint: '+endpoint);  
        
        HttpRequest req = new HttpRequest();
        req.setMethod('POST');
        req.setEndpoint(endpoint);
        req.setTimeout(120000);  //max time
                
        String val;
        JSONGenerator gen = JSON.createGenerator(true);
        gen.writeStartObject();
            if(paramMap.get('transactionId') != null){
                gen.writeObjectField('transactionId', paramMap.get('transactionId'));
            }
            if(paramMap.get('companyCode') != null){
                gen.writeObjectField('companyCode', paramMap.get('companyCode'));
            }
            if(paramMap.get('letterCode') != null){
                gen.writeObjectField('letterCode', paramMap.get('letterCode'));
            }
            if(paramMap.get('letterDescription') != null){
                gen.writeObjectField('letterDescription', paramMap.get('letterDescription'));
            }
            if(paramMap.get('countryCode') != null){
                gen.writeObjectField('countryCode', paramMap.get('countryCode'));
            }
            if(paramMap.get('operatingUnit') != null){
                gen.writeObjectField('operatingUnit', paramMap.get('operatingUnit'));
            }
            if(paramMap.get('invoiceNumber') != null){
                gen.writeObjectField('invoiceNumber', paramMap.get('invoiceNumber'));
            }
            if(paramMap.get('ebsInstance') != null){
                gen.writeObjectField('ebsInstance', paramMap.get('ebsInstance'));
            }
            
        gen.writeEndObject();
        
        System.debug('genRequest: '+gen.getAsString());  
        
        req.setBody(gen.getAsString());
        
        System.debug('final req: '+req.getBody());
                
        Http http1 = new Http();
        HttpResponse res = new HttpResponse();
        
        System.debug('res: '+res);
        
        try {
            res = http1.send(req);
            System.debug('++ call response ' + res.getBody());
            
        } catch (System.CalloutException e) {
            GC_CA_DomainLayer.logError(e, 'getInvoiceInfo', null);
            response.isSuccess = false;
            response.statusCode = 500;
            response.message = e.getMessage();
        }
        
        // 2. Process response
        if (res.getStatusCode() != 200) {
            response.isSuccess = false;
            response.statusCode = res.getStatusCode();
            response.message = 'Error in datapower connection';
            GC_CA_DomainLayer.logError('getInvoiceData', 'Error in datapower connection');
            System.debug(res);
        } else {
            String jsonStr = res.getBody();
            System.debug(jsonStr);
            
            if( req.getBody() == res.getBody() ){
                GC_CA_DomainLayer.logError('getInvoiceData other error', 'Catch failure at FPD side datapower -- handle echo');
                throw new CalloutException();
            }
            else{
                response.isSuccess = true;
                response.resp = (GetInvoiceDataResp)JSON.deserialize(jsonStr, GetInvoiceDataResp.class);
                response.statusCode = res.getStatusCode();
            }
        }
        return response;
    }
    
    // start wrapper classes here
    public class WebResponse{
        @AuraEnabled public Boolean isSuccess;
        @AuraEnabled public Integer statusCode;
        @AuraEnabled public String message;
        @AuraEnabled public GetInvoiceDataResp resp;
        //@AuraEnabled public GetCustomerStatementErr error;
        public WebResponse(){}
    }
    
    /*public class GetInvoiceDataResp {
        @AuraEnabled public String transactionId;
        @AuraEnabled public String ebsResponse;
        @AuraEnabled public String pdfRequest;
        @AuraEnabled public Status status;
        public GetInvoiceDataResp(){}
    }*/
    
     public class GetInvoiceDataResp {
        @AuraEnabled public String transactionId;
        @AuraEnabled public String docName;
        @AuraEnabled public String docDescription;
        @AuraEnabled public String pdfRequest;
        @AuraEnabled public Status status;
        public GetInvoiceDataResp(){}
    }
    
    public class Status {
        @AuraEnabled public StatusCode statusCode;
        @AuraEnabled public Message message;
        @AuraEnabled public String severity;
        public Status(){}
    }
    
    public class Message {
        public Message(){}
    }
    
    public class StatusCode {
        public StatusCode(){}
    }

}