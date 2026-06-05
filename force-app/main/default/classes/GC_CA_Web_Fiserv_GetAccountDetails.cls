/**
 *  Created By      :   Clay Phillips
 *  Created Date    :   2025-01-17
 *  @description    :   This class gets details for an Account like its credit limit and available credit left
 ******************************************************************************
 * Date             Developer                               Description       
 ******************************************************************************
 * 17 JAN 2025      CAT FI Perficient (Clay Phillips)       Initial Creation (US 57966)
 * 24 JAN 2025      CAT FI Perficient (Clay Phillips)       Made scheme and pan encryption dynamic and using the accountCountry API metadata object now
 * 27 JAN 2025      CAT FI Perficient (Clay Phillips)       Changed method parameter for getAccountDetails to a param map
 * 05 JUNE 2025     Rajesh Meda							    Created Fiserv Utility Class and used them to handle amount fields data, date fields data and account prefix
**/

public with sharing class GC_CA_Web_Fiserv_GetAccountDetails implements Database.AllowsCallouts{
    public static WebResponse getAccountDetails(Map<String, Object> paramMap){ 
        try{
            //make sure user has access to the account
            List<Account> lstAccount = [SELECT Id, AccountNumber,Account_Classification_TSYS__c FROM Account WHERE AccountNumber = :(String)paramMap.get('accountNumber') WITH USER_MODE];

            if(lstAccount == null || lstAccount.isEmpty()){
                return null;
            } else {
                string fisvAcc = GC_CA_Web_Fiserv_Utilty.getFiservAccountNumberPrefix(lstAccount[0]);
                paramMap.put('fisvAcc',fisvAcc);
                WebResponse response = new WebResponse();
        
                // 1. Issue Call
                String namedCred  = 'callout:GISDataPower_FPDMiddleware_FISV_GetAccountBalance';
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
                    //System.debug('++ call response ' + res.getBody());
                } catch (System.CalloutException e) {
                    response.isSuccess = false;
                    response.statusCode = 500;
                    response.message = e.getMessage();
                    //System.debug('**Exception **' + e.getMessage());
                }

                // 2. Process response
                response.statusCode = res.getStatusCode();
                if (res.getStatusCode() != 200) {
                    response.isSuccess = false;
                    response.message = 'Error in fiserv connection';
                    // System.debug(res);
                } else {
                    response.isSuccess = true;
                    response.response = processFiservAccountDetailsResponse(res.getBody());
                }
                return response;
            } 
        } catch(exception ex){
            //System.debug('**Exception **' + ex.getMessage());
            return null;
        }
    }

    private static string buildReqBody(Map<String, Object> paramMap){
        GC_CA_Country_API_Configuration__mdt countrySettings = API_POS_Utility.getCountryAPIConfigs((String)paramMap.get('accountCountry'));
        JSONGenerator gen = JSON.createGenerator(true);
        gen.writeStartObject();
        gen.writeFieldName('common');
        gen.writeStartObject();
        gen.writeStringField('clientNumber', countrySettings.Client_Number__c);
        gen.writeStringField('org', countrySettings.Org__c);
        gen.writeEndObject();
		gen.writeStringField('transactionId', (String)paramMap.get('accountNumber')+system.now());
        string accountNumber = (String)paramMap.get('fisvAcc') + (String)paramMap.get('accountNumber');
        //system.debug('**FISV accountNumber***'+accountNumber);
        gen.writeStringField('account', accountNumber);
        if(paramMap.get('scheme') != null){
            gen.writeStringField('scheme','0');
        }
        if(paramMap.get('panEncryption') != null){
            gen.writeStringField('panEncryption', '0' );
        }
        gen.writeEndObject();
        
        //System.debug('json payload\n' + gen.getAsString());        
        return gen.getAsString();
    }
    
    private static String processFiservAccountDetailsResponse(String fiservResp){
        try {
            Map<String, Object> fiservAcctDetailRespMap = (Map<String, Object>)JSON.deserializeUntyped(fiservResp);
        
            if(fiservAcctDetailRespMap.containsKey('crlim')){
                fiservAcctDetailRespMap.put('crlim', GC_CA_Web_Fiserv_Utilty.convertFiservAmountInCentsToAmountInDollars((String)fiservAcctDetailRespMap.get('crlim')));
            }
            if(fiservAcctDetailRespMap.containsKey('availCredit')){
                fiservAcctDetailRespMap.put('availCredit', GC_CA_Web_Fiserv_Utilty.convertFiservAmountInCentsToAmountInDollars((String)fiservAcctDetailRespMap.get('availCredit')));
            }
            String processedResponse = JSON.serialize(fiservAcctDetailRespMap);
            return processedResponse;
        } catch(Exception e) {
            //System.debug('Error processing Fiserv get account details response: ' + e.getMessage());
            return fiservResp;
        }
        
    }

    public class WebResponse{
        @AuraEnabled public Boolean isSuccess {get;set;}
        @AuraEnabled public Integer statusCode {get;set;}
        @AuraEnabled public String message {get;set;}
        @AuraEnabled public String response {get;set;}
    } 
}