public class GC_CA_Web_RedeemPoints implements Database.AllowsCallouts {
    // issue call
    // process response
    // return inner object
     
    public static WebResponse submitRedemption(Map<String, Object> paramMap){
        WebResponse response = new WebResponse();
        String locale = UserInfo.getLocale();
        
        // 1. Issue Call
        String namedCred  = 'callout:GISDataPower_FPDMiddleware_TSYS_Generic';
        String addEnv = GP_Properties__c.getInstance('GC_CA_Web_DPENV').long_value__c;
        String addUri = GP_Properties__c.getInstance('GC_CA_Web_SubmitRedemptionURL').long_value__c;
        String endpoint = namedCred + addEnv + addUri;
        HttpRequest req = new HttpRequest();
        req.setMethod('POST');
        req.setEndpoint(endpoint);
        req.setTimeout(120000);  //max time
        
        req.setBody(buildReqBody(paramMap)); 
        
        Http http1 = new Http();
        HttpResponse res = new HttpResponse();
        
        try {
            res = http1.send(req);
            //System.debug('++ call response ' + res.getBody());
            
        } catch (System.CalloutException e) {
            GC_CA_DomainLayer.logError(e, 'SubmitRedemption', null);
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
            //System.debug(res);
        } else {
            String jsonStr = res.getBody();
            jsonStr = jsonStr.replace('"type":', '"typev":'); // type is a reserved word in Apex
            //String jsonStr = '' + 
            //'{"title":"Operation cannot be completed","status":404,"detail":"Operation could not be completed, due to the system error."}';
            
            try{
                
                if( req.getBody() == res.getBody() ){
                    GC_CA_DomainLayer.logError('SubmitRedemption other error', 'Catch failure at FPD side datapower -- handle echo');
                    throw new CalloutException();
                }
                SubmitRedeemErr err = (SubmitRedeemErr)JSON.deserialize(jsonStr, SubmitRedeemErr.class);
                if(err.status != null){
                    // we must have some error
                    response.isSuccess = false;
                    response.statusCode = err.status;
                    response.error = err;
                    response.message = '';
                    
                    if(err.errors != null){
                        for(ErrItem em : err.errors){
                            //System.debug('Try error type "' + err.typev + '"" for ' + em.field + ': ' + em.message );
                            response.message += GC_Utility.getLabelTranslated(('GC_CA_Web_'+ err.typev), locale);
                        }
                    } else {
                        //System.debug('Try error type "' + err.typev + '"" for ' + err.detail );
                        response.message += GC_Utility.getLabelTranslated(('GC_CA_Web_'+ err.typev), locale);
                    }
                    
                } else {
                    // we must have some data
                    response.isSuccess = true;
                    response.resp = (SubmitRedeemResp)JSON.deserialize(jsonStr, SubmitRedeemResp.class);
                    response.statusCode = res.getStatusCode();
                    response.message = GC_Utility.getLabelTranslated('GC_CA_Web_SubmitRedemptionSuccess', locale);
                } // end err status check
                
            } catch (Exception e) {
                GC_CA_DomainLayer.logError(e, 'SubmitRedemption other error', null);
                response.isSuccess = false;
                response.statusCode = 500;
                response.message = GC_Utility.getLabelTranslated('GC_CA_Web_DefaultExceptionMsg', locale);
            } // end trycatch
        } // end datapower response check
        
        return response; // 3. Return inner object 
    } // end method 
    
    // start utility methods here
      
    public static string buildReqBody(Map<String, Object> paramMap){
		String val;
        String timev = '' + DateTime.now().getTime();
        JSONGenerator gen = JSON.createGenerator(true);
        gen.writeStartObject();
        	if(paramMap.get('cardNumber') != null){
                val = paramMap.get('cardNumber') + timev;
                gen.writeObjectField('transactionId', val);
                gen.writeObjectField('cardNumber', paramMap.get('cardNumber'));
            }

            if(paramMap.get('redemptionType') != null){
                gen.writeObjectField('redemptionType', paramMap.get('redemptionType'));
            } else{
                gen.writeObjectField('redemptionType', 'SHOP');
            }
            if(paramMap.get('rewardsValue') != null){gen.writeObjectField('rewardsValue', paramMap.get('rewardsValue'));}
        	//gen.writeObjectField('paymentSource', UserInfo.getUserId());        	
        gen.writeEndObject();
        
        //System.debug('json payload\n' + gen.getAsString());
        return gen.getAsString();
    }
    // end utility methods
    
	// start wrapper classes here
	public class WebResponse{
        @AuraEnabled public Boolean isSuccess;
        @AuraEnabled public Integer statusCode;
        @AuraEnabled public String message;
        @AuraEnabled public SubmitRedeemResp resp;
        @AuraEnabled public SubmitRedeemErr error;
        public WebResponse(){}
    } 
    
    public class SubmitRedeemResp {
        @AuraEnabled public RewardsBalance rewardsBalance;
        @AuraEnabled public Identifiers identifiers;
        public SubmitRedeemResp(){}
    }
    
    public class RewardsBalance {
        @AuraEnabled public Decimal value;
        @AuraEnabled public String rewardscurrency;
        @AuraEnabled public String rejected;
        public RewardsBalance(){}
    }
        
    public class Identifiers {
        @AuraEnabled public String accountId;
        @AuraEnabled public String cardLast4;
        public Identifiers(){}
    }
    
    public class SubmitRedeemErr {
        @AuraEnabled public String title;
        @AuraEnabled public Integer status;
        @AuraEnabled public String detail;
        @AuraEnabled public String typev; 	// type is a reserved word
        @AuraEnabled public List<ErrItem> errors;
        public SubmitRedeemErr(){}
    }
    
    public class ErrItem {
        @AuraEnabled public String field;
        @AuraEnabled public String rejected;
        @AuraEnabled public String message;
        public ErrItem(){}
    }
    
    // end wrapper classes
}