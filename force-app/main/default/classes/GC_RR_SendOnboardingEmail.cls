/*<!--
- @author  CAT FI
- @date    16 APRIL 2024
- @group 
-
- @description
- This class is for making the Marketing Cloud API call and getting the Onboarding email
- @log
- =======================================================================================
- Date            Developer                         Description       
- =======================================================================================
- 16 APRIL 2024     CAT FI  (Daniel Berrio)         Initial Creation
-->*/
public with sharing class GC_RR_SendOnboardingEmail {
    
    /*
        Method for calling the Auth API and the Marketing Cloud Onboarding Email API
    */
    public static ResponseWarpper sendOnboardingEmail(String reqDetails){
        ResponseWarpper result;
        String endpoint;
        String contentType;
        String token;
		
        /*
        // Getting the Endpoint and the Content-Type for the Auth API call
        endpoint = GP_Properties__c.getInstance('PC_AuthV2URL').Long_Value__c;
        contentType = GP_Properties__c.getInstance('PC_AuthV2ContentType').Long_Value__c;
        
        // Creating the HTTP request for the Auth API call
        HttpRequest req1 = new HttpRequest();
        req1.setMethod('POST');
        req1.setHeader('Content-Type', contentType);
        req1.setEndpoint(endpoint);      
        req1.setBody(buildURLEncode());
        Http http = new Http();
        HttpResponse res = new HttpResponse();
        
        // Calling the Auth API
        try {
            res = http.send(req1);           
        } catch (System.CalloutException e) {
            System.debug('Error: on Catch Line # 21');        }
        
            if(res == null){
            System.debug('Exiting with null auth call response');
        }

        // Getting the token, endpoint, and Content Type for the Onboarding Email API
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
        
        // Creating the HTTP request for the Onboarding Email API call
        HTTP http1 = new HTTP();
		HttpRequest request = new HttpRequest();
        HttpResponse response = new HttpResponse();
        request.setMethod('POST');
		request.setEndpoint(endpoint);   
        //request.setHeader('Authorization','Bearer '+ token); 
		//request.setHeader('Content-Type', contentType);
        request.setBody(buildReqBody(reqDetails));
        
        // Calling the Onboarding Email API
        try{
            response = http1.send(request);
            System.debug('Response: ');
            System.debug('Request: ');
        }
        catch(System.CalloutException e){
            System.debug('Error: on Catch Line # 44');
        }
        
        // Returning the result of the Onboarding Email API call
        if(response != null){
            result = (ResponseWarpper)JSON.deserialize(response.getBody(), ResponseWarpper.class);
        }
        
        return result;
    }

    /*
        Method for constructing the URL to get the Token from the Auth API with the required parameters:

        Required Parameters:
        * Grant Type
        * Client Id
        * Client Secret
    */
    /*public static String buildURLEncode(){
        String grantType;
        String clientId;
        String clientSecret;
        
        // Check if we are (or not) in a sandbox environment to grab the correct parameters that we're sending to the Auth API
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
    } */
    
    /*
        Method for returning the Acces Token from the Auth API's Response Body
    */
    /*
    public static String parseTokenResp(String respBody){
        AuthCallResponse resp = (AuthCallResponse)JSON.deserialize(respBody, AuthCallResponse.class);
        return resp.access_token;
    }
	*/
    
    public with sharing class AuthCallResponse {
        String access_token;
        String token_type;
        Integer expires_in;
        String scope;
        String soap_instance_url;
        String rest_instance_url;
    }

    /*
        Method for formatting into a JSON all the Data that we need for the API call
    */
    public static String buildReqBody(String reqDetails){
        
        // Grabbing all the fields from the String sent in the GC_RR_SendOnboardingEmailInvocation class
        Map<String, object> data = (Map<String, object>)Json.deserializeUntyped(reqDetails);
        String contactKey = (String)data.get('contactKey');
        String contactId = (String)data.get('contactId');
        String eventDefKey = (String)data.get('eventDefKey');
        String contactEmail = (String)data.get('contactEmail');
        String contactPreferredLang = (String)data.get('contactPreferredLanguage');
        String accountId = (String)data.get('accountId');
        String accountSource = (String)data.get('accountSource');
        
        // Formatting into a JSON all the fields for the API call
        String jsonS = JSON.serialize(
            new Map<String, Object> {
                'ContactKey' => contactKey,
                'EventDefinitionKey' => eventDefKey,
                'Data' => new Map<String, Object> {
                    'subscriberkey' => contactId,
                    'EmailAddress' => contactEmail,
                    'Contact_Id' => contactId,
                    'Contact_Preferred_Language__c' => contactPreferredLang,
                    'Account_Id' => accountId,
                    'Account_SOURCE__c' => accountSource
                }
            }
        );

        return jsonS;
    }    
    
    /*
        Wrapper class that stores all the response's data from the API call
    */
    public class ResponseWarpper{
        public String eventInstanceId;
        public String message;
        public String status;
        public Integer errorcode;
        public Integer statusCode;
    }
}