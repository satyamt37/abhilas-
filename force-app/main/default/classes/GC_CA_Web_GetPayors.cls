public class GC_CA_Web_GetPayors implements Database.AllowsCallouts {
    // issue call
    // process response
    // return inner object
    public static WebResponse getPayorsByPmtSrc(Map<String, Object> paramMap, String accSourceDb){

        system.debug(accSourceDb + 'accSourceDb 10 getpayor');

        // should we move all this to a reusable utility method in some GC_CA_Web_Utility.cls ?
        WebResponse response = new WebResponse();
        String locale = UserInfo.getLocale();

        
        // 1. Issue Call
        String namedCred  = 'callout:GISDataPower_FPDMiddleware_TSYS_Generic';
        String addEnv = GP_Properties__c.getInstance('GC_CA_Web_DPENV').long_value__c;
        String addUri = GP_Properties__c.getInstance('GC_CA_Web_RetrPayorsByPmtSrcURL').long_value__c;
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
            GC_CA_DomainLayer.logError(e, 'getPayorsByPmtSrc', null);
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

            /*String jsonStr = '' + 
            ////'{"title":"Operation cannot be completed","status":404,"detail":"Operation could not be completed, due to the system error."}';
                '{"payors": [{"routingNumber": "061100606","address": {"city": "COLUMBUS","postalCode": "319010000","stateProvince": "GA", ' +
                '"line2": "","line1": "1000 ONE TSYS WAY"},"accountTitle": "Test Primary","accountType": "CHECKING","name": "TVQA2321", ' +
                '"bankName": "CB&T A Div of Synovus BK","lastModifiedPaymentSource": "LCAPMNT","isBusinessAccount": "false","accountNumber": "98787681"' +
                '},{"routingNumber": "061100606","address": {"city": "BANGLORE","postalCode": "319010000","stateProvince": "GA","line2": "", ' +
                '"line1": "1000 TWO TSYS WAY"},"accountTitle": "Test Primary","accountType": "CHECKING","name": "PRIMARY AC", ' +
                '"bankName": "CB&T A Div of Synovus BK","lastModifiedPaymentSource": "PMNTSRC","isBusinessAccount": "true","accountNumber": "98767681"' +
                '}]}';*/
            
            try{
                if( req.getBody() == res.getBody() ){
                    GC_CA_DomainLayer.logError('GetPayor other error', 'Catch failure at FPD side datapower -- handle echo');
                    throw new CalloutException();
                }
                GetPayorErr err = (GetPayorErr)JSON.deserialize(jsonStr, GetPayorErr.class);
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
                    response.resp = (GetPayorResp)JSON.deserialize(jsonStr, GetPayorResp.class);
                    response.statusCode = res.getStatusCode();
                    ////response.message = GC_Utility.getLabelTranslated('GC_CA_Web_GetPayorSuccess', locale);
                } // end err status check
                
            } catch (Exception e) {
                GC_CA_DomainLayer.logError(e, 'GetPayor other error', null);
                response.isSuccess = false;
                response.statusCode = 500;
                response.message = GC_Utility.getLabelTranslated('GC_CA_Web_DefaultExceptionMsg', locale);
            } // end trycatch
        } // end datapower response check
        
        return response; // 3. Return inner object 
    } // end method 
    
    // start utility methods here

    public static Map<String, Object> buildParams(GetPayorResp resp){
        Map<String, Object> resultMap = new Map<String, Object>();
        Integer i = 1;
        String vp; // variable prefix

        for(PayorItem item : resp.payors){
            vp = 'p' + i;
            if(item.routingNumber != null){resultMap.put(vp + 'routingNumber', item.routingNumber);}
            if(item.accountTitle != null){resultMap.put(vp + 'accountTitle', item.accountTitle);}
            if(item.accountType != null){resultMap.put(vp + 'accountType', item.accountType);}
            if(item.cardExpiryYear != null){resultMap.put(vp + 'cardExpiryYear', item.cardExpiryYear);}
            if(item.cardExpiryMonth != null){resultMap.put(vp + 'cardExpiryMonth', item.cardExpiryMonth);}
            if(item.cardType != null){resultMap.put(vp + 'cardType', item.cardType);}
            if(item.name != null){resultMap.put(vp + 'name', item.name);}
            if(item.bankName != null){resultMap.put(vp + 'bankName', item.bankName);}
            if(item.isBusinessAccount != null){resultMap.put(vp + 'isBusinessAccount', item.isBusinessAccount);}
            if(item.lastModifiedPaymentSource != null){resultMap.put(vp + 'lastModifiedPaymentSource', item.lastModifiedPaymentSource);}
            if(item.accountNumber != null){resultMap.put(vp + 'accountNumber', item.accountNumber);}
            if(item.address.city != null){resultMap.put(vp + 'city', item.address.city);}
            if(item.address.countrycode != null){resultMap.put(vp + 'countryCode', item.address.countrycode);}
            if(item.address.postalcode != null){resultMap.put(vp + 'postalCode', item.address.postalcode);}
            if(item.address.county != null){resultMap.put(vp + 'county', item.address.county);}
            if(item.address.description != null){resultMap.put(vp + 'description', item.address.description);}
            if(item.address.stateProvince != null){resultMap.put(vp + 'stateProvince', item.address.stateProvince);}
            if(item.address.line1 != null){resultMap.put(vp + 'line1', item.address.line1);}
            if(item.address.line2 != null){resultMap.put(vp + 'line2', item.address.line2);}
            if(item.address.line3 != null){resultMap.put(vp + 'line3', item.address.line3);}
            if(item.address.addressId != null){resultMap.put(vp + 'addressId', item.address.addressId);}
            i++;
        }
        return resultMap;
    }
    
    public static string buildReqBody(Map<String, Object> paramMap, String accSourceDb){

        system.debug(accSourceDb + 'accSourceDb 138');
		String val;
        String timev = '' + DateTime.now().getTime();
        JSONGenerator gen = JSON.createGenerator(true);
        gen.writeStartObject();
        	if(paramMap.get('accountNumber') != null){
                val = paramMap.get('accountNumber') + timev;
                gen.writeObjectField('transactionId', val);
                System.debug('TRXID ' + val);
            } 
            String paymentSource;
            if(GC_CA_CCA_BankAccountsHandler.isAPIRequest){
                paymentSource = [SELECT Id FROM User WHERE Id=: GC_CA_CCA_BankAccountsHandler.currentUser].Id;
            } else {
                paymentSource = UserInfo.getUserId();
            }
			gen.writeObjectField('paymentSource', paymentSource);
            String locale = UserInfo.getLocale();	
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
        @AuraEnabled public GetPayorResp resp;
        @AuraEnabled public GetPayorErr error;
        public WebResponse(){}
    } 
    
    public class GetPayorResp {
        @AuraEnabled public List<PayorItem> payors;
        public GetPayorResp(){}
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
    
    public class GetPayorErr {
        @AuraEnabled public String title;
        @AuraEnabled public Integer status;
        @AuraEnabled public String detail;
        @AuraEnabled public String typev; 	// type is a reserved word
        @AuraEnabled public List<ErrItem> errors;
        public GetPayorErr(){}
    }
    
    public class ErrItem {
        @AuraEnabled public String field;
        @AuraEnabled public String rejected;
        @AuraEnabled public String message;
        public ErrItem(){}
    }
    
    // end wrapper classes
}