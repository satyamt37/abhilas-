/*<!--
- @author  CAT FI Perficient
- @date    02 JAN 2023
- @group 
-
- @description
- This class is used for gc_carousel lwc component
- @log
- =======================================================================================
- Date            Developer                               Description       
- =======================================================================================
- 02 JAN 2023     CAT FI Perficient     				  Initial Creation 
-->*/
public with sharing class GC_Web_GetInvoices implements Database.AllowsCallouts{
    public static WebResponse getInvoiceInfo(Map<String, Object> paramMap){
        WebResponse response = new WebResponse();
        
        String namedCred  = 'callout:GISDataPower_FPDMiddleware_OEBS';
        String addUri = GP_Properties__c.getInstance('GC_InvoiceList').long_value__c;
        
        String endpoint = namedCred + addUri;
        System.debug('endpoint: '+endpoint);  
        
        HttpRequest req = new HttpRequest();
        req.setMethod('GET');
        req.setEndpoint(endpoint);
        req.setTimeout(120000);  //max time
                
        String val;
        JSONGenerator gen = JSON.createGenerator(true);
        gen.writeStartObject();
            if(paramMap.get('transactionId') != null){
                gen.writeObjectField('transactionId', paramMap.get('transactionId'));
            }
            if(paramMap.get('sourceId') != null){
                gen.writeObjectField('sourceId', paramMap.get('sourceId'));
            }
            if(paramMap.get('operatingUnit') != null){
                gen.writeObjectField('operatingUnit', paramMap.get('operatingUnit'));
            }
            if(paramMap.get('contractNumber') != null){
                gen.writeObjectField('contractNumber', paramMap.get('contractNumber'));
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
            GC_CA_DomainLayer.logError('getInvoiceInfo', 'Error in datapower connection');
            System.debug(res);
        } else {
            String jsonStr = res.getBody();
            System.debug(jsonStr);
            
            if( req.getBody() == res.getBody() ){
            	GC_CA_DomainLayer.logError('getInvoiceInfo other error', 'Catch failure at FPD side datapower -- handle echo');
                throw new CalloutException();
            }
            else{
                response.isSuccess = true;
            	response.resp = (GetInvoiceResp)JSON.deserialize(jsonStr, GetInvoiceResp.class);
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
        @AuraEnabled public GetInvoiceResp resp;
        @AuraEnabled public GetInvoiceErr error;
        public WebResponse(){}
    } 
    
    public class GetInvoiceResp {
        @AuraEnabled public String transactionId;
        //@AuraEnabled public String sourceId;
        @AuraEnabled public String operatingUnit;
        @AuraEnabled public String contractNumber;
        @AuraEnabled public List<InvoiceDetails> invoiceList;
        @AuraEnabled public GetInvoiceErr status;
        public GetInvoiceResp(){}
    }
    
    public class InvoiceDetails {
        @AuraEnabled public String customerName;
        @AuraEnabled public String invoiceNumber;
        @AuraEnabled public Date dueDate;
        @AuraEnabled public Decimal amount;
        @AuraEnabled public String communityUrl;
    }
    
    public class GetInvoiceErr {
		@AuraEnabled public String statusCode;
		@AuraEnabled public String message;
        @AuraEnabled public String severity;
        public GetInvoiceErr(){}
    }

}