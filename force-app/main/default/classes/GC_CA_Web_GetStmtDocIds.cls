/*
 * This is a two step process
 * 	 1. Call to get the doc Ids by card. 
 * 	 2. Call to get the doc data by Id. 
*/
public class GC_CA_Web_GetStmtDocIds {
    // issue call
    // process response
    // return inner object
    public static WebResponse getStmtDocIdsByCard(Map<String, Object> paramMap){
        // should we move all this to a reusable utility method in some GC_CA_Web_Utility.cls ?
        WebResponse response = new WebResponse();
        String locale = UserInfo.getLocale();

        
        // 1. Issue Call
        String namedCred  = 'callout:GISDataPower_FPDMiddleware_TSYS_Generic';
        String addEnv = GP_Properties__c.getInstance('GC_CA_Web_DPENV').long_value__c;      
        String addUri = GP_Properties__c.getInstance('GC_CA_Web_GetStmtByCardURL').long_value__c;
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
            GC_CA_DomainLayer.logError(e, 'GetStmtDocIds', null);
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
            /*String jsonStr = '' + */
            
            try{
                if( req.getBody() == res.getBody() ){
                    GC_CA_DomainLayer.logError('GetStmtDocIds other error', 'Catch failure at FPD side datapower -- handle echo');
                    throw new CalloutException();
                }
                GetStmtDocIdsErr err = (GetStmtDocIdsErr)JSON.deserialize(jsonStr, GetStmtDocIdsErr.class);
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
                    response.resp = (GetStmtDocIdsResp)JSON.deserialize(jsonStr, GetStmtDocIdsResp.class);
                    response.statusCode = res.getStatusCode();
                    //response.message = GC_Utility.getLabelTranslated('', locale);
                } // end err status check
                
            } catch (Exception e) {
                GC_CA_DomainLayer.logError(e, 'GetStmtDocIds other error', null);
                response.isSuccess = false;
                response.statusCode = 500;
                response.message = GC_Utility.getLabelTranslated('GC_CA_Web_DefaultExceptionMsg', locale);
            } // end trycatch
        } // end datapower response check
        
        return response; // 3. Return inner object 
    } // end method 
    
    // start utility methods here
     
    public static string buildReqBody(Map<String, Object> paramMap){
		Date dateParam;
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
        	if(true){gen.writeObjectField('statementType', 'MONTHLY');}
            if(paramMap.get('fromDate') != null){
                dateParam = Date.valueOf(paramMap.get('fromDate'));
                String monStr = String.valueOf(dateParam.month());
                String dateVal = '' + dateParam.year() + '-' + monStr.leftPad(2, '0');
                gen.writeObjectField('fromDate', dateVal); // YYYY-MM
            }
        	if(paramMap.get('dateTo') != null){
            	dateParam = Date.valueOf(paramMap.get('dateTo'));
            } else{
                dateParam = Date.today();
            }
            String monStr = String.valueOf(dateParam.month());
            String dateVal = '' + dateParam.year() + '-' + monStr.leftPad(2, '0');
            gen.writeObjectField('toDate', dateVal); // YYYY-MM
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
        @AuraEnabled public GetStmtDocIdsResp resp;
        @AuraEnabled public GetStmtDocIdsErr error;
        public WebResponse(){}
    } 
    
    public class GetStmtDocIdsResp {
		@AuraEnabled public StmtWrapper statements;
        @AuraEnabled public String nextEndDate;
        public GetStmtDocIdsResp(){}
    }
   
    public class StmtWrapper {
        @AuraEnabled public List<StmtItem> monthlyStatements;
        public StmtWrapper(){}
    }
    
    public class StmtItem {
        @AuraEnabled public String statementId;
        @AuraEnabled public String statementDate;
        @AuraEnabled public String cardLast4;
        @AuraEnabled public String statementType;
        public StmtItem(){}
    }
       
    public class GetStmtDocIdsErr {
        @AuraEnabled public String title;
        @AuraEnabled public Integer status;
        @AuraEnabled public String detail;
        @AuraEnabled public String typev; 	// type is a reserved word
        @AuraEnabled public List<ErrItem> errors;
        public GetStmtDocIdsErr(){}
    }
    
    public class ErrItem {
        @AuraEnabled public String field;
        @AuraEnabled public String rejected;
        @AuraEnabled public String message;
        public ErrItem(){}
    }
    
    // end wrapper classes
}