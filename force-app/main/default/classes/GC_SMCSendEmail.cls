/*<!--
- @author  CAT FI PERFICIENT
- @date    17 APR 2025
- @group 
-
- @description
- This class sends the secure message details and gets back the response
- @log
- =======================================================================================
- Date            Developer                         Description       
- =======================================================================================
- 17 APR 2025     CAT FI PERFICIENT         Initial Creation
-->*/
public with sharing class GC_SMCSendEmail {

    public static ResponseWarpper sendEmail(string reqDetails){
        ResponseWarpper result;
        string endpoint;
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
        request.setBody(buildReqBody(reqDetails));
        String requestBody = buildReqBody(reqDetails);
        System.debug('reqBody'+requestBody);
        try{
            response = http1.send(request);
        }
        catch(System.CalloutException e){
            System.debug(Logginglevel.ERROR, e.getMessage());
        }
        if(response != null){
            result = (ResponseWarpper)JSON.deserialize(response.getBody(), ResponseWarpper.class);
        }
        System.debug('result: '+result);
        return result;
    }
     //Generate JSON response for body
     public static String buildReqBody(String reqDetails){
        Map<string, object> data = (Map<string, object>)Json.deserializeUntyped(reqDetails);
        string eventDefKey = (string)data.get('eventDefKey');
        string contactId = (string)data.get('contactId');
        string contactKey = (string)data.get('contactKey');
        string contactEmail = (string)data.get('contactEmail');
        string contactName = (string)data.get('contactName');
        string contactlanguage = (string)data.get('contactlanguage');
        string sourceDB = (string)data.get('sourceDB');
        string accountId = (string)data.get('accountId');
        string messageId = (string)data.get('messageId');
       
        String jsonS = JSON.serialize(
            new Map<String, Object> {
                'EventDefinitionKey' => eventDefKey,
                'ContactKey' => contactKey,
                'Data' => new Map<String, Object> {
                    'subscriberkey' => contactKey,
                    'EmailAddress' => contactEmail,
                    'Contact_Id' => contactId,
                    'Contact_Preferred_Language__c' => contactlanguage,
                    'Contact_Name' => contactName,
                    'Account_Id' => accountId,
                    'Account_SOURCE__c' => sourceDB,
                    'MCF_Secure_Message_Center__c_Id' => messageId
                }
            }
        );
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