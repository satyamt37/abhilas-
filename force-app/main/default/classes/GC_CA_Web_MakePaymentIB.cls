public class GC_CA_Web_MakePaymentIB implements Database.AllowsCallouts {
    // issue call
    // process response
    // return inner object
    public static WebResponse submitMakePaymentIB(Map<String, Object> paramMap, String accSourceDb){
        system.debug(accSourceDb + 'accSourceDb GC_CA_MAKEPAYMENTIB');

        // should we move all this to a reusable utility method in some GC_CA_Web_Utility.cls ?
        WebResponse response = new WebResponse();
       // String locale = UserInfo.getLocale();
        String locale;
        if(GC_CA_CCA_MakePaymentHandler.isAPIRequest){
            locale = [SELECT Id, LocaleSidKey FROM User WHERE Id=: GC_CA_CCA_MakePaymentHandler.currentUser].LocaleSidKey;
           // System.debug('locale >>'+ locale);
        } else {
            locale = UserInfo.getLocale();
        }
        
        // 1. Issue Call
        String namedCred  = 'callout:GISDataPower_FPDMiddleware_TSYS_Generic';
        String addEnv = GP_Properties__c.getInstance('GC_CA_Web_DPENV').long_value__c;
        String addUri = GP_Properties__c.getInstance('GC_CA_Web_MakePaymentIBURL').long_value__c;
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
            GC_CA_DomainLayer.logError(e, 'submitMakePaymentIB', null);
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
            ////jsonStr = jsonStr.replace('"type":', '"typev":'); // type is a reserved word in Apex
            //String jsonStr = '' + 

            try{
                if( req.getBody() == res.getBody() ){
                    GC_CA_DomainLayer.logError('MakePaymentIB other error', 'Catch failure at FPD side datapower -- handle echo');
                    throw new CalloutException();
                }
                
                MakePaymentIBErr err = (MakePaymentIBErr)JSON.deserialize(jsonStr, MakePaymentIBErr.class);
                if(err.Errors != null && err.Errors.size() > 0){
                    response.isSuccess = false;
                    response.statusCode = 500;
                    response.error = err;
                    response.message = '';
                    for(GenericMsgItem item : err.Errors){
                        System.debug('Try error type "' + item.code + '" ' + item.text);
                        response.message += item.code + '" ' + item.text; // will need to translate somehow
                    }
                    
                } else {
                    // we have a success
                    response.isSuccess = true;
                    response.resp = (MakePaymentIBResp)JSON.deserialize(jsonStr, MakePaymentIBResp.class);
                    response.statusCode = res.getStatusCode();
                    response.message = GC_Utility.getLabelTranslated('GC_CA_Web_MakePaymentIBSuccess', locale) + ' ' +
                        GC_Utility.getLabelTranslated('GC_CA_Web_ConfirmationNumber', locale) + ' ' + response.resp.confirmationNumber;
                }
                              
            } catch (Exception e) {
                GC_CA_DomainLayer.logError(e, 'MakePaymentIB other error', null);
                response.isSuccess = false;
                response.statusCode = 500;
                response.message = GC_Utility.getLabelTranslated('GC_CA_Web_DefaultExceptionMsg', locale);
            } // end trycatch
        } // end datapower response check
        
        return response; // 3. Return inner object 
    } // end method 

    
    // start utility methods here
      
    public static string buildReqBody(Map<String, Object> paramMap, String accSourceDb){
        system.debug(accSourceDb + 'accSourceDb GC_CA_MAKEPAYMENTIB');

		String val;
        String timev = '' + DateTime.now().getTime();
        PayorItem payor = (PayorItem)paramMap.get('payor');
        List<InvoicePmtItem> pmtList = (List<InvoicePmtItem>)paramMap.get('invoicePmtList'); //TODO: will this work?
        
        // !! basically none of these fields are actually optional.
        JSONGenerator gen = JSON.createGenerator(true);
        gen.writeStartObject();
        	if(paramMap.get('accountNumber') != null){
                val = paramMap.get('accountNumber') + timev;
                gen.writeObjectField('transactionId', val);
            }
        	if(paramMap.get('FeeAmount') != null){gen.writeObjectField('FeeAmount', paramMap.get('FeeAmount'));}
        	if(payor.name != null){gen.writeObjectField('PayorName', payor.name);}        
            
            gen.writeFieldName('Address');
            gen.writeStartObject();
        	if(payor.address.line1 != null){gen.writeObjectField('AddressLine1', payor.address.line1);}
            if(payor.address.line2 != null){gen.writeObjectField('AddressLine2', payor.address.line2);}
        	if(payor.address.city != null){gen.writeObjectField('City', payor.address.city);}
            if(payor.address.stateProvince != null){gen.writeObjectField('StateProvince', payor.address.stateProvince);}
        	if(payor.address.postalCode != null){gen.writeObjectField('ZipCode', payor.address.postalCode);}
            gen.writeEndObject();
			
            if(paramMap.get('accountNumber') != null){gen.writeObjectField('AccountNumber', paramMap.get('accountNumber'));} //card number
            
        	String locale = UserInfo.getLocale();
        	List<GC_CA_GlobalSettings__mdt> valList = [SELECT GC_CA_QuickRemitAppName__c, Account_Source_DB__c	
                                                       FROM GC_CA_GlobalSettings__mdt WHERE Account_Source_DB__c =: accSourceDb
                                                       LIMIT 1];            
            if(valList != null && valList[0].GC_CA_QuickRemitAppName__c != ''){
            	gen.writeObjectField('ApplicationName', valList[0].GC_CA_QuickRemitAppName__c);
            }
            if(paramMap.get('FeeWasWaived') != null){gen.writeObjectField('FeeWasWaived', paramMap.get('FeeWasWaived'));}
            if(payor.isBusinessAccount != null){gen.writeObjectField('IsBusinessPayorAccount', payor.isBusinessAccount);}
            if(true){gen.writeObjectField('OperatorId', 'FPDMCFADMIN');}
            if(paramMap.get('PaymentAmount') != null){gen.writeObjectField('PaymentAmount', paramMap.get('PaymentAmount'));}
            if(paramMap.get('PaymentDate') != null){
                Date dateParam = Date.valueOf(paramMap.get('PaymentDate'));
                String monStr = String.valueOf(dateParam.month());
                String dayStr = String.valueOf(dateParam.day());
                String dateVal = '' + dateParam.year() + '-' + monStr.leftPad(2, '0') + '-' + dayStr.leftPad(2, '0');
                gen.writeObjectField('PaymentDate', dateVal); // YYYY-MM-DD
            }
            gen.writeFieldName('InvoiceDetails');
            gen.writeStartArray();
                for(InvoicePmtItem pmt : pmtList){
                    gen.writeStartObject();
                    if(pmt.SequenceNum != null){gen.writeObjectField('SequenceNum', pmt.SequenceNum);}
                    if(pmt.InvoiceNumber != null){gen.writeObjectField('InvoiceNumber', pmt.InvoiceNumber);}
                    if(pmt.Amount != null){gen.writeObjectField('Amount', pmt.Amount);}
                    gen.writeEndObject();
                }
            gen.writeEndArray();
            gen.writeFieldName('PayorACHDetails');
            gen.writeStartObject();
                if(payor.accountType != null){
                    val = payor.accountType.toLowerCase();
                    val = val.capitalize();
                    gen.writeObjectField('AccountType', val);
                }
                if(true){gen.writeObjectField('ACHStandardEntryClassCode', 'WEB');}
                if(payor.accountNumber != null){gen.writeObjectField('AccountNumber', payor.accountNumber);}
                if(payor.routingNumber != null){gen.writeObjectField('TransitRoutingNumber', payor.routingNumber);}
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
        @AuraEnabled public MakePaymentIBResp resp;
        @AuraEnabled public MakePaymentIBErr error;
        public WebResponse(){}
    } 
    
    public class MakePaymentIBResp {
        @AuraEnabled public String ConfirmationNumber;
        public MakePaymentIBResp(){}
    }
        
    public class MakePaymentIBErr {
        @AuraEnabled public List<GenericMsgItem> Errors;
        public MakePaymentIBErr(){}
    }    
         
    public class GenericMsgItem {
        @AuraEnabled public String Code;
        @AuraEnabled public String Text;
        public GenericMsgItem(){}
    }
    
    public class InvoicePmtItem {
        @AuraEnabled public String SequenceNum;
        @AuraEnabled public String InvoiceNumber;
        @AuraEnabled public String Amount;
        public InvoicePmtItem(){}
    }
    
    public class PayorItem {
        @AuraEnabled public String name;
        @AuraEnabled public String accountNumber;
        @AuraEnabled public String routingNumber;
        @AuraEnabled public Address address;
        @AuraEnabled public Boolean isBusinessAccount;
        @AuraEnabled public String accountType;
        @AuraEnabled public String accountTitle;
        /*@AuraEnabled public String cardExpiryYear;
        @AuraEnabled public String cardExpiryMonth;
        @AuraEnabled public String cardType;*/
        @AuraEnabled public String bankName;
        @AuraEnabled public String lastModifiedPaymentSource;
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