/*<!--
- @author  CAT FI Perficient
- @date    10 SEP 2023
- @group 
-
- @description
- This class is used for gc_CVA_Account_Summary_View lwc component
- The class was set to without sharing until the Tech team work on Asset sharing for Customer users.
- @date 2 OCT 2023, Class is set to with sharing after the Asset sharing was worked on US 28374
- @log
- =======================================================================================
- Date            Developer                               Description       
- =======================================================================================
- 10 SEP 2023     CAT FI Perficient    		  Initial Creation 
-->*/

public with sharing class GC_CVA_Account_ViewController {
    @AuraEnabled
    public static accountContractAssetsWrapper getContractAssetInfo(boolean isActive, String accountId) {
        system.debug('accountId###'+ accountId);
        
        String queryLimit = 'LIMIT 1000';
        String activeStatus = isActive ? 'ACTIVE' : 'INACTIVE';
        String recordTypeDeveloperName = GC_CVA_Utilities.getSetting('Record Type', 'Contract', null);
        system.debug('q==> ' + 'select Id, Name, Payment_due_date_Account_Summary__c, CVA_Status__c, Active_Assets__c,RecordType.DeveloperName from Contract_c__c where CVA_Status__c = :activeStatus AND Account__c = \'' + String.escapeSingleQuotes(accountId) + '\'' + ' AND RecordType.DeveloperName = :recordTypeDeveloperName order By Payment_due_date_Account_Summary__c ASC nulls last, Name ASC nulls last ' + queryLimit);
        List<Contract_c__c> contracts = Database.query('select Id, Name, Payment_due_date_Account_Summary__c, CVA_Status__c, Active_Assets__c,RecordType.DeveloperName from Contract_c__c where CVA_Status__c = :activeStatus AND Account__c = \'' + String.escapeSingleQuotes(accountId) + '\'' + ' AND RecordType.DeveloperName = :recordTypeDeveloperName  WITH USER_MODE order By Payment_due_date_Account_Summary__c ASC nulls last, Name ASC nulls last ' + String.escapeSingleQuotes(queryLimit));       
        system.debug('contracts###'+ contracts);
        system.debug('contractSize'+contracts.size());
        Boolean noAssetData = false;
        
        if (contracts.size() > 100) {
            noAssetData = true; 
        }
         List<contractAssetsWrapper> contractAssets = new List<contractAssetsWrapper>();
        accountContractAssetsWrapper accountContractAssets = new accountContractAssetsWrapper();
        List<Asset__c> assets = [SELECT Id, SerialNumber__c, CVA_Years__c, Model__c, Description__c,CVA_Hours__c,Current_Hours__c, Contract_Number__c,
                                 (SELECT id, Interval_Sequence__c, Completed__c from Preventative_Maintenances__r order by Interval_Sequence__c asc)
                                 FROM Asset__c
                                 WHERE Contract_Number__c IN: contracts WITH USER_MODE] ;
        for(Asset__c asset: assets){
            if (asset.Contract_Number__c != null && !noAssetData ) {
                contractAssetsWrapper cw = new contractAssetsWrapper();
                cw.contractId = asset.Contract_Number__c;
                cw.serialNumber = asset.SerialNumber__c;
                cw.cvaYears = asset.CVA_Years__c;
                cw.model = asset.Model__c;
                cw.description = asset.Description__c;
                cw.cvaHours = asset.CVA_Hours__c;
                cw.currentHours = asset.Current_Hours__c;
                cw.assetId = asset.Id;
                list<PMWrapper> futurePmList=new list<PMWrapper>();
                list<PMWrapper> pastPmList=new list<PMWrapper>();
                for (Preventative_Maintenance__c pm: asset.Preventative_Maintenances__r){
                    PMWrapper p = new PMWrapper(integer.valueof(pm.Interval_Sequence__c));
                    if (pm.Completed__c == 'YES'){
                        pastPmList.add(p);
                    }else{
						futurePmList.add(p);
                    }
                }
				cw.pastPmList=pastPmList;
				cw.futurePmList=futurePmList;
                if(cw.futurePmList.size()>0){
                    cw.currentInterval = string.valueof(cw.futurePmList[0].intervalSequence);
                }
                else if (cw.pastPmList.size()!=0 || cw.futurePmList.size()!= 0){
                    cw.currentInterval = System.Label.GC_CVA_PM_Completed;
                }
                contractAssets.add(cw);
            }
        }                      
        if(!contractAssets.isEmpty()){
            accountContractAssets.accountId = accountId;
            accountContractAssets.contractAssets = contractAssets;
            system.debug('accountContractAssets###'+ accountContractAssets.contractAssets);
        }
        return accountContractAssets;
    }
    
    @AuraEnabled
    public static TA_Country__c getCountryDetails() { 
        User loggedInUser = GC_Utility.currentUser;
       	string country = loggedInUser.Portal_Country__c;
        
        return GC_Utility.getCountrySettings(country);  
        
    }
    
    public class contractAssetsWrapper{
        @AuraEnabled public String contractId;
        @AuraEnabled public String serialNumber;
        @AuraEnabled public String cvaYears;
        @AuraEnabled public String model;
        @AuraEnabled public String description;
        @AuraEnabled public Decimal cvaHours;
        @AuraEnabled public Decimal currentHours;
        @AuraEnabled public String assetId;
        @AuraEnabled public string currentInterval;
        @AuraEnabled public list<PMWrapper> futurePmList;
        @AuraEnabled public list<PMWrapper> pastPmList;
    }
    
        public class PMWrapper {
        @AuraEnabled 
        public integer intervalSequence;
        public PMWrapper(integer interval) {
            this.intervalSequence = interval;
        }
    }
    
    public class accountContractAssetsWrapper{
        @AuraEnabled public string accountId {get; set;}
        @AuraEnabled public List<contractAssetsWrapper> contractAssets {get; set;}
    }    

}