public with sharing class LEX_TA_CP_FinanceConfigQuoteSettingCont {
    @Auraenabled
    public static List<TA_Quote_FinanceSetting__c>  getInitializationData(Id qsId){ 
        
        List<TA_Quote_FinanceSetting__c> ratesList = [select End_Term__c, Rate__c , Start_Term__c 
                                                      from TA_Quote_FinanceSetting__c 
                                                      where QuoteSetting__c =: qsID with security_enforced];
        if(!ratesList.isEmpty()){
            ratesList.sort();  
        }
        
        return ratesList;     
    }
    
    @Auraenabled
    public static string  getDatabaseField(Id qsId){ 
        
        TA_QuoteSetting__c quoteSetting = [select Id, Database_Field__c
                                           from TA_QuoteSetting__c 
                                           where Id =: qsId with security_enforced];             
        return quoteSetting.Database_Field__c;     
    }
    
    @Auraenabled
    public static ResponseWrapper setupValues(Id qsId){ 
        ResponseWrapper response = new ResponseWrapper();
        try{
            
            List<TA_Quote_FinanceSetting__c> qryList = [select End_Term__c, Rate__c , Start_Term__c 
                                                        from TA_Quote_FinanceSetting__c 
                                                        where QuoteSetting__c =: qsId with security_enforced];
            
            if(qryList == null || qryList.size() == 0)
            {
                List<TA_Quote_FinanceSetting__c> settingsToCeate = new List<TA_Quote_FinanceSetting__c>();
                for(Integer x = 0; x < 6; x ++) {
                    TA_Quote_FinanceSetting__c newQuoteFinanceSetting = new TA_Quote_FinanceSetting__c(QuoteSetting__c = qsId);
                    settingsToCeate.add(newQuoteFinanceSetting);
                } 
                
                //Option 1
              
                if(!settingsToCeate.isEmpty() && Schema.SObjectType.TA_Quote_FinanceSetting__c.isCreateable()){
                    SObjectAccessDecision securityDecision = Security.stripInaccessible(AccessType.CREATABLE, settingsToCeate);
                     insert securityDecision.getRecords();
                } 
                    
                 //Option 2   
                 /*   SObjectAccessDecision securityDecision = Security.stripInaccessible(AccessType.CREATABLE, settingsToCeate);
                    List<TA_Quote_FinanceSetting__c> settingsToCeateRec =  securityDecision.getRecords();
                    insert settingsToCeateRec;
                    */
                
                response.rateList = settingsToCeate;
            }
            else{
                qryList.sort();
                response.rateList = qryList;
            }
            response.isSuccess = true;  
        }
        catch(Exception ex){
            response.isSuccess = false;
            response.message = ex.getMessage();
        }  
        return response;   
    }
    
    @Auraenabled
    public static GC_Utility.DetailedResponse  checkCalculation(string machinePrice, string term, string qsId){ 
        GC_Utility.DetailedResponse response = new GC_Utility.DetailedResponse();
        try{  
            string calcCost = TA_Cls_calc_SuperTrump.calcFinanceConfig(Decimal.valueOf(machinePrice), term, qsId);
            response.message = calcCost;
            response.isSuccess = true;
        }
        catch(Exception ex){
            response.isSuccess = false; 
            response.message = ex.getMessage();
        }
        return response;
    }
    
    @Auraenabled
    public static GC_Utility.DetailedResponse saveConfig(List<TA_Quote_FinanceSetting__c> rateList){  
        GC_Utility.DetailedResponse response = new GC_Utility.DetailedResponse();
        try{
            /*
            SObjectAccessDecision securityDecision = Security.stripInaccessible(
                AccessType.UPDATABLE, rateList);
            List<TA_Quote_FinanceSetting__c> rateListRec =  securityDecision.getRecords();
            update rateListRec;
*/
            
             if(!rateList.isEmpty() && Schema.SObjectType.TA_Quote_FinanceSetting__c.isUpdateable()){
                    SObjectAccessDecision securityDecision = Security.stripInaccessible(AccessType.UPDATABLE, rateList);
                     update securityDecision.getRecords();
                } 
            response.isSuccess = true; 
        }
        catch(Exception ex){
            response.isSuccess = false; 
            response.message = ex.getMessage();
        }
        return response;
    }
    
    public class ResponseWrapper implements GC_Aattributeable{
        @Auraenabled
        public List<TA_Quote_FinanceSetting__c> rateList {get;set;}
        @Auraenabled
        public Boolean isSuccess {get;set;}
        @Auraenabled
        public string message {get;set;}
        
    }
}