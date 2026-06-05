public with sharing class GC_CVA_StagingCostDetails  {
    @AuraEnabled
    public static String displayAccountCallout(Id stageId) {
        try {
            List<sobject> stagingRec = AccessControllUtil.AccessCheck(stageId);
            if (stagingRec.size() == 0){
                throw new AuraHandledException('Access denied');
            }
        CVA_EBS_Staging__c staging = [SELECT id,Current_Oracle_Price__c,Opportunity_Name__c, Customer_Price_Adjustment__c,CVA_Price_ID__c,Term__c,CVA_Hours__c,PM_Description__c,Digital_Service__c,
                                          Generation__c,Filter_Discount_Code__c, Starting_Interval_Position__c, Price_ID_Description__c, Labor_Rate_Code__c, Machine_Status__c,Model__c,Serial_Number__c,Equipment_Configuration__c, CVA_Price__c, 
                                          Customer_Price_Adjustment_Reason__c, Opportunity_Name__r.Renewal__c, Opportunity_Name__r.Renewal_Batch_Status__c
                                          FROM CVA_EBS_Staging__c WHERE id =:stageId WITH USER_MODE LIMIT 1];
        HTTPRequest req = new HTTPRequest();
        GC_CVA_StagingCostDetails.req reqObj = new GC_CVA_StagingCostDetails.req();
        String status = (staging.Machine_Status__c=='New') ? 'New' : 'Used';
        //reqObj.CVA_PROD_ID = staging.CVA_Price_ID__c; //Commented this line for US 88156 as it's no longer required.
        reqObj.CVA_TRM = (staging.Opportunity_Name__r.Renewal__c && staging.Opportunity_Name__r.Renewal_Batch_Status__c != null) ? '24' : String.valueOf(staging.Term__c * 12);
        system.debug('Renewal==> ' + staging.Opportunity_Name__r.Renewal__c + ' BStatus==> ' + staging.Opportunity_Name__r.Renewal_Batch_Status__c);
        system.debug('CVA_TRM==> ' + reqObj.CVA_TRM);
        reqObj.CVA_HRS =staging.CVA_Hours__c;
        reqObj.CVA_PROD_DESC = staging.Price_ID_Description__c; //Added this line for US 88156
        reqObj.START_INTVL_POSITION = staging.Starting_Interval_Position__c !=null ? staging.Starting_Interval_Position__c.replaceAll('[^0-9]','') : null; //Added this line for US 88156
        reqObj.LBR_RATE_CD = staging.Labor_Rate_Code__c; //Added this line for US 88156
        reqObj.FLT_DISC_RATE = staging.Filter_Discount_Code__c; //Added this line for US 88156
        //reqObj.PM_DESC = staging.PM_Description__c; //Commented this line for US 88156 as it's no longer required.
        reqObj.DGTL_SVC_TYP = staging.Digital_Service__c;
        reqObj.CVA_MCH_GEN = staging.Generation__c;
        reqObj.CVA_MCH_STAT = status;
        reqObj.CVA_MDL = staging.Model__c;
        reqObj.SN_PFX = staging.Serial_Number__c?.substring(0, 3).toUpperCase();
        reqObj.MCH_CNFG = staging.Equipment_Configuration__c;
        reqObj.STAGING_ID = staging.id;
        List<GC_CVA_StagingCostDetails_DWH__mdt> costReqDetails = new List<GC_CVA_StagingCostDetails_DWH__mdt>();
        costReqDetails = [select id, Value__c from GC_CVA_StagingCostDetails_DWH__mdt where DeveloperName = 'StagingCostDetails_DWH_ENV' WITH USER_MODE];
        //reqObj.ENV = costReqDetails[0].Value__c; //Renamed MW Tag on this line for US 88156.
        reqObj.DWH_INSTANCE = costReqDetails[0].Value__c; //Added this line for US 88156
        String orgName = System.DomainParser.parse(URL.getOrgDomainURL()).getSandboxName();
        if(!String.isBlank(orgName)){
            reqObj.SOURCE_SYSTEM = orgName;
        }
        else{
            reqObj.SOURCE_SYSTEM= System.Label.GC_CVA_Source_System_Label;
        }
        req.setMethod('POST');
        req.setEndpoint('callout:GISDataPower_FPDMiddleware_Getcvacostid');
        req.setBody(JSON.serialize(reqObj));
        req.setHeader('Content-Type','application/json');
        HTTP http = new HTTP();
        HTTPResponse response = http.send(req);
        Map<String, Object> stagingReasonDefaults = GC_CVA_CreateStagingObjects.getStagingReasonDefaults();
        
        String strResponse = response.getBody();
        system.debug('strResponse --> ' +strResponse);
        if(response.getstatusCode() == 200 && response.getbody() != null){
            GC_CVA_StagingCostDetails.res resObj =   (GC_CVA_StagingCostDetails.res)JSON.deserialize(strResponse, GC_CVA_StagingCostDetails.res.class);  
            if( resObj.errorText != null &&  resObj.errorText != '' ){
                return resObj.errorText; 
            }
            if(resObj.CVA_COST_ID==null){
                Map<String, Object> resObjRaw = (Map<String, Object>) JSON.deserializeUntyped(strResponse);
                if(resObjRaw!=null && resObjRaw.containsKey('DatapowerError')){
                    String errormsg = (String) resObjRaw.get('DatapowerError');
                    return 'DatapowerError: ' + errormsg;
                } else {
                    return 'Error';
                }
            }
            if(resObj.CVA_PRC_ID==null){
                Map<String, Object> resObjRaw = (Map<String, Object>) JSON.deserializeUntyped(strResponse);
                if(resObjRaw!=null && resObjRaw.containsKey('DatapowerError')){
                    String errormsg = (String) resObjRaw.get('DatapowerError');
                    return 'DatapowerError: ' + errormsg;
                } else {
                    return 'Error';
                }
            }
            CVA_EBS_Staging__c stagingRecord = new CVA_EBS_Staging__c(
                Id = staging.Id,
                CVA_Cost_ID__c = resObj.CVA_COST_ID,
                CVA_Price_ID__c = resObj.CVA_PRC_ID,  //Added this line for US 88156
                Cost_ID_Description__c = resObj.CVA_COST_DESC,
                Current_Oracle_Price__c = resObj.CVA_PRC_AMT != null ? integer.valueOf(resObj.CVA_PRC_AMT) : null,
                Customer_Price_Adjustment__c = staging.CVA_Price__c != null && resObj.CVA_PRC_AMT != null ? staging.CVA_Price__c - integer.valueOf(resObj.CVA_PRC_AMT) : null,
                Customer_Price_Adjustment_Reason__c = staging.Customer_Price_Adjustment__c != 0 ? (String) stagingReasonDefaults.get('customerPriceAdjustmentReason') : staging.Customer_Price_Adjustment_Reason__c
            );
            GC_CVA_Utilities.SecureSave ssv = new GC_CVA_Utilities.SecureSave();
            List<Database.SaveResult> updateResult = ssv.doUpdate(
                stagingRecord
            );
            return 'Success';
        } else {
            if(response.getbody() != null){
                GC_CVA_StagingCostDetails.res resObj = (GC_CVA_StagingCostDetails.res)JSON.deserialize(strResponse, GC_CVA_StagingCostDetails.res.class);   
                if(resObj!=null && resObj.errorText!=null){
                    system.debug('resObj.errorText ' + resObj.errorText);
                    return resObj.errorText;
                }
                Map<String, Object> resObjRaw = (Map<String, Object>) JSON.deserializeUntyped(strResponse);
                if(resObjRaw!=null && resObjRaw.containsKey('DatapowerError')){
                    String errormsg = (String) resObjRaw.get('DatapowerError');
                    return 'DatapowerError: ' + errormsg;
                }
            }
            return 'Error';
        }
        } catch(exception e) {
            return '';
        }
        
    }
    
    /*Method Name: searchSerialNo
    //Method Return Type: String
    //Created By: Anupam Shrivastava
    //Description: This method will return Model Number upon Serial Number search*/
    public static String searchSerialNo(String searchString) {
        try {
        GC_CVA_StagingCostDetails_DWH__mdt costReqDetails = [select id, Value__c from GC_CVA_StagingCostDetails_DWH__mdt where DeveloperName = 'StagingCostDetails_DWH_ENV' WITH USER_MODE];
        HTTPRequest req = new HTTPRequest();
        GC_CVA_StagingCostDetails.SearchSerialNumber reqObj = new GC_CVA_StagingCostDetails.SearchSerialNumber();
        reqObj.SN_PFX = searchString.substring(0,3);
        reqObj.IS_FOR_MDL = 'Y';
        reqObj.ENV = costReqDetails.Value__c;
        req.setMethod('POST');
        req.setEndpoint('callout:GISDataPower_FPDMiddleware_Getcvacostid');
        req.setBody(JSON.serialize(reqObj));
        req.setHeader('Content-Type','application/json');
        HTTP http = new HTTP();
        HTTPResponse response = http.send(req);
        Map<String, Object> stagingReasonDefaults = GC_CVA_CreateStagingObjects.getStagingReasonDefaults();
        
        String strResponse = response.getBody();
        if(response.getstatusCode() == 200 && response.getbody() != null){
            GC_CVA_StagingCostDetails.res resObj =   (GC_CVA_StagingCostDetails.res)JSON.deserialize(strResponse, GC_CVA_StagingCostDetails.res.class);  
                return resObj.CVA_MDL != null ? resObj.CVA_MDL : 'error';
            }
         else {
            return 'error';
        }}
        catch(exception e) {
            return 'error';
        }
    }
    
    public class req{
        //public String CVA_PROD_ID; //Commented this line for US 88156 as it's no longer required. 
        public String CVA_TRM;  
        public String CVA_HRS;  
        //public String PM_DESC;    //Commented this line for US 88156 as it's no longer required.
        public String DGTL_SVC_TYP; 
        public String CVA_MCH_GEN;  
        public String CVA_MCH_STAT; 
        public String CVA_MDL;  
        public String SN_PFX;   
        public String MCH_CNFG; 
        //public String ENV; //Renamed Tag this line for US 88156.
        public String DWH_INSTANCE; //Added this line for US 88156.
        public String STAGING_ID;
        public String CVA_PROD_DESC;
        public String START_INTVL_POSITION;
        public String LBR_RATE_CD;
        public String FLT_DISC_RATE;
        public String SOURCE_SYSTEM;
    }
    public class res{
        public String errorText;
        public String errorSeverity;
        public String CVA_COST_ID;  
        public String CVA_COST_DESC;    
        public String CVA_PRC_AMT;  
        public String CVA_MDL;
        public String CVA_PRC_ID; // Added this line for US 88156
    }
    
    public class SearchSerialNumber {
        public String SN_PFX;   //ZCF
        public String IS_FOR_MDL;   //Y
        public String ENV;  //FPDWP
        public SearchSerialNumber parse(String json){
            return (SearchSerialNumber) System.JSON.deserialize(json, SearchSerialNumber.class);
        }
    }
}