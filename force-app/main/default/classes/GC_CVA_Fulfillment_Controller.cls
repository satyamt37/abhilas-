public with sharing class GC_CVA_Fulfillment_Controller {
    @AuraEnabled
    public static AssetWrapper getAsset(Id assetId){
        assetId = String.escapeSingleQuotes(assetId);
            list<sobject> assetRec = AccessControllUtil.AccessCheck(assetId);
            if (assetRec.size() == 0){
                throw new AuraHandledException('Access denied'); 
            }
        try {
            asset__c asset = [SELECT Id, Account__r.name, Contract_Number__r.Name, Contract_Number__r.CVA_Status__c, Equipment_Configuration__c, Contract_Number__r.CVA_Dealer_Code__c,
                                Preventative_Maintenance__c, Model__c, SerialNumber__c, Product_Family__c, Description__c, Generation__c, Filter_Discount_Code__c,
                                (SELECT id, Interval_Sequence__c, Completed__c, Completion_Date__c from Preventative_Maintenances__r order by Interval_Sequence__c asc)
                                from Asset__c where Id =: assetRec[0].Id WITH USER_MODE];
            GC_CVA_Fulfillment_Controller.caseGetter cg = new GC_CVA_Fulfillment_Controller.caseGetter();
            AssetWrapper result = new AssetWrapper(asset.Account__r.Name, asset.Contract_Number__r.Name, asset.Contract_Number__r.CVA_Status__c,
                                                    asset.Preventative_Maintenance__c, asset.Model__c, asset.SerialNumber__c, asset.Product_Family__c, asset.generation__c,
                                                    asset.Equipment_Configuration__c, asset.Description__c, asset.Contract_Number__r.CVA_Dealer_Code__c, asset.Filter_Discount_Code__c);
            list<Preventative_Maintenance__c> pastPM = new list <Preventative_Maintenance__c>();
            list<Preventative_Maintenance__c> futurePM = new list <Preventative_Maintenance__c>();
            for (Preventative_Maintenance__c pm: asset.Preventative_Maintenances__r){
                PMWrapper p = new PMWrapper(integer.valueof(pm.Interval_Sequence__c), pm.Completion_Date__c, pm.Completed__c, pm.Id);
                if (pm.Completed__c == 'YES'){
                    result.pastPmList.add(p);
                }else{
                    result.futurePmList.add(p);
                }
            }
            if(result.futurePmList.size()>0){
                result.currentInterval = string.valueof(result.futurePmList[0].intervalSequence);
                String dealerCode = cg.getDealerCode(assetRec[0].Id, result.futurePmList[0].pmId);
                if(dealerCode != null) {
                    result.laborRateCode = dealerCode;
                }
            }

            system.debug('result = ' + result);
            return result;
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    
    //private class to grab the dealer code in system mode because customer users do not have access to the CaseAsset object
    private without sharing class caseGetter {
        private String getDealerCode(Id assetId, Id pmId) {
            List<CaseAssets__c> caseAsset = [SELECT Case__r.Dealer_Code__c FROM CaseAssets__c WHERE Asset__r.Id = :String.escapeSingleQuotes(assetId) AND Case__r.Preventative_Maintenance__c = :String.escapeSingleQuotes(pmId) WITH SYSTEM_MODE LIMIT 1];
            if(!caseAsset.isEmpty()) {
                return caseAsset[0].Case__r.Dealer_Code__c;
            } else {
                return null;
            }
        }
    }

    public class AssetWrapper {
        @AuraEnabled 
        public string accountName;
        @AuraEnabled
        public string contractNumber;
        @AuraEnabled
        public string cvaStatus;
        @AuraEnabled
        public string preventativeMaintenance;
        @AuraEnabled
        public string model;
        @AuraEnabled
        public string serialNumber;
        @AuraEnabled
        public string productFamily;
        @AuraEnabled
        public string description;
        @AuraEnabled
        public string generation;
        @AuraEnabled
        public string config;
        @AuraEnabled
        public string currentInterval;
        @AuraEnabled
        public string laborRateCode;
        @AuraEnabled
        public Decimal filterDiscountRate;
        @AuraEnabled
        public list<PMWrapper> futurePmList;
        @AuraEnabled
        public list<PMWrapper> pastPmList;
        public AssetWrapper(String accName, String conNumber, String status, String pm, String model, String serialNo, string family, string generation, string config, string description, String laborRate, Decimal filterDiscount) {
            this.accountName = accName;
            this.contractNumber = conNumber;
            this.cvaStatus = status;
            this.preventativeMaintenance = pm;
            this.model = model;
            this.serialNumber = serialNo;
            this.productFamily = family;
            this.description = description;
            this.config = config;
            this.generation = generation;
            this.laborRateCode = laborRate;
            this.filterDiscountRate = filterDiscount;
            this.futurePmList = new list<PMWrapper>();
            this.pastPmList = new list<PMWrapper>();

        }
    }
    public class PMWrapper {
        @AuraEnabled 
        public integer intervalSequence;
        @AuraEnabled 
        public date completionDate;
        @AuraEnabled 
        public string isComplete;
        @AuraEnabled 
        public Id pmId;
        public PMWrapper(integer interval, date completeDate, string completed, Id pmId) {
            this.intervalSequence = interval;
            this.completionDate = completeDate;
            this.isComplete = completed;
            this.pmId = pmId;
        }
    }
}