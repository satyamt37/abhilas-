public with sharing class GC_CP_SendCatCreditsEmailCertificate {

    public static ResponseWarpper sendEmailCertificate(String reqDetails){
        ResponseWarpper result;
        String endpoint;
        String contentType;
        String token;
    
        /*endpoint = GP_Properties__c.getInstance('PC_AuthV2URL').Long_Value__c;
        contentType = GP_Properties__c.getInstance('PC_AuthV2ContentType').Long_Value__c;
            
        HttpRequest req1 = new HttpRequest();
        req1.setMethod('POST');
        req1.setHeader('Content-Type', contentType);
        req1.setEndpoint(endpoint);      
        req1.setBody(buildURLEncode());
        Http http = new Http();
        HttpResponse res = new HttpResponse();
        try {
            res = http.send(req1);           
        } catch (System.CalloutException e) {
            System.debug(Logginglevel.ERROR, e.getMessage()); 
       }
        if(res == null){
            System.debug('Exiting with null auth call response');
        }
        token = parseTokenResp(res.getBody());
    
        endpoint = GP_Properties__c.getInstance('GC_MCInteraction_URL').Long_Value__c;
        contentType = GP_Properties__c.getInstance('PC_SMSQMO_ContentType').Long_Value__c;
    */
        
        Boolean isSandBox = [SELECT IsSandbox FROM Organization LIMIT 1].isSandbox;
        if(isSandBox){
            endpoint  = 'callout:SendRewardCert_MarketingCloud';
        }
        else{
            endpoint  = 'callout:SendRewardCert_MarketingCloudProd';
        }
        
        // Call to marketing cloud api
        HTTP http1 = new HTTP();
        HttpRequest request = new HttpRequest();
        HttpResponse response = new HttpResponse();
        request.setMethod('POST');
        request.setEndpoint(endpoint);
        //request.setHeader('Authorization','Bearer '+ token); 
        //request.setHeader('Content-Type', contentType);
        request.setBody(buildReqBody(reqDetails));
        try{
            response = http1.send(request);
        }
        catch(System.CalloutException e){
            System.debug(Logginglevel.ERROR, e.getMessage());
        }
        if(response != null){
            result = (ResponseWarpper)JSON.deserialize(response.getBody(), ResponseWarpper.class);
        }
        return result;
    }
    
    /*public static String buildURLEncode(){
        String grantType;
        String clientId;
        String clientSecret;
        
        Boolean isSandBox = [SELECT IsSandbox FROM Organization LIMIT 1].isSandbox;
        if(isSandBox){
            grantType = GP_Properties__c.getInstance('PC_AuthV2_GrantType').Long_Value__c;
            clientId = GP_Properties__c.getInstance('GC_AuthV2_ClientId_Sandbox').Long_Value__c;
            clientSecret = GP_Properties__c.getInstance('GC_AuthV2_ClientSecret_Sandbox').Long_Value__c;
        }
        else{
            grantType = GP_Properties__c.getInstance('PC_AuthV2_GrantType').Long_Value__c;
            clientId = GP_Properties__c.getInstance('PC_AuthV2_ClientId').Long_Value__c;
            clientSecret = GP_Properties__c.getInstance('PC_AuthV2_ClientSecret').Long_Value__c;
        }
        return 
            'grant_type=' + EncodingUtil.urlEncode(grantType, 'UTF-8') +
            '&client_id=' + EncodingUtil.urlEncode(clientId, 'UTF-8') + 
            '&client_secret=' + EncodingUtil.urlEncode(clientSecret, 'UTF-8');            
    }
        
    public static String parseTokenResp(String respBody){
        AuthCallResponse resp = (AuthCallResponse)JSON.deserialize(respBody, AuthCallResponse.class);
        return resp.access_token;
    }*/
        
    public with sharing class AuthCallResponse {
        String access_token;
        String token_type;
        Integer expires_in;
        String scope;
        String soap_instance_url;
        String rest_instance_url;
    }
    
    //Generate JSON response for body
    public static String buildReqBody(String reqDetails){
            
        Map<String, object> data = (Map<String, object>)Json.deserializeUntyped(reqDetails);   
        Boolean isNAUser = (Boolean)data.get('isNAResponse');

        // Common Data Fields
        Map<String, Object> dataMap = new Map<String, Object>{
            'EventDefinitionKey' => (String)data.get('eventDefKey'),
            'ContactKey' => (String)data.get('contactKey')
        };

        // Initialize Data Map based on `isNAUser`
        Map<String, Object> nestedDataMap = new Map<String, Object>();
        nestedDataMap.put('subscriberkey', (String)data.get('contactKey'));
        nestedDataMap.put('Contact_Id', (String)data.get('contactId'));
        nestedDataMap.put('EmailAddress', (String)data.get('contactEmail'));
        nestedDataMap.put('Contact_Preferred_Language__c', (String)data.get('contactPreferredLanguage'));
        nestedDataMap.put('Account_Id', (String)data.get('accountId'));
        nestedDataMap.put('Account_Name', (String)data.get('accountName'));
        nestedDataMap.put('Account_SOURCE__c', (String)data.get('source'));
        
        nestedDataMap.put('Loyalty_Account_Id', (String)data.get('Loyalty_Account_Id'));
        nestedDataMap.put('Account_RR_Opt_In_Cat_Rewards__c', (String)data.get('optInCatRewards'));
        nestedDataMap.put('Account_RR_Cat_Rewards_Consent_Date__c', (String)data.get('rewardsConsentDate'));
        if (isNAUser) {
            nestedDataMap.put('Account_Effective_Start_Date__c', (String)data.get('effectiveStartDate'));
            nestedDataMap.put('Account_Prepaid_Credit_Amount__c', (String)data.get('creditAmount'));
            nestedDataMap.put('Account_Program_Name__c', (String)data.get('programName'));
           
            nestedDataMap.put('Cat_Credit_Account_Id', (String)data.get('Cat_Credit_Account_Id'));
            nestedDataMap.put('Cat_Credit_Account_RR_Opt_In_Cat_Rewards__c', (String)data.get('catOptInCatRewards'));
            nestedDataMap.put('Cat_Credit_Account_RR_Cat_Rewards_Consent_Date__c', (String)data.get('catRewardsConsentDate'));
            nestedDataMap.put('Account_CurrencyIsoCode', (String)data.get('currencyIsoCode'));
            
        
            
        } else {
            nestedDataMap.put('CPC_Prepaid_Program__c_Id', (String)data.get('programId'));
            nestedDataMap.put('CPC_Prepaid_Program__c_Name', (String)data.get('programName'));
            nestedDataMap.put('CPC_Prepaid_Credit__c_Id', (String)data.get('cpcPrepaidCreditId'));
            nestedDataMap.put('CPC_Prepaid_Credit__c_CPC_Amount_Issued__c', (String)data.get('creditAmount'));
            nestedDataMap.put('CPC_Prepaid_Credit__c_CPC_Effective_Start_Date__c', (String)data.get('effectiveStartDate'));
            nestedDataMap.put('CPC_Prepaid_Credit__c_CurrencyIsoCode', (String)data.get('currencyIsoCode'));
        }    
        // Add Nested Data Map  
        dataMap.put('Data', nestedDataMap);
        String jsonS = JSON.serialize(dataMap); 
        return jsonS;
    }    
    
    public class ResponseWarpper{
        public String eventInstanceId;
        public String message;
        public String status;
        public Integer errorcode;
        public Integer statusCode;
    }
}