/*******************************************************************************
 *  Created By      :   Rajesh Meda
 *  Created Date    :   2024-04-01
 *  Description     :   This class is responsible for handling the TSYS removal of authorizations from a card.
 *                      It provides a method to remove authorizations by card number.
 *
 *  Created By      :   Rajesh Meda
 *  Created Date    :   2024-04-01
 *  Description     :   Initial Implementaion.
 *******************************************************************************/
public with sharing class GC_CA_Web_RemoveAuthorizations {
    
    /**
     * This method removes authorizations from a card by card number.
     * It takes a TSYSRequest with the following properties:
     * - cardNumber: the card number of the card to remove authorizations from
     * - amount: the amount of the transaction
     * - currency: the currency of the transaction
     * - authorizationId: the identifier of the authorization to remove
     * It returns a WebResponse object with the result of the operation.
     */
    public static GC_CA_Web_TSYS_GenerateJSON.WebResponse removeAuthorizationsByCard(GC_CA_Web_TSYS_GenerateJSON.WebRequest request){
        GC_CA_Web_TSYS_GenerateJSON.WebResponse webResponse = new GC_CA_Web_TSYS_GenerateJSON.WebResponse();
        String locale = UserInfo.getLocale();
        request.virtualCardReversal = false;
        request.typev = API_POS_Constants.PURCHASE_REVERSAL;

        String serializedRequest = JSON.serialize(request, true);
        serializedRequest = GC_CA_Web_TSYS_GenerateJSON.replaceReservedWordsInJSONRequest(serializedRequest);
        
        // 1. Issue Call
        String namedCred  = 'callout:GISDataPower_FPDMiddleware_TSYS_Authorization'; //https://fpdwsq.rd.cat.com:9443/TSYS/PRE
        String addEnv = GP_Properties__c.getInstance('GC_CA_Web_TSYS_DPENV').long_value__c;// /
        String addUri = GP_Properties__c.getInstance('GC_CA_Web_RemoveAuthsByCardURL').long_value__c;// removeauthorizationbycardnumber
        String endpoint = namedCred + addEnv + addUri;
        
        HttpRequest req = new HttpRequest();
        req.setMethod('POST');
        req.setEndpoint(endpoint);
        req.setTimeout(120000);
        req.setBody(serializedRequest);
        Http http1 = new Http();
        HttpResponse res = new HttpResponse();
        
        try {
            System.debug('Request: ' + serializedRequest);
            res = http1.send(req);
            System.debug('Response: ' + res.getBody());
            
            // 2. Process response
            webResponse = GC_CA_Web_TSYS_GenerateJSON.processResponse(res.getBody(), webResponse);
            
        } catch (Exception e) {
            System.debug('Exception: ' + e.getMessage() + ' Caused By:' + e.getCause() + ' Stack Trace:' + e.getStackTraceString());
            GC_CA_DomainLayer.logError(e, 'RemoveAuthorizationsByCard', null);
            webResponse.status = 500;
            webResponse.title = 'GC_CA_Web_DefaultExceptionMsg';
        }
        return webResponse; // 3. Return inner object 
    }
}