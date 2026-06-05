public class GC_CA_Web_GetFastIronL3 {
    // issue call
    // process response
    // return inner object
    
    public static WebResponse getL3ItemInfo(Map<String, Object> paramMap){
        WebResponse response = new WebResponse();
        String locale = UserInfo.getLocale();
        
        // 1. Issue Call
        String namedCred  = 'callout:GISDataPower_FPDMiddleware_TSYS_Generic';
        String addEnv = GP_Properties__c.getInstance('GC_CA_Web_DPENV').long_value__c;
        String addUri = GP_Properties__c.getInstance('GC_CA_Web_GetFastIronL3URL').long_value__c;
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
            GC_CA_DomainLayer.logError(e, 'getFastIronL3', null);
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
            //jsonStr = jsonStr.replace('"type":', '"typev":'); // type is a reserved word in Apex
            try{
                if( req.getBody() == res.getBody() ){
                    GC_CA_DomainLayer.logError('getL3 other error', 'Catch failure at FPD side datapower -- handle echo');
                    throw new CalloutException();
                }
                GetL3Err err = (GetL3Err)JSON.deserialize(jsonStr, GetL3Err.class);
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
                    response.resp = (GetL3Resp)JSON.deserialize(jsonStr, GetL3Resp.class);
                    response.statusCode = res.getStatusCode();
                    ////response.message = GC_Utility.getLabelTranslated('GC_CA_Web_GetPayorSuccess', locale);
                } // end err status check
                
            } catch (Exception e) {
                GC_CA_DomainLayer.logError(e, 'GetL3 other error', null);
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
        	if(paramMap.get('accountNumber') != null){
                val = paramMap.get('accountNumber') + timev;
                gen.writeObjectField('transactionId', val);
                System.debug('TRXID ' + val);
            }
			
            gen.writeObjectField('dealercode', paramMap.get('dealercode'));
            gen.writeObjectField('invoicenumber', paramMap.get('invoicenumber'));
        
            if(paramMap.get('invoicedate') != null){
                Date dateParam = Date.valueOf(paramMap.get('invoicedate'));
                String monStr = String.valueOf(dateParam.month());
                String dayStr = String.valueOf(dateParam.day());
                String dateVal = '' + dateParam.year() + '-' + monStr.leftPad(2, '0') + '-' + dayStr.leftPad(2, '0');
                gen.writeObjectField('invoicedate', dateVal); // YYYY-MM-DD
            }
        
            gen.writeObjectField('invoicetype', paramMap.get('invoicetype'));
            gen.writeObjectField('invoiceamount', paramMap.get('invoiceamount'));
            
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
        @AuraEnabled public GetL3Resp resp;
        @AuraEnabled public GetL3Err error;
        public WebResponse(){}
    } 
    
    public class GetL3Resp {
        @AuraEnabled public String transactionId;
        @AuraEnabled public String dealerCode;
        @AuraEnabled public String invoiceNumber;
        @AuraEnabled public String invoiceDate;
        @AuraEnabled public String invoiceType;
        @AuraEnabled public Decimal invoiceAmount;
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
        @AuraEnabled public List<Segment> segments;
 		@AuraEnabled public Integer segmentsCount;
        @AuraEnabled public List<SalesDetails> salesDetails;
        @AuraEnabled public Integer salesDetailsCount;
        @AuraEnabled public Integer errorCode;
        @AuraEnabled public String errorMessage;
        public GetL3Resp(){}
    }
     
    public class Segment {
        @AuraEnabled public String segmentNumber;
        @AuraEnabled public String segmentDescription;
        @AuraEnabled public Decimal laborTotal;
        @AuraEnabled public Decimal partsTotal;
        @AuraEnabled public Decimal miscellaneousTotal;
        @AuraEnabled public Decimal segmentTotal;
        @AuraEnabled public List<PartDetail> partsDetails;
        @AuraEnabled public Integer partsDetailsCount;
        public Segment(){}
    }
     
    public class PartDetail {
        @AuraEnabled public Integer ordinal;
        @AuraEnabled public Decimal quantity;
        @AuraEnabled public String partNumber;
        @AuraEnabled public String description;
        @AuraEnabled public Decimal unitSale;
        public PartDetail(){}
    }
    
    public class SalesDetails {
        @AuraEnabled public Decimal quantity;
        @AuraEnabled public String description;
        @AuraEnabled public Decimal price;
        public SalesDetails(){}
    }

    public class GetL3Err {
        @AuraEnabled public String title;
        @AuraEnabled public Integer status;
        @AuraEnabled public String detail;
        @AuraEnabled public String typev; 	// type is a reserved word
        @AuraEnabled public List<ErrItem> errors;
        public GetL3Err(){}
    }
    
    public class ErrItem {
        @AuraEnabled public String field;
        @AuraEnabled public String rejected;
        @AuraEnabled public String message;
        public ErrItem(){}
    }
    
    // end wrapper classes
}