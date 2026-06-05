/*<!--
- @author  CAT FI Perficient
- @date    27 FEB 2023
- @group 
-
- @description
- This class is used to call webservice
- @log
- =======================================================================================
- Date            Developer                               Description       
- =======================================================================================
- 27 FEB 2023     CAT FI Perficient     				  Initial Creation 
-->*/

public with sharing class GC_Web_GetCustomerStatement implements Database.AllowsCallouts {
public static WebResponse getCustomerStatementInfo(Map<String, Object> paramMap){
        WebResponse response = new WebResponse();
        
        String namedCred  = 'callout:GISDataPower_FPDMiddleware_OEBS';
        String addUri = GP_Properties__c.getInstance('GC_CustomerStatementList').long_value__c;
    
        String endpoint = namedCred + addUri;
        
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
            if(paramMap.get('accountNumber') != null){
                gen.writeObjectField('accountNumber', paramMap.get('accountNumber'));
            }
    		if(paramMap.get('dateFrom') != null){
                gen.writeObjectField('dateFrom', paramMap.get('dateFrom'));
            }
    		if(paramMap.get('dateTo') != null){
                gen.writeObjectField('dateTo', paramMap.get('dateTo'));
            }
    		if(paramMap.get('dueDay') != null){
                gen.writeObjectField('dueDay', paramMap.get('dueDay'));
            }
            if(paramMap.get('ebsInstance') != null){
                gen.writeObjectField('ebsInstance', paramMap.get('ebsInstance'));
            }
    		if(paramMap.get('countryCode') != null){
                gen.writeObjectField('countryCode', paramMap.get('countryCode'));
            }
    		if(paramMap.get('sourceDb') != null){
                gen.writeObjectField('sourceDb', paramMap.get('sourceDb'));
            }
            if(paramMap.get('contractNumber') != null){
                gen.writeObjectField('contractNumber', paramMap.get('contractNumber'));
            }
            if(paramMap.get('documentType') != null){
                gen.writeObjectField('documentType', paramMap.get('documentType'));
            }
            if(paramMap.get('invoiceNumber') != null){
                gen.writeObjectField('invoiceNumber', paramMap.get('invoiceNumber'));
            }
            if(paramMap.get('letterCode') != null){
                gen.writeObjectField('letterCode', paramMap.get('letterCode'));
            }
            if(paramMap.get('companyCode') != null){
                gen.writeObjectField('companyCode', paramMap.get('companyCode'));
            }
            if(paramMap.get('comment') != null){
                gen.writeObjectField('comment', paramMap.get('comment'));
            }
            if(paramMap.get('asOfDate') != null){
                gen.writeObjectField('asOfDate', paramMap.get('asOfDate'));
            }
            if(paramMap.get('customerName') != null){
                gen.writeObjectField('customerName', paramMap.get('customerName'));
            }
            if(paramMap.get('accountingManagerName') != null){
                gen.writeObjectField('accountingManagerName', paramMap.get('accountingManagerName'));
            }
            if(paramMap.get('accountantName') != null){
                gen.writeObjectField('accountantName', paramMap.get('accountantName'));
            }
        gen.writeEndObject();
        
        
        req.setBody(gen.getAsString());
        System.debug('final req: '+req.getBody());        
        Http http1 = new Http();
        HttpResponse res = new HttpResponse();
        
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
        if (res.getStatusCode() != 200 || (res.getBody()!=null && res.getBody().containsIgnoreCase('DatapowerError'))) {
            response.isSuccess = false;
            response.statusCode = res.getStatusCode();
            response.message = 'Error in datapower connection';
            GC_CA_DomainLayer.logError('getCustomerStatementInfo', 'Error in datapower connection');
        } else {
            String jsonStr = res.getBody();
            
            if( req.getBody() == res.getBody() ){
            	GC_CA_DomainLayer.logError('getCustomerStatementInfo other error', 'Catch failure at FPD side datapower -- handle echo');
                throw new CalloutException();
            }
            else{
                response.isSuccess = true;
            	response.resp = (GetCustomerStatementResp)JSON.deserialize(jsonStr, GetCustomerStatementResp.class);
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
        @AuraEnabled public GetCustomerStatementResp resp;
        //@AuraEnabled public GetCustomerStatementErr error;
        public WebResponse(){}
    }
    
    public class GetCustomerStatementResp {
        @AuraEnabled public String transactionId;
        @AuraEnabled public String ebsResponse;
        @AuraEnabled public String customerStatementPDF;
        @AuraEnabled public Status status;
        public GetCustomerStatementResp(){}
    }
    
    public class Status {
		@AuraEnabled public String statusCode;
		@AuraEnabled public String message;
        @AuraEnabled public String severity;
        public Status(){}
    }
    
    /*public class GetCustomerStatementErr {
		@AuraEnabled public String statusCode;
		@AuraEnabled public String message;
        @AuraEnabled public String severity;
        public GetCustomerStatementErr(){}
    }*/

}