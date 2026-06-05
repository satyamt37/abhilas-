/*
- @author  Shankar Vuppula 
- @description
- This class is used for callouts for POS DailySummary , transaction Fee Summary and FinancingOffer Summary
	called from GC_POS_Reports_Details 
- @log
- =======================================================================================
- Date            Developer                               Description       
- =======================================================================================
- 10 OCT 2024     CAT FI (Shankar)          Initial Creation 

*/ 
public with sharing class GC_POS_Reports_FeeSummaryAPI {
    
    public static  GC_POS_Reports_GenerateJSON.WebResponse POSFeeSummary(GC_POS_Reports_GenerateJSON.webRequest ReportsRequest,boolean isDaily) {
        GC_POS_Reports_GenerateJSON.WebResponse response = new GC_POS_Reports_GenerateJSON.WebResponse();
        String jsonString = JSON.serialize(ReportsRequest,true);
        system.debug('**jsonString**'+jsonString);

        // 1. Issue Call
        String namedCred  = 'callout:GISDataPower_FPDMiddleware_DWAPI';
        String addUri;
        if(isDaily){
            addUri = GP_Properties__c.getInstance('GC_CA_POS_Daily_Fee_Summary').long_value__c;
        }else{
             addUri = GP_Properties__c.getInstance('GC_CA_POS_Monthly_Fee_Summary').long_value__c;
        }
        String endpoint = namedCred + addUri;
        system.debug('***endpoint**'+endpoint);
        HttpRequest req = new HttpRequest();
        req.setMethod('POST');
        req.setEndpoint(endpoint);
        req.setTimeout(120000);  //max time
        req.setBody(jsonString); 
        
        Http http1 = new Http();
        HttpResponse res = new HttpResponse();
        
        try {
            res = http1.send(req);
            System.debug('++ call response ' + res.getBody());
            String respBodyStr = res.getBody();
            response = GC_POS_Reports_GenerateJSON.processResponse(respBodyStr,response);
            Map<String, Object> responseUntyped = (Map<String, Object>) JSON.deserializeUntyped(respBodyStr);
            system.debug('**responseUntyped***'+responseUntyped);
            system.debug('**responseUntyped keyset***'+responseUntyped.keyset());
            system.debug('**responseUntyped values***'+responseUntyped.values());
            system.debug('**response***'+response);
            return response;
        } catch (Exception e) {
            GC_CA_DomainLayer.logError(e, 'getAuthorizationsByCard', null);
            //response.status = 500;
            //response.title = 'GC_CA_Web_DefaultExceptionMsg';
            return null;
        }
        
    }

    //61674 - Fiserv Account Summary API for Account Funding, Fee Summary Details.
    public static  GC_POS_Reports_GenerateJSON.WebResponse getFiservAccountSummary(GC_POS_Reports_GenerateJSON.webRequest accountSummaryRequest) {
        String accountSummaryJsonRequestString = JSON.serializePretty(accountSummaryRequest,true);
        GC_POS_Reports_GenerateJSON.WebResponse accountSummaryResponse = new GC_POS_Reports_GenerateJSON.WebResponse();

        String namedCred  = 'callout:GISDataPower_FPDMiddleware_DWAPI_Account_Summary_Fiserv';
        String endPoint = namedCred;

        HttpRequest req = new HttpRequest();
        req.setMethod('POST');
        req.setEndpoint(endPoint);
        req.setTimeout(120000);
        req.setBody(accountSummaryJsonRequestString); 
        
        Http http1 = new Http();
        HttpResponse res = new HttpResponse();
        
        try {
            res = http1.send(req);
            String respBodyStr = res.getBody();
            accountSummaryResponse = GC_POS_Reports_GenerateJSON.processResponse(respBodyStr, accountSummaryResponse);
            return accountSummaryResponse;
        } catch (Exception e) {
            GC_CA_DomainLayer.logError(e, 'DWH_getAccountSummaryFS', null);
            return null;
        }
        
    }
}