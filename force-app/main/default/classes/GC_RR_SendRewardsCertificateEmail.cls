public with sharing class GC_RR_SendRewardsCertificateEmail {
    public static ResponseWarpper sendCertEmail(string reqDetails){
        ResponseWarpper result;
        string endpoint;
        string contentType;
        string token;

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
            System.debug(Logginglevel.ERROR, e.getMessage());        }
        if(res == null){
            System.debug('Exiting with null auth call response');
        }
        token = parseTokenResp(res.getBody());

        endpoint = GP_Properties__c.getInstance('GC_MCInteraction_URL').Long_Value__c;
        contentType = GP_Properties__c.getInstance('PC_SMSQMO_ContentType').Long_Value__c;*/
        
        Boolean isSandBox = [SELECT IsSandbox FROM Organization LIMIT 1].isSandbox;
        if(isSandBox){
            endpoint = 'callout:SendRewardCert_MarketingCloud';
        }
        else{
            endpoint = 'callout:SendRewardCert_MarketingCloudProd';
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
        
        Map<string, object> data = (Map<string, object>)Json.deserializeUntyped(reqDetails);
        string eventDefKey = (string)data.get('eventDefKey');
        string contactId = (string)data.get('contactId');
        string contactEmail = (string)data.get('contactEmail');
        string name = (string)data.get('name');
        string vanNum = (string)data.get('vanNum');
        string sourceDB = (string)data.get('sourceDB');
        string language = (string)data.get('language');
        string program = (string)data.get('program');
        string creditAmount = (string)data.get('creditAmount');
        string startDate = (string)data.get('startDate');
        string expirationDate = (string)data.get('expirationDate');
        string virtual_account_id = (string)data.get('Virtual_Account_Id');
        string loyalty_Account_Id = (string)data.get('Loyalty_Account_Id');
        string cat_Credit_Account_Id = (string)data.get('Cat_Credit_Account_Id');
        string optInCatRewards = (string)data.get('optInCatRewards');
        string rewardsConsentDate = (string)data.get('rewardsConsentDate');
        string catOptInCatRewards = (string)data.get('catOptInCatRewards');
        string catRewardsConsentDate = (string)data.get('catRewardsConsentDate');
        string currencyIsoCode = (string)data.get('currencyIsoCode');
         
         
        /*
        JSONGenerator gen = JSON.createGenerator(true);
        gen.writeStartObject();
        gen.writeStringField('EventDefinitionKey', eventDefKey);
        gen.writeStringField('ContactKey', contactId);
        gen.writeFieldName('Data');
        gen.writeStartObject();
        gen.writeStringField('subscriberkey', contactId);
        gen.writeStringField('emailaddress', contactEmail);
        gen.writeStringField('Virtual_Account_Name', name);
        gen.writeStringField('Virtual_Account_VAN__c', vanNum);
        gen.writeStringField('Virtual_Account_SOURCE__c', sourceDB);
        gen.writeStringField('Contact_Preferred_Language__c', language);
        gen.writeStringField('Virtual_Account_Program_Name__c', program);
        gen.writeStringField('Virtual_Account_Prepaid_Credit_Amount__c', creditAmount);
        gen.writeStringField('Virtual_Account_Effective_Start_Date__c', startDate);
        gen.writeStringField('Virtual_Account_Credit_Expiration_Date__c', expirationDate);
        gen.writeEndObject();
        gen.writeEndObject();
        
        return gen.getAsString();
        */
        String jsonS = JSON.serialize(
            new Map<String, Object> {
                'EventDefinitionKey' => eventDefKey,
                'ContactKey' => contactId,
                'Data' => new Map<String, Object> {
                    'Virtual_Account_Id' => Virtual_Account_Id,
                    'subscriberkey' => contactId,
                    'emailaddress' => contactEmail,
                    'Virtual_Account_Name' => name,
                    'Virtual_Account_VAN__c' => vanNum,
                    'Virtual_Account_SOURCE__c' => sourceDB,
                    'Contact_Preferred_Language__c' => language,
                    'Virtual_Account_Program_Name__c' => program,
                    'Virtual_Account_Prepaid_Credit_Amount__c' => creditAmount,
                    'Virtual_Account_Effective_Start_Date__c' => startDate,
                    'Virtual_Account_Credit_Expiration_Date__c' => expirationDate,
                    'Account_RR_Opt_In_Cat_Rewards__c' => optInCatRewards,
                    'Account_RR_Cat_Rewards_Consent_Date__c' => catRewardsConsentDate,
                    'Loyalty_Account_Id' => loyalty_Account_Id,
                    'Cat_Credit_Account_Id' => cat_Credit_Account_Id,    
                    'Cat_Credit_Account_RR_Opt_In_Cat_Rewards__c' => catOptInCatRewards,
                    'Cat_Credit_Account_RR_Cat_Rewards_Consent_Date__c' => catRewardsConsentDate,
                    'Account_CurrencyIsoCode' => currencyIsoCode    
                        
                        
                }
            }
        );
        System.debug('DEBUG JSON: ' + JSON.serializePretty(jsonS));  
        return jsonS;
    }    
    
    public class ResponseWarpper{
        public string eventInstanceId;
        public String message;
        public string status;
        public Integer errorcode;
        public Integer statusCode;
    }
}