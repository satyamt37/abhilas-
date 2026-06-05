//Batch to roll up the Cat Card balances and Cat Credit balances to CVR account

public with sharing class GC_RR_SumUpBalanceToCVR_Batch implements Database.Batchable<SObject> {
    public Database.QueryLocator start(Database.BatchableContext bc) {
        return Database.getQueryLocator('Select Id, Name, RR_Total_Cat_Card_Rewards_Balance__c, RR_Total_Cat_Credits_Balance__c, RR_Year_to_Date_Cat_Rewards_Earned__c, RR_Prev_Year_Cat_Rewards_Earned__c, RR_Lifetime_Cat_Rewards_Earned__c From Account Where Account.RecordType.DeveloperName = \'Loyalty_Account_Type\' AND ID IN (\'001O200000pGigqIAC\',\'001O200000pGl4oIAC\',\'001O200000pGl4lIAC\',\'001Pi000063x95NIAQ\') With USER_MODE');
    }
    
    public void execute(Database.BatchableContext bc, List<Account> accountList) {
        //execute method
        //Collect LTY account ids
        Set<String> ltyIdSet = new Set<String>();
        Map<String,Account> ltyIdAccMap = new Map<String,Account>();
        for(Account acc :accountList){
            System.debug('Account Name = ' + acc.name);
            ltyIdSet.add(acc.Id);
            ltyIdAccMap.put(acc.Id,acc);
        }
        //Fetch Rewards Point Tracker data and transfer the data from Points tracker to CVR
        List<Promotion> promotion = [Select Id, Name From Promotion Where Name = 'Purchase ECommerce Base Promotion' With USER_MODE LIMIT 1];
        if(!promotion.isEmpty()){
            List<RR_Rewards_Points_Tracker__c> pointTrackerList = [Select Id, RR_YTD_Points_Earned__c, RR_Previous_Year_Points_Earned__c, RR_Lifetime_Points_Earned__c, LoyaltyProgramMemberId__r.AccountId From RR_Rewards_Points_Tracker__c Where PromotionId__c =: promotion[0].Id And LoyaltyProgramMemberId__r.AccountId In :ltyIdSet With USER_MODE];
            for(RR_Rewards_Points_Tracker__c lmpTracker :pointTrackerList){
                ltyIdAccMap.get(lmpTracker.LoyaltyProgramMemberId__r.AccountId).RR_Year_to_Date_Cat_Rewards_Earned__c = lmpTracker.RR_YTD_Points_Earned__c;
                ltyIdAccMap.get(lmpTracker.LoyaltyProgramMemberId__r.AccountId).RR_Prev_Year_Cat_Rewards_Earned__c = lmpTracker.RR_Previous_Year_Points_Earned__c;
                ltyIdAccMap.get(lmpTracker.LoyaltyProgramMemberId__r.AccountId).RR_Lifetime_Cat_Rewards_Earned__c  = lmpTracker.RR_Lifetime_Points_Earned__c;
            }
        }
       
        
        //Fetch all commercial accounts associated with LTY
        List<Account> commAccountList = [SELECT Id, Name, Rewards_Balance__c, RR_Loyalty_Account_ID__c, Account_Classification_TSYS__c, Product_Type_TSYS__c FROM Account where Account.RecordType.DeveloperName = 'Commercial_Account_Type' And Account_Classification_TSYS__c in ('Corporate') And Product_Type_TSYS__c in ('Statement Bill', 'Invoice Bill') And RR_Loyalty_Account_ID__c in: ltyIdSet With USER_MODE];
        Map<String,List<Account>> ltyIdCommAccMap = new Map<String,List<Account>>();
        for(Account acc :commAccountList){
            if(!ltyIdCommAccMap.containsKey(acc.RR_Loyalty_Account_ID__c)){
                ltyIdCommAccMap.put(acc.RR_Loyalty_Account_ID__c, new List<Account>());
            }
            ltyIdCommAccMap.get(acc.RR_Loyalty_Account_ID__c).add(acc);
        }
        
        //Iterate through ltyIdCommAccMap
        for (Id key : ltyIdCommAccMap.keySet()) {
            Decimal sumUpBalance = 0;
            List<Account> commAccList = ltyIdCommAccMap.get(key);
            for(Account acc :commAccList){
                sumUpBalance += acc.Rewards_Balance__c;
            }
            ltyIdAccMap.get(key).RR_Total_Cat_Card_Rewards_Balance__c = sumUpBalance;
        }
        
        //------------------------------------------------
        //Fetch all VPP associated with LTY
        List<Account> vppAccList = [SELECT Id, Name, VAN__c, Available_Amount__c, RR_Loyalty_Account_ID__c, GC_CA_Virtual_Account_Status__c, Account_Status__c, Credit_Type__c FROM Account Where RecordType.DeveloperName = 'Virtual_Account_Type' And GC_CA_Virtual_Account_Status__c = 'ACTIVE' And Account_Status__c = 'ACTIVE' And Credit_Type__c in ('Rewards','Misc. Prepaids','Milestone Credit') And VAN__c <> null And Available_Amount__c > 0 And RR_Loyalty_Account_ID__c in: ltyIdSet With USER_MODE];
        Map<String,List<Account>> ltyIdVppAccMap = new Map<String,List<Account>>();
        for(Account acc :vppAccList){
            System.debug('Virtual Account = ' + acc.Name + ', ' + acc.Available_Amount__c +', ' + acc.RR_Loyalty_Account_ID__c);
            if(!ltyIdVppAccMap.containsKey(acc.RR_Loyalty_Account_ID__c)){
                ltyIdVppAccMap.put(acc.RR_Loyalty_Account_ID__c, new List<Account>());
            }
            ltyIdVppAccMap.get(acc.RR_Loyalty_Account_ID__c).add(acc);
        }
        
        //Iterate through ltyIdVppAccMap
        for (Id key : ltyIdVppAccMap.keySet()) {
            Decimal sumUpBalance = 0;
            List<Account> commAccList = ltyIdVppAccMap.get(key);
            for(Account acc :commAccList){
                sumUpBalance += acc.Available_Amount__c;
            }
            System.debug('Iterated key = ' + key + ' For current balance = ' + sumUpBalance);
            //confirm mapping
            ltyIdAccMap.get(key).RR_Total_Cat_Credits_Balance__c = sumUpBalance;
        }
        
        //Fetch CPC associated with LTY
        List<Account> cpcAssLtyList = [SELECT Id, Name, CPC_Prepaid_Credit_Account_Balance__c, RR_Loyalty_Account_ID__c From Account Where RecordType.DeveloperName = 'Prepaid_Credit_Account_Type' And RR_Loyalty_Account_ID__c In :ltyIdSet With USER_MODE];
        for(Account acc :cpcAssLtyList){
            ltyIdAccMap.get(acc.RR_Loyalty_Account_ID__c).RR_Total_Cat_Credits_Balance__c = acc.CPC_Prepaid_Credit_Account_Balance__c;
        }
        
        //Update LTY accounts
        //update accountList;
        try{
            for(Account acc : accountList){
                System.debug('Updating ' + acc);
            }
            SObjectAccessDecision updateAccDetail = Security.stripInaccessible(AccessType.UPDATABLE, accountList);
            System.debug('Trying to update ' + updateAccDetail.getRecords());
            update updateAccDetail.getRecords();
        } Catch(Exception e){
            System.debug('Exception while updating LTY accounts');
        }
        
    }
    
    public void finish(Database.BatchableContext bc){
         system.debug('***End Time in Finish****'+system.now());
    }
}