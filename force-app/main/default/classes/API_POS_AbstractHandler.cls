/***
 * Virtual class for POS integration
 * This class has common logic to read request and validate required fields from the request and throw error if required nodes are missing 
 * Shankar Vuppula
 */ 

 public virtual with sharing class API_POS_AbstractHandler extends API_POS_GenerateJSON{
	public static Map<String, Object> requestUntyped;
    public static Request requestTyped;
    public static ErrorResponse err;
    public static List<Dealer_Location__c> dealerLocationRecord = new List<Dealer_Location__c>();
    public static Map<String, Object> evaluationMap;
    //public static Integration_Logs__c IntegrationLog = new Integration_Logs__c();
    public static Map<String, API_POS_Enum2SFValue_Mapping__mdt> apiEnumToSFValueMap {
        get {
            if (apiEnumToSFValueMap == null) {
                apiEnumToSFValueMap = new Map<String, API_POS_Enum2SFValue_Mapping__mdt>();
                for(API_POS_Enum2SFValue_Mapping__mdt recrd: [SELECT DeveloperName, MasterLabel, API_Enum_Value__c, SF_Value__c FROM API_POS_Enum2SFValue_Mapping__mdt]){
                    apiEnumToSFValueMap.put(recrd.DeveloperName, recrd);
                }
            }
            return apiEnumToSFValueMap;
        }
        private set;
    }
    public static Map<String, API_POS_Enum2SFValue_Mapping__mdt> sfValueToapiEnumMap {
        get {
            if (sfValueToapiEnumMap == null) {
                sfValueToapiEnumMap = new Map<String, API_POS_Enum2SFValue_Mapping__mdt>();
                for(API_POS_Enum2SFValue_Mapping__mdt recrd: [SELECT DeveloperName, MasterLabel, API_Enum_Value__c, SF_Value__c FROM API_POS_Enum2SFValue_Mapping__mdt]){
                    sfValueToapiEnumMap.put(recrd.SF_Value__c, recrd);
                }
            }
            return sfValueToapiEnumMap;
        }
        private set;
    }
    public Enum API_Batch_Status {Capturing, Captured, Initializing, PendingCapture}
    public Enum API_Transaction_Status {TransactionApproved, TransactionDeclined, TransactionVoided, TransactionReturned, TransactionExpired}
    // constructor 
    public void API_POS_AbstractHandler(){
        
    }
    public static API_POS_Enum2SFValue_Mapping__mdt getValueFromApiEnumToSFValueMap(String key) {
        return apiEnumToSFValueMap.containsKey(key) ? apiEnumToSFValueMap.get(key) : null;
    }
    public static String getEnumFromApiEnumToSFValueMap(String sfValue) {
        return sfValueToapiEnumMap.containsKey(sfValue) ? sfValueToapiEnumMap.get(sfValue).API_Enum_Value__c : sfValue;
    }
    // Handle the request and validate required fields
    public static void handle(RestRequest req, RestResponse rsp){
        rsp.headers.put('Content-Type', 'application/json');
        //API_POS_Utility.trackingId = req.headers.get('X-Cat-API-Tracking-Id');
        API_POS_Utility.getApiInfo(req.requestURI);
        API_POS_Utility.uri = req.requestURI;
        API_POS_Utility.httpMethodVal = req.httpMethod;
        system.debug('**uri**'+API_POS_Utility.uri);
        system.debug('**API_POS_Utility.httpMethodVal**'+API_POS_Utility.httpMethodVal);
        //List<String> lstParams = API_POS_Utility.uri.split('/');
        requestUntyped = API_POS_Utility.deserializeUntyped(req);
        requestTyped = API_POS_Utility.deserializeTyped(req);
        system.debug('***Abs Handler requestUntyped**'+requestUntyped);
        system.debug('**Abs Handler requestTyped***'+requestTyped);
        API_POS_Utility.trackingId =(req.headers.get('X-Cat-API-Tracking-Id'))!=null? (String)req.headers.get('X-Cat-API-Tracking-Id'):API_POS_Utility.generateRandomNumber();
        rsp.headers.put('X-Cat-API-Tracking-Id', API_POS_Utility.trackingId);
        err = new ErrorResponse();
        // validation for all Required fields
        err = API_POS_Utility.generateRequiredErrorResponse(requestUntyped);
       
        // validate API User Credentials
        if(err==null && (API_POS_Utility.IS_CREDIT_DEALER ||API_POS_Utility.IS_CARD_DEALER ) ){
             validateReqWithAPIUserCred(req,rsp);
        }
        if(err != null){
            rsp.statusCode = 400;
            rsp.responseBody = API_POS_Utility.serializeJson(err);
            /*if(IntegrationLog == null){
            //IntegrationLog = API_POS_Utility.createEventLog(false,err,'','','');
            //API_POS_Utility.createEventLogAttachment(IntegrationLog,API_POS_Utility.serializeStrJson(req.requestBody),API_POS_Utility.serializeStrJson(rsp.responseBody));
            }*/
        }
    }
    
    // This method is for HttpGet Method to read the rq params
    public static void handleGetReq(RestRequest req, RestResponse rsp){
        set<string> setvalExclude = new set<string>{'/catCard/dealer/dealers','/catCredits/dealer/dealers'};
        String accId = '';
        rsp.headers.put('Content-Type', 'application/json');
        API_POS_Utility.getApiInfo(req.requestURI);
        API_POS_Utility.uri = req.requestURI;
        API_POS_Utility.httpMethodVal = req.httpMethod;
        system.debug('**uri**'+API_POS_Utility.uri);
        system.debug('**API_POS_Utility.httpMethodVal**'+API_POS_Utility.httpMethodVal);
        List<String> lstParams = API_POS_Utility.uri.split('/');
        requestUntyped = req.params;
        string jsonstring = API_POS_Utility.serializeJson(req.params);
        requestTyped = API_POS_Utility.deserializeTyped(jsonstring);
        API_POS_Utility.trackingId =(req.headers.get('X-Cat-API-Tracking-Id'))!=null? (String)req.headers.get('X-Cat-API-Tracking-Id'):API_POS_Utility.generateRandomNumber();
        rsp.headers.put('X-Cat-API-Tracking-Id', API_POS_Utility.trackingId);
        if(lstParams.Contains('accounts')){
            system.debug('**In Account Search***');
            API_POS_Utility.uri = req.requestURI.substringBeforeLast('/');
            system.debug('**API_POS_Utility.uri***'+API_POS_Utility.uri);
            accId = req.requestURI.substringAfterLast('/');
            requestUntyped.put('accountId',accId);
            requestTyped.accountId = accId;
        }
        system.debug('**jsonstring req***'+jsonstring);
        
        system.debug('***Abs Handler requestUntyped**'+requestUntyped);
        system.debug('**Abs Handler requestTyped***'+requestTyped);
        
        err = new ErrorResponse();
        
        Map<String, Object> evalMap = evaluateCall(req, rsp);
        String credentialType = (String)evalMap.get('credentialType');
        Map<String, Object> claims = (Map<String, Object>)evalMap.get('claims');
        // validation for all Required fields
        err = API_POS_Utility.generateRequiredErrorResponse(requestUntyped, claims, credentialType);
        
        // validate API User Credentials
        if(err==null && (API_POS_Utility.IS_CREDIT_DEALER ||API_POS_Utility.IS_CARD_DEALER ) ){
            if(!setvalExclude.contains(API_POS_Utility.uri)){
                if(credentialType == 'PingFed'){
                    validateReqWithAPIUserCred(req, rsp);
                } else {
                    //If the dealer location code isn't valid for the user who called the API and they aren't a whitelited user, throw an error
                    if((Boolean)evalMap.get('isWhitelisted') == false && (Boolean)evalMap.get('locationValid') == false){
                        err = API_POS_Utility.generateCustomMessage('catafltnorgcode','');
                    }
                }
            }
        }

        if(err != null){
            rsp.statusCode = 400;
            rsp.responseBody = API_POS_Utility.serializeJson(err);
        }
    }
    
    private static void validateReqWithAPIUserCred(RestRequest req, RestResponse rsp){
        Boolean isRequestValid = false;
        
        try{
            if(req.headers.containskey('x-cat-consumer-key')){
                String consumerKey=(req.headers.get('x-cat-consumer-key'))!=null? (String)req.headers.get('x-cat-consumer-key'):''; 
                String dealerLocationId= requestUntyped.get('dealerLocationId')!=null ? (String) requestUntyped.get('dealerLocationId'): '';
                
                if(!String.isBlank(dealerLocationId) && !String.isEmpty(dealerLocationId)){
                    new ByPassSharing().setDealerLocations(dealerLocationId);

                    String apiUserCredentials ;
                    if(!dealerLocationRecord.isEmpty()){
                      apiUserCredentials  = dealerLocationRecord[0].Parent_Dealer__c !=null ? 
                                            dealerLocationRecord[0].Parent_Dealer__r.API_User_Credentials__c :
                                            dealerLocationRecord[0].API_User_Credentials__c;
                    } 

                    isRequestValid = apiUserCredentials !=null && apiUserCredentials==consumerKey;
                }
                
                if(!isRequestValid){
                    err=API_POS_Utility.generateCustomMessage('xCatConsumerKey','');
                    //IntegrationLog = API_POS_Utility.createEventLog(false,err,'','','');
            		//API_POS_Utility.createEventLogAttachment(IntegrationLog,API_POS_Utility.serializeStrJson(requestTyped),API_POS_Utility.serializeStrJson(err));
                    return ;    
                }  
            }else{
                err=API_POS_Utility.generateCustomMessage('xCatConsumerKey','');
                //IntegrationLog = API_POS_Utility.createEventLog(false,err,'','','');
           // API_POS_Utility.createEventLogAttachment(IntegrationLog,API_POS_Utility.serializeStrJson(requestTyped),API_POS_Utility.serializeStrJson(err));
                return ;    
            }
        }Catch(Exception ex){
            rsp.statusCode = 400;
            rsp.responseBody = API_POS_Utility.serializeJson(API_POS_Utility.generateErrorResponse(''));
           // IntegrationLog = API_POS_Utility.createEventLog(false,ex,'','','');
           // API_POS_Utility.createEventLogAttachment(IntegrationLog,API_POS_Utility.serializeStrJson(requestTyped),API_POS_Utility.serializeStrJson(err));
        }
        return;
    }

    //Created for US 102258 to determine whether the call is coming from Azure or PingFed and also do whitelist and dealer location checks
    private static Map<String, Object> evaluateCall(RestRequest req, RestResponse rsp){
        if(evaluationMap != null){
            return evaluationMap;
        }
        evaluationMap = new Map<String, Object>();
        System.debug('headers: ' + req.headers);
        for(String header : req.headers.keySet()){
            System.debug('header name: ' + header + ' header value: ' + req.headers.get(header));
        }
        String bearer = 'Bearer ';
        String tokenWithBearer = (String)req.headers.get('authorization');
        String token = tokenWithBearer.substring(bearer.length());
        Map<String, Object> claims = JWTDecoder.decodeToken(token);
        String credentialType;

        String iss = (String)claims.get('iss');
        if(iss.contains('microsoftonline')){
            credentialType = 'Azure';
        } else{
            credentialType = 'PingFed';
        } 
        
        evaluationMap.put('credentialType', credentialType);
        evaluationMap.put('claims', claims);
        
        if(credentialType == 'Azure'){
            List<Dealer_POS_Whitelisted_Client_Id__mdt> whitelistedClientIds = Dealer_POS_Whitelisted_Client_Id__mdt.getAll().values();
            String clientId = (String)claims.get('azp');
            Boolean isWhitelisted = false;
            if(String.isNotBlank(clientId)){
                for(Dealer_POS_Whitelisted_Client_Id__mdt whitelistedClientId : whitelistedClientIds){
                    if(whitelistedClientId.Client_Id__c == clientId){
                        isWhitelisted = true;
                        break;
                    }
                }
            }
            
            evaluationMap.put('isWhitelisted', isWhitelisted);

            Boolean locationValid = false;
            String locationCode = (String)claims.get('catafltnorgcode');
            if(String.isNotBlank(locationCode)){
                new ByPassSharing().setDealerLocationsByCode(locationCode);

                if(!dealerLocationRecord.isEmpty()){
                    locationValid = false;
                    // err = API_POS_Utility.generateCustomMessage('catafltnorgcode','');
                }
            }

            evaluationMap.put('locationValid', locationValid);
        }
        return evaluationMap;
    }
    
    private without sharing class ByPassSharing{
        
        private void setDealerLocations(String dealerLocationId){
            dealerLocationRecord = [SELECT Id, API_User_Credentials__c, Parent_Dealer__c,Parent_Dealer__r.API_User_Credentials__c FROM Dealer_Location__c WHERE Id = :String.escapeSingleQuotes(dealerLocationId)];
        } 

        private void setDealerLocationsByCode(String dealerLocationCode){
            dealerLocationRecord = [SELECT Id, Dealer_Code__c, API_User_Credentials__c, Parent_Dealer__c,Parent_Dealer__r.API_User_Credentials__c FROM Dealer_Location__c WHERE Dealer_Code__c = :String.escapeSingleQuotes(dealerLocationCode)];
        } 
    }
    
    public static void createIntegrationLog(){
    // System.enqueueJob(new IntegrationLogQueueable(, reqTyped, rsp));
    }
}