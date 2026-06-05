/**
 *  Created By      :   Shankara Chary Vuppula 
 *  Created Date    :   2025-02-19
 *  @description    :   Generic class to make calls to Fiserv
 ******************************************************************************
 * Date             Developer                               Description       
 ******************************************************************************
 * 19 FEB 2025      Shankara Chary Vuppula                  Initial Creation (US 60345)
**/

public with sharing class GC_CA_Web_Fiserv_Callout implements Database.AllowsCallouts{
    public static WebResponse makeCallout(Map<String, Object> paramMap){ 
        //paramMap Needs to have mandatory params 
        //1) endpoint
        //2) requestBody
        //3)
        try{
            //Create response wrapper instance store response from callout and form endpoint
            WebResponse response = new WebResponse();
            string namedCredentialEndpoint = 'callout:'+(string)paramMap?.get('endpoint'); //'callout:GISDataPower_FPDMiddleware_TSYS_Generic'; //Update named credential

            // 1. Issue Call 
            HttpRequest req = new HttpRequest();
            req.setMethod('POST');
            req.setEndpoint(namedCredentialEndpoint);
            req.setBody((string)paramMap?.get('requestBody'));
            req.setTimeout(120000);  //max time
            
            Http http1 = new Http();
            HttpResponse res = new HttpResponse();
            
            //Make REST call to endpoint and populate the response wrapper instance with failure details if the callout fails
            try {
                res = http1.send(req);
            } catch (System.CalloutException e) {
                response.isSuccess = false;
                response.statusCode = 500;
                response.message = e.getMessage();
                System.debug('**Exception **' + e.getMessage());
            }
            
            // 2. Process response
            // 57981 populate statusCode
            response.statusCode = res.getStatusCode();
            if (res.getStatusCode() != 200) {
                response.isSuccess = false;
                response.message = 'Error in fiserv connection';
            } else {
                response.isSuccess = true;
                response.response = res.getBody();
            }
            return response;            
        }catch(exception ex){
            System.debug('**Exception **' + ex.getMessage());
            return null;
        }
    }

    //Wrapper class to store response details
    public class WebResponse{
        @AuraEnabled public Boolean isSuccess {get;set;}
        @AuraEnabled public Integer statusCode {get;set;}
        @AuraEnabled public String message {get;set;}
        @AuraEnabled public String response {get;set;}
    }
}