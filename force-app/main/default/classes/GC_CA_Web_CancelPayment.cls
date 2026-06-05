public class GC_CA_Web_CancelPayment implements Database.AllowsCallouts {
    // issue call
    // process response
    // return inner object
    public static WebResponse submitCancelPayment(Map<String, Object> paramMap, String accSourceDb){
        system.debug(accSourceDb + 'accSourceDb accSourceDb');

        // should we move all this to a reusable utility method in some GC_CA_Web_Utility.cls ?
        WebResponse response = new WebResponse();
        String locale;
        if(GC_CA_CCA_CancelPaymentHandler.isAPIRequest){
            locale = [SELECT Id, LocaleSidKey FROM User WHERE Id=: GC_CA_CCA_CancelPaymentHandler.currentUser].LocaleSidKey;
        } else {
            locale = UserInfo.getLocale();
        }
        
        // 1. Issue Call
        String namedCred  = 'callout:GISDataPower_FPDMiddleware_TSYS_Generic';
        String addEnv = GP_Properties__c.getInstance('GC_CA_Web_DPENV').long_value__c;
        String addUri = GP_Properties__c.getInstance('GC_CA_Web_CancelPaymentURL').long_value__c;
        String endpoint = namedCred + addEnv + addUri;
        HttpRequest req = new HttpRequest();
        req.setMethod('POST');
        req.setEndpoint(endpoint);
        req.setTimeout(120000);  //max time
        
        req.setBody(buildReqBody(paramMap, accSourceDb)); 
        
        Http http1 = new Http();
        HttpResponse res = new HttpResponse();
        
        try {
            res = http1.send(req);
            System.debug('++ call response ' + res.getBody());
            
        } catch (System.CalloutException e) {
            GC_CA_DomainLayer.logError(e, 'submitCancelPayment', null);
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

            try{
                if( req.getBody() == res.getBody() ){
                    GC_CA_DomainLayer.logError('CancelPayment other error', 'Catch failure at FPD side datapower -- handle echo');
                    throw new CalloutException();
                }
                CancelPaymentErr err = (CancelPaymentErr)JSON.deserialize(jsonStr, CancelPaymentErr.class);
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
                    response.resp = (CancelPaymentResp)JSON.deserialize(jsonStr, CancelPaymentResp.class);
                    response.statusCode = res.getStatusCode();
                    response.message = GC_Utility.getLabelTranslated('GC_CA_Web_CancelPaymentSuccess', locale); //+ ' ' +
                        //GC_Utility.getLabelTranslated('GC_CA_Web_ConfirmationNumber', locale) + ' ' + response.resp.confirmationNumber;
                } // end err status check
                
            } catch (Exception e) {
                GC_CA_DomainLayer.logError(e, 'CancelPayment other error', null);
                response.isSuccess = false;
                response.statusCode = 500;
                response.message = GC_Utility.getLabelTranslated('GC_CA_Web_DefaultExceptionMsg', locale);
            } // end trycatch
        } // end datapower response check
        
        return response; // 3. Return inner object 
    } // end method 

    
    // start utility methods here
      
    public static string buildReqBody(Map<String, Object> paramMap, String accSourceDb){
        system.debug(accSourceDb + 'accSourceDb accSourceDb');

		String val;
        String timev = '' + DateTime.now().getTime();
        JSONGenerator gen = JSON.createGenerator(true);
        
        gen.writeStartObject();
        	if(paramMap.get('confirmationNumber') != null){
                val = paramMap.get('confirmationNumber') + timev;
                gen.writeObjectField('transactionId', val);
            }
        	if(paramMap.get('confirmationNumber') != null){gen.writeObjectField('confirmationNumber', paramMap.get('confirmationNumber'));}
            String paymentSource;
            if(GC_CA_CCA_CancelPaymentHandler.isAPIRequest){
                paymentSource = [SELECT Id FROM User WHERE Id=: GC_CA_CCA_CancelPaymentHandler.currentUser].Id;
            } else {
                paymentSource = UserInfo.getUserId();
            }
            gen.writeObjectField('paymentSource', paymentSource);
            List<GC_CA_GlobalSettings__mdt> valList = [SELECT GC_CA_QuickRemitAppName__c, Account_Source_DB__c 
                                                       FROM GC_CA_GlobalSettings__mdt WHERE Account_Source_DB__c =: accSourceDb
                                                       LIMIT 1];            
            if(valList != null && valList[0].GC_CA_QuickRemitAppName__c != ''){
                gen.writeObjectField('paymentChannel', valList[0].GC_CA_QuickRemitAppName__c);
            }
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
        @AuraEnabled public CancelPaymentResp resp;
        @AuraEnabled public CancelPaymentErr error;
        public WebResponse(){}
    } 
    
    public class CancelPaymentResp {
        @AuraEnabled public Boolean wasCancelled;
        public CancelPaymentResp(){}
    }

    public class CancelPaymentErr {
        @AuraEnabled public String title;
        @AuraEnabled public Integer status;
        @AuraEnabled public String detail;
        @AuraEnabled public String typev; 	// type is a reserved word
        @AuraEnabled public List<ErrItem> errors;
        public CancelPaymentErr(){}
    }
    
    public class ErrItem {
        @AuraEnabled public String field;
        @AuraEnabled public String rejected;
        @AuraEnabled public String message;
        public ErrItem(){}
    }
    
    // end wrapper classes
}