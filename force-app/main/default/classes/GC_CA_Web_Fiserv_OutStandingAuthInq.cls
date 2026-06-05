/**
 * @description API class to handle Fiserv outstanding authorizations
 * @author medar
 * @date 2025-05-08
 * 05 JUNE 2025     Rajesh Meda     Referenced Fiserv Utility Class methods to handle amount fields data, date fields data and account prefix
 */
public with sharing class GC_CA_Web_Fiserv_OutStandingAuthInq implements Database.AllowsCallouts {
    public static WebResponse getOutstandingAuthorisations(Map<String, Object> paramMap){ 
        try{
            if(!paramMap.containsKey('accountNumber')){
                return null;
            }
            String accountNumber = (String)paramMap.get('accountNumber');
            List<Account> lstAccount = [SELECT Id, Account_Classification_TSYS__c FROM Account WHERE AccountNumber = :String.escapeSingleQuotes(accountNumber) WITH USER_MODE];

            if(lstAccount == null || lstAccount.isEmpty()){
                return null;
            } else {
                string fisvAccPrefix = GC_CA_Web_Fiserv_Utilty.getFiservAccountNumberPrefix(lstAccount[0]);
                paramMap.put('fisvAccPrefix',fisvAccPrefix);
                WebResponse response = new WebResponse();
        
                // 1. Issue Call
                String namedCred  = 'callout:GISDataPower_FPDMiddleware_FISV_GetOutStandingAuthorisations';
                String endpoint = namedCred;
        
                HttpRequest req = new HttpRequest();
                req.setMethod('POST');
                req.setEndpoint(endpoint);
                req.setBody(buildReqBody(paramMap));
                req.setTimeout(120000);
            	
                Http http1 = new Http();
                HttpResponse res = new HttpResponse();

                try {
                    res = http1.send(req);
                } catch (System.CalloutException e) {
                    response.isSuccess = false;
                    response.statusCode = 500;
                    response.message = e.getMessage();
                }

                // 2. Process response
                response.statusCode = res.getStatusCode();
                //74148 - Added change to handle Fiserv Success response with status code as 200 but it sends errorCode or message in response body instead of actual response data.
                Map<String, Object> fiservRespMap = (Map<String, Object>) JSON.deserializeUntyped(res.getBody());
                if (GC_CA_Web_Fiserv_Utilty.hasErrorInFiservResponse(res.getStatusCode(), fiservRespMap)) {
                    response.isSuccess = false;
                    response.message = fiservRespMap.containsKey('message') ? String.valueOf(fiservRespMap.get('message')) :  'Error in fiserv connection';
                } else {
                    response.isSuccess = true;
                    response.response = processFiservOutstandingAuthDetailsResponse(fiservRespMap);
                }
                return response;
            } 
        } catch(exception ex){
            return null;
        }
    } 
    private static string buildReqBody(Map<String, Object> paramMap){
        //accountCountry Fallback value (current user - Portal_Country__c or LocalSideKey) for API and LWC.
        String accountCountry = paramMap.containsKey('accountCountry') ? (String)paramMap.get('accountCountry') : GC_Utility.currentUserCountry;
        String accountNumber = paramMap.containsKey('accountNumber') ? (String)paramMap.get('accountNumber') : '';
        GC_CA_Country_API_Configuration__mdt countrySettings = API_POS_Utility.getCountryAPIConfigs(accountCountry);
        JSONGenerator gen = JSON.createGenerator(true);
        gen.writeStartObject();
        
        gen.writeFieldName('common');
        gen.writeStartObject();
        gen.writeStringField('clientNumber', (countrySettings?.Client_Number__c ?? ''));
        gen.writeStringField('org', (countrySettings?.Org__c ?? ''));
        gen.writeEndObject();
		
        gen.writeStringField('transactionId', accountNumber + system.now());
        
        string fiservAccountNumber = (String)paramMap.get('fisvAccPrefix') + accountNumber;
        gen.writeStringField('acctNbr', fiservAccountNumber);
        
        gen.writeStringField('procBillAcct', '1');//To Process Sub Accounts - 1, Normal Accounts - 0

        gen.writeEndObject();
        return gen.getAsString();
    }
    
    private static String processFiservOutstandingAuthDetailsResponse(Map<String, Object> fiservRespMap){
        try {
            //74148 - Added change to process pending transactions only if authGrp of array element exist in Outstanding Auth response details. If not present in response, then return pending transactions as null.
            if(fiservRespMap.containsKey('authGrp')){
            // Get the authGrp array
            List<Object> authGrpList = (List<Object>) fiservRespMap.get('authGrp');
            
            // Loop through each item in authGrp and extract effDate
            for(Object authObj : authGrpList) {
                Map<String, Object> authMap = (Map<String, Object>) authObj;
                String effDate = (String) authMap.get('effDate');
                String effDateConverted = GC_CA_Web_Fiserv_Utilty.convertFiservDateToSFDate(effDate);
                
                String authAmt = (String) authMap.get('authAmt');
                String authAmtConverted = GC_CA_Web_Fiserv_Utilty.convertFiservAmountInCentsToAmountInDollars(authAmt);
                
                authMap.put('effDate', effDateConverted);
                authMap.put('authAmt', authAmtConverted);
                
            }
            String processedResponse = JSON.serialize(fiservRespMap);
            return processedResponse;
            } else {
                return null;
            }
            
        } catch(Exception e) {
            //System.debug('Error processing Fiserv get outstanding auth details response: ' + e.getMessage());
            return null;//74148 - Added change to return null if there is any exception in processing fiserv response.
        }
        
    }

    public class WebResponse{
        @AuraEnabled public Boolean isSuccess {get;set;}
        @AuraEnabled public Integer statusCode {get;set;}
        @AuraEnabled public String message {get;set;}
        @AuraEnabled public String response {get;set;}
    } 
}