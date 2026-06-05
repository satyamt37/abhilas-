/**
 * @description API class to handle Fiserv relationship inquiry used to retrieve customer information based on the Account/Card Number (or) Customer Number (or) Relationship Number.
 * @author medar
 * @date 2025-05-27
 */
public with sharing class GC_CA_Web_Fiserv_RelationshipInquiry {
    public static WebResponse getRelatedAccountsInfo(Map<String, Object> paramMap){ 
        try{
            if(!paramMap.containsKey('accountNumber')){
                return null;
            }
            if(!paramMap.containsKey('accountCountry')){
                return null;
            }
            String accountNumber = (String)paramMap.get('accountNumber');
            List<Account> lstAccount = [SELECT Id, Account_Classification_TSYS__c, Company_Number_TSYS__c FROM Account WHERE AccountNumber = :String.escapeSingleQuotes(accountNumber) WITH USER_MODE];

            if(lstAccount == null || lstAccount.isEmpty()){
                return null;
            } else {
                WebResponse response = new WebResponse();
                paramMap.put('companyNumber', lstAccount[0].Company_Number_TSYS__c);
        
                // 1. Issue Call
                String namedCred  = 'callout:GISDataPower_FPDMiddleware_FISV_GetRelatedAccountsInfo';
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
                Map<String, Object> fiservRelationshipInquiryRespMap = (Map<String, Object>)JSON.deserializeUntyped(res.getBody());
                if (GC_CA_Web_Fiserv_Utilty.hasErrorInFiservResponse(res.getStatusCode(), fiservRelationshipInquiryRespMap)) {
                    response.isSuccess = false;
                    response.message = fiservRelationshipInquiryRespMap.containsKey('message') ? String.valueOf(fiservRelationshipInquiryRespMap.get('message')) : 'Error in fiserv connection';
                } else {
                    response.isSuccess = true;
                    response.response = processFiservRelationshipInquiryResponse(fiservRelationshipInquiryRespMap);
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
        String companyNumber = paramMap.containsKey('companyNumber') ? (String)paramMap.get('companyNumber') : '';
        GC_CA_Country_API_Configuration__mdt countrySettings = API_POS_Utility.getCountryAPIConfigs(accountCountry);
        JSONGenerator gen = JSON.createGenerator(true);
        gen.writeStartObject();
        
        gen.writeFieldName('common');
        gen.writeStartObject();
        gen.writeStringField('clientNumber', (countrySettings?.Client_Number__c ?? ''));
        gen.writeStringField('org', (countrySettings?.Org__c ?? ''));
        gen.writeEndObject();
		
        gen.writeStringField('transactionId', companyNumber + system.now());
        
        string fisvRelationshipNumber = companyNumber;
        gen.writeStringField('actCustRel', fisvRelationshipNumber);
        
        gen.writeStringField('type', '2');//Type of the number entered in actCustRel: 0-Account Number, 1-Customer Number, 2-Relationship Number

        gen.writeStringField('foreignUse', '0');//Value indicates whether the incoming action is applied to the local or foreign account. The values are: 0 = Local account (default) 1 = Foreign account
        gen.writeEndObject();
        return gen.getAsString();
    }

    private static String processFiservRelationshipInquiryResponse(Map<String, Object> fiservRelationshipInquiryRespMap){
        try {
            if(fiservRelationshipInquiryRespMap.containsKey('crlim')){
                fiservRelationshipInquiryRespMap.put('crlim', GC_CA_Web_Fiserv_Utilty.convertFiservAmountInCentsToAmountInDollars((String)fiservRelationshipInquiryRespMap.get('crlim')));
            }
            if(fiservRelationshipInquiryRespMap.containsKey('otbOpenToBuy')){//74317 Updated mapping to show credit available from new field in fiserv response.
                fiservRelationshipInquiryRespMap.put('otbOpenToBuy', GC_CA_Web_Fiserv_Utilty.convertFiservAmountInCentsToAmountInDollars((String)fiservRelationshipInquiryRespMap.get('otbOpenToBuy')));
            }
            String processedResponse = JSON.serialize(fiservRelationshipInquiryRespMap);
            return processedResponse;
        } catch(Exception e) {
            //System.debug('Error processing Fiserv get account details response: ' + e.getMessage());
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