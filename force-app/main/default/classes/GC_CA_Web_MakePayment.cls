public class GC_CA_Web_MakePayment implements Database.AllowsCallouts {
    // issue call
    // process response
    // return inner object
    public static WebResponse submitMakePayment(Map<String, Object> paramMap, String accSourceDb){
        // should we move all this to a reusable utility method in some GC_CA_Web_Utility.cls ?
        WebResponse response = new WebResponse();
        String locale;
        if(GC_CA_CCA_MakePaymentHandler.isAPIRequest){
            locale = [SELECT Id, LocaleSidKey FROM User WHERE Id=: GC_CA_CCA_MakePaymentHandler.currentUser].LocaleSidKey;
         //   System.debug('locale >>'+ locale);
        } else {
            locale = UserInfo.getLocale();
        }
        system.debug(accSourceDb + 'accSourceDb GC_CA_Web_MAKEPAYMENT');

        // 1. Issue Call
        String namedCred  = 'callout:GISDataPower_FPDMiddleware_TSYS_Generic';
        String addEnv = GP_Properties__c.getInstance('GC_CA_Web_DPENV').long_value__c;
        String addUri = GP_Properties__c.getInstance('GC_CA_Web_MakePaymentURL').long_value__c;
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
            GC_CA_DomainLayer.logError(e, 'submitMakePayment', null);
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
                    GC_CA_DomainLayer.logError('MakePayment other error', 'Catch failure at FPD side datapower -- handle echo');
                    throw new CalloutException();
                }
                MakePaymentErr err = (MakePaymentErr)JSON.deserialize(jsonStr, MakePaymentErr.class);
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
                    response.resp = (MakePaymentResp)JSON.deserialize(jsonStr, MakePaymentResp.class);
                    response.statusCode = res.getStatusCode();
                    response.message = GC_Utility.getLabelTranslated('GC_CA_Web_MakePaymentSuccess', locale) + ' ' +
                        GC_Utility.getLabelTranslated('GC_CA_Web_ConfirmationNumber', locale) + ' ' + response.resp.confirmationNumber;
                } // end err status check
                
            } catch (Exception e) {
                GC_CA_DomainLayer.logError(e, 'MakePayment other error', null);
                response.isSuccess = false;
                response.statusCode = 500;
                response.message = GC_Utility.getLabelTranslated('GC_CA_Web_DefaultExceptionMsg', locale);
            } // end trycatch
        } // end datapower response check
        
        return response; // 3. Return inner object 
    } // end method 

    
    // start utility methods here
      
    public static string buildReqBody(Map<String, Object> paramMap, String accSourceDb){
        system.debug(accSourceDb + 'accSourceDb GC_CA_MAKEPAYMENT');

		String val;
        String timev = '' + DateTime.now().getTime();
        PayorItem payor = (PayorItem)paramMap.get('payor');
        JSONGenerator gen = JSON.createGenerator(true);
        
        gen.writeStartObject();
        	if(payor.accountNumber != null){
                val = payor.accountNumber + timev;
                gen.writeObjectField('transactionId', val);
            }
        	if(paramMap.get('cardNumber') != null){gen.writeObjectField('cardNumber', paramMap.get('cardNumber'));}
            gen.writeFieldName('payor');
            gen.writeStartObject();
        		if(payor.routingNumber != null){gen.writeObjectField('routingNumber', payor.routingNumber);}
                gen.writeFieldName('address');
                gen.writeStartObject();
        			if(payor.address.city != null){gen.writeObjectField('city', payor.address.city);}
        			if(payor.address.postalCode != null){gen.writeObjectField('postalCode', payor.address.postalCode);}
        			if(payor.address.stateProvince != null){gen.writeObjectField('stateProvince', payor.address.stateProvince);}
        			if(payor.address.line1 != null){gen.writeObjectField('line1', payor.address.line1);}
        			if(payor.address.line2 != null){gen.writeObjectField('line2', payor.address.line2);}
        			if(payor.address.line3 != null){gen.writeObjectField('line3', payor.address.line3);}
                gen.writeEndObject();
                
        		if(true){gen.writeObjectField('standardEntryCode', 'WEBSITE');}
        		if(payor.accountTitle != null){
                    val = payor.accountTitle.left(30); // TSYS has limit 30 len
                    gen.writeObjectField('accountTitle', val);
                }
                if(payor.accountType != null){gen.writeObjectField('accountType', payor.accountType);}
                if(payor.name != null){
                    val = payor.name.left(25); // TSYS has limit 25 len
                    gen.writeObjectField('name', val);
                }
                if(payor.isBusinessAccount != null){gen.writeObjectField('isBusinessAccount', payor.isBusinessAccount);}
                if(payor.accountNumber != null){gen.writeObjectField('accountNumber', payor.accountNumber);}
                String locale = UserInfo.getLocale();	
                List<GC_CA_GlobalSettings__mdt> valList = [SELECT GC_CA_QuickRemitAppName__c, Account_Source_DB__c
                                                           FROM GC_CA_GlobalSettings__mdt WHERE Account_Source_DB__c =: accSourceDb
                                                           LIMIT 1];            
                if(valList != null && valList[0].GC_CA_QuickRemitAppName__c != ''){
                    gen.writeObjectField('paymentChannel', valList[0].GC_CA_QuickRemitAppName__c);
                }
            gen.writeEndObject();
        
        	String paymentSource;
            if(GC_CA_CCA_MakePaymentHandler.isAPIRequest){
                paymentSource = [SELECT Id FROM User WHERE Id=: GC_CA_CCA_MakePaymentHandler.currentUser].Id;
            } else {
                paymentSource = UserInfo.getUserId();
            }
            gen.writeObjectField('paymentSource', paymentSource);
            //if(paramMap.get('paymentSource') != null){gen.writeObjectField('paymentSource', paramMap.get('paymentSource'));}
            gen.writeFieldName('payment');
            gen.writeStartObject();
                if(paramMap.get('date') != null){
                    Date dateParam = Date.valueOf(paramMap.get('date'));
                    String monStr = String.valueOf(dateParam.month());
                    String dayStr = String.valueOf(dateParam.day());
                    String dateVal = '' + dateParam.year() + '-' + monStr.leftPad(2, '0') + '-' + dayStr.leftPad(2, '0');
                    gen.writeObjectField('date', dateVal); // YYYY-MM-DD
                }
                gen.writeFieldName('amount');
                gen.writeStartObject();
                    if(paramMap.get('currency') != null){gen.writeObjectField('currency', paramMap.get('currency'));}
                    if(paramMap.get('value') != null){gen.writeObjectField('value', paramMap.get('value'));}
                gen.writeEndObject();
            gen.writeEndObject();
        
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
        @AuraEnabled public MakePaymentResp resp;
        @AuraEnabled public MakePaymentErr error;
        public WebResponse(){}
    } 
    
    public class MakePaymentResp {
        @AuraEnabled public Identifiers identifiers;
        @AuraEnabled public String confirmationNumber;
        public MakePaymentResp(){}
    }
        
    public class ProcessMsgItem {
        @AuraEnabled public String description;
        @AuraEnabled public String messageId;
        public ProcessMsgItem(){}
    }
    
    public class Identifiers {
        @AuraEnabled public String accountId;
        @AuraEnabled public String cardLast4;
        public Identifiers(){}
    }
    
    public class MakePaymentErr {
        @AuraEnabled public String title;
        @AuraEnabled public Integer status;
        @AuraEnabled public String detail;
        @AuraEnabled public String typev; 	// type is a reserved word
        @AuraEnabled public List<ErrItem> errors;
        public MakePaymentErr(){}
    }
    
    public class ErrItem {
        @AuraEnabled public String field;
        @AuraEnabled public String rejected;
        @AuraEnabled public String message;
        public ErrItem(){}
    }
    
    public class PayorItem {
        @AuraEnabled public String routingNumber;
        @AuraEnabled public Address address;
        @AuraEnabled public String accountTitle;
        @AuraEnabled public String accountType;
        @AuraEnabled public String cardExpiryYear;
        @AuraEnabled public String cardType;
        @AuraEnabled public String name;
        @AuraEnabled public String bankName;
        @AuraEnabled public Boolean isBusinessAccount;
        @AuraEnabled public String lastModifiedPaymentSource;
        @AuraEnabled public String accountNumber;
        @AuraEnabled public String cardExpiryMonth;
        public PayorItem(){}
    }
    
    public class Address {
        @AuraEnabled public String city;
        @AuraEnabled public String countryCode;
        @AuraEnabled public String postalCode;
        @AuraEnabled public String county;
        @AuraEnabled public String description;
        @AuraEnabled public String stateProvince;
        @AuraEnabled public String line1;
        @AuraEnabled public String line2;
        @AuraEnabled public String line3;
        @AuraEnabled public String addressId;
        public Address(){}
    }
    
    
    // end wrapper classes
}