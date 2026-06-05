public class GC_CA_Web_GetPayHistoryIB {
    // issue call
    // process response
    // return inner object
    public static WebResponse getIBPayHistory(Map<String, Object> paramMap){
        // should we move all this to a reusable utility method in some GC_CA_Web_Utility.cls ?
        WebResponse response = new WebResponse();
        String locale = UserInfo.getLocale();

        
        // 1. Issue Call
        String namedCred  = 'callout:GISDataPower_FPDMiddleware_TSYS_Generic';
        String addEnv = GP_Properties__c.getInstance('GC_CA_Web_DPENV').long_value__c;      
        String addUri = GP_Properties__c.getInstance('GC_CA_Web_GetIBPayDetailURL').long_value__c;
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
            GC_CA_DomainLayer.logError(e, 'GetPayHistoryIBDetail', null);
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
            jsonStr = jsonStr.replace('"date":', '"datev":'); // date is a reserved word in Apex
            jsonStr = jsonStr.replace('"currency":', '"currencyv":'); // currency is a reserved word in Apex

            /*String jsonStr = '' + */
            
            try{
                if( req.getBody() == res.getBody() ){
                    GC_CA_DomainLayer.logError('GetPayHistoryIBDetail other error', 'Catch failure at FPD side datapower -- handle echo');
                    throw new CalloutException();
                }
                GetPayHistoryIBErr err = (GetPayHistoryIBErr)JSON.deserialize(jsonStr, GetPayHistoryIBErr.class);
                if(err.faults.size() > 0){
                    // we must have some error
                    response.isSuccess = false;
                    response.statusCode = 400;
                    response.error = err;
                    response.message = '';
                    
                    for(ErrItem em : err.faults){
                        System.debug('Error type "' + em.code + '"" for ' + em.faultPath + ': ' + em.faultDesc + ' ' + em.faultTSYSInfo );
                        //response.message += GC_Utility.getLabelTranslated(('GC_CA_Web_'+ err.typev), locale);
                    }
                    
                } else {
                    // we must have some data
                    response.isSuccess = true;
                    response.resp = (GetPayHistoryIBResp)JSON.deserialize(jsonStr, GetPayHistoryIBResp.class);
                    response.statusCode = res.getStatusCode();
                    ////response.message = GC_Utility.getLabelTranslated('GC_CA_Web_GetPayorSuccess', locale);
                } // end err status check
                
            } catch (Exception e) {
                GC_CA_DomainLayer.logError(e, 'GetPayHistoryIBDetail other error', null);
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
                gen.writeObjectField('key', paramMap.get('cardNumber'));
            }
        	if(true){gen.writeObjectField('keyType', 'cardNbr');}	
        	if(paramMap.get('pageItems') != null){gen.writeObjectField('pageItems', paramMap.get('pageItems'));}
            gen.writeFieldName('invoiceBillingParams');
            gen.writeStartObject();
            	if(true){gen.writeObjectField('version', '1.1.0');}
        		//if(true){gen.writeObjectField('invStatus', 'Open');}
        		//if(true){gen.writeObjectField('tranType', 'Payment');}
                gen.writeFieldName('dateTranRange');
                gen.writeStartObject();
                    if(paramMap.get('dateFrom') != null){
                        Date dateParam = Date.valueOf(paramMap.get('dateFrom'));
                        String monStr = String.valueOf(dateParam.month());
                        String dayStr = String.valueOf(dateParam.day());
                        String dateVal = '' + dateParam.year() + '-' + monStr.leftPad(2, '0') + '-' + dayStr.leftPad(2, '0');
                        gen.writeObjectField('dateFrom', dateVal); // YYYY-MM-DD
                    }
                    if(paramMap.get('dateTo') != null){
                        Date dateParam = Date.valueOf(paramMap.get('dateTo')); // *This is optional.
                        String monStr = String.valueOf(dateParam.month());
                        String dayStr = String.valueOf(dateParam.day());
                        String dateVal = '' + dateParam.year() + '-' + monStr.leftPad(2, '0') + '-' + dayStr.leftPad(2, '0');
                        gen.writeObjectField('dateTo', dateVal); // YYYY-MM-DD
                    }
        		gen.writeEndObject();
                gen.writeFieldName('amtRange');
                gen.writeStartObject();
		            if(paramMap.get('currencyv') != null){gen.writeObjectField('amtMinCode', paramMap.get('currencyv'));} //USD for example
                    if(true){gen.writeObjectField('amtMin', '0.00');}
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
        @AuraEnabled public GetPayHistoryIBResp resp;
        @AuraEnabled public GetPayHistoryIBErr error;
        public WebResponse(){}
    } 
    
    public class GetPayHistoryIBResp {
		@AuraEnabled public List<InvPmtItem> invoiceBillingResponse;
        
        public GetPayHistoryIBResp(){}
    }
   
    public class InvPmtItem {
        @AuraEnabled public String invoiceNbr;
        @AuraEnabled public String dateStmtBegin;
        @AuraEnabled public String datePost;
        @AuraEnabled public String timePost;
        @AuraEnabled public String billingAcctNbr;
        //@AuraEnabled public IBTran tran;
        @AuraEnabled public IBAmount amtOpen;
        @AuraEnabled public String delinquentDays;
        @AuraEnabled public String dateDue;
        @AuraEnabled public String dateClosed;
        @AuraEnabled public String checkNbr;
        @AuraEnabled public String refNbr;
        @AuraEnabled public String dealerRefNbr;
        public InvPmtItem(){}
    }
    
    public class IBAmount {
        @AuraEnabled public String amtOpencode;
        @AuraEnabled public String amount;
        public IBAmount(){}
    }
       
    public class GetPayHistoryIBErr {
        @AuraEnabled public String title;
        @AuraEnabled public Integer status;
        @AuraEnabled public String detail;
        @AuraEnabled public String typev; 	// type is a reserved word
        @AuraEnabled public List<ErrItem> faults;
        public GetPayHistoryIBErr(){}
    }
    
    public class ErrItem {
        @AuraEnabled public String code;
        @AuraEnabled public String status;
        @AuraEnabled public String statusMsg;
        @AuraEnabled public String trackingID;
        @AuraEnabled public String faultDesc;
        @AuraEnabled public String faultPath;
        @AuraEnabled public String faultSource;
        @AuraEnabled public String faultTSYSInfo;
        public ErrItem(){}
    }
    
    // end wrapper classes
}