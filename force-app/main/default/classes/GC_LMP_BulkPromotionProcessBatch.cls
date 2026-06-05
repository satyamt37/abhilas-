/*
Needed For Testing:
    => Create Capped Promotion Record
    => How will we determine Dealer Code for a given promotion, pass in through batch scheduling OR custom field on Promotion Record
    => For the demo, we are hardcoding the cap. Is a new field needed?
    => What is Journal Subtype for Promotions? Unique to Promotion or generic for Cat Card Accrual?
*/

//Run Batch
//GC_LMP_BulkPromotionProcessBatch btch = new GC_LMP_BulkPromotionProcessBatch('Ohio 2 Promotion','0lSU900000002t3MAA','B330',150);
//database.executeBatch(btch,150);

// 'Purchase Cat Card','Capped flow test multiple dealers','',150
// journalSubType,  promotionName, dealerCode, batchSize


//Schedule Batch
//System.schedule('LMP Promotion Batch [Promo Name]', '0 0 0 0 * ? *', new GC_LMP_BulkPromotionProcessBatch('','',150));
public with sharing class GC_LMP_BulkPromotionProcessBatch implements Database.Batchable<SObject>, Schedulable {
    //'Ohio Cat 2% Promotion' -> Record Name
    //'LMP_Promo_Ohio_Cat_2_Promotion' -> Flow Name
    //'Ohio 2% Promotion' -> Value Passed to the batch
    String journalStatus = 'Pending';
    String journalType = 'Accrual';
    String journalSubType;
    String promotionName;
    String flowName;
    String dealerCode;
    List<String> dealerCodeList;
    Integer batchSize;
    Promotion promoRecord;
    String uncappedFlow = 'LMP_Uncapped_Promo';
    String cappedFlow = 'LMP_Capped_Promo';
    
    public GC_LMP_BulkPromotionProcessBatch(String journalSubType, String promotionName, String dealerCode, Integer batchSize){
        this.journalSubType = journalSubType;
        this.promotionName = promotionName;
        /*
        //Query Promotion Record Based on promotion name
        //Get List Dealer Code from custom field
        //Get Activtiy date range from fields
        */
        //this.promoRecord = [SELECT id, startDate, endDate FROM Promotion WHERE Name =: promotionName WITH USER_MODE LIMIT 1];
        this.promoRecord = [SELECT id, startDate, endDate, Dealer_Code__c, Promotion_Limit_Type__c, Promotion_Cap__c FROM Promotion WHERE Name =: promotionName WITH USER_MODE LIMIT 1];
        this.batchSize = batchSize;
        //this.dealerCode = dealerCode;
        this.dealerCodeList = this.promoRecord.Dealer_Code__c.replaceAll(' ','').split(',');
        string strippedPromoName = promotionName.replaceAll(' ','_');
        }

    public Database.QueryLocator start(Database.BatchableContext BC) {
        return Database.getQueryLocator([SELECT id, MemberId, Source__c, LoyaltyProgramId,CurrencyIsoCode, LoyaltyProgram.Name,
        ActivityDate, JournalTypeId, JournalType.Name, JournalSubTypeId, JournalSubType.Name, Status, TransactionAmount
        FROM TransactionJournal 
        WHERE Status =: journalStatus 
        AND JournalType.Name =: journalType 
        AND JournalSubtype.Name =: journalSubType 
        AND Dealer_Code__c In :dealerCodeList 
        AND Dealer_Code__c != null
        AND ActivityDate >=: promoRecord.startDate 
        AND ActivityDate <=: promoRecord.endDate 
        ORDER BY MemberId, ActivityDate]);
    }
    
    public void execute(Database.BatchableContext BC, List<TransactionJournal> journalList) {
        //Loop through Transaction Journals to find a unique list of related Program Member IDs
        Set<LoyaltyProgramMember> memberRecords = new Set<LoyaltyProgramMember>();
        Set<Id> memberIds = new Set<Id>();
        for (TransactionJournal journal : journalList) {
            LoyaltyProgramMember memberRecord = new LoyaltyProgramMember();
            memberRecord.id = journal.MemberId;
            memberRecords.add(memberRecord);
            memberIds.add(journal.MemberId);
        }
        Map<String, Object> flowInputs = new Map<String, Object>();
        
       if(this.promoRecord.Promotion_Limit_Type__c == 'Capped'){

           Decimal promoCap = 0;
           if(this.promoRecord.Promotion_Cap__c != null){
               promoCap = Decimal.valueOf(this.promoRecord.Promotion_Cap__c);
           }

            //Grab Points Tracker List tied to any Members with a new Transaction Journal, expecting 1 per member
           List<RR_Rewards_Points_Tracker__c> trackerList = [SELECT Id, RR_YTD_Points_Earned__c, PromotionId__c, LoyaltyProgramMemberId__c, 
           LoyaltyProgramMemberId__r.Account.Account_Country__c, RR_Lifetime_Points_Earned__c, RR_Previous_Year_Points_Earned__c  
           FROM RR_Rewards_Points_Tracker__c 
           WHERE LoyaltyProgramMemberId__c in :memberIds 
           AND PromotionId__c =: this.promoRecord.Id 
           WITH USER_MODE FOR UPDATE];
           
           //If any tracker records are missing for this promotion, indicate those members when sending to the flow
           Map<Id,RR_Rewards_Points_Tracker__c> memberIdToTracker = new Map<Id,RR_Rewards_Points_Tracker__c> ();
           List<Id> missingTrackerMembers = new List<Id>();
                    
           flowName = cappedFlow;

           //Flow Input Variable Formatting
           flowInputs.put('journalList',journalList);
           flowInputs.put('pointsTrackerList',trackerList);
           flowInputs.put('memberRecords',memberRecords);
           flowInputs.put('promotionId',this.promoRecord.Id);
           flowInputs.put('ThePromoCap',promoCap);
        }
        else if(this.promoRecord.Promotion_Limit_Type__c == 'Uncapped'){
            flowName = uncappedFlow;
            //Flow Input Variable Formatting
            flowInputs.put('journalList',journalList);
            flowInputs.put('memberRecords',memberRecords);
            flowInputs.put('promotionId',this.promoRecord.Id);
        }
       
        try{
            //Call Flow to run based on formatted flowInputs variable
            ////Promo Name 'Thompson 2% Promotion' => Flow Name 'LMP_Promo_Thompson_2_Promotion'
            Flow.Interview flowInterview = Flow.Interview.createInterview(flowName, flowInputs);
            flowInterview.start();

        } Catch (Exception e){
            System.debug('[DM] Exception on flow run');
        }
    }
    
    public void finish(Database.BatchableContext BC) {
        // Any post-processing logic
    }
    
    public void execute(SchedulableContext SC) {
		GC_LMP_BulkPromotionProcessBatch btch = new GC_LMP_BulkPromotionProcessBatch(
            this.journalSubType,
            this.promotionName,
            null,
            this.batchSize
        );
		database.executeBatch(btch,batchSize);
    }
}