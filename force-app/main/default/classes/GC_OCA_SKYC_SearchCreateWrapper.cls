/*
***********************************************************************
Apex Class Name    : GC_OCA_SKYC_SearchCreateWrapper
Created Date       : Sep 22, 2025
@description       : Task - 81491
@author            : Niraj Baghele
Modification Log:
Ver   Date         Author                               Modification
1.0   09-22-2-25   Niraj Baghele                        Initial Version
***********************************************************************
*/
public with sharing class GC_OCA_SKYC_SearchCreateWrapper {
    public static final string SKYC_CALLOUT = 'SKYC Search & Create';
    
        @AuraEnabled
        public static void skycSearchAndCreateCallout(String ocaId, String ocaName, String ownerId) {
            TA_Country__c taCountry = GC_Utility.getCountrySettings();
            system.debug('[#] taCountry <<< ' + taCountry);
            if(taCountry.GC_OCA_Enable_SKYC_Call__c){
                    if(GC_OCA_Utils.getOcaCalloutTrackerList(SKYC_CALLOUT,ocaId) == true){
                        GC_OCA_Utils.trackCalloutStart(SKYC_CALLOUT, ocaId, false);
                    }
                    else{
                        GC_OCA_Utils.trackCalloutStart(SKYC_CALLOUT, ocaId, true);
                    }
                    skycCalloutAsync(ocaId, ocaName, ownerId);
                    GC_OCA_Utils.trackCalloutComplete(SKYC_CALLOUT, ocaId);
                }
        }
    /* Created Future Method 
     * Param:-
     * ocaId - Passing current oca Id to use collected data for request 
     * ocaName - Passing current oca Name to use in request
     * ownerId - May use in future
	*/
    @future (callout=true)
    public static void skycCalloutAsync(String ocaId, String ocaName, String ownerId) {
        system.debug('[#] param <<< ' + ocaId + ' ' + ocaName + ' ' + ownerId);
        GC_OCA_SKYC_SearchCreateResponseWrapper CallSKYC = new makeCall().makeCallSKYC(ocaId, ocaName, ownerId);
        GC_OCA_Utils.trackCalloutComplete(SKYC_CALLOUT, ocaId); 
    }
    /* Created request and inserting OCA_Decision__c with ExternalApplicationID__c from responce
     * Param:-
     * ocaId - Passing current oca Id to use collected data for request 
     * ocaName - Passing current oca Name to use in request
     * ownerId - May be use in future
	*/
    // Trampoline to "bounce" up into "with sharing" context
    private without sharing class makeCall {
        private GC_OCA_SKYC_SearchCreateResponseWrapper makeCallSKYC(String ocaId, String ocaName, String ownerId){
        GC_OCA_SKYC_SearchCreateResponseWrapper respWrap = null;
        String namedCred = 'callout:GISDataPower_FPDMiddleware_SKYC';  
        String addEnv = GP_Properties__c.getInstance('GC_CA_Web_CLEARID_DPENV').long_value__c; // used existing one
        String addUri = GP_Properties__c.getInstance('GC_OCA_Web_SKYC_URL').long_value__c;
        String endpoint = namedCred + addEnv + addUri;
        
        /* Creating request */
        HttpRequest req = new HttpRequest();
        req.setMethod('POST');
        req.setEndpoint(endpoint);
        req.setHeader('Content-Type', 'application/json');
        req.setTimeout(120000); 
        req.setBody(getSKYCallBody(ocaId,ocaName,ownerId));

        //Initialize HTTP
        Http http1 = new Http();
        HttpResponse res = new HttpResponse();
        try {
            /* START: hardcoded body for testing, we will delete this code once service will working */
            /*String jsonBody = '{'+
                ' "transactionId": "OCA-000267258",' +
                ' "matchRank": "1",' +
                ' "applicationId": "4927-8225-7470-8910",' +
                ' "treeUrl": "https://blue-uat.simplekyc.com/",' +
                ' "isSuccess": "true",' +
                //' "status": [' +
                ' "status": ' +
                ' {' +
                ' "statusCode": "SKYC-200",' +
                ' "message": "OK. New application created successfully",' +
                ' "severity": "INFO"' +
                ' }' +
                //' ]' +
            '}';
            res.setBody(jsonBody);
            res.setStatusCode(200);
            res.setStatus('OK');
            res.setHeader('Content-Type', 'application/json');*/
            /* END: hardcoded body for testing, we will delete this code once service will working */
            
            res = http1.send(req); //will enable this line
            if(res.getStatusCode() == 200){
                String jsonStr=res.getBody();
                jsonStr = jsonStr.replaceAll('NEED_MAPPING', '0');
                respWrap = (GC_OCA_SKYC_SearchCreateResponseWrapper) System.JSON.deserialize(jsonStr, GC_OCA_SKYC_SearchCreateResponseWrapper.class);
                
                /* Doing update */ 
                System.debug('[#] ocaId <<< ' + ocaId);
                System.debug('[#] applicationId <<< ' + respWrap.applicationId);
                
                OCA_Decision__c ocaDecision = [SELECT Id, OCA__r.Id, ExternalApplicationID__c FROM OCA_Decision__c WHERE OCA__r.Id = :ocaId WITH SYSTEM_MODE LIMIT 1];
                //OCA_Decision__c ocaDecision = [SELECT Id, OCA__c, ExternalApplicationID__c FROM OCA_Decision__c WHERE OCA__c = 'a2bdx000000H9gPAAS' WITH SYSTEM_MODE LIMIT 1];
                /*if (!Schema.sObjectType.OCA_Decision__c.fields.ExternalApplicationID__c.isUpdateable()) {
                    return null;
                }*/
                
                System.debug('[#] ocaDecision <<< ' + ocaDecision);
                ocaDecision.ExternalApplicationID__c = respWrap.applicationId; //'4927-8225-7470-8011';
                
                // Perform the update in system mode
				Database.update(ocaDecision, AccessLevel.SYSTEM_MODE);
            }
        } catch (System.CalloutException e){
            /*System.debug('caught exception \n'
                         + 'Exception Message: ' + e.getMessage() + '\n'
                         + 'Exception Cause: ' + e.getCause() + '\n'
                         + 'Exception LineNumber: ' + e.getLineNumber() + '\n'
                         + 'Exception TypeName: ' + e.getTypeName() + '\n'
                        );*/
        }
		
        return respWrap;
    }
    }
    
    
    /* Mapping values to request param */
    private static String getSKYCallBody(String ocaId, String ocaName, String ownerId){
        Online_Credit_Application__c ocaData = [SELECT Id, Federal_Tax_ID_Number__c, Account__r.Account_AR_State__c,Account__r.ShippingState,Account__r.ShippingCountry FROM Online_Credit_Application__c WHERE Id =:ocaId WITH SYSTEM_MODE];
        String ShippingState = ocaData.Account__r.ShippingState;
        String stateVal = ShippingState.substring(2);
        GC_OCA_SKYC_SearchCreateRequestWrapper wrapper = new GC_OCA_SKYC_SearchCreateRequestWrapper();
        wrapper.transactionId = ocaName;
        wrapper.search = ocaData.Federal_Tax_ID_Number__c; //'Simple Kyc';
        wrapper.searchWhere = GC_OCA_Callout_Static_Value__mdt.getInstance('AU_searchWhere').Attribute_Value__c; //'e';
        wrapper.entityTypeResponse = GC_OCA_Callout_Static_Value__mdt.getInstance('AU_entityTypeResponse').Attribute_Value__c; //'v';
        wrapper.country = ocaData.Account__r.ShippingCountry;//GC_OCA_Callout_Static_Value__mdt.getInstance('AU_country').Attribute_Value__c; //'AU';
        wrapper.state = stateVal; //'BA';
        wrapper.force = GC_OCA_Callout_Static_Value__mdt.getInstance('AU_force').Attribute_Value__c; //'yes';
        wrapper.responseType = GC_OCA_Callout_Static_Value__mdt.getInstance('AU_responseType').Attribute_Value__c; //'v';
        wrapper.ruleSet = GC_OCA_Callout_Static_Value__mdt.getInstance('AU_ruleSet').Attribute_Value__c; //'a';

        return JSON.serialize(wrapper);
    }

    /* This wrapper is for request */
    private class GC_OCA_SKYC_SearchCreateRequestWrapper{
        public String transactionId{get;set;}
        public String search{get;set;}
        public String searchWhere{get;set;}
        public String entityTypeResponse{get;set;}
        public String country{get;set;}
        public String state{get;set;}
        public String force{get;set;}
        public String responseType{get;set;}
        public String ruleSet{get;set;}
    }
}