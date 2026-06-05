public class GC_CA_Web_GetL3Transactions implements Database.AllowsCallouts {
    // issue call
    // process response
    // return inner object
    public static WebResponse getL3Transactions(Map<String, Object> paramMap){
        // should we move all this to a reusable utility method in some GC_CA_Web_Utility.cls ?
        WebResponse response = new WebResponse();
        String locale = UserInfo.getLocale();


        // 1. Issue Call
        String namedCred  = 'callout:GISDataPower_FPDMiddleware_TSYS_Generic';
        String addEnv = GP_Properties__c.getInstance('GC_CA_Web_DPENV').long_value__c;      
        String addUri = GP_Properties__c.getInstance('GC_CA_Web_GetL3ItemInfoURL').long_value__c;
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
            GC_CA_DomainLayer.logError(e, 'getL3Transactions', null);
            response.isSuccess = false;
            response.statusCode = 500;
            response.message = e.getMessage();
        }
        
        // 2. Process response
        if (res.getStatusCode() != 200) {
            response.isSuccess = false;
            response.statusCode = res.getStatusCode();
            response.message = 'Error in datapower connection';
            GC_CA_DomainLayer.logError('getL3Transactions', 'Error in datapower connection');
            System.debug(res);
        } else {
            String jsonStr = res.getBody();
            //jsonStr = jsonStr.replace('"creditTransTypeDesc":{}', '"creditTransTypeDesc":""'); // the type is mismatched otherwise
            System.debug(jsonStr);
            
            try{
                if( req.getBody() == res.getBody() ){
                    GC_CA_DomainLayer.logError('GetL3Transactions other error', 'Catch failure at FPD side datapower -- handle echo');
                    throw new CalloutException();
                }
                GetL3TransErr err = (GetL3TransErr)JSON.deserialize(jsonStr, GetL3TransErr.class);
                if(err.errorCode != 0 || err.errorMessage != null){
                    // we must have some error
                    response.isSuccess = false;
                    response.error = err;
                    response.message = '';
					System.debug('errorCode ' + err.errorCode + ': ' + err.errorMessage);
                } else {
                    // we must have some data
                    response.isSuccess = true;
                    response.resp = (GetL3TransResp)JSON.deserialize(jsonStr, GetL3TransResp.class);
                    response.statusCode = res.getStatusCode();
                    ////response.message = GC_Utility.getLabelTranslated('GC_CA_Web_GetxSuccess', locale);
                } // end err status check
                
            } catch (Exception e) {
                GC_CA_DomainLayer.logError(e, 'GetL3Transactions other error', null);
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
        	if(paramMap.get('invoicenumber') != null){
                val = paramMap.get('invoicenumber') + timev;
                gen.writeObjectField('transactionId', val);
                System.debug('TRXID ' + val);
                gen.writeObjectField('invoicenumber', paramMap.get('invoicenumber'));
            }
        	if(paramMap.get('dealercode') != null){ gen.writeObjectField('dealercode', paramMap.get('dealercode')); }
        	if(paramMap.get('invoicedate') != null){
                Date dateParam = Date.valueOf(paramMap.get('invoicedate'));
                String monStr = String.valueOf(dateParam.month());
                String dayStr = String.valueOf(dateParam.day());
                String dateVal = '' + dateParam.year() + '-' + monStr.leftPad(2, '0') + '-' + dayStr.leftPad(2, '0');
                gen.writeObjectField('invoicedate', dateVal); // YYYY-MM-DD
            }
        	if(paramMap.get('invoicetype') != null){ gen.writeObjectField('invoicetype', paramMap.get('invoicetype')); }
        	if(paramMap.get('invoiceamount') != null){ gen.writeObjectField('invoiceamount', paramMap.get('invoiceamount')); }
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
        @AuraEnabled public GetL3TransResp resp;
        @AuraEnabled public GetL3TransErr error;
        public WebResponse(){}
    } 
    
    public class GetL3TransResp {
        @AuraEnabled public String dealerCode;
        @AuraEnabled public String invoiceNumber;
        @AuraEnabled public String invoiceDate;
        @AuraEnabled public String invoiceType;
        @AuraEnabled public String invoiceAmount;
        @AuraEnabled public String dealerCustomerNumber;
        @AuraEnabled public String dealerCustomerName;
        @AuraEnabled public String referenceDocumentNumber;
        @AuraEnabled public String assignedInvoiceNumber;
        @AuraEnabled public String poNumber;
        @AuraEnabled public String promotionText;
        @AuraEnabled public Decimal partsAmount;
        @AuraEnabled public Decimal taxAmount;
        @AuraEnabled public Decimal laborAmount;
        @AuraEnabled public Decimal miscellaneousAmount;
        @AuraEnabled public Boolean warrantyFlag;
        @AuraEnabled public String matchDate;
        @AuraEnabled public List<L3SegmentItem> segments;
        @AuraEnabled public Decimal segmentsCount;
        //@AuraEnabled public Integer errorCode;
		//@AuraEnabled public Object errorMessage;
        public GetL3TransResp(){}
    }

    public class L3SegmentItem {
        @AuraEnabled public String segmentNumber;
        @AuraEnabled public String segmentDescription;
        @AuraEnabled public Decimal laborTotal;
        @AuraEnabled public Decimal partsTotal;
        @AuraEnabled public Decimal miscellaneousTotal;
        @AuraEnabled public Decimal segmentTotal;
        @AuraEnabled public List<PartDetailItem> partsDetails;
		@AuraEnabled public Decimal partsDetailsCount;
        public L3SegmentItem(){}
    }

    public class PartDetailItem {
        @AuraEnabled public Decimal ordinal;
        @AuraEnabled public Decimal quantity;
        @AuraEnabled public String partNumber;
        @AuraEnabled public String description;
        @AuraEnabled public Decimal unitSale;
        public PartDetailItem(){}
    }
 
    public class GetL3TransErr {
		@AuraEnabled public Integer errorCode;
		@AuraEnabled public Object errorMessage;
        public GetL3TransErr(){}
    }
    
    // end wrapper classes
}