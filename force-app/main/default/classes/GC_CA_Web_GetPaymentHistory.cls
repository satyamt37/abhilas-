public class GC_CA_Web_GetPaymentHistory extends GC_CA_DomainLayer implements Database.AllowsCallouts  {
    public static final string PAYMENT = 'PAYMENT';
    // issue call
    // process response
    // return inner object
    public static WebResponse getPayHistoryByCard(Map<String, Object> paramMap, String accSourceDb){
        system.debug(accSourceDb + 'accSourceDb accSourceDb');

        // should we move all this to a reusable utility method in some GC_CA_Web_Utility.cls ?
        WebResponse response = new WebResponse();
        String locale = UserInfo.getLocale();
        system.debug(paramMap + 'paramMap ');
        
        // 1. Issue Call
        String namedCred  = 'callout:GISDataPower_FPDMiddleware_TSYS_Generic';
        String addEnv = GP_Properties__c.getInstance('GC_CA_Web_DPENV').long_value__c;      
        String addUri = GP_Properties__c.getInstance('GC_CA_Web_GetPayHistoryByCardURL').long_value__c;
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
            GC_CA_DomainLayer.logError(e, 'getPayHistoryByCard', null);
            response.isSuccess = false;
            response.statusCode = 500;
            response.message = e.getMessage();
        }
        System.debug('++ call getStatusCode ' + res.getStatusCode());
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
                    GC_CA_DomainLayer.logError('GetPayHistory other error', 'Catch failure at FPD side datapower -- handle echo');
                    throw new CalloutException();
                }
                GetPayHistoryErr err = (GetPayHistoryErr)JSON.deserialize(jsonStr, GetPayHistoryErr.class);
                System.debug('++ erre ' + err);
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
                    System.debug('++ ELSE PART ');
                    // we must have some data
                    response.isSuccess = true;
                    response.resp = (GetPayHistoryResp)JSON.deserialize(jsonStr, GetPayHistoryResp.class);
                    response.statusCode = res.getStatusCode();
                    ////response.message = GC_Utility.getLabelTranslated('GC_CA_Web_GetPayorSuccess', locale);
                } // end err status check
                
            } catch (Exception e) {
                 System.debug('++ e getLineNumber ' + e.getLineNumber());
                 System.debug('++ e getMessage ' + e.getMessage());
                GC_CA_DomainLayer.logError(e, 'GetPayHistory other error', null);
                response.isSuccess = false;
                response.statusCode = 500;
                response.message = GC_Utility.getLabelTranslated('GC_CA_Web_DefaultExceptionMsg', locale);
            } // end trycatch
        } // end datapower response check
         System.debug('++ response ' + response);
        return response; // 3. Return inner object 
    } // end method 
    
    
    public static WebResponse getFuturePaymentsByCard(Map<String, Object> paramMap, String accSourceDb){
        system.debug(accSourceDb + 'accSourceDb accSourceDb');

        // should we move all this to a reusable utility method in some GC_CA_Web_Utility.cls ?
        WebResponse allHistoryResponse;
        WebResponse response = new WebResponse();
        String locale = UserInfo.getLocale();
        
        try{
            
            allHistoryResponse = getPayHistoryByCard(paramMap, accSourceDb);
            response.isSuccess = true;
            response.statusCode = 200;
            //response.message;
            response.resp = new GetPayHistoryResp();
            response.resp.paymentHistory = new List<PmtHistoryItem>();
            System.debug('allHistoryResponse '+allHistoryResponse);
             System.debug('allHistoryResponse++ '+allHistoryResponse.resp.paymentHistory);
            for(PmtHistoryItem item : allHistoryResponse.resp.paymentHistory){
                if(item.status == 'PENDING' || item.status == 'FUTURE'){
                    response.resp.paymentHistory.add(item); 
                }	
            }
        } catch (Exception e) {
            GC_CA_DomainLayer.logError(e, 'GetPayHistory other error', null);
            response.isSuccess = false;
            response.statusCode = 500;
            response.message = GC_Utility.getLabelTranslated('GC_CA_Web_DefaultExceptionMsg', locale);
        } // end trycatch
        
        return response; // 3. Return inner object 
    } // end method 
    
    // start utility methods here
    
    public static string buildReqBody(Map<String, Object> paramMap, String accSourceDb){
        system.debug(accSourceDb + 'accSourceDb accSourceDb');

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
        String locale = UserInfo.getLocale();	
        List<GC_CA_GlobalSettings__mdt> valList = [SELECT GC_CA_QuickRemitAppName__c, Account_Source_DB__c
                                                   FROM GC_CA_GlobalSettings__mdt WHERE Account_Source_DB__c =: accSourceDb
                                                   LIMIT 1];            
        if(valList != null && valList[0].GC_CA_QuickRemitAppName__c != ''){
            gen.writeObjectField('paymentChannel', valList[0].GC_CA_QuickRemitAppName__c);
        }
        //gen.writeObjectField('paymentSource', paramMap.get('paymentSource'));
        gen.writeEndObject();
        
        System.debug('json payload\n' + gen.getAsString());        
        return gen.getAsString();
    }
    // end utility methods
    
    // Start this method in use to return Payment History Data From SF added by Amol.
    public static WebResponse getPaymentHistoryDataFromSF(Map<String, Object> paramMap){
        
        WebResponse response = new WebResponse();
        String locale = UserInfo.getLocale();
        List <Transaction_History__c> paymentHistoryList = new List <Transaction_History__c>();
        try{
            paymentHistoryList = getTransactionPaymentHistoryData(paramMap);        
            response.isSuccess = true;
            response.statusCode = 200;
            response.paymentTransactionHistoryResp = paymentHistoryList;
            response.resp = null;
            //response.message = ;
          
        } catch (Exception e) {
            GC_CA_DomainLayer.logError(e, 'getPaymentHistoryDataFromSF', null);
            response.isSuccess = false;
            response.statusCode = 500;
            response.message = GC_Utility.getLabelTranslated('GC_CA_Web_DefaultExceptionMsg', locale);
        } // end trycatch
        
        return response; 
    } 
    // end this method in use to return Payment Histor yData From SF
    
    //Start this method is used to get the payment history data from SF Transaction_History__c object. added by Amol.
    public static List <Transaction_History__c> getTransactionPaymentHistoryData(Map<String, Object> paramMap) {
        try {
            String accId = String.valueOf(paramMap.get('accId'));
            Date startDate = Date.valueOf(String.valueOf(paramMap.get('startDate')));
            Date endDate =Date.valueOf(String.valueOf(paramMap.get('endDate')));

            List <Transaction_History__c> paymentHistoryList = new List <Transaction_History__c>();
            
            if (accId != null) {
                paymentHistoryList = [SELECT Id, Account__r.Name, Transaction_Date__c, Transaction_Type_TSYS__c,Transacting_Account_Number_TSYS__c,Original_Amount_TSYS__c,Transaction_Description_TSYS__c,GC_CA_Payment_Type__c,CurrencyIsoCode FROM Transaction_History__c where Account__c=: accId and Transaction_Date__c >=: startDate and Transaction_Date__c <=: endDate and Transaction_Type_TSYS__c =:PAYMENT];  
                /*QueryEditor paymentHistoryResult = new QueryEditor('Transaction_History__c', ' where Account__c =   \'' + accId + '\' AND Transaction_Date__c >=  ' + startDate.year()+'-'+String.valueOf(startDate.month()).leftPad(2, '0')+'-'+startDate.day()+  ' AND Transaction_Date__c <= '  + endDate.year()+'-'+String.valueOf(endDate.month()).leftPad(2, '0')+'-'+endDate.day()+  '  AND Transaction_Type_TSYS__c  = \'' + PAYMENT + '\' ');
                paymentHistoryList = (List <Transaction_History__c > ) paymentHistoryResult.ResultSet;*/
                System.debug('paymentHistoryList>>>>>'+paymentHistoryList);
                if (paymentHistoryList.size() != 0) {
                    System.debug('paymentHistoryList>>'+paymentHistoryList);
                    return paymentHistoryList;  
                }
            }
            
            return paymentHistoryList;
        } catch (Exception e) {
            System.debug(Logginglevel.ERROR, e.getMessage());
            logError(e, 'getTransactionPaymentHistoryData', '');
            throw new AuraHandledException(e.getMessage());
        }
    }
    
    //End this method is used to get the payment history data from SF Transaction_History__c object.
    
    // start wrapper classes here
    public class WebResponse{
        @AuraEnabled public Boolean isSuccess;
        @AuraEnabled public Integer statusCode;
        @AuraEnabled public String message;
        @AuraEnabled public GetPayHistoryResp resp;
        @AuraEnabled public GetPayHistoryErr error;
        @AuraEnabled public List <Transaction_History__c > paymentTransactionHistoryResp;
        public WebResponse(){}
    } 
    
    public class GetPayHistoryResp {
        @AuraEnabled public List<PmtHistoryItem> paymentHistory;
        @AuraEnabled public Identifiers identifiers;
        public GetPayHistoryResp(){}
    }
    
    public class PmtHistoryItem {
        @AuraEnabled public String datev;	//date is a reserved word
        @AuraEnabled public Amount amount;
        @AuraEnabled public String confirmationNumber;
        @AuraEnabled public String entryDate;
        @AuraEnabled public String accountTitle;
        @AuraEnabled public String accountType;
        @AuraEnabled public String bankName;
        @AuraEnabled public String paymentType;
        @AuraEnabled public String status;
        public PmtHistoryItem(){}
    }
    
    public class Identifiers {
        @AuraEnabled public String accountId;
        @AuraEnabled public String cardLast4;
        public Identifiers(){}
    }
    
    public class Amount {
        @AuraEnabled public String currencyv; // currency is a reserved word
        @AuraEnabled public String value;
        public Amount(){}
    }
    
    public class GetPayHistoryErr {
        @AuraEnabled public String title;
        @AuraEnabled public Integer status;
        @AuraEnabled public String detail;
        @AuraEnabled public String typev; 	// type is a reserved word
        @AuraEnabled public List<ErrItem> errors;
        public GetPayHistoryErr(){}
    }
    
    public class ErrItem {
        @AuraEnabled public String field;
        @AuraEnabled public String rejected;
        @AuraEnabled public String message;
        public ErrItem(){}
    }
    
    // end wrapper classes
}