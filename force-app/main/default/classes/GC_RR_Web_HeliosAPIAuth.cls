public with sharing class GC_RR_Web_HeliosAPIAuth implements Database.AllowsCallouts {
       public static Boolean overrideIsSandbox = null;

    private static Boolean isRunningInSandbox() {
        if (overrideIsSandbox != null) {
            return overrideIsSandbox;
        }
        return [SELECT IsSandbox FROM Organization LIMIT 1].IsSandbox;
    }
    public static string getHeliosToken(){
      //Boolean isSandBox = [SELECT IsSandbox FROM Organization LIMIT 1].isSandbox;
     // Boolean isSandBox = Test.isRunningTest() ? false : [SELECT IsSandbox FROM Organization LIMIT 1].IsSandbox;
       Boolean isSandBox = isRunningInSandbox();
      string fedloginurl;
      String ContentType;
      String grant_type;
      String client_id;
      string client_secret;
        //step 1: 
        HttpRequest req = new HttpRequest();
        if(isSandBox){
          //fedloginurl = GC_RR_Cat_Vantage_Webservices__mdt.getInstance('RR_Fedlogin_URL_API_Endpoint').Non_Prod_Value__c;
          req.setEndpoint('Callout:RR_Web_Helios_Non_Prod_Auth');
          ContentType = GC_RR_Cat_Vantage_Webservices__mdt.getInstance('RR_Content_URL_Type').Non_Prod_Value__c;
          grant_type = GC_RR_Cat_Vantage_Webservices__mdt.getInstance('RR_Grant_Type').Non_Prod_Value__c;
        }
        else{
          //fedloginurl = GC_RR_Cat_Vantage_Webservices__mdt.getInstance('RR_Fedlogin_URL_API_Endpoint').RR_Value__c;
          req.setEndpoint('Callout:RR_Web_Helios_Prod_Auth');
          ContentType = GC_RR_Cat_Vantage_Webservices__mdt.getInstance('RR_Content_URL_Type').RR_Value__c;
          grant_type = GC_RR_Cat_Vantage_Webservices__mdt.getInstance('RR_Grant_Type').RR_Value__c;
        }

        //req.setHeader('Content-Type', ContentType);

        //Blob headerValue = Blob.valueOf(client_id + ':' + client_secret);
        //String GRPauthorizationHeaderclient = 'Basic ' + EncodingUtil.base64Encode(headerValue);

        //req.setHeader('Authorization', GRPauthorizationHeaderclient);

        req.setBody('grant_type=client_credentials');
        req.setMethod('POST');
        req.setTimeout(120000);  //max time


        Http http = new Http();
        HTTPResponse resfedlogintoken;
        resfedlogintoken = http.send(req);
        //System.debug('resfedlogintoken' + resfedlogintoken.getBody());
        
        string token;
        token = parseTokenResp(resfedlogintoken.getBody());

        return token;
    }

    public static string getUserIdentityManagementToken(){
     // Boolean isSandBox = Test.isRunningTest() ? false : [SELECT IsSandbox FROM Organization LIMIT 1].IsSandbox;
        //Boolean isSandBox = [SELECT IsSandbox FROM Organization LIMIT 1].isSandbox;
      Boolean isSandBox = isRunningInSandbox();string fedloginurl;
      String ContentType;
      String grant_type;
      String client_id;
      string client_secret;
      //step 1: 
      HttpRequest req = new HttpRequest();
      if(isSandBox){
        fedloginurl = GC_RR_Cat_Vantage_Webservices__mdt.getInstance('RR_Fedlogin_URL_API_Endpoint').Non_Prod_Value__c;
        ContentType = GC_RR_Cat_Vantage_Webservices__mdt.getInstance('RR_Content_URL_Type').Non_Prod_Value__c;
        grant_type = GC_RR_Cat_Vantage_Webservices__mdt.getInstance('RR_Grant_Type').Non_Prod_Value__c;
        client_id = GC_RR_Cat_Vantage_Webservices__mdt.getInstance('RR_User_Management_Client_ID').Non_Prod_Value__c;
        client_secret = GP_Properties__c.getInstance('RR_UserManagementClientSecret_nonProd').Long_Value__c;
      }
      else{
        fedloginurl = GC_RR_Cat_Vantage_Webservices__mdt.getInstance('RR_Fedlogin_URL_API_Endpoint').RR_Value__c;
        ContentType = GC_RR_Cat_Vantage_Webservices__mdt.getInstance('RR_Content_URL_Type').RR_Value__c;
        grant_type = GC_RR_Cat_Vantage_Webservices__mdt.getInstance('RR_Grant_Type').RR_Value__c;
        client_id = GC_RR_Cat_Vantage_Webservices__mdt.getInstance('RR_User_Management_Client_ID').RR_Value__c;
        client_secret = GP_Properties__c.getInstance('RR_User_Management_Client_Secret').Long_Value__c;
      }

      req.setHeader('Content-Type', ContentType);

      Blob headerValue = Blob.valueOf(client_id + ':' + client_secret);
      String GRPauthorizationHeaderclient = 'Basic ' + EncodingUtil.base64Encode(headerValue);

      req.setHeader('Authorization', GRPauthorizationHeaderclient);

      req.setBody('grant_type=client_credentials');
      req.setMethod('POST');
      req.setEndpoint(fedloginurl);
      req.setTimeout(120000);  //max time


      Http http = new Http();
      HTTPResponse resfedlogintoken;
      resfedlogintoken = http.send(req);
      //System.debug('resfedlogintoken' + resfedlogintoken.getBody());
      
      string token;
      token = parseTokenResp(resfedlogintoken.getBody());

      return token;
  }

      
  public static String parseTokenResp(String respBody) {
    authCallResponse resp =
      (authCallResponse) JSON.deserialize(respBody, authCallResponse.class);
    return resp.access_token;
  }


  public with sharing class authCallResponse {
    String access_token;    
    String token_type;
    Integer expires_in;
    
  }

}