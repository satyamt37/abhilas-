public with sharing class GC_CA_Web_GetTransactions implements Database.AllowsCallouts {
    // issue call
    // process response
    // return inner object
    public static WebResponse getTransactionsByCardRange(Map<String, Object> paramMap){
        System.debug('paramMap +++ '+paramMap);
        // should we move all this to a reusable utility method in some GC_CA_Web_Utility.cls ?
        WebResponse response = new WebResponse();
        String locale = UserInfo.getLocale();

        // 1. Issue Call
        String endpoint  = 'callout:GISDataPower_FPDMiddleware_TSYS_Get_Transactions'; //US 68920: Clay Phillips
        HttpRequest req = new HttpRequest();
        req.setMethod('POST');
        req.setEndpoint(endpoint);
        req.setTimeout(120000);  //max time
        
        req.setBody(buildReqBody(paramMap)); 
        
        Http http1 = new Http();
        HttpResponse res = new HttpResponse();
        
        try {
            res = http1.send(req);
            System.debug('++ call response ' + res);
        } 
        catch (System.CalloutException e) {
            GC_CA_DomainLayer.logError(e, 'getTransactionsByCard', null);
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
            jsonStr = jsonStr.replace('"creditTransTypeDesc":{}', '"creditTransTypeDesc":""'); // the type is mismatched otherwise
            jsonStr = jsonStr.replace('"currency":', '"currencyv":'); // currency is a reserved word in Apex
            jsonStr = jsonStr.replace('"payments":{}', '"payments":""'); // the type is mismatched otherwise
            jsonStr = jsonStr.replace('"payments":"PAYMENT RECEIVED -- THANK"', '"payments":"'+ GC_Utility.getLabelTranslated('GC_CA_PaymentRecv', locale) + '"');
            jsonStr = jsonStr.replace('"invoiceStatus":"O"', '"invoiceStatus":"'+ GC_Utility.getLabelTranslated('GC_Open', locale) + '"'); // business wants us to rewrite
            jsonStr = jsonStr.replace('"invoiceStatus":"C"', '"invoiceStatus":"'+ GC_Utility.getLabelTranslated('GC_Closed', locale) + '"'); // business wants us to rewrite
            System.debug(jsonStr);
            
            try{
                if( req.getBody() == res.getBody() ){
                    GC_CA_DomainLayer.logError('GetTransactions other error', 'Catch failure at FPD side datapower -- handle echo');
                    throw new CalloutException();
                }
                GetTransactionsErr err = (GetTransactionsErr)JSON.deserialize(jsonStr, GetTransactionsErr.class);
                if(err.DWHResponse != null){
                    // we must have some error
                    response.isSuccess = false;
                    response.error = err;
                    response.message = '';
					System.debug('errorCode ' + err.DWHResponse.errorCode + ': ' + err.DWHResponse.errorMessage);
                } else {
                    // we must have some data
                    response.isSuccess = true;
                    response.resp = (GetTransactionsResp)JSON.deserialize(jsonStr, GetTransactionsResp.class);
                    for(TrxItem item : response.resp.TransactionsByRangeList.results){
                        if(item.debitCreditIndicator == 'C'){
                            item.amount = item.amount * -1; // These are credits, but QuickRemit just gives an absolute value
                        }
                    }
                    response.statusCode = res.getStatusCode();
                    ////response.message = GC_Utility.getLabelTranslated('GC_CA_Web_GetxSuccess', locale);
                } // end err status check
                
            } catch (Exception e) {
                GC_CA_DomainLayer.logError(e, 'GetTransactions other error', null);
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
                gen.writeObjectField('CCAN', paramMap.get('cardNumber'));
            }
        	
        	if(paramMap.get('startPostDate') != null){
                Date dateParam = Date.valueOf(paramMap.get('startPostDate'));
                String monStr = String.valueOf(dateParam.month());
                String dayStr = String.valueOf(dateParam.day());
                String dateVal = '' + dateParam.year() + '-' + monStr.leftPad(2, '0') + '-' + dayStr.leftPad(2, '0');
                gen.writeObjectField('startPostDate', dateVal); // YYYY-MM-DD
            }
        	if(paramMap.get('endPostDate') != null){
                Date dateParam = Date.valueOf(paramMap.get('endPostDate'));
                String monStr = String.valueOf(dateParam.month());
                String dayStr = String.valueOf(dateParam.day());
                String dateVal = '' + dateParam.year() + '-' + monStr.leftPad(2, '0') + '-' + dayStr.leftPad(2, '0');
                gen.writeObjectField('endPostDate', dateVal); // YYYY-MM-DD
            }
            gen.writeObjectField('sourceDatabase', paramMap.get('sourceDatabase'));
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
        @AuraEnabled public GetTransactionsResp resp;
        @AuraEnabled public GetTransactionsErr error;
        public WebResponse(){}
    } 
    
    public class GetTransactionsResp {
        @AuraEnabled public TrxList TransactionsByRangeList;
        public GetTransactionsResp(){}
    }

    public class TrxList {
        @AuraEnabled public List<TrxItem> results;
        public TrxList(){}
    }

    public class TrxItem {
        @AuraEnabled public String corporateNumber;
        @AuraEnabled public String accountNumber;
        @AuraEnabled public String accountName;
        @AuraEnabled public String payments;
        @AuraEnabled public String transactionDate;
        @AuraEnabled public String postDate;
        @AuraEnabled public Decimal amount;
        @AuraEnabled public String debitCreditIndicator;
        @AuraEnabled public String currencyv;
        @AuraEnabled public String transactionRefNumber;
        @AuraEnabled public String catCode;
        @AuraEnabled public String creditTransTypeDesc;
        @AuraEnabled public String invoiceNumber;
        //36638
        @AuraEnabled public String invoiceRefNumber;
        @AuraEnabled public String invoiceStatus;
        @AuraEnabled public String remainingDueAmount;
        @AuraEnabled public String dueDate;
        @AuraEnabled public String dealerCode;

        public TrxItem(){}
    }
 
    public class GetTransactionsErr {
        @AuraEnabled public DWHErrItem DWHResponse;
        public GetTransactionsErr(){}
    }
    
    public class DWHErrItem {
        @AuraEnabled public String errorCode;
        @AuraEnabled public String errorMessage;
        @AuraEnabled public String errorSeverity;
        public DWHErrItem(){}
    }
    
    // end wrapper classes
}