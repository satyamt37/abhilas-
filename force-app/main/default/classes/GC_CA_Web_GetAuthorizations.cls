public class GC_CA_Web_GetAuthorizations implements Database.AllowsCallouts {
    // issue call
    // process response
    // return inner object
    public static WebResponse getAuthorizationsByCard(Map<String, Object> paramMap){
        // should we move all this to a reusable utility method in some GC_CA_Web_Utility.cls ?
        WebResponse response = new WebResponse();
        String locale = UserInfo.getLocale();

        
        // 1. Issue Call
        String namedCred  = 'callout:GISDataPower_FPDMiddleware_TSYS_Generic';
        String addEnv = GP_Properties__c.getInstance('GC_CA_Web_DPENV').long_value__c;      
        String addUri = GP_Properties__c.getInstance('GC_CA_Web_GetAuthsByCardURL').long_value__c;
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
            System.debug('++ call response ' + res.getBody());
            
        } catch (System.CalloutException e) {
            GC_CA_DomainLayer.logError(e, 'getAuthorizationsByCard', null);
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
            jsonStr = jsonStr.replace('"dateTime":', '"dateTimev":'); // date is a reserved word in Apex
            jsonStr = jsonStr.replace('"currency":', '"currencyv":'); // currency is a reserved word in Apex

            /*String jsonStr = '' + */
            
            try{
                if( req.getBody() == res.getBody() ){
                    GC_CA_DomainLayer.logError('GetAuthorizations other error', 'Catch failure at FPD side datapower -- handle echo');
                    throw new CalloutException();
                }
                GetAuthorizationsErr err = (GetAuthorizationsErr)JSON.deserialize(jsonStr, GetAuthorizationsErr.class);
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
                    response.resp = (GetAuthorizationsResp)JSON.deserialize(jsonStr, GetAuthorizationsResp.class);
                    response.statusCode = res.getStatusCode();
                    ////response.message = GC_Utility.getLabelTranslated('GC_CA_Web_GetPayorSuccess', locale);
                } // end err status check
                
            } catch (Exception e) {
                GC_CA_DomainLayer.logError(e, 'GetAuthorizations other error', null);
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
                System.debug('TRXID ' + val);
                gen.writeObjectField('cardNumber', paramMap.get('cardNumber'));
            }
        	/*
        	if(paramMap.get('from') != null){
                Date dateParam = Date.valueOf(paramMap.get('from'));
                String monStr = String.valueOf(dateParam.month());
                String dayStr = String.valueOf(dateParam.day());
                String dateVal = '' + dateParam.year() + '-' + monStr.leftPad(2, '0') + '-' + dayStr.leftPad(2, '0');
                gen.writeObjectField('from', dateVal); // YYYY-MM-DD
            }
        	if(paramMap.get('to') != null){
                Date dateParam = Date.valueOf(paramMap.get('to'));
                String monStr = String.valueOf(dateParam.month());
                String dayStr = String.valueOf(dateParam.day());
                String dateVal = '' + dateParam.year() + '-' + monStr.leftPad(2, '0') + '-' + dayStr.leftPad(2, '0');
                gen.writeObjectField('to', dateVal); // YYYY-MM-DD
            }
        	if(paramMap.get('authorizationType') != null){gen.writeObjectField('authorizationType', paramMap.get('authorizationType'));}
        	if(paramMap.get('sequenceNumber') != null){gen.writeObjectField('sequenceNumber', paramMap.get('sequenceNumber'));}
        	if(paramMap.get('authorizationMessageType') != null){gen.writeObjectField('authorizationMessageType', paramMap.get('authorizationMessageType'));}
        	if(paramMap.get('detailCategory') != null){gen.writeObjectField('detailCategory', paramMap.get('detailCategory'));}
        	if(paramMap.get('authorizationId') != null){gen.writeObjectField('authorizationId', paramMap.get('authorizationId'));}
        	if(paramMap.get('pageItem') != null){gen.writeObjectField('pageItem', paramMap.get('pageItem'));}
			*/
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
        @AuraEnabled public GetAuthorizationsResp resp;
        @AuraEnabled public GetAuthorizationsErr error;
        public WebResponse(){}
    } 
    
    public class GetAuthorizationsResp {
        @AuraEnabled public Identifiers identifiers;
        @AuraEnabled public List<AuthItem> authorizations;
        @AuraEnabled public pageItem paging;
        public GetAuthorizationsResp(){}
    }

    public class AuthItem {
        @AuraEnabled public String dateTimev;  //dateTime is a reserved word
        @AuraEnabled public String diversionIndicator;
        @AuraEnabled public String sequenceNumber;
        @AuraEnabled public Amount amount;
        @AuraEnabled public String response;
        @AuraEnabled public AuthMetaItem meta;
        @AuraEnabled public String authorizationId;
        @AuraEnabled public String authorizationMessageType;
        @AuraEnabled public String accountCurrencyCode;
        @AuraEnabled public String processingInformation;
        @AuraEnabled public MerchantItem merchant;
        @AuraEnabled public MsgSrcItem messageSource;
        @AuraEnabled public String reason;
        @AuraEnabled public String typev; // type is a reserved word
        @AuraEnabled public String responseCode;
        @AuraEnabled public String status;
        public AuthItem(){}
    }
    
    public class pageItem {
        @AuraEnabled public String next;
        public pageItem(){}
    }
    
    public class Identifiers {
        @AuraEnabled public String customerId;
        @AuraEnabled public String accountId;
        @AuraEnabled public String cardLast4;
        public Identifiers(){}
    }
 
    public class Amount {
        @AuraEnabled public String currencyv; // currency is a reserved word
        @AuraEnabled public String value;
        public Amount(){}
    }
    
    public class AuthMetaItem {
        @AuraEnabled public String originalCardNumber;
        @AuraEnabled public String responseReason;
        public AuthMetaItem(){}
    }
     
    public class MerchantItem {
        @AuraEnabled public String categoryCode; 
        @AuraEnabled public String id;
        public MerchantItem(){}
    }
     
    public class MsgSrcItem {
        @AuraEnabled public String sourceCode;
        @AuraEnabled public String sourceDescription;
        public MsgSrcItem(){}
    }
    
    public class GetAuthorizationsErr {
        @AuraEnabled public String title;
        @AuraEnabled public Integer status;
        @AuraEnabled public String detail;
        @AuraEnabled public String typev; 	// type is a reserved word
        @AuraEnabled public List<ErrItem> errors;
        public GetAuthorizationsErr(){}
    }
    
    public class ErrItem {
        @AuraEnabled public String field;
        @AuraEnabled public String rejected;
        @AuraEnabled public String message;
        public ErrItem(){}
    }
    
    // end wrapper classes
}