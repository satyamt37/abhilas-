public with sharing class GC_LMP_FisvBulkAccrualProcessBatch implements Database.Batchable<SObject>, Schedulable, Database.Stateful {
    
    private Set<String> targetSources;
    
    // Variable to track orphan IDs across batches
    private List<Id> processedOrphanIds = new List<Id>();

    // Queries metadata and populates the targetSources variable.
    public GC_LMP_FisvBulkAccrualProcessBatch() {
        targetSources = new Set<String>();
        
        // Query the Custom Metadata
        for (GC_RR_Fiserv_BlockCode_countries__mdt setting : [
            SELECT Country_Code__c 
            FROM GC_RR_Fiserv_BlockCode_countries__mdt 
            WHERE Is_Enabled_For_Accrual_Batch__c = true
            WITH USER_MODE
        ]) {
            targetSources.add(setting.Country_Code__c + '_LTY');
        }
    }

    public Database.QueryLocator start(Database.BatchableContext BC) {
        String query = 'SELECT Id, MemberId, Source__c, LoyaltyProgramId, CurrencyIsoCode, LoyaltyProgram.Name, ' +
                       'ActivityDate, JournalTypeId, JournalType.Name, JournalSubTypeId, JournalSubType.Name, Status, ' +
                       'TransactionAmount, Cat_Card_Transaction_Number__c, Cat_Card_Transaction_Number__r.Account__c, ' +
                       'Cat_Card_Transaction_Number__r.Transacting_Dealer_Number_TSYS__c, Cat_Card_Transaction_Number__r.Transaction_Description_TSYS__c, ' +
                       'Cat_Card_Transaction_Number__r.Transacting_Dealer_Name_TSYS__c ' +
                       'FROM TransactionJournal ' +
                       'WHERE Source__c IN :targetSources AND Status = \'Pending\' ' +
                       'AND JournalType.Name = \'Accrual\' AND JournalSubtype.Name = \'Purchase Cat Card\' ' +
                       'WITH USER_MODE ORDER BY MemberId, ActivityDate';
        return Database.getQueryLocator(query);
    }
    
    public void execute(Database.BatchableContext BC, List<TransactionJournal> journalList) {
        
        // Split journals into two lists
        List<TransactionJournal> journalsForNormalProcessing = new List<TransactionJournal>();
        List<TransactionJournal> orphanJournals = new List<TransactionJournal>();
        
        for (TransactionJournal journal : journalList) {
            // Check for missing Transaction History link (Orphan check)
            if (journal.Cat_Card_Transaction_Number__c == null) {
                orphanJournals.add(journal);
            } else {
                journalsForNormalProcessing.add(journal);
            }
        }

        // --- Process "Normal" Journals ---
        if (!journalsForNormalProcessing.isEmpty()) {
            // Loop through Transaction Journals to find a unique list of related Program Member IDs
            Set<ID> memberIds = new Set<ID>();
            
            for (TransactionJournal journal : journalsForNormalProcessing) {
                memberIds.add(journal.MemberId);
            }
            
            // Pass the Journals to the class for filtration
            List<TransactionJournal> filteredJournals = GC_RR_FiservTransactionsProcessor.filterRecords(journalsForNormalProcessing, 'Accrual');
            
            // Flow Input Variable Formatting
            Map<String, Object> flowInputs = new Map<String, Object>{
                'filteredJournals' => filteredJournals
            };
            try{
                // Call Flow to run based on formatted flowInputs variable
                if(!Test.isRunningTest()){
                    Flow.Interview flowInterview = Flow.Interview.createInterview('GC_LMP_FISV_1_CatCard_Update_YTD', flowInputs);
                    flowInterview.start();
                }
            } Catch (Exception e){
                system.debug('Exception Occurred');
            }
        }

        // --- Process "Orphan" Journals ---
        if (!orphanJournals.isEmpty()) {
            // Add the IDs to our stateful list for the email
            for (TransactionJournal orphan : orphanJournals) {
                this.processedOrphanIds.add(orphan.Id);
            }
            processOrphanJournals(orphanJournals);
        }
    }
    
    // Add New Helper Method to handle 0-point logic
    private void processOrphanJournals(List<TransactionJournal> orphanJournals) {
        List<LoyaltyLedger> ledgersToInsert = new List<LoyaltyLedger>();
        
        for (TransactionJournal journal : orphanJournals) {
            // Change Status to 'Processed'
            journal.Status = 'Processed';
            
            // Create 0-point loyalty ledger
            LoyaltyLedger zeroPointLedger = new LoyaltyLedger();
            zeroPointLedger.LoyaltyProgramMemberId = journal.MemberId;
            zeroPointLedger.TransactionJournalId = journal.Id;
            zeroPointLedger.ActivityDate = journal.ActivityDate;
            zeroPointLedger.Points = 0;
            
            ledgersToInsert.add(zeroPointLedger);
        }
        
        try {
            if (!ledgersToInsert.isEmpty()) {
                insert ledgersToInsert;
            }
            update orphanJournals;
        } catch (DmlException e) {
            system.debug('Exception Occurred');
        }
    }

    public void finish(Database.BatchableContext BC) {
        
        // New Email Logic for Orphans
        if (!processedOrphanIds.isEmpty()) {
            Integer orphanCount = processedOrphanIds.size();
            // Format the list of IDs as a clean, comma-separated string
            String idListString = String.join(processedOrphanIds, ', ');
            
            String subject = System.Label.GC_LMP_Orphan_Journals_Email_Subject;
            
            String messageBody = String.format(
                '{0} journal(s) have been processed without proper Transaction History linkage. <br/><br/>' + 
                'Please review the following Transaction Journal IDs: <br/><pre>{1}</pre>', 
                new List<String>{
                    String.valueOf(orphanCount), 
                    idListString
                }
            );
            
            Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
            String[] toAddresses = new String[] {System.label.GC_RR_DeliveryGroupEmail};
            mail.setToAddresses(toAddresses);
            mail.setSubject(subject);
            mail.setHtmlBody(messageBody);
            Messaging.sendEmail(new Messaging.SingleEmailMessage[] { mail });
        }

        List<AggregateResult> journalList = [Select count(id) From TransactionJournal Where Status = 'Pending' And JournalSubtype.Name in ('Purchase Cat Card') And Source__c =:targetSources WITH USER_MODE];        
        
        if(Integer.valueOf(journalList[0].get('expr0')) > 0){
            Integer failureCount = 0;
            
            for (AggregateResult result : journalList) {
                failureCount += (Integer)result.get('expr0');
            }
            
            String messageBody = '<html><body><p>' + System.label.GC_LMP_BulkAccrual_Body2 + ' ' + failureCount +'</p> </body></html>';

            // Send an email 
            Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
            String[] toAddresses = new String[] {System.label.GC_RR_DeliveryGroupEmail};
            mail.setToAddresses(toAddresses);
            mail.setSubject(System.label.GC_LMP_FisvBulkAccrual_Subject);
            mail.setHtmlBody(messageBody);
            Messaging.sendEmail(new Messaging.SingleEmailMessage[] { mail });
        }
    }
    
    public void execute(SchedulableContext SC) {
        GC_LMP_FisvBulkAccrualProcessBatch btch = new GC_LMP_FisvBulkAccrualProcessBatch();
        database.executeBatch(btch,150);
    }
}