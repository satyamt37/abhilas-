public class GC_CA_Web_AddPayor implements Database.AllowsCallouts {
    // issue call
    // process response
    // return inner object
   // public static WebResponse submitAddPayor(Map<String, Object> paramMap){
        public static WebResponse submitAddPayor(Map<String, Object> paramMap, String accSourceDb){

        system.debug(accSourceDb + 'accSourceDb add payor');

        // should we move all this to a reusable utility method in some GC_CA_Web_Utility.cls ?
        WebResponse response = new WebResponse();
        String locale = UserInfo.getLocale();
        
        // 1. Issue Call
        String namedCred  = 'callout:GISDataPower_FPDMiddleware_TSYS_Generic';
        String addEnv = GP_Properties__c.getInstance('GC_CA_Web_DPENV').long_value__c;
        String addUri = GP_Properties__c.getInstance('GC_CA_Web_AddPayorURL').long_value__c;
        String endpoint = namedCred + addEnv + addUri;
        HttpRequest req = new HttpRequest();
        req.setMethod('POST');
        req.setEndpoint(endpoint);
        req.setTimeout(120000);  //max time
        
        //req.setBody(buildReqBody(paramMap)); 
        req.setBody(buildReqBody(paramMap, accSourceDb)); 



        
        Http http1 = new Http();
        HttpResponse res = new HttpResponse();
        
        try {
            res = http1.send(req);
            System.debug('++ call response ' + res.getBody());
            
        } catch (System.CalloutException e) {
            GC_CA_DomainLayer.logError(e, 'submitAddPayor', null);
            response.isSuccess = false;
            response.statusCode = 500;
            response.message = e.getMessage();
        }
        
        // 2. Process response
        if (res.getStatusCode() != 200) {
            response.isSuccess = false;
            response.statusCode = res.getStatusCode();
            response.message = 'Error in datapower connection';
            GC_CA_DomainLayer.logError(null, 'Error in datapower connection', null);
            System.debug(res);
        } else {
            String jsonStr = res.getBody();
            jsonStr = jsonStr.replace('"type":', '"typev":'); // type is a reserved word in Apex
            //String jsonStr = '' + 
            //'{"title":"Operation cannot be completed","status":404,"detail":"Operation could not be completed, due to the system error."}';
            ////    '{"payorAdded": "true"}';
            try{
                if( req.getBody() == res.getBody() ){
                    GC_CA_DomainLayer.logError('AddPayor other error', 'Catch failure at FPD side datapower -- handle echo');
                    throw new CalloutException();
                }
                AddPayorErr err = (AddPayorErr)JSON.deserialize(jsonStr, AddPayorErr.class);
                if(err.status != null){
                    // we must have some error
                    response.isSuccess = false;
                    response.statusCode = err.status;
                    response.error = err;
                    response.message = '';
                    
                    if(err.errors != null){
                        for(ErrItem em : err.errors){
                            System.debug('Try error type "' + err.typev + '"" for ' + em.field + ': ' + em.message );
                            response.message += GC_Utility.getLabelTranslated(('GC_CA_Web_'+ err.typev), locale);
                        }
                    } else {
                        System.debug('Try error type "' + err.typev + '"" for ' + err.detail );
                        response.message += GC_Utility.getLabelTranslated(('GC_CA_Web_'+ err.typev), locale);
                    }
                    
                } else {
                    // we must have some data
                    response.isSuccess = true;
                    response.resp = (AddPayorResp)JSON.deserialize(jsonStr, AddPayorResp.class);
                    response.statusCode = res.getStatusCode();
                    response.message = GC_Utility.getLabelTranslated('GC_CA_Web_AddPayorSuccess', locale);
                } // end err status check
                
            } catch (Exception e) {
                GC_CA_DomainLayer.logError(e, 'AddPayor other error', null);
                response.isSuccess = false;
                response.statusCode = 500;
                response.message = GC_Utility.getLabelTranslated('GC_CA_Web_DefaultExceptionMsg', locale);
            } // end trycatch
        } // end datapower response check
        
        return response; // 3. Return inner object 
    } // end method 
    
    // start utility methods here
      
    //public static string buildReqBody(Map<String, Object> paramMap){
    public static string buildReqBody(Map<String, Object> paramMap, String accSourceDb){


       system.debug(accSourceDb + 'accSourceDb 106');

		String val;
        String timev = '' + DateTime.now().getTime();
        JSONGenerator gen = JSON.createGenerator(true);
        gen.writeStartObject();
        	if(paramMap.get('accountNumber') != null){
                val = paramMap.get('accountNumber') + timev;
                gen.writeObjectField('transactionId', val);
            }
            gen.writeFieldName('payor');
            gen.writeStartObject();
        		if(paramMap.get('routingNumber') != null){gen.writeObjectField('routingNumber', paramMap.get('routingNumber'));}
                gen.writeFieldName('address');
                gen.writeStartObject();
        			if(paramMap.get('city') != null){gen.writeObjectField('city', paramMap.get('city'));}
        			if(paramMap.get('postalCode') != null){gen.writeObjectField('postalCode', paramMap.get('postalCode'));}
        			if(paramMap.get('stateProvince') != null){gen.writeObjectField('stateProvince', paramMap.get('stateProvince'));}
        			if(paramMap.get('line1') != null){gen.writeObjectField('line1', paramMap.get('line1'));}
        			if(paramMap.get('line2') != null){gen.writeObjectField('line2', paramMap.get('line2'));}
        			if(paramMap.get('line3') != null){gen.writeObjectField('line3', paramMap.get('line3'));}
                gen.writeEndObject();
                
        		if(paramMap.get('accountTitle') != null){
                    val = paramMap.get('accountTitle').toString().left(30); // TSYS has limit 30 len
                    gen.writeObjectField('accountTitle', val);
                }
                if(paramMap.get('accountType') != null){gen.writeObjectField('accountType', paramMap.get('accountType'));}
                if(paramMap.get('name') != null){gen.writeObjectField('name', paramMap.get('name'));}
                if(paramMap.get('isBusinessAccount') != null){gen.writeObjectField('isBusinessAccount', paramMap.get('isBusinessAccount'));}
                if(paramMap.get('accountNumber') != null){gen.writeObjectField('accountNumber', paramMap.get('accountNumber'));}
                String locale = UserInfo.getLocale();	
                List<GC_CA_GlobalSettings__mdt> valList = [SELECT GC_CA_QuickRemitAppName__c, Account_Source_DB__c
                                                           FROM GC_CA_GlobalSettings__mdt WHERE Account_Source_DB__c =: accSourceDb
                                                           LIMIT 1];            
                if(valList != null && valList[0].GC_CA_QuickRemitAppName__c != ''){
                    gen.writeObjectField('paymentChannel', valList[0].GC_CA_QuickRemitAppName__c);
                }
            gen.writeEndObject();
        
        	gen.writeObjectField('paymentSource', UserInfo.getUserId());        	
        gen.writeEndObject();
        
        System.debug('json payload\n' + gen.getAsString());
        return gen.getAsString();
    }
    // end utility methods
    
	// start wrapper classes here
	public class WebResponse{
        @AuraEnabled public Boolean isSuccess;
        @AuraEnabled public Integer statusCode;
        @AuraEnabled public String message;
        @AuraEnabled public AddPayorResp resp;
        @AuraEnabled public AddPayorErr error;
        public WebResponse(){}
    } 
    
    public class AddPayorResp {
        @AuraEnabled public String payorAdded;
        public AddPayorResp(){}
    }
    
    public class AddPayorErr {
        @AuraEnabled public String title;
        @AuraEnabled public Integer status;
        @AuraEnabled public String detail;
        @AuraEnabled public String typev; 	// type is a reserved word
        @AuraEnabled public List<ErrItem> errors;
        public AddPayorErr(){}
    }
    
    public class ErrItem {
        @AuraEnabled public String field;
        @AuraEnabled public String rejected;
        @AuraEnabled public String message;
        public ErrItem(){}
    }
    
    // end wrapper classes
}