public with sharing class GC_RR_SendRewardsCertificateEmailMX {
    
    public static ResponseWarpper sendCertEmailMX(String reqDetails){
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
            System.debug('Response: ' + response);
            System.debug('Request: ' + request);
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
        String contactKey = (String)data.get('contactKey');
        String contactId = (String)data.get('contactId');
        String eventDefKey = (String)data.get('eventDefKey');
        String contactEmail = (String)data.get('contactEmail');
        String language = (String)data.get('contactPreferredLanguage');
        String accountId = (String)data.get('accountId');
        String name = (String)data.get('accountName');
        String vanNum = (String)data.get('accNumber');
        String accountBalance = (String)data.get('cpcPrepaidCreditAccBalance');
        String prepaidProgramName = (String)data.get('cpcPrepaidProgramName');
        String prepaidCreditId = (String)data.get('cpcPrepaidCreditId');
        String amountRemaining = (String)data.get('cpcAmountRemaining');
        String expirationDate = (String)data.get('cpcExpirationDate');
        String startDate = (String)data.get('cpcEffectiveStartDate');
       
        //New 2fa
        String Account_SOURCE_c = (String)data.get('Account_SOURCE_c');
        String CPC_Prepaid_Credit_c_CPC_Amount_Issued_c = (String)data.get('CPC_Prepaid_Credit_c_CPC_Amount_Issued_c');
        String CPC_Prepaid_Program_c_Id = (String)data.get('CPC_Prepaid_Program_c_Id');
         
       String loyaltyAccountId = (String)data.get('Loyalty_Account_Id');
       String optInCatRewards = (String)data.get('optInCatRewards');
       String catRewardsConsentDate = (String)data.get('catRewardsConsentDate');
       String currencyIsoCode = (String)data.get('currencyIsoCode');  

        String jsonS = JSON.serialize(
            new Map<String, Object> {
                'EventDefinitionKey' => eventDefKey,
                'ContactKey' => contactKey,
                'Data' => new Map<String, Object> {
                    'subscriberkey' => contactId,
                    'emailaddress' => contactEmail,
                    'Contact_Preferred_Language__c' => language,
                    'Account_Id' => accountId,
                    'Account_Name' => name,
                    'Account_AccountNumber' => vanNum,
                    'Account_CPC_Prepaid_Credit_Account_Balance__c' => accountBalance,
                    'CPC_Prepaid_Program__c_Name' => prepaidProgramName,
                    'CPC_Prepaid_Credit__c_Id' => prepaidCreditId,
                    'CPC_Prepaid_Credit__c_CPC_Amount_Remaining__c' => amountRemaining,
                    'CPC_Prepaid_Credit__c_CPC_Expiration_Date__c' => expirationDate,
                    'CPC_Prepaid_Credit__c_CPC_Effective_Start_Date__c' => startDate,
                    'Account_SOURCE__c' => Account_SOURCE_c,
                    'CPC_Prepaid_Credit__c_CPC_Amount_Issued__c' => CPC_Prepaid_Credit_c_CPC_Amount_Issued_c,
                    'CPC_Prepaid_Program__c_Id' => CPC_Prepaid_Program_c_Id,
                    'Loyalty_Account_Id' => loyaltyAccountId,
                    'Account_RR_Cat_Rewards_Consent_Date__c' => catRewardsConsentDate,
                    'Account_RR_Opt_In_Cat_Rewards__c' => optInCatRewards,
                    'CPC_Prepaid_Credit__c_CurrencyIsoCode' => currencyIsoCode 
               }
            }
        );
        System.debug('DEBUG JSON: ' + JSON.serializePretty(jsonS));  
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