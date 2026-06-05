/**
* @description       : Generate a new request to DWH whenever a record is getting created in CVA Dealers Offer Object for Product Build.
* The callout hits DWH system (thru middleware) and get the Response
* @author            : Maintainence Crew 
* @last modified on  : 02-09-2026
* @history           : US 71013
**/
public with sharing class GC_CVA_MW_ProdBuildRequest  {
   
    @InvocableMethod(label='GC_CVA_MW_ProdBuildRequest' description='method used to create records on DWH')
    
    public static void sendProdBuildreqtoFlow(List<Id> dealerOfferIds){
         Boolean isDuplicate = false;
         try{
             List<gc_CVA_Dealer_Default_Offer__c> newdealerOffers = [SELECT Id, Currency__c, Comments__c, Dealer_Preference_Profile__c,
                                                        Digital_Service__c, Filter_Discount_Code__c, Hours__c, Interval_Sequence__c, Labor_Rate_Code__c, Machine_Status__c,
                                                        Number_of_Inspections_To_Include__c, Name, PM_Description__c, Product_Group__c,
                                                        Starting_Interval_Position__c, Term__c, Type_of_Inspection__c FROM gc_CVA_Dealer_Default_Offer__c WHERE Id IN :dealerOfferIds WITH USER_MODE];    
                                                        
            List<gc_CVA_Dealer_Default_Offer__c> olddealerOffers = [SELECT Id, Currency__c, Comments__c, Dealer_Preference_Profile__c,
                                                        Digital_Service__c, Filter_Discount_Code__c, Hours__c, Interval_Sequence__c, Labor_Rate_Code__c, Machine_Status__c,
                                                        Number_of_Inspections_To_Include__c, Name, PM_Description__c, Product_Group__c,
                                                        Starting_Interval_Position__c, Term__c, Type_of_Inspection__c FROM gc_CVA_Dealer_Default_Offer__c WHERE Id NOT IN :dealerOfferIds WITH USER_MODE]; 
                                                        
            for(gc_CVA_Dealer_Default_Offer__c newdealerOff : newdealerOffers){
               
                for(gc_CVA_Dealer_Default_Offer__c olddealerOff : olddealerOffers){
                
                    if(newdealerOff.Currency__c == olddealerOff.Currency__c && newdealerOff.Digital_Service__c == olddealerOff.Digital_Service__c && newdealerOff.Filter_Discount_Code__c == olddealerOff.Filter_Discount_Code__c && newdealerOff.Hours__c == olddealerOff.Hours__c&&
                    newdealerOff.Interval_Sequence__c == olddealerOff.Interval_Sequence__c&& newdealerOff.Labor_Rate_Code__c == olddealerOff.Labor_Rate_Code__c && newdealerOff.Machine_Status__c == olddealerOff.Machine_Status__c && newdealerOff.Number_of_Inspections_To_Include__c == olddealerOff.Number_of_Inspections_To_Include__c &&
                    newdealerOff.PM_Description__c == olddealerOff.PM_Description__c && newdealerOff.Product_Group__c == olddealerOff.Product_Group__c && newdealerOff.Term__c == olddealerOff.Term__c && newdealerOff.Type_of_Inspection__c == olddealerOff.Type_of_Inspection__c ){
                        
                        isDuplicate  = true;
                        break;
                    }
                }
                if(!isDuplicate){
                    sendProdBuildReq(newdealerOff.Id);
                }
            }
        }catch(Exception e){
                System.debug(e.getMessage());
        }
    }
    @future(callout=true)
    public static void sendProdBuildReq(Id dealeroffId) {
    try{
        Id santizedRecordId = String.escapeSingleQuotes(dealeroffId);
        list<sobject> reqRecs = AccessControllUtil.AccessCheck(santizedRecordId);
                if (reqRecs.size() == 0) {
                    throw new AuraHandledException('Access denied');
                }
            gc_CVA_Dealer_Default_Offer__c dealerOff = [SELECT Id, Currency__c, Comments__c, Dealer_Preference_Profile__c,
                                                        Digital_Service__c, Filter_Discount_Code__c, Hours__c, Interval_Sequence__c, Labor_Rate_Code__c, Machine_Status__c,
                                                        Number_of_Inspections_To_Include__c, Name, PM_Description__c, Product_Group__c,
                                                        Starting_Interval_Position__c, Term__c, Type_of_Inspection__c FROM gc_CVA_Dealer_Default_Offer__c WHERE id =:reqRecs[0].Id WITH USER_MODE LIMIT 1];
            HTTPRequest req = new HTTPRequest();
            GC_CVA_MW_ProdBuildRequest.req reqObj = new GC_CVA_MW_ProdBuildRequest.req();
            reqObj.transactionId = dealerOff.Id;
            reqObj.term =dealerOff.Term__c;
            reqObj.productGroup = dealerOff.Product_Group__c;
            reqObj.hours = dealerOff.Hours__c;
            reqObj.machineStatus = dealerOff.Machine_Status__c;
            reqObj.pmDescription = dealerOff.PM_Description__c;
            reqObj.laborRateCode = dealerOff.Labor_Rate_Code__c;
            reqObj.digitalService = dealerOff.Digital_Service__c;
            reqObj.filterDiscountCode = dealerOff.Filter_Discount_Code__c;
            reqObj.intervalSequence = dealerOff.Interval_Sequence__c;
            reqObj.numOfInspectionsToInclude = dealerOff.Number_of_Inspections_To_Include__c;
            reqObj.typeOfInspection = dealerOff.Type_of_Inspection__c;
            reqObj.currencyCode = dealerOff.Currency__c;
            List<GC_CVA_ProductBuildDetails_DWH__mdt> prodBuildDetails = new List<GC_CVA_ProductBuildDetails_DWH__mdt>();
            prodBuildDetails = [select id, Value__c from GC_CVA_ProductBuildDetails_DWH__mdt where DeveloperName = 'ProductBuildDetails_DWH_ENV' WITH USER_MODE];
            reqObj.dwhInstance = prodBuildDetails [0].Value__c;
            String orgName = System.DomainParser.parse(URL.getOrgDomainURL()).getSandboxName();
            if(!String.isBlank(orgName)){
                reqObj.sourceSystem = orgName;
            }
            else{
                reqObj.sourceSystem = System.Label.GC_CVA_Source_System_Label;
            }
            //reqObj.sourceSystem = orgName;
            req.setMethod('POST');
            req.setTimeout(120000);
            req.setEndpoint('callout:GISDataPower_FPDMiddleware_Getcvaprodbuild');
            req.setBody(JSON.serialize(reqObj));
            req.setHeader('Content-Type','application/json');
            HTTP http = new HTTP();
            HTTPResponse response = http.send(req);
            String strResponse = response.getBody();
            if(response.getstatusCode() == 200 && response.getbody() != null){
                
                system.debug('strResponse --> ' +strResponse);
                
             }
             else {
                if(response.getbody() != null){
                    GC_CVA_MW_ProdBuildRequest.res resObj = (GC_CVA_MW_ProdBuildRequest.res)JSON.deserialize(strResponse, GC_CVA_MW_ProdBuildRequest.res.class);   
                    if(resObj!=null && resObj.errorText!=null){
              system.debug('resObj.errorText ' + resObj.errorText);
                    
            }
            Map<String, Object> resObjRaw = (Map<String, Object>) JSON.deserializeUntyped(strResponse);
            if(resObjRaw!=null && resObjRaw.containsKey('DatapowerError')){
              String errormsg = (String) resObjRaw.get('DatapowerError');
              system.debug('errormsg ' + errormsg);
            }
                }
            }
        }catch(Exception e){
                System.debug(e.getMessage());
        }
    } 
    
    
    
    public class req{
        public String transactionId;  
        public String term;  
        public String productGroup;  
        public String hours;  
        public String machineStatus;  
        public String pmDescription;  
        public String laborRateCode;  
        public String digitalService;  
        public String filterDiscountCode;  
        public String intervalSequence;  
        public String numOfInspectionsToInclude;
        public String typeOfInspection;
        public String currencyCode;
        public String dwhInstance;
        public String sourceSystem;
    }
    public class res{
        public String errorText;
        public String errorSeverity;
        
    }

}