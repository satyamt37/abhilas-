//Run Batch
//GC_LMP_BulkAccrualProcessBatch btch = new GC_LMP_BulkAccrualProcessBatch();
//database.executeBatch(btch,150);
public class GC_LMP_BulkAccrualProcessBatch implements Database.Batchable<SObject>, Schedulable {

    public Database.QueryLocator start(Database.BatchableContext BC) {
        return Database.getQueryLocator('select id, MemberId, Source__c, LoyaltyProgramId,CurrencyIsoCode, LoyaltyProgram.Name, ActivityDate, JournalTypeId, JournalType.Name, JournalSubTypeId, JournalSubType.Name, Status, TransactionAmount from TransactionJournal where Status = \'Pending\' and JournalType.Name = \'Accrual\' and JournalSubtype.Name = \'Purchase ECommerce\'  order by MemberId, ActivityDate');
    }
    
    public void execute(Database.BatchableContext BC, List<TransactionJournal> journalList) {
        //Loop through Transaction Journals to find a unique list of related Program Member IDs
        Set<ID> memberIds = new Set<ID>();
        for (TransactionJournal journal : journalList) {
            memberIds.add(journal.MemberId);
        }
        
        //Grab Points Tracker List tied to any Members with a new Transaction Journal, expecting 1 per member
        List<RR_Rewards_Points_Tracker__c> trackerList = [Select Id, LoyaltyProgramMemberId__r.source__c,RR_YTD_Points_Earned__c, PromotionId__c, LoyaltyProgramMemberId__c, LoyaltyProgramMemberId__r.Account.Account_Country__c, RR_Lifetime_Points_Earned__c, RR_Previous_Year_Points_Earned__c  from RR_Rewards_Points_Tracker__c where LoyaltyProgramMemberId__c in :memberIds AND PromotionId__r.Name = 'Purchase ECommerce Base Promotion' WITH USER_MODE FOR UPDATE];
        //Flow Input Variable Formatting
        Map<String, Object> flowInputs = new Map<String, Object>{
            'journalList' => journalList,
            'pointsTrackerList' => trackerList
        };
        try{
            //Call Flow to run based on formatted flowInputs variable
            ////Promo Name 'Thompson 2% Promotion' => Flow Name 'LMP_Promo_Thompson_2_Promotion'
            if(!Test.isRunningTest()){
                Flow.Interview flowInterview = Flow.Interview.createInterview('LMP_3_Ecommerce_Update_YTD', flowInputs);
            	flowInterview.start();
            }
        } Catch (Exception e){
            System.debug('[DM] Exception on flow run');
        }
    }
    
    public void finish(Database.BatchableContext BC) {
        // Any post-processing logic
        User currentUser = [Select Id, Contact.AccountId, contactId, Portal_Country__c From user Where id=: userInfo.getUserId() LIMIT 1];        
        //GC_RR_Countries_Config__mdt countryData = [Select Label, Country__c, LMP_Ecommerce_Max_Current_Year__c, LMP_Ecommerce_Max_Yearly_Points__c From GC_RR_Countries_Config__mdt Where Country__c =: currentUser.Portal_Country__c LIMIT 1];
        //final decimal yearly_Points = countryData.LMP_Ecommerce_Max_Yearly_Points__c;
        //Integer currentYear = Integer.valueOf(countryData.LMP_Ecommerce_Max_Current_Year__c);
        Integer currentYear = System.today().year();
        System.debug(System.today());
        
        List<AggregateResult> ltyLedgerList = [select LoyaltyProgramMemberId, LoyaltyProgramMember.MembershipNumber, sum(points) from LoyaltyLedger where CALENDAR_YEAR(convertTimezone(CreatedDate)) =: currentYear and eventType = 'Credit' AND
                                           (TransactionJournal.JournalType.Name = 'Manual Points Adjustment' OR (TransactionJournal.JournalType.Name in ('Accrual', 'Accrual Reversal') and TransactionJournal.JournalSubType.Name in ('Purchase ECommerce', 'Manual Adjustment'))) and points > 0 and LoyaltyProgramMemberId in 
                                         (select LoyaltyMemberId from LoyaltyMemberCurrency where DAY_ONLY(convertTimezone(LastAccrualProcessedDate)) >= LAST_N_DAYS:7) group by LoyaltyProgramMemberId, LoyaltyProgramMember.MembershipNumber having sum(points) > 450];
        String allLtyProgMemberId;
        if(!ltyLedgerList.isEmpty()){
            List<String> ltyMemberIdList = new List<String>();
            for (AggregateResult result : ltyLedgerList) {
                String ltyProgMembId = (String)result.get('LoyaltyProgramMemberId');
                ltyMemberIdList.add(ltyProgMembId);
            }
            allLtyProgMemberId = String.join(ltyMemberIdList,', ');
            
            // Send an email 
            /*Messaging.SingleEmailMessage ltymail = new Messaging.SingleEmailMessage();
            String[] toAddress = new String[] {'fpdvantagerewardsproductdeliveryGroup@cat.com'};
                ltymail.setToAddresses(toAddress);
            ltymail.setSubject(System.label.GC_LMP_BulkAccrual_Subject);
            ltymail.setPlainTextBody(System.label.GC_LMP_BulkAccrual_Body1 + allLtyProgMemberId);
            Messaging.sendEmail(new Messaging.SingleEmailMessage[] { ltymail });*/
        }
        
        List<AggregateResult> journalList = [Select count(id) From TransactionJournal Where Status = 'Pending' And JournalSubtype.Name in ('Purchase ECommerce')];
		
        if(Integer.valueOf(journalList[0].get('expr0')) > 0 || !ltyLedgerList.isEmpty()){
            Integer failureCount = 0;
            for (AggregateResult result : journalList) {
                failureCount += (Integer)result.get('expr0');
            }
            
            String messageBody = '<html><body><p>'+ System.label.GC_LMP_BulkAccrual_Body1 + ': ' + allLtyProgMemberId + '</p><br><p>' + System.label.GC_LMP_BulkAccrual_Body2 + ' ' + failureCount +'</p> </body></html>';

            // Send an email 
            Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
            String[] toAddresses = new String[] {'fpdvantagerewardsproductdeliveryGroup@cat.com'};
            mail.setToAddresses(toAddresses);
            mail.setSubject(System.label.GC_LMP_BulkAccrual_Subject);
            //mail.setPlainTextBody(System.label.GC_LMP_BulkAccrual_Body2 + failureCount);
            mail.setHtmlBody(messageBody);
            Messaging.sendEmail(new Messaging.SingleEmailMessage[] { mail });
        }
        
    }    
    public void execute(SchedulableContext SC) {
    GC_LMP_BulkAccrualProcessBatch btch = new GC_LMP_BulkAccrualProcessBatch();
    database.executeBatch(btch,150);
    }
}