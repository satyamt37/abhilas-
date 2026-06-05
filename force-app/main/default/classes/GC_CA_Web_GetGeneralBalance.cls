public class GC_CA_Web_GetGeneralBalance implements Database.AllowsCallouts {
    // issue call
    // process response
    // return inner object
    public static WebResponse getAcctInfoByCard(Map<String, Object> paramMap){
        // should we move all this to a reusable utility method in some GC_CA_Web_Utility.cls ?
        WebResponse response = new WebResponse();
        String locale = UserInfo.getLocale();

        
        // 1. Issue Call
        String namedCred  = 'callout:GISDataPower_FPDMiddleware_TSYS_Generic';
        String addEnv = GP_Properties__c.getInstance('GC_CA_Web_DPENV').long_value__c;      
        String addUri = GP_Properties__c.getInstance('GC_CA_Web_GetAcctInfoByCardURL').long_value__c;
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
            GC_CA_DomainLayer.logError(e, 'getAcctInfoByCard', null);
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
                    GC_CA_DomainLayer.logError('GetAcctInfo other error', 'Catch failure at FPD side datapower -- handle echo');
                    throw new CalloutException();
                }
                GetAcctInfoErr err = (GetAcctInfoErr)JSON.deserialize(jsonStr, GetAcctInfoErr.class);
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
                    response.resp = (GetAcctInfoResp)JSON.deserialize(jsonStr, GetAcctInfoResp.class);
                    response.statusCode = res.getStatusCode();
                    ////response.message = GC_Utility.getLabelTranslated('GC_CA_Web_GetPayorSuccess', locale);
                } // end err status check
                
            } catch (Exception e) {
                GC_CA_DomainLayer.logError(e, 'GetAcctInfo other error', null);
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
        @AuraEnabled public GetAcctInfoResp resp;
        @AuraEnabled public GetAcctInfoErr error;
        public WebResponse(){}
    } 
    
    public class GetAcctInfoResp {
        @AuraEnabled public Identifiers identifiers;
        @AuraEnabled public MetaItem meta;
        @AuraEnabled public CompanyInformation companyInformation;
        @AuraEnabled public String typev;
        @AuraEnabled public String authorizationLevel;
        @AuraEnabled public Amount currentBalance;
        @AuraEnabled public Amount statementBalance;
        @AuraEnabled public Amount cashSinceLastCycle;
        @AuraEnabled public Amount purchasesSinceLastCycle;
        @AuraEnabled public BalanceInfo availableBalanceInformation;
        @AuraEnabled public String paymentDueDate;
        @AuraEnabled public String billingDay;
        @AuraEnabled public String openedDate;
        @AuraEnabled public String lastBillingDate;
        @AuraEnabled public String previousStatementDate;
        @AuraEnabled public String expirationDate;
        @AuraEnabled public String firstUseDate;
        public GetAcctInfoResp(){}
    }
 
    public class Identifiers {
        @AuraEnabled public String customerId;
        @AuraEnabled public String accountId;
        @AuraEnabled public String cardLast4;
        public Identifiers(){}
    }
    
    public class MetaItem {
        @AuraEnabled public String expirationDate;
        @AuraEnabled public String status;
        public MetaItem(){}
    }
     
    public class CompanyInformation {
        @AuraEnabled public String accountType;
        @AuraEnabled public String billingType;
        @AuraEnabled public String companyId;
        @AuraEnabled public String corpAccountLast4;
        public CompanyInformation(){}
    }
     
    public class BalanceInfo {
        @AuraEnabled public Amount maxAvailableBalance;
        @AuraEnabled public Amount availableBalance;
        @AuraEnabled public Amount availableBalanceAtPosting;
        public BalanceInfo(){}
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
    
    public class GetAcctInfoErr {
        @AuraEnabled public String title;
        @AuraEnabled public Integer status;
        @AuraEnabled public String detail;
        @AuraEnabled public String typev; 	// type is a reserved word
        @AuraEnabled public List<ErrItem> errors;
        public GetAcctInfoErr(){}
    }
    
    public class ErrItem {
        @AuraEnabled public String field;
        @AuraEnabled public String rejected;
        @AuraEnabled public String message;
        public ErrItem(){}
    }
    
    // end wrapper classes
}