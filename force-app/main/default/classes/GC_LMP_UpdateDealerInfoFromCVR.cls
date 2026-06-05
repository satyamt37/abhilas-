public with sharing class GC_LMP_UpdateDealerInfoFromCVR implements Database.Batchable<SObject>, Database.Stateful, Schedulable {
    Integer batchSize = 200;
    GC_RR_Countries_Config__mdt countyConfig;
    
    public void execute(SchedulableContext ctx){
        GC_LMP_UpdateDealerInfoFromCVR batch = new GC_LMP_UpdateDealerInfoFromCVR(this.batchSize);
        Database.executeBatch(batch, this.batchSize);
    }
    
    public GC_LMP_UpdateDealerInfoFromCVR(Integer batchSize){
        this.batchSize = batchSize;
        
    }
    
    public Database.QueryLocator start(Database.BatchableContext context) {
        Id prepaidRecordTypeId = AdminUtility.getAccountRecordTypeId('Prepaid_Credit_Account_Type');
        return Database.getQueryLocator([
           SELECT Id, RR_Loyalty_Account_ID__c, RR_Loyalty_Account_ID__r.Dealer_Code_del__c, RR_Loyalty_Account_ID__r.Dealer_Name__c, RR_Loyalty_Account_ID__r.DCN__c,Dealer_Code_del__c,Dealer_Name__c,DCN__c
           FROM Account
           WHERE RecordTypeId = :prepaidRecordTypeId
           AND Dealer_Code_del__c = NULL
           AND RR_Loyalty_Account_ID__c != NULL
           AND RR_Loyalty_Account_ID__r.Dealer_Code_del__c != NULL
           WITH USER_MODE
           ORDER By RR_Loyalty_Account_ID__c
        ]);
    }
    
    public void execute(Database.BatchableContext context, List<Account> cpcAccounts) {
        List<Account> accountsToUpdate = new List<Account>();
        Set<String> dealerCodesIds = new Set<String>();
        for (Account acc : cpcAccounts) {
                dealerCodesIds.add(acc.RR_Loyalty_Account_ID__r.Dealer_Code_del__c);
         } 
         Map<String,Dealer_Location__c> validDealerCodes = getRelatedDealerCodes(dealerCodesIds);
        
         for (Account acc : cpcAccounts) {
             if (validDealerCodes.containsKey(acc.RR_Loyalty_Account_ID__r.Dealer_Code_del__c)){
                  acc.Dealer_Code_del__c = acc.RR_Loyalty_Account_ID__r.Dealer_Code_del__c;
                  acc.Dealer_Name__c = acc.RR_Loyalty_Account_ID__r.Dealer_Name__c;
                  acc.DCN__c = acc.RR_Loyalty_Account_ID__r.DCN__c;
                  accountsToUpdate.add(acc);
                 
             }
               
         } 
        
       update as user accountsToUpdate;       
    }
    
    public void finish(Database.BatchableContext context) {
    }
     private Map<String,Dealer_Location__c> getRelatedDealerCodes(Set<String> dealerIds) {
     Map<String,Dealer_Location__c> relatedDealerCodes = new Map<String,Dealer_Location__c>();
   
        if (!dealerIds.isEmpty()) {
            List<Dealer_Location__c> validDealerCodes = [
                SELECT Name
                FROM Dealer_Location__c
                WHERE Name IN :dealerIds
                WITH USER_MODE
            ];
           
            for (Dealer_Location__c dlc : validDealerCodes) {
                if (!relatedDealerCodes.containsKey(dlc.Name)) {
                    relatedDealerCodes.put(dlc.Name,dlc);
                }
            }
        }
        return relatedDealerCodes;
    }
    
}