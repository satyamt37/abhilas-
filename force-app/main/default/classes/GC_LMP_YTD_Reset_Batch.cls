public with sharing class GC_LMP_YTD_Reset_Batch implements Database.Batchable<sObject>, Schedulable{
    String cycleBatch;
    String currentYear = DateTime.Now().format('yyyy', 'America/Chicago');
    //Date currentDate = Date.valueOf('2025-01-01');//Date.valueOf(currentYear+'-01-01');
    Integer intYear = Integer.valueOf(currentYear);
    Integer batchSize = 200;

    public GC_LMP_YTD_Reset_Batch(String cycleBatch, Integer batchSize){
        this.cycleBatch = cycleBatch;
        this.batchSize = batchSize;
    }

    public Database.QueryLocator start(Database.BatchableContext bc){
        /* Manage 'Rewards Transaction' object fields for query */
        List<GC_RR_Countries_Config__mdt> getSource = [SELECT Source_Value__c FROM GC_RR_Countries_Config__mdt WHERE Batch_Run_Cycle__c = :cycleBatch WITH USER_MODE];
        List<String> sourceStringList = new List<String>();
        for(GC_RR_Countries_Config__mdt sourceValue : getSource) {
            sourceStringList.add(sourceValue.Source_Value__c);
        }
        //Testing Values
       // return Database.getQueryLocator([SELECT ID,RR_YTD_Points_Earned__c, RR_Previous_Year_Points_Earned__c, LoyaltyProgramMemberId__c FROM RR_Rewards_Points_Tracker__c WHERE PromotionId__c =: promotionId AND RR_YTD_Reset_Previous_Run__c != null AND CALENDAR_YEAR(RR_YTD_Reset_Previous_Run__c) <: intYear AND  Source__c IN :sourceStringList AND ID IN ('a66U90000004tSXIAY', 'a66U90000004tabIAA', 'a66U90000004tfRIAQ', 'a66U90000004tkHIAQ', 'a66U90000004vCbIAI') WITH USER_MODE]);
       return Database.getQueryLocator([SELECT ID,RR_YTD_Points_Earned__c, RR_Previous_Year_Points_Earned__c, LoyaltyProgramMemberId__c FROM RR_Rewards_Points_Tracker__c WHERE PromotionId__r.name = 'Purchase ECommerce Base Promotion' AND RR_YTD_Reset_Previous_Run__c != null AND CALENDAR_YEAR(RR_YTD_Reset_Previous_Run__c) <: intYear AND  Source__c IN :sourceStringList WITH USER_MODE]);
    }

    public void execute(Database.BatchableContext bc, List<RR_Rewards_Points_Tracker__c> trackerList){
        List<String> memberIdList = new List<String>();
        List<Account> ltyAccountList = new List<Account>();
        //Populate List of Member Records
        for(RR_Rewards_Points_Tracker__c trackerRecord : trackerList){
            memberIdList.add(trackerRecord.LoyaltyProgramMemberId__c);
        }
        //Program Member List will act as our Accounts to update
        Map<Id, LoyaltyProgramMember> memberList = new Map<Id, LoyaltyProgramMember>([SELECT Id, AccountId, Account.RR_Year_to_Date_Cat_Rewards_Earned__c,Account.RR_YTD_Reset_Last_Run__c FROM LoyaltyProgramMember WHERE Id IN :memberIdList WITH USER_MODE]);
        
        //Loop through Tracker Records to populate new values
        for(RR_Rewards_Points_Tracker__c trackerRecord : trackerList){
            //Grab Member Record
            LoyaltyProgramMember memberRecord = memberList.get(trackerRecord.LoyaltyProgramMemberId__c);
            Decimal ytdAmount = trackerRecord.RR_YTD_Points_Earned__c;//Store YTD Value before wiping
            //Populate New Tracker values
            trackerRecord.RR_YTD_Points_Earned__c = 0.00;
            trackerRecord.RR_Previous_Year_Points_Earned__c = ytdAmount;
            trackerRecord.RR_YTD_Reset_Previous_Run__c = Date.valueOf(DateTime.Now().format('yyyy-MM-dd', 'America/Chicago'));
            //Populate New Account Values
            Account ltyAccountRecord = new Account(
                Id = memberRecord.AccountId,
                RR_Year_to_Date_Cat_Rewards_Earned__c = 0.00,
                RR_Prev_Year_Cat_Rewards_Earned__c = ytdAmount,
                RR_YTD_Reset_Last_Run__c = currentYear
            );
            ltyAccountList.add(ltyAccountRecord);
        }

        //Secure Update on Tracker Records
        if(!trackerList.isEmpty() && Schema.SObjectType.RR_Rewards_Points_Tracker__c.isUpdateable()){
            SObjectAccessDecision securityTrackerDecision = Security.stripInaccessible(AccessType.UPDATABLE, trackerList);
            update securityTrackerDecision.getRecords();
        }
        //Secure Update on Loyalty Records
        if(!ltyAccountList.isEmpty() && Schema.SObjectType.RR_Rewards_Points_Tracker__c.isUpdateable()){
            SObjectAccessDecision securityLtyDecision = Security.stripInaccessible(AccessType.UPDATABLE, ltyAccountList);
            update securityLtyDecision.getRecords();
        }
    }

    public void finish(Database.BatchableContext bc){
        
    }

    //Schedule Method
    public void execute(SchedulableContext SC) {
		GC_LMP_YTD_Reset_Batch btch = new GC_LMP_YTD_Reset_Batch(cycleBatch,batchSize);
		database.executeBatch(btch,batchSize);
    }
}