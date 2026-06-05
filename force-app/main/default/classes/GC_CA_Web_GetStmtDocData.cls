/*
 * This is a two step process
 * 	 1. Call to get the doc Ids by card. 
 * 	 2. Call to get the doc data by Id. 
 *  80214 - Added with sharing
 * 85786 - Removed all the unused code and related wrapper classes. Calling class GC_CA_pdfController is only using pdfBytes variable data and nothing else.
 * So we will just return it and removed unnecessary wrappers.
*/
public with sharing class GC_CA_Web_GetStmtDocData {
    
    public static string getStmtDocDataById(Map<String, Object> paramMap){
        String locale = UserInfo.getLocale();

        
        // 1. Issue Call
        String namedCred  = 'callout:GISDataPower_FPDMiddleware_TSYS_Generic';
        String addEnv = GP_Properties__c.getInstance('GC_CA_Web_DPENV').long_value__c;      
        String addUri = GP_Properties__c.getInstance('GC_CA_Web_GetStmtDataByIdURL').long_value__c;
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
            GC_CA_DomainLayer.logError(e, 'GetStmtDocData', null);
            return null;
        }
        
        // 2. Process response
        if (res.getStatusCode() != 200) {
            System.debug(res);
            return null;
        } else {
            try{
                if( req.getBody() == res.getBody() ){
                    GC_CA_DomainLayer.logError('GetStmtDocData other error', 'Catch failure at FPD side datapower -- handle echo');
                    throw new CalloutException();
                }
                
                // 85786 Heap Size Fix - Check for pdfBytes response first (smaller payload) without deserialization as it doubles memory heap.
                if(res.getBody().contains('"pdfBytes"')){
                    // 85786 Heap Size Fix - Removed Deserialize as it doubles memory during deserialization
                    //JSONParser - streaming parser helps to avoid memory doubling effect.
                    //Stream Parser - extract only pdfBytes using JSONParser to minimize heap
                    JSONParser p = JSON.createParser(res.getBody());
                    res = null;//clear res object from memory for apex GC
                    while (p.nextToken() != null) {
                        if (p.getCurrentToken() == JSONToken.FIELD_NAME) {
                            String tokenName = p.getText();
                            if (tokenName == 'pdfBytes') {
                                //Move on to pdfBytes value
                                p.nextToken();
                                return p.getText();
                            }
                        }
                    }
                    // 85786 Heap Size Fix - Ends
                } else {
                    return null;
                }
                
            } catch (Exception e) {
                GC_CA_DomainLayer.logError(e, 'GetStmtDocData other error', null);
                return null;
            } 
            return null;
        }
    }
    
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
        	if(paramMap.get('statementId') != null){gen.writeObjectField('statementId', paramMap.get('statementId'));}
           
        gen.writeEndObject();
        
        System.debug('json payload\n' + gen.getAsString());        
        return gen.getAsString();
    }
    // end utility methods
}