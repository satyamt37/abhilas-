/**
 *  Created By      :   Clay Phillips
 *  Created Date    :   11-12-2025
 *  @description    :   This class makes the callout to TSYS to get an Account's status(es)
 ******************************************************************************
 * Date             Developer                               Description       
 ******************************************************************************
 * NOV 12 2025      CAT FI Perficient (Clay Phillips)       Initial Creation
**/

public with sharing class GC_CA_Web_TSYS_GetAccountStatus {
    public static WebResponse getAccountStatus(Map<String, Object> paramMap){ 
        try{
            //make sure user has access to the account
            List<Account> lstAccount = [SELECT Id, AccountNumber FROM Account WHERE AccountNumber = :(String)paramMap.get('accountNumber') WITH USER_MODE];

            if(lstAccount == null || lstAccount.isEmpty()){
                return null;
            } else {
                paramMap.put('cardNumber', lstAccount[0].AccountNumber);
                String transactionId = lstAccount[0].AccountNumber + System.now();
                paramMap.put('transactionId', transactionId);

                WebResponse response = new WebResponse();
        
                // 1. Issue Call
                String namedCred  = 'callout:GISDataPower_FPDMiddleware_TSYS_GetAccountStatus'; //Named Credential URL needs to be updated with value from middleware
                String endpoint = namedCred;
        
                HttpRequest req = new HttpRequest();
                req.setMethod('POST');
                req.setEndpoint(endpoint);
                req.setBody(JSON.serialize(paramMap));
                System.debug('reqbody: ' + paramMap);
                req.setTimeout(120000);
            	
                Http http1 = new Http();
                HttpResponse res = new HttpResponse();

                try {
                    res = http1.send(req);
                    System.debug('++ call response ' + res.getBody());
                } catch (System.CalloutException e) {
                    response.isSuccess = false;
                    response.statusCode = 500;
                    response.message = e.getMessage();
                    System.debug('**Exception **' + e.getMessage());
                }

                // 2. Process response
                response.statusCode = res.getStatusCode();
                if (res.getStatusCode() != 200) {
                    response.isSuccess = false;
                    response.message = 'Error in tsys connection';
                    System.debug(res);
                } else {
                    response.isSuccess = true;
                    response.response = res.getBody();
                }
                System.debug('account status response: ' + response);
                return response;
            } 
        } catch(exception ex){
            System.debug('**Exception **' + ex.getMessage());
            return null;
        }
    }

    public class WebResponse{
        public Boolean isSuccess {get;set;}
        public Integer statusCode {get;set;}
        public String message {get;set;}
        public String response {get;set;}
    }

    public class AccountStatusResponse{
        public Identifiers identifiers {get;set;}
        public List<Status> status {get;set;}
    }

    public class Identifiers{
        public String customerId {get;set;}
        public String accountId {get;set;}
        public String cardLast4 {get;set;}
        public String uniqueId {get;set;}
    }

    public class Status{
        public String reason {get;set;}
        public String description {get;set;}
        public String code {get;set;}
    }
}