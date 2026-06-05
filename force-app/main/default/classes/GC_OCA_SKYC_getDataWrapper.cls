/*
***********************************************************************
Apex Class Name    : GC_OCA_SKYC_getDataWrapper
Created Date       : Oct 06, 2025
@description       : US - 80983
@author            : Niraj Baghele
Modification Log:
Ver   Date         Author                               Modification
1.0   10-6-25      Niraj Baghele                        Initial Version
***********************************************************************
*/
public with sharing class GC_OCA_SKYC_getDataWrapper {
    public static final string SKYC_CALLOUT = 'SKYC Get Data';
    public static final string R = 'Red';
    public static final string O = 'Orange';
    public static final string B = 'Blue';
    public static final string G = 'Green';
    public static final decimal matchVal = 0.9;
    /*
* This method called by lws
*/
    @AuraEnabled
    public static void skycGetDataCallout(String ocaId, String ocaName, String ownerId) {
        TA_Country__c taCountry = GC_Utility.getCountrySettings();
        if(taCountry.GC_OCA_Enable_SKYC_Call__c){
            String checkExtAppId = new getExtAppId().getExternalApplicationID(ocaId);
            if(checkExtAppId != null && checkExtAppId != ''){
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
    }
    
    /*
* Created Future Method, to call SKYC getData API
*/
    @future (callout=true)
    public static void skycCalloutAsync(String ocaId, String ocaName, String ownerId) {
        String totalPercentage = '0';
        String fullName = '';
        String fullNameSKYC = '';
        String updatedFlag = '';
        Id ownerOCAId = null;
        Id idOwner = null;
        Decimal threshold = 60;
        Decimal matchingPercentage = 0;
        
        List<Online_Credit_Application_Owner__c> ocaOwnersInfo = new List<Online_Credit_Application_Owner__c>();
        List<Online_Credit_Application_Owner__c> ocaOwners = [SELECT Id, First_Name__c, Middle_Name__c, Last_Name__c, Business_Name__c, Co_Applicant_Type__c, Online_Credit_Application__c FROM Online_Credit_Application_Owner__c WHERE Online_Credit_Application__c =:ocaId WITH USER_MODE];
        
        /* Making callout from here */
        List<GC_OCA_SKYC_getDataResponseWrapper> getDataCallSKYC = new makeCall().makeCallSKYC(ocaId, ocaName, ownerId);
        
        /* START: Fuzzy match flag logic & update record */
        for(Online_Credit_Application_Owner__c ocaOwner: ocaOwners){
            idOwner = ocaOwner.Id;
            ownerOCAId = ocaOwner.Online_Credit_Application__c;
            String fullNameIndividual = ocaOwner.First_Name__c + ' ' + ocaOwner.Last_Name__c;
            fullName = fullNameIndividual.toLowerCase();
            
            /* Making callout from here */
            //List<GC_OCA_SKYC_getDataResponseWrapper> getDataCallSKYC = new makeCall().makeCallSKYC(ocaId, ocaName, ownerId);
            
            List<GC_OCA_SKYC_getDataResponseWrapper.cls_naturalPeople> peoplesRes = getDataCallSKYC[0].ultimateOwnership.naturalPeople;
            for(GC_OCA_SKYC_getDataResponseWrapper.cls_naturalPeople peopleRes: peoplesRes) {
                String skycFullName = peopleRes.firstName + ' ' + peopleRes.lastName;
                fullNameSKYC = skycFullName.toLowerCase();    
                Decimal similarityPercent = GC_OCA_FuzzyMatchHelper.isFuzzyMatch(fullName, fullNameSKYC, threshold);
                Boolean conditionOne = similarityPercent > threshold;
                Boolean conditionTwo = similarityPercent > matchingPercentage;
                
                //system.debug('[#] condition <<< ' + conditionOne + ' & ' + conditionTwo);
                if(conditionOne && conditionTwo){
                    String skycTP = peopleRes.totalPercentage;
                    String formatPercentage = skycTP.replace('%', '');
                    totalPercentage = formatPercentage;
                    matchingPercentage = Decimal.valueOf(formatPercentage).setScale(0, RoundingMode.HALF_UP);
                }
            }
            Online_Credit_Application_Owner__c oOwner = new Online_Credit_Application_Owner__c(
            Id = ocaOwner.Id );
            if(totalPercentage != '0'){
                oOwner.SKYC_UBO__c = Decimal.valueOf(totalPercentage).setScale(0, RoundingMode.HALF_UP);
                /*Online_Credit_Application_Owner__c oOwner = new Online_Credit_Application_Owner__c(
                    Id = ocaOwner.Id,
                    SKYC_UBO__c = Decimal.valueOf(totalPercentage).setScale(0, RoundingMode.HALF_UP)
                );
                ocaOwnersInfo.add(oOwner);*/
                totalPercentage = '0';
            }else{
                oOwner.SKYC_UBO__c = null;
                totalPercentage = '0';
            }
            ocaOwnersInfo.add(oOwner);
        }
        /* END: Fuzzy match flag logic & update record */
        /* START: Lookup risk flag logic & update record */
        integer redFlag = 0;
        integer orangeFlag = 0;
        integer blueFlag = 0;
        integer greenFlag = 0;
        
        /* Making callout from here */
        //List<GC_OCA_SKYC_getDataResponseWrapper> getDataCallSKYCFlag = new makeCall().makeCallSKYC(ocaId, ocaName, ownerId);
        List<GC_OCA_SKYC_getDataResponseWrapper.cls_flagsToInvestigate> colourFlag = getDataCallSKYC[0].flagsToInvestigate;
        
        try{
            for(GC_OCA_SKYC_getDataResponseWrapper.cls_flagsToInvestigate flag : colourFlag){
                if(flag.colour == R){
                    redFlag += 1;
                }if(flag.colour == O){
                    orangeFlag += 1;
                }if(flag.colour == B){
                    blueFlag += 1;
                }if(flag.colour == G){
                    greenFlag += 1;
                }
            
            }
            if(redFlag > 0){
                updatedFlag = 'High Risk';
            }else if(orangeFlag > 0){
                updatedFlag = 'Medium Risk';
            }else if(blueFlag > 0){
                updatedFlag = 'Low Risk';
            }else if(greenFlag > 0){
                updatedFlag = 'Low Risk';
            }else{
                updatedFlag = 'Low Risk'; // if no risk flag found then set it to Low Risk
            }
            String updateOCAO = new ocaOwner().ocaOwnerUpdate(ocaOwnersInfo);
            string updateOCAD = new ocaDecision().ocaDecisionUpdate(ocaId, updatedFlag);
        }
        catch (Exception e) {
            updatedFlag = '';
            String updateOCAO = new ocaOwner().ocaOwnerUpdate(ocaOwnersInfo);
        	string updateOCAD = new ocaDecision().ocaDecisionUpdate(ocaId, updatedFlag);
        }
        /*for(GC_OCA_SKYC_getDataResponseWrapper.cls_flagsToInvestigate flag : colourFlag){
            if(flag.colour == R){
                redFlag += 1;
            }if(flag.colour == O){
                orangeFlag += 1;
            }if(flag.colour == B){
                blueFlag += 1;
            }if(flag.colour == G){
                greenFlag += 1;
            }
            
        }
        if(redFlag > 0){
            updatedFlag = 'High Risk';
        }else if(orangeFlag > 0){
            updatedFlag = 'Medium Risk';
        }else if(blueFlag > 0){
            updatedFlag = 'Low Risk';
        }else if(greenFlag > 0){
            updatedFlag = 'Low Risk';
        }else{
            updatedFlag = '';
        }
        
        String updateOCAO = new ocaOwner().ocaOwnerUpdate(ocaOwnersInfo);
        string updateOCAD = new ocaDecision().ocaDecisionUpdate(ocaId, updatedFlag);*/
        /* END: Lookup risk flag logic & update record */
    }
    // Trampoline to "bounce" up into "with sharing" context
    private without sharing class makeCall {
        private List<GC_OCA_SKYC_getDataResponseWrapper> makeCallSKYC(String ocaId, String ocaName, String ownerId){
            List<GC_OCA_SKYC_getDataResponseWrapper> respWrap = null;
            String namedCred = 'callout:GISDataPower_FPDMiddleware_SKYC';  
            String addEnv = GP_Properties__c.getInstance('GC_CA_Web_CLEARID_DPENV').long_value__c; // used existing one
            String addUri = GP_Properties__c.getInstance('GC_OCA_Web_SKYC_getData_URL').long_value__c;
            String endpoint = namedCred + addEnv + addUri;
            
            OCA_Decision__c ocaDecision = [SELECT Id, OCA__r.Id, ExternalApplicationID__c FROM OCA_Decision__c WHERE OCA__r.Id =:ocaId WITH SYSTEM_MODE LIMIT 1];
            String extAppId = ocaDecision.ExternalApplicationID__c;
            
            /* Creating request */
            HttpRequest req = new HttpRequest();
            req.setMethod('POST');
            req.setEndpoint(endpoint);
            req.setHeader('Content-Type', 'application/json');
            req.setTimeout(120000); 
            req.setBody(getDataSKYCallBody(ocaId,ocaName,ownerId,extAppId));
            
            //Initialize HTTP
            Http http1 = new Http();
            HttpResponse res = new HttpResponse();
            
            try {
                res = http1.send(req);
                if(res.getStatusCode() == 200){
                    String jsonStr= '[' + res.getBody() + ']';
                    //String jsonStr= res.getBody();
                    jsonStr = jsonStr.replaceAll('NEED_MAPPING', '0');
                    respWrap = (List<GC_OCA_SKYC_getDataResponseWrapper>) System.JSON.deserialize(jsonStr, List<GC_OCA_SKYC_getDataResponseWrapper>.class);
                }
                
            }catch (System.CalloutException e){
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
    
    // Trampoline to "bounce" up into "with sharing" context
    private without sharing class ocaDecision{
        private string ocaDecisionUpdate(String ocaId, String flag){
            OCA_Decision__c ocaDecision = [SELECT Id, OCA__r.Id, SKYC_Risk_Flag__c FROM OCA_Decision__c WHERE OCA__r.Id = :ocaId WITH SYSTEM_MODE LIMIT 1];
            ocaDecision.SKYC_Risk_Flag__c = flag;
            Database.update(ocaDecision, AccessLevel.SYSTEM_MODE);
            return null;
        }
    }
    
    // Trampoline to "bounce" up into "with sharing" context
    private without sharing class getExtAppId{
        private string getExternalApplicationID(String ocaId){
            OCA_Decision__c ocaDecision = [SELECT Id, OCA__r.Id, ExternalApplicationID__c FROM OCA_Decision__c WHERE OCA__r.Id = :ocaId WITH SYSTEM_MODE LIMIT 1];
            String idExtApp = ocaDecision.ExternalApplicationID__c;
            return idExtApp;
        }
    }
    
    // Trampoline to "bounce" up into "with sharing" context
    private without sharing class ocaOwner{
        private string ocaOwnerUpdate(List<Online_Credit_Application_Owner__c> ocaOwnersDetails){
            system.debug('[#] ocaOwnersDetails <<< ' + ocaOwnersDetails);
            List<Online_Credit_Application_Owner__c> ocaoList = new List<Online_Credit_Application_Owner__c>();
            for(Online_Credit_Application_Owner__c ocaoUpdates: ocaOwnersDetails){
                Online_Credit_Application_Owner__c updateOwnerRecord = [SELECT Id, SKYC_UBO__c FROM Online_Credit_Application_Owner__c WHERE Id =: ocaoUpdates.Id WITH SYSTEM_MODE LIMIT 1];
                updateOwnerRecord.SKYC_UBO__c = ocaoUpdates.SKYC_UBO__c;
                ocaoList.add(updateOwnerRecord);
            }
            //system.debug('[#] ocaoList <<< ' + ocaoList);
            
            Database.update(ocaoList, AccessLevel.SYSTEM_MODE);
            return null;
        }
    }    
    /* Mapping values to request param */
    private static String getDataSKYCallBody(String ocaId, String ocaName, String ownerId, String extAppId){
        Online_Credit_Application__c ocaData = [SELECT Id, Federal_Tax_ID_Number__c, Account__r.Account_AR_State__c FROM Online_Credit_Application__c WHERE Id =:ocaId WITH USER_MODE];
        
        GC_OCA_SKYC_getDataRequestWrapper wrapper = new GC_OCA_SKYC_getDataRequestWrapper();
        wrapper.transactionId = ocaName; // OCA-00001234
        wrapper.applicationId = extAppId; // 4927-8225-7470-8011
        
        return JSON.serialize(wrapper);
    }
    /* This wrapper is for request */
    private class GC_OCA_SKYC_getDataRequestWrapper{
        public String transactionId{get;set;}
        public String applicationId{get;set;}
    }
    
    public class WrapperObject{
        public String firstName { get; set; }
        public String middleName { get; set; }
        public String lastName { get; set; }
        
        public WrapperObject(String firstName, String middleName, String lastName){
            this.firstName = firstName;
            this.middleName = middleName;
            this.lastName = lastName;
        }
    }
}