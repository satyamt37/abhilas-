public class GC_CA_Web_GetRewardBalance implements Database.AllowsCallouts {
    // issue call
    // process response
    // return inner object
    public static WebResponse getRewardAcctByCard(Map<String, Object> paramMap){
        // should we move all this to a reusable utility method in some GC_CA_Web_Utility.cls ?
        WebResponse response = new WebResponse();
        String locale = UserInfo.getLocale();

        
        // 1. Issue Call
        String namedCred  = 'callout:GISDataPower_FPDMiddleware_TSYS_Generic';
        String addEnv = GP_Properties__c.getInstance('GC_CA_Web_DPENV').long_value__c;      
        String addUri = GP_Properties__c.getInstance('GC_CA_Web_GetRewardAcctByCard').long_value__c;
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
            GC_CA_DomainLayer.logError(e, 'getRewardAcctByCard', null);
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
			//jsonStr = jsonStr.replace('"segmentEarnInformation":[],', ''); // breaks the deserialize 
            //jsonStr = jsonStr.replace('"identifiers":{"cardLast4":"7899"},', '');
            
			//System.debug(jsonStr);
            /*String jsonStr = '' + */
            //String jsonStr = '{"transactionId":"56145500270779821676479628043","rewardsAccountStatus":"OPEN","canRedeemRewards":true,"canEarnRewards":true,"rewardsBalance":{"pending":{"value":"0.00","rewardscurrency":"CAT CARD REWARDS"},"available":{"value":"446.05","rewardscurrency":"CAT CARD REWARDS"}},"accountAttributes":{"accountRewardsQualifier1":"CATRWDUS"}}';

            
            try{
                if( req.getBody() == res.getBody() ){
                    GC_CA_DomainLayer.logError('getRewardAcctByCard other error', 'Catch failure at FPD side datapower -- handle echo');
                    throw new CalloutException();
                }
                GetRewardAcctErr err = (GetRewardAcctErr)JSON.deserialize(jsonStr, GetRewardAcctErr.class);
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
                    response.resp = (GetRewardAcctResp)JSON.deserialize(jsonStr, GetRewardAcctResp.class);
                    response.statusCode = res.getStatusCode();
                    ////response.message = GC_Utility.getLabelTranslated('GC_CA_Web_GetPayorSuccess', locale);
                } // end err status check
                
            } catch (Exception e) {
                GC_CA_DomainLayer.logError(e, 'getRewardAcctByCard other error', null);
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
                //System.debug('TRXID ' + val);
                gen.writeObjectField('cardNumber', paramMap.get('cardNumber'));
            }
			//gen.writeObjectField('paymentSource', paramMap.get('paymentSource'));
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
        @AuraEnabled public GetRewardAcctResp resp;
        @AuraEnabled public GetRewardAcctErr error;
        public WebResponse(){}
    } 
    
    public class GetRewardAcctResp {
        @AuraEnabled public String rewardsAccountStatus;
        @AuraEnabled public Boolean canRedeemRewards;
        @AuraEnabled public Boolean canEarnRewards;
        @AuraEnabled public BalItem rewardsBalance;
        @AuraEnabled public AttrItem accountAttributes;
        public GetRewardAcctResp(){}
    }

    public class BalItem {
        @AuraEnabled public Amount pending;
        @AuraEnabled public Amount available;
        public BalItem(){}
    }    
    
    public class Amount {
        @AuraEnabled public String rewardscurrency; 
        @AuraEnabled public String value;
        public Amount(){}
    }
        
    public class AttrItem {
        @AuraEnabled public String accountRewardsQualifier1;
        public AttrItem(){}
    }    
       
    public class GetRewardAcctErr {
        @AuraEnabled public String title;
        @AuraEnabled public Integer status;
        @AuraEnabled public String detail;
        @AuraEnabled public String typev; 	// type is a reserved word
        @AuraEnabled public List<ErrItem> errors;
        public GetRewardAcctErr(){}
    }
    
    public class ErrItem {
        @AuraEnabled public String field;
        @AuraEnabled public String rejected;
        @AuraEnabled public String message;
        public ErrItem(){}
    }
    
    // end wrapper classes
}