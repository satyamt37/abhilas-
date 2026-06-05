/*******************************************************************************
 *  Created By      :   Shankar Vuppula
 *  Created Date    :   2024-04-01
 *  Description     :   This class is responsible for handling the TSYS fetching of authorizations/ transactions for a card.
 *                      It provides a method to fetch transactions by card number in time range .
 *******************************************************************************/

public with sharing class GC_CA_Web_GetAuthByCard {
    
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
        String addUri = GP_Properties__c.getInstance('GC_CA_Web_GetAuthByCard').long_value__c;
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
            Map<String, Object> responseUntyped = (Map<String, Object>) JSON.deserializeUntyped(respBodyStr);
            system.debug('**responseUntyped***'+responseUntyped);
            system.debug('**responseUntyped keyset***'+responseUntyped.keyset());
            system.debug('**responseUntyped values***'+responseUntyped.values());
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
          "transactionId": "56145500297269091712253174099",
          "cardNumber": "****",
		  "to": "2024-04-07",
  		  "from": "2024-01-01"
        }
        
        Sample response :
        {
            "identifiers":{"cardLast4":"6909"},
            "authorizations":[
            
            {"type":"PURCHASE",
            "amount":{"value":"287.16","currency":"USD"},
            "dateTime":"2024-04-02T14:31:11.83-04:00",
            "authorizationId":"REFURUFVVEh8MjAyNC0wNC0wMlQxNDozMToxMS44MzAsVElNRUFVVEh8MTQzMTExODMw",
            "response":"APPROVED",
            "status":"MATCHED",
            "authorizationCode":"048785",
            "accountCurrencyCode":"USD",
            "merchant":{"categoryCode":"5072"},
            "authorizationMessageType":"INITIAL_AUTHORIZATION_REQUEST",
            "diversionIndicator":false,
            "processingInformation":"NORMAL_PROCESSING",
            "meta":{"originalCardNumber":****,"responseReason":"APPROVED"}
            }],"transactionId":"56145500297269091712253174099"
		}
		*/
    
}