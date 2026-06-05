public with sharing class LEX_NewCaseAssetsController {
    
    public class error {
        @AuraEnabled public boolean hasError {get;set;}
        @AuraEnabled public string errorMessage {get;set;}
        
        public error(boolean hasErr, string msg) {
            hasError = hasErr;
            errorMessage = msg;
        }
    }
    
    @AuraEnabled
    public static error checkError(ID caseId) {
        Case currentCase = [select Id, Type, isClosed, AccountId from Case where Id =: caseId];
        List <CaseContract__c> CaseContractList = [select Contract__c from CaseContract__c where Case__c =:caseId];
        
        //check if contracts exist before proceeding, if none return error
        if(CaseContractList.isEmpty())
            return new error(true, system.label.Case_Asset_No_Contract_Associated);
        
        //check if case is closed exist before proceeding, if closed return error
        if(currentCase.isClosed == TRUE){
            return new error(true, system.label.CaseContract_Insert_Error);
        }
        
        //check if all assets are already added, if so return error
        List<string> contractIds = new List<string>();
        for (CaseContract__c a: CaseContractList){
            contractIds.add(a.Contract__c);
        }
        List<Asset__c> assetList = [select SerialNumber__c,Repo_Case_Open__c, Legal_Case_Open__c, Contract_Number__c, Contract_Number__r.Name,Disposition_Date__c 
                     from Asset__c where Contract_Number__c IN :contractIds order by Contract_Number__r.Name];
        
        List<CaseAssets__c> caseAssetList = [SELECT Asset__c from CaseAssets__c where Case__c =:caseId];
        
        
        if(!caseAssetList.isEmpty() && !assetList.isEmpty() && caseAssetList.size() == assetList.size()){
            return new error(true, system.label.Case_Asset_All_Asset_Added);
        }
        
        return new error(false,'');
    }
    
    @AuraEnabled
    public static List<Asset__c> getActiveCaseAssets(ID caseId) {
        List<Id> caIds=new List<Id>();
        List<Asset__c> ccActive = new List<Asset__c>();
        List<CaseAssets__c> caseAssetList = [SELECT Asset__c from CaseAssets__c where Case__c =:caseId];
        List <CaseContract__c> CaseContractList = [select Contract__c from CaseContract__c where Case__c =:caseId];
        
        List<string> contractIds = new List<string>();
        for (CaseContract__c a: CaseContractList){
            contractIds.add(a.Contract__c);
        }
        
        for(CaseAssets__c ca: caseAssetList){
            caIds.add(ca.Asset__c);
        }
        for(Asset__c a: [select Id,  Name, Legal_Case_Open__c, Repo_Case_Open__c, Contract_Number__c, Contract_Number__r.Name, Equipment_Type__c, SerialNumber__c, Model__c, Disposition_Date__c, Inventory_Date__c from Asset__c 
                            where Contract_Number__c IN :contractIds AND Id NOT IN :caIds order by Contract_Number__r.Name, Name]){
            if(a.Disposition_Date__c == null && a.Inventory_Date__c == null)
                ccActive.add(a);
        }
        return ccActive;
    }
    
    @AuraEnabled
    public static List<Asset__c> getInactiveCaseAssets(ID caseId) {
        List<Id> caIds=new List<Id>();
        List<Asset__c> ccInactive = new List<Asset__c>();
        List<CaseAssets__c> caseAssetList = [SELECT Asset__c from CaseAssets__c where Case__c =:caseId];
        List <CaseContract__c> CaseContractList = [select Contract__c from CaseContract__c where Case__c =:caseId];
        
        List<string> contractIds = new List<string>();
        for (CaseContract__c a: CaseContractList){
            contractIds.add(a.Contract__c);
        }
        
        for(CaseAssets__c ca: caseAssetList){
            caIds.add(ca.Asset__c);
        }
        for(Asset__c a: [select Id,  Name, Legal_Case_Open__c, Repo_Case_Open__c, Contract_Number__c, Contract_Number__r.Name, Equipment_Type__c, SerialNumber__c, Model__c, Disposition_Date__c, Inventory_Date__c from Asset__c 
                            where Contract_Number__c IN :contractIds AND Id NOT IN :caIds order by Contract_Number__r.Name, Name]){
            if(a.Disposition_Date__c != null || a.Inventory_Date__c != null)
                ccInactive.add(a);        
        }
        return ccInactive;
    }
    
    @AuraEnabled
    public static boolean SaveCaseAsset(List<Asset__c> selectedAssetList, ID caseId)
    {
        List<CaseAssets__c> insertList = new List<CaseAssets__c>();
        for (Asset__c a: selectedAssetList)
        {
            CaseAssets__c temp = new CaseAssets__c ();
            temp.Asset__c = a.Id;
            temp.Case__c = caseId;
            temp.Asset_Type__c = a.Equipment_Type__c;
            temp.Serial_Number__c = a.SerialNumber__c;
            temp.Model__c = a.Model__c;
            temp.Unique_Number__c = String.valueOf(temp.Case__c) + String.valueOf(temp.Asset__c);
            insertList.add(temp);
        }
        insert insertList;
        return true;
    }

}