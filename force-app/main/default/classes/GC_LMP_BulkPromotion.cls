// Run Batch
// This Apex Class was based on GC_LMP_BulkAccrualProcessBatch

// Created in March 2025 by Khali A. Crawford for User Story 61152 Manual Uploads for Promotions Flow Creation and Process

public class GC_LMP_BulkPromotion implements Database.Batchable<SObject>, Schedulable {
    // Map<String, Object> promotionId = new Map<String, Object>();

    string promotionId;

    // Accept in the Promotion ID when the batch class is invoked
    public GC_LMP_BulkPromotion(string promotionId) {
        this.promotionId = promotionId;
    }
    
    public Database.QueryLocator start(Database.BatchableContext BC) {
        // Run query to grab for information on Transaction Journals needed for this batch
        return Database.getQueryLocator('select id, MemberId, Source__c, LoyaltyProgramId,CurrencyIsoCode, LoyaltyProgram.Name, ActivityDate, JournalTypeId, JournalType.Name, JournalSubTypeId, JournalSubType.Name, Status, TransactionAmount, PromotionId from TransactionJournal where Status = \'Pending\' and JournalType.Name = \'Accrual\' and JournalSubtype.Name = \'Promotion Adjustment\'  and PromotionId =\''+  promotionId+'\' WITH USER_MODE order by MemberId, ActivityDate');
    }
    
    public void execute(Database.BatchableContext BC, List<TransactionJournal> journalList) {
        //Loop through Transaction Journals to find a unique list of related Program Member IDs
        

        // Create the new parameter, flowInputs,
        Map<String, Object> flowInputs = new Map<String, Object>{'journalList' => journalList};

        try{
            if(!Test.isRunningTest()){
                Flow.Interview flowInterview = Flow.Interview.createInterview('LMP_Manual_Promotion_Adjustment', flowInputs);
            	flowInterview.start();
            }
        } Catch (Exception e){
            System.debug('[DM] Exception on flow run');
        }
    }
    
    public void finish(Database.BatchableContext BC) {
        // Any post-processing logic
    }

    public void execute(SchedulableContext SC) {
        GC_LMP_BulkPromotion btch = new GC_LMP_BulkPromotion(promotionId);
    database.executeBatch(btch,150);
    }
}