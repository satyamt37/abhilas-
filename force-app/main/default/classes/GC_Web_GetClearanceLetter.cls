/*<!--
- @author  CAT FI Perficient
- @date    30 AUG 2023
- @group 
-
- @description
- This class is used to call webservice
- @log
- =======================================================================================
- Date            Developer                               Description       
- =======================================================================================
- 30 AUG 2023     CAT FI Perficient     				  Initial Creation 
-->*/

public with sharing class GC_Web_GetClearanceLetter implements Database.AllowsCallouts {
public static WebResponse getClearanceLetter(Map<String, Object> paramMap){
        WebResponse response = new WebResponse();
        
        String namedCred  = 'callout:GISDataPower_FPDMiddleware_OEBS';
        String addUri = GP_Properties__c.getInstance('GC_ClearanceLetter').long_value__c;
    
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
            if(paramMap.get('contractNumber') != null){
                gen.writeObjectField('contractNumber', paramMap.get('contractNumber'));
            }
            if(paramMap.get('ebsInstance') != null){
                gen.writeObjectField('ebsInstance', paramMap.get('ebsInstance'));
            }
            if(paramMap.get('documentType') != null){
                gen.writeObjectField('documentType', paramMap.get('documentType'));
            }
            if(paramMap.get('objectType') != null){
                gen.writeObjectField('objectType', paramMap.get('objectType'));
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
            GC_CA_DomainLayer.logError(e, 'getClearanceLetterInfo', null);
            response.isSuccess = false;
            response.statusCode = 500;
            response.message = e.getMessage();
        }
        
        // 2. Process response
        if (res.getStatusCode() != 200 || (res.getBody()!=null && res.getBody().containsIgnoreCase('DatapowerError'))) {
            response.isSuccess = false;
            response.statusCode = res.getStatusCode();
            response.message = 'Error in datapower connection';
            GC_CA_DomainLayer.logError('getClearanceLetterInfo', 'Error in datapower connection');
        } else {
            String jsonStr = res.getBody();
            
            if( req.getBody() == res.getBody() ){
            	GC_CA_DomainLayer.logError('getClearanceLetterInfo other error', 'Catch failure at FPD side datapower -- handle echo');
                throw new CalloutException();
            }
            else{
                response.isSuccess = true;
            	response.resp = (GetClearanceLetterResp)JSON.deserialize(jsonStr, GetClearanceLetterResp.class);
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
        @AuraEnabled public GetClearanceLetterResp resp;
        public WebResponse(){}
    }
    
    public class GetClearanceLetterResp {
        @AuraEnabled public String transactionId;
        @AuraEnabled public String pdf;
        @AuraEnabled public Status status;
        public GetClearanceLetterResp(){}
    }
    
    public class Status {
		@AuraEnabled public String statusCode;
		@AuraEnabled public String message;
        @AuraEnabled public String severity;
        public Status(){}
    }
}