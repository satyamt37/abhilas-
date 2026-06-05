public with sharing class GC_LMP_FisvBulkReturnProcessBatch implements Database.Batchable<SObject>, Schedulable, Database.Stateful {
    private Set<String> targetSources;

    // Queries metadata and populates the targetSources variable.
    public GC_LMP_FisvBulkReturnProcessBatch() {
        targetSources = new Set<String>();
        
        // Query the Custom Metadata
        for (GC_RR_Fiserv_BlockCode_countries__mdt setting : [
            SELECT Country_Code__c 
            FROM GC_RR_Fiserv_BlockCode_countries__mdt 
            WHERE Is_Enabled_For_Return_Batch__c = true
            WITH USER_MODE
        ]) {
            targetSources.add(setting.Country_Code__c + '_LTY');
        }
    }

    public Database.QueryLocator start(Database.BatchableContext bc) {
        String query = 'SELECT Id, MemberId, Source__c, LoyaltyProgramId, CurrencyIsoCode, LoyaltyProgram.Name, ' +
                       'ActivityDate, JournalTypeId, JournalType.Name, JournalSubTypeId, JournalSubType.Name, Status, ' +
                       'TransactionAmount, Cat_Card_Transaction_Number__c, Cat_Card_Transaction_Number__r.Account__c, ' +
                       'Cat_Card_Transaction_Number__r.Transacting_Dealer_Number_TSYS__c, Cat_Card_Transaction_Number__r.Transaction_Description_TSYS__c, ' +
                       'Cat_Card_Transaction_Number__r.Transacting_Dealer_Name_TSYS__c ' +
                       'FROM TransactionJournal ' +
                       'WHERE Source__c IN :targetSources AND Status = \'Pending\' ' +
                       'AND JournalType.Name = \'Return\' AND JournalSubType.Name = \'Return Cat Card\' ' +
                       'WITH USER_MODE';
        return Database.getQueryLocator(query);
    }
    
    public void execute(Database.BatchableContext bc, List<TransactionJournal> journalList) {

        // Pass the Journals to the class for filteration
        List<TransactionJournal> filteredJournals = GC_RR_FiservTransactionsProcessor.filterRecords(journalList, 'Return');
        
        //Flow Input Variable Formatting
        Map<String, Object> flowInputs = new Map<String, Object>{
            'journalList' => filteredJournals
        };
        try{
            //Call Flow to run based on formatted flowInputs variable
            if(!Test.isRunningTest()){
                Flow.Interview flowInterview = Flow.Interview.createInterview('GC_LMP_FISV_1_CatCard_Return', flowInputs);
            	flowInterview.start();
            }
        } Catch (Exception e){
            System.debug('Exception on flow run');
        }
    }
    
    public void finish(Database.BatchableContext bc){
        List<AggregateResult> journalList = [SELECT count(id) FROM TransactionJournal WHERE Status = 'Pending' And JournalSubtype.Name IN ('Return Cat Card') And Source__c =: targetSources WITH USER_MODE];
        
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
            mail.setSubject(System.label.GC_LMP_FisvBulkReturn_Subject);
            mail.setHtmlBody(messageBody);
            Messaging.sendEmail(new Messaging.SingleEmailMessage[] { mail });
        }
    }
    
    public void execute(SchedulableContext SC) {
        GC_LMP_FisvBulkReturnProcessBatch btch = new GC_LMP_FisvBulkReturnProcessBatch();
        database.executeBatch(btch,150);
    }
}