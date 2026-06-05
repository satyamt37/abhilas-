/*******************************************************************************
 *  Created By      :   Shankar Vuppula
 *  Created Date    :   2024-04-01
 *  Description     :   This class is responsible for handling the TSYS creating of authorizations for a card.
 *                      It provides a method to create authorizations by card number.
 *******************************************************************************/

public class GC_CA_Web_RequestAuthByCard {
    public static  GC_CA_Web_TSYS_GenerateJSON.WebResponse getAuthorizationsByCard(GC_CA_Web_TSYS_GenerateJSON.webRequest TSYSRequest){
        
        GC_CA_Web_TSYS_GenerateJSON.WebResponse response = new GC_CA_Web_TSYS_GenerateJSON.WebResponse();
        String locale = UserInfo.getLocale();
        String jsonString = JSON.serialize(TSYSRequest,true);
        system.debug('**jsonString**'+jsonString);
        String jsonReq = GC_CA_Web_TSYS_GenerateJSON.replaceReservedWordsInJSONRequest(jsonString);
        system.debug('**jsonReq**'+jsonReq);
        // 1. Issue Call
        String namedCred  = 'callout:GISDataPower_FPDMiddleware_TSYS_Authorization';
        String addEnv = GP_Properties__c.getInstance('GC_CA_Web_TSYS_DPENV').long_value__c;      
        String addUri = GP_Properties__c.getInstance('GC_CA_Web_ReqAuthByCardnumber').long_value__c;
        String endpoint = namedCred + addEnv + addUri;
        system.debug('***endpoint**'+endpoint);
        HttpRequest req = new HttpRequest();
        req.setMethod('POST');
        req.setEndpoint(endpoint);
        req.setTimeout(120000);  //max time
        req.setBody(jsonReq); 
        
        Http http1 = new Http();
        HttpResponse res = new HttpResponse();
        
        try {
            res = http1.send(req);
            System.debug('++ call response ' + res.getBody());
            String respBodyStr = res.getBody();
            response = GC_CA_Web_TSYS_GenerateJSON.processResponse(respBodyStr,response);
            system.debug('**response***'+response);
        } catch (System.CalloutException e) {
            GC_CA_DomainLayer.logError(e, 'getAuthorizationsByCard', null);
            response.status = 500;
            response.title = 'GC_CA_Web_DefaultExceptionMsg';
        }
        
        return response; // 3. Return inner object 
    } // end method 
    /*sample request 
         {
                  "typev": "PURCHASE", // have this as purchase all the time for this API
                  "transactionId": "test4321", // have this as unique number to search in alfred
                  "merchantCategoryCode": "5599",
                  "cardNumber": "0000990123941975",
                  "cardExpiration": {
                    "unavailable": "false", 
                    "nonExpiring": "true", //having this as true , for cat card
                    "datev": "2074-04-07" // add 50years to current date for this field. this is not available in sf but needed for TSYS
                  },
                  "authorizationCurrency": "MXN",
                  "amount": {
                    "value": "1",
                    "currencyv": "MXN"
                  }

          Sample response :
                {
                  "transactionId": "test4321",
                  "identifiers": {
                    "cardLast4": "1975"
                  },
                  "reason": "APPROVED",
                  "response": "Approved",
                  "approvalCode": "036284"
                }
           }*/
    
}