public with sharing class LEX_NewCaseContractController {
    
    @AuraEnabled
    public static boolean isCaseClosed(ID caseId) {
        string status = [select Id, Status, isClosed, Type, RecordTypeId, AccountId, CaseNumber from Case where Id =: caseId].Status;
        return status == 'Closed';
    }
    
    @AuraEnabled
    public static List<Contract_c__c> getActiveCaseContracts(ID caseId) {
        RecordType collectionCCRt = [SELECT Id FROM RecordType WHERE DeveloperName = 'Collection_Contracts'].get(0);
        RecordType caseCCRt = [SELECT Id FROM RecordType WHERE DeveloperName = 'Case_Contracts'].get(0);
        RecordType collCaseRt = [SELECT Id FROM RecordType WHERE SObjectType ='Case' AND Name ='Collections'].get(0);
        
        string collCaseRecordtype = collCaseRt.Id;
        string ccRecordType = caseCCRt.Id;
        string collectionsCCRecordType = collectionCCRt.Id;
        Case currentCase = [select Id, isClosed, Type, RecordTypeId, AccountId, CaseNumber from Case where Id =: caseId];
        
        try{  
            List<contract_c__c> ccList = new List<contract_c__c>();
            List<Id> caseContractIds= new List<Id>(); 
            for(CaseContract__c cc : [SELECT Contract__c from CaseContract__c where Case__c =: caseId]){
                caseContractIds.add(cc.Contract__c);
            }
            if(String.valueof(currentCase.get('AccountId'))!=null){    
                for(Contract_c__c c: [Select Id, Repo_Case_Open__c, Default_Case_Open__c, Legal_Case_Open__c, Name, Account__r.Name,Contract_Status__c, RecordTypeId, Contract_Type__c,Default_Flag__c, Next_Due_Date__c, Balance_Remaining__c, Active_Assets__c, Repo_Flag__c, Total_Past_Due__c,Past_Due_Total__c, Mod_Flag__c, Collection_Case_Open__c,Reportable_Collection_Status__c from Contract_c__c where Account__c =:currentCase.AccountId AND Id NOT IN :caseContractIds order by Name]){
                    if(c.Active_Assets__c != null && c.Active_Assets__c > 0)
                        ccList.add(c);
                }
            }
            return ccList;
        }
        catch(Exception e){
            return new List<contract_c__c>();
        }
    }
    
    @AuraEnabled
    public static List<Contract_c__c> getInactiveCaseContracts(ID caseId) {
        RecordType collectionCCRt = [SELECT Id FROM RecordType WHERE DeveloperName = 'Collection_Contracts'].get(0);
        RecordType caseCCRt = [SELECT Id FROM RecordType WHERE DeveloperName = 'Case_Contracts'].get(0);
        RecordType collCaseRt = [SELECT Id FROM RecordType WHERE SObjectType ='Case' AND Name ='Collections'].get(0);
        
        string collCaseRecordtype = collCaseRt.Id;
        string ccRecordType = caseCCRt.Id;
        string collectionsCCRecordType = collectionCCRt.Id;
        Case currentCase = [select Id, isClosed, Type, RecordTypeId, AccountId, CaseNumber from Case where Id =: caseId];
        
        try{  
            List<contract_c__c> ccList = new List<contract_c__c>();
            List<Id> caseContractIds= new List<Id>(); 
            for(CaseContract__c cc : [SELECT Contract__c from CaseContract__c where Case__c =: caseId]){
                caseContractIds.add(cc.Contract__c);
            }
            if(String.valueof(currentCase.get('AccountId'))!=null){    
                for(Contract_c__c c: [Select Id, Repo_Case_Open__c, Default_Case_Open__c, Legal_Case_Open__c, Name, Account__r.Name,Contract_Status__c, RecordTypeId, RecordType.Name, Contract_Type__c,Default_Flag__c, Next_Due_Date__c, Balance_Remaining__c, Active_Assets__c, Repo_Flag__c, Total_Past_Due__c,Past_Due_Total__c, Mod_Flag__c, Collection_Case_Open__c,Reportable_Collection_Status__c from Contract_c__c where Account__c =:currentCase.AccountId AND Id NOT IN :caseContractIds order by Name]){
                    if(c.Active_Assets__c == null || c.Active_Assets__c == 0)
                        ccList.add(c);
                }
            }
            return ccList;
        }
        catch(Exception e){
            return new List<contract_c__c>();
        }
    }
    
    @AuraEnabled
    public static boolean SaveCaseContract(List<Contract_c__c> selectedCaseContracts, ID caseId) {
        RecordType collectionCCRt = [SELECT Id FROM RecordType WHERE DeveloperName = 'Collection_Contracts'].get(0);
        RecordType caseCCRt = [SELECT Id FROM RecordType WHERE DeveloperName = 'Case_Contracts'].get(0);
        RecordType collCaseRt = [SELECT Id FROM RecordType WHERE SObjectType ='Case' AND Name ='Collections'].get(0);
        
        string error;
        string collCaseRecordtype = collCaseRt.Id;
        string ccRecordType = caseCCRt.Id;
        string collectionsCCRecordType = collectionCCRt.Id;
        Case currentCase = [select Id, isClosed, Type, RecordTypeId, AccountId, CaseNumber from Case where Id =: caseId];
        
        Boolean collCaseOpen = FALSE;
        Boolean collCase = FALSE;
        List<Contract_c__c> contractsToUpdate = new List<Contract_c__c>();
        List<CaseContract__c> insertList = new List<CaseContract__c>();
        
        for (Contract_c__c a: selectedCaseContracts) {
            CaseContract__c temp = new CaseContract__c ();
            if(a.Collection_Case_Open__c == TRUE){
                collCaseOpen = TRUE;
            }
            //ALM 1500 - Required change to verify by case type
            if(currentCase.Type == 'Collections') {
                temp.RecordTypeId = collectionsCCRecordType;
                collCase = TRUE;
                a.Collection_Case_Open__c = TRUE;
                contractsToUpdate.add(a);                        
            }
            else{
                temp.RecordTypeId  = ccRecordType; 
            }
            if((collCaseOpen == TRUE && collCase == TRUE)){
                //ALM 1500 - Required change to verify by case type
                list<CaseContract__c> existingCases = [select Case__r.CaseNumber from CaseContract__c where Case__r.Type = 'Collections' and Contract__c IN: selectedCaseContracts];  
                if (existingCases != null && existingCases.size() == 1)
                {
                    error = system.label.Case_Contract_Seletcted_Contract_Added + ' ' + existingCases[0].Case__r.CaseNumber;
                }
                else{
                    error = system.label.Contract_Already_Added;
                }
                throw new AuraHandledException(error);
            }
            else{
                
                temp.Contract__c = a.Id;                    
                temp.Case__c = caseId;
                temp.Active_Assets__c = a.Active_Assets__c;
                temp.Next_Due_Date__c = a.Next_Due_Date__c;
                temp.Balance_Remaining__c = a.Balance_Remaining__c;
                temp.Total_Past_Due_Amount__c = a.Past_Due_Total__c;
                temp.Unique_Number__c = String.valueOf(temp.Contract__c)+String.valueOf(temp.Case__c);
                insertList.add(temp);
            }
        }
        
        if(!insertList.isEmpty() && insertList.size()>0){
            insert insertList;
            update contractsToUpdate;
            return true;
        }
        return false;
        
    }
}