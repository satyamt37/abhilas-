public with sharing class API_POS_Utility extends API_POS_GenerateJSON{
    
    public static final string IS_REQUIRED = 'is required';
    public static final string IS_INVALID = 'is invalid';
    public static final string IS_SUCCESS = 'SUCCESS';
    public static final string IS_FAILURE = 'FAILURE';
    public static final string PROCESS_NAME = 'API POS';
    public static final string VALIDATION_ERR = 'Validation error occured due to data';
    public static final string EXCEPTION_ERR = 'Exception occured in the process';
    public static final string ERR_CODE = '400';
    PUBLIC static string API_SOURCE = '';
    PUBLIC static boolean IS_CREDIT_DEALER = false;
    PUBLIC static boolean IS_CARD_DEALER = false;
    PUBLIC static boolean IS_CARD_COMMERCE = false;

     public static final string Source = 'POS';
    public static list<API_Error_Messages__mdt> lstErrorMsgRec = new list<API_Error_Messages__mdt>();
    public static map<string,API_Error_Sub_Code__mdt> mapSubErrorMsgRec = new map<string,API_Error_Sub_Code__mdt>();
    public static string uri;
    public static string httpMethodVal;
    public static string trackingId;
    public static List<String> populateMissingFieldNames(Map<String, String> requiredFieldNameMap) {
        List<String> missingFieldNameList = new List<String>();
        for (String fieldName : requiredFieldNameMap.keySet()) {
            if (String.isBlank(requiredFieldNameMap.get(fieldName))) {
                missingFieldNameList.add(fieldName);
            }
        }
        return missingFieldNameList;
    }
    
    // Determine what type of API is it
    public static void getApiInfo(string uri){
        list<string> lstUri = uri.split('/');
        if(lstUri.contains('dealer') && lstUri.contains('catCredits')){
            IS_CREDIT_DEALER = true;
            API_SOURCE = 'POS CREDITS DEALER';
        }
        else if(lstUri.contains('dealer') && lstUri.contains('catCard')){
            IS_CARD_DEALER = true;
            API_SOURCE = 'POS CARD DEALER';
        }
        else if( lstUri.contains('catCard')){
            IS_CARD_COMMERCE=true;
            API_SOURCE = 'POS CARD COMMERCE';
        }else{
            API_SOURCE = 'POS CREDIT COMMERCE';
        }
    }
    
    // Using custom metadata to get the required fields 
    public static ErrorResponse generateRequiredErrorResponse(map<string,object> requestUntyped) {
        map<string,string> mapReqFields = new map<string,string>();
        List<String> missingFieldNameList = new List<String>();
        ErrorResponse response = new ErrorResponse();
        list<details> lstDetails = new list<details>();
        //lstErrorRec = [select Error_Code__c,Error_Message__c,nodeName__c,Required__c,API_Error_Message__r.URI__c,API_Error_Message__r.Error_Message__c,API_Error_Message__r.ErrorCode__c from API_Error_Sub_Code__mdt where API_Error_Message__r.URI__c = :uri];
        getErrorCMT(uri);
        system.debug('**lstErrorMsgRec**'+lstErrorMsgRec);
        system.debug('**mapSubErrorMsgRec**'+mapSubErrorMsgRec);
        response.code = string.valueOf(lstErrorMsgRec[0].ErrorCode__c.setScale(0));
        response.description = lstErrorMsgRec[0].Error_Message__c;
        for(API_Error_Sub_Code__mdt errorRec :lstErrorMsgRec[0].API_Error_Childs__r){
            if(errorRec.Required__c && (!requestUntyped.containsKey(errorRec.nodeName__c) ||(requestUntyped.containsKey(errorRec.nodeName__c) && String.isBlank(String.ValueOf(requestUntyped.get(errorRec.nodeName__c)))))){
                system.debug('***In errDetail list**');
                Details errDetail = new Details();
                string errMsg = string.isBlank(errorRec.Error_Message__c) ? IS_REQUIRED : errorRec.Error_Message__c;
                string msg = errorRec.nodeName__c +' '+ errMsg;
                errDetail = generateErrorDetail(errorRec.Error_Code__c,msg,errorRec.nodeName__c);
                /* errDetail.subcode = errorRec.Error_Code__c;
                errDetail.field = errorRec.nodeName__c;
                errDetail.message = errorRec.nodeName__c +' '+ errorRec.Error_Message__c;*/
                system.debug('***In errDetail**'+errDetail);
                lstDetails.add(errDetail);
                //missingFieldNameList.add(errorRec.nodeName__c);
            }
        }
        response.details = lstDetails;
        system.debug('**lstDetails***'+lstDetails);
        if(!lstDetails.isEmpty()){
            return response;
        }
        return null;
    }

    public static ErrorResponse generateRequiredErrorResponse(Map<String, Object> requestUntyped, Map<String, Object> claims, String credentialType) {
        map<string,string> mapReqFields = new map<string,string>();
        List<String> missingFieldNameList = new List<String>();
        ErrorResponse response = new ErrorResponse();
        list<details> lstDetails = new list<details>();
        
        getErrorCMT(uri);
        system.debug('**lstErrorMsgRec**'+lstErrorMsgRec);
        system.debug('**mapSubErrorMsgRec**'+mapSubErrorMsgRec);
        response.code = string.valueOf(lstErrorMsgRec[0].ErrorCode__c.setScale(0));
        response.description = lstErrorMsgRec[0].Error_Message__c;
        String requiredField = 'Required__c';
        if(credentialType == 'Azure'){
            requiredField = 'Required_for_Azure__c';
        }

        //List<sObject> errorSubcodes = (List<sObject>)lstErrorMsgRec[0].API_Error_Childs__r;
        for(API_Error_Sub_Code__mdt errorRec :lstErrorMsgRec[0].API_Error_Childs__r){
            //If it's a PingFed call, only check the requestUntyped map but if it's Azure, both maps (requestUntyped and claims) need to be checked
            if(requiredField == 'Required__c'){
                if(errorRec.Required__c && (!requestUntyped.containsKey(errorRec.nodeName__c) ||(requestUntyped.containsKey(errorRec.nodeName__c) && String.isBlank(String.ValueOf(requestUntyped.get(errorRec.nodeName__c)))))){
                    system.debug('***In errDetail list**');
                    Details errDetail = new Details();
                    string errMsg = string.isBlank(errorRec.Error_Message__c) ? IS_REQUIRED : errorRec.Error_Message__c;
                    string msg = errorRec.nodeName__c +' '+ errMsg;
                    errDetail = generateErrorDetail(errorRec.Error_Code__c,msg,errorRec.nodeName__c);
                    system.debug('***In errDetail**'+errDetail);
                    lstDetails.add(errDetail);
                }
            } else{
                if(errorRec.Required_for_Azure__c
                    && ((!requestUntyped.containsKey(errorRec.nodeName__c) && !claims.containsKey(errorRec.nodeName__c))
                    ||(requestUntyped.containsKey(errorRec.nodeName__c) && String.isBlank(String.ValueOf(requestUntyped.get(errorRec.nodeName__c))))
                    ||(claims.containsKey(errorRec.nodeName__c) && String.isBlank(String.ValueOf(claims.get(errorRec.nodeName__c)))))){
                        system.debug('***In errDetail list**');
                        Details errDetail = new Details();
                        string errMsg = string.isBlank(errorRec.Error_Message__c) ? IS_REQUIRED : errorRec.Error_Message__c;
                        string msg = errorRec.nodeName__c +' '+ errMsg;
                        errDetail = generateErrorDetail(errorRec.Error_Code__c,msg,errorRec.nodeName__c);
                        system.debug('***In errDetail**'+errDetail);
                        lstDetails.add(errDetail);
                }
            }
        }

        response.details = lstDetails;
        system.debug('**lstDetails***'+lstDetails);
        if(!lstDetails.isEmpty()){
            return response;
        }
        return null;
    }
    
    public static ErrorResponse generateErrorResponse(string fieldName){
        if(lstErrorMsgRec.isEmpty()){
            getErrorCMT(uri);
        }
        system.debug('***fieldName**'+fieldName);
        system.debug('**lstErrorMsgRec***'+lstErrorMsgRec);
        system.debug('***mapSubErrorMsgRec**'+mapSubErrorMsgRec);
        ErrorResponse errResp = new ErrorResponse();
        errResp = generateError(string.valueOf(lstErrorMsgRec[0].ErrorCode__c.setScale(0)),lstErrorMsgRec[0].Error_Message__c);
        list<details> details = new list<details>();
        details det = new details();
        system.debug('***fieldName blank**'+string.isBlank(fieldName));
        boolean chkGenericErr = (string.isBlank(fieldName) || (mapSubErrorMsgRec.containsKey(fieldName) && mapSubErrorMsgRec.get(fieldName).confidential__c));
        String errCode = chkGenericErr == true ? string.isBlank(fieldName) ? string.valueOf(lstErrorMsgRec[0].ErrorCode__c.setScale(0)) : mapSubErrorMsgRec.get(fieldName).Error_Code__c : mapSubErrorMsgRec.containsKey(fieldName) ? mapSubErrorMsgRec.get(fieldName).Error_Code__c : string.valueOf(lstErrorMsgRec[0].ErrorCode__c.setScale(0)) ;
        String fieldNameVal = chkGenericErr == true ? '' : fieldName;
        string errMsg =  chkGenericErr == true ? lstErrorMsgRec[0].Generic_Error_Message__c : fieldNameVal +' '+IS_INVALID;
        det = generateErrorDetail(errCode,errMsg,fieldNameVal);
        details.add(det);
        errResp.details = details;
        return errResp;
    }
    public static void getErrorCMT(string uri){
        system.debug('**uri***'+uri);
        system.debug('**httpMethodVal**'+httpMethodVal);
        lstErrorMsgRec = [select ErrorCode__c,Error_Message__c,Generic_Error_Message__c,Integration_Name__c,sub_Type__c,URI__c,(select Id,Error_Code__c,Error_Message__c,nodeName__c,Required__c,confidential__c,API_Error_Message__r.Generic_Error_Message__c from API_Error_Childs__r) from API_Error_Messages__mdt where URI__c =:uri and HttpMethod__c =:httpMethodVal WITH USER_MODE];
        system.debug('**CMT**'+lstErrorMsgRec);
        for(API_Error_Messages__mdt errRec:lstErrorMsgRec){
            for(API_Error_Sub_Code__mdt errSubRec :errRec.API_Error_Childs__r ){
                system.debug('***errSubRec**'+errSubRec);
                mapSubErrorMsgRec.put(errSubRec.nodeName__c,errSubRec); 
            }
        }
        system.debug('**CMT Map**'+mapSubErrorMsgRec);
    }
    public static ErrorResponse generateError(string code, string description){
        ErrorResponse response = new ErrorResponse();
        response.code = code;
        response.description = description;
        return response;
    }
    
    public static details generateErrorDetail(string subcode, string message,string field){
        Details detailMsg = new Details();
        detailMsg.field = field;
        detailMsg.message = message;
        detailMsg.subcode = subcode;
        return detailMsg;
    }
    
    // passing our custom error message from custom metadata
    public static ErrorResponse generateCustomMessage(string nodeName,string replaceValue){
        if(lstErrorMsgRec.isEmpty()){
            getErrorCMT(uri);
        }
        ErrorResponse errResp = new ErrorResponse();
        errResp = generateError(string.valueOf(lstErrorMsgRec[0].ErrorCode__c.setScale(0)),lstErrorMsgRec[0].Error_Message__c);
        list<details> details = new list<details>();
        String subcode = mapSubErrorMsgRec.get(nodeName).Error_Code__c;
        String message = mapSubErrorMsgRec.get(nodeName).Error_Message__c;
        message = message.replace('{0}',replaceValue);
        string field = nodeName;    
        details det = generateErrorDetail(subcode,message,null);
        details.add(det);
        errResp.details = details;
        return errResp;
    }
    
    public static ErrorResponse generateWebResponseCustomMessage(string subcodeStatus,string messageDetail){
        if(lstErrorMsgRec.isEmpty()){
            getErrorCMT(uri);
        }
        ErrorResponse errResp = new ErrorResponse();
        errResp = generateError(string.valueOf(lstErrorMsgRec[0].ErrorCode__c.setScale(0)),lstErrorMsgRec[0].Error_Message__c);
        list<details> details = new list<details>();
        String subcode = subcodeStatus;
        String message = messageDetail;  
        details det = generateErrorDetail(subcode,message,null);
        details.add(det);
        errResp.details = details;
        return errResp;
    }
    
    public static blob serializeJson(object response){
        return Blob.valueOf(JSON.serialize(response,true));
    }
    public static string serializeStrJson(object response){
        return JSON.serialize(response,true);
    }
    public static string serializeJson(Map<String, Object> response){
        return JSON.serialize(response,true);
    }
    public static Map<String, Object> deserializeUntyped(RestRequest req){
        return (Map<String, Object>) JSON.deserializeUntyped(req.requestBody.toString() );
    }
    public static Map<String, Object> deserializeUntyped(string req){
        return (Map<String, Object>) JSON.deserializeUntyped(req);
    }
    
    
    public static Request  deserializeTyped(RestRequest req){
        system.debug('**req**'+req.requestBody.toString());
        Request jsonReq = (Request)JSON.deserialize(req.requestBody.toString() ,Request.class);
        return jsonReq;
    }
    public static Request  deserializeTyped(string req){
        system.debug('**req**'+req);
        Request jsonReq = (Request)JSON.deserialize(req ,Request.class);
        return jsonReq;
    }

    //36868
    public static Map<String, Object> convertBlobToUntypedMap(Blob blobData) {
        String strData = blobData.toString();
        Map<String, Object> deserializedMap = (Map<String, Object>) JSON.deserializeUntyped(strData);
        return deserializedMap;
    }
    
    public static void dummyResponse(RestRequest req, RestResponse rsp){
        JSONGenerator gen = JSON.createGenerator(true);
        gen.writeStartObject();
        gen.writeObjectField('message', 'Success');
        gen.writeEndObject();
        rsp.headers.put('Content-Type', 'application/json');
        rsp.responseBody = Blob.valueOf(gen.getAsString());
        rsp.statusCode = 200;
        return;
    }
    
    public static List<Contact> populateContactList(String accID, String userEmail) {
        List<ID> contactIdList = new List<ID>();
        for (AccountContactRelation rel : [SELECT ContactId FROM AccountContactRelation WHERE AccountId = :accID WITH USER_MODE]) {
            contactIdList.add(rel.ContactId);
        }
        List<Contact> contactList = [ SELECT ID, Name, Inactive__c FROM Contact
                                        WHERE ID IN :contactIdList
                                        AND Email = :userEmail and Inactive__c = false WITH USER_MODE
                                    ];
        return contactList;
    }
    
    public static List<Dealer_Location__c> populateDealerList(String dealerCode, String accountCountry) {
        List<ID> contactIdList = new List<ID>();
        
        List<Dealer_Location__c> dealerList = [ Select Id,Name,Dealer_Name__c,Dealer_Code__c,Dealer_Location_Name__c from Dealer_Location__c where Name =: dealerCode and country__c =:accountCountry  WITH USER_MODE];
        return dealerList;
    }
    
    public class Response {
        public String posTransactionId { get; set; } 
        public String posTransactionNumber { get; set; }  
        public String status { get; set; } 
        
        public Response(String posTransactionId, String posTransactionNumber, String status) {
            this.posTransactionId = posTransactionId;
            this.posTransactionNumber = posTransactionNumber;
            this.status = status;
        }
    }
    
    public static Map<String, String> picklistValues(String objectName, String fieldName) {
        Map<String, String> values = new Map<String, String>{};
            List<Schema.DescribeSobjectResult> results = Schema.describeSObjects(new List<String>{objectName});
        
        for(Schema.DescribeSobjectResult res : results) {
            for (Schema.PicklistEntry entry : res.fields.getMap().get(fieldName).getDescribe().getPicklistValues()) {
                if (entry.isActive()) {
                    values.put(entry.getValue(), entry.getLabel());
                }
            }
        }
        return values;
    }
    
    // generate unique number for transaction 
    public static String generateRandomNumber() {
        // Generate a random number 
        String chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
        String randomNumber = '';
        for (Integer i = 0; i < 10; i++) {
            Integer index = Math.mod(Math.abs(Crypto.getRandomInteger()), chars.length());
            randomNumber += chars.substring(index, index + 1);
        }
        return randomNumber;
    }
    
    // Method to fetch top most parent Account 
    public static list<account> FindParent(String accId) {
        /* assumption is that we are only having 3 level hirarchey
        // 1) individual account parent will be sub account or corp account
        //2)sub account parent will always be corp account
        // optimize to this logic later 
        Boolean top = false;
        list<Account> acc = new list<account>();
        Account a = [Select Id, Name, AccountNumber, ParentId, 
                     Parent.Name, Parent.AccountNumber, Parent.ParentId, 
                     Parent.Parent.Name, Parent.Parent.AccountNumber, Parent.Parent.ParentId
                     From Account  where id = :accId
                     WITH USER_MODE LIMIT 1];
        if(a != null){
            Account parentAcc = new Account();
            system.debug();
            if(a.Parent.Parent.ParentId == null){
                parentAcc.Id = a.Parent.ParentId;
                parentAcc.Name = a.Parent.Parent.Name;
                parentAcc.AccountNumber = a.Parent.Parent.AccountNumber;
                parentAcc.ParentId = a.Parent.Parent.ParentId;
                
            } else if(a.Parent.ParentId == null){
                parentAcc.Id = a.ParentId;
                parentAcc.Name = a.Parent.Name;
                parentAcc.AccountNumber = a.Parent.AccountNumber;
                parentAcc.ParentId = a.Parent.ParentId;
                
            }
            else {//Adding Individual Account
                parentAcc.Id = a.Id;
                parentAcc.Name = a.Name;
                parentAcc.AccountNumber = a.AccountNumber;
                parentAcc.ParentId = a.ParentId;
                
            }
            acc.add(parentAcc);
        }*/
        Boolean top = false;
        list<Account> acc = new list<account>();
        while (!top) {
            Account a = [Select id,Name,ParentId,AccountNumber,Credit_Revoked_TSYS__c From Account  where id = :accId WITH USER_MODE LIMIT 1];
            system.debug('**acc**'+a);
            if (a.ParentID != null) {
            accId = a.ParentID;
            } else {
            top = true;
            acc.add(a);
            }
        }
        return acc ;
    }
    //57981 - Method to fetch API Configurations based on country
    public static GC_CA_Country_API_Configuration__mdt getCountryAPIConfigs(String country) {
        GC_CA_Country_API_Configuration__mdt countryAPIConfig;
        if(String.isNotBlank(country)) {
            countryAPIConfig = GC_CA_Country_API_Configuration__mdt.getInstance(country.toUpperCase().trim());
        }
        return countryAPIConfig;
    }
}