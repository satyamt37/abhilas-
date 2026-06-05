public with sharing class GC_LMP_QualifyingPointsAccrualBatch implements Database.Batchable<SObject>, Schedulable {
    
    public List<GC_RR_Countries_Config__mdt> countryConfig = [Select Id, Country__c, Loyalty_Source_Value__c, Qualifying_Points_Accrual_Zero_P__c From GC_RR_Countries_Config__mdt Where Qualifying_Points_Accrual__c = true WITH USER_MODE];
    
    public Database.QueryLocator start(Database.BatchableContext bc) {
        Set<String> journalSubTypes = new Set<String>{ 'Purchase Parts Services','Purchase Machines'};
            Set<String> targetSources = new Set<String>();
        for (GC_RR_Countries_Config__mdt config : this.countryConfig) {
            if (String.isNotBlank(config.Loyalty_Source_Value__c)) {
                targetSources.add(config.Loyalty_Source_Value__c);
            }
        }
        String query = 'SELECT Id, MemberId, Source__c, LoyaltyProgramId, CurrencyIsoCode, LoyaltyProgram.Name, Lty_Currency_Rewards_Eligible_Amt__c, Quantity, ' +
            'ActivityDate, JournalTypeId, JournalType.Name, JournalSubTypeId, JournalSubType.Name, Status, Peg_Rate__c, ' +
            'TYPEOF member WHEN LoyaltyProgramMember THEN Id, CurrencyIsoCode END,'+
            'TransactionAmount, Cat_Card_Transaction_Number__c, Cat_Card_Transaction_Number__r.Account__c, ' +
            'Cat_Card_Transaction_Number__r.Transacting_Dealer_Number_TSYS__c, Cat_Card_Transaction_Number__r.Transaction_Description_TSYS__c, ' +
            'Cat_Card_Transaction_Number__r.Transacting_Dealer_Name_TSYS__c ' +
            'FROM TransactionJournal ' +
            'WHERE Source__c IN :targetSources AND Status = \'Pending\' ' +
            'AND JournalSubType.Name IN :journalSubTypes ' + 
            'WITH USER_MODE ORDER BY MemberId Desc,Lty_Currency_Rewards_Eligible_Amt__c Desc,Quantity Desc';
        return Database.getQueryLocator(query);
    }
    
    public void execute(Database.BatchableContext bc, List<TransactionJournal> journalList) {
        
        
        Map<String, Boolean> countryToZeroPointsMap = new Map<String, Boolean>();
        
        for (GC_RR_Countries_Config__mdt config : countryConfig) {
            if (String.isNotBlank(config.Country__c)) {
                countryToZeroPointsMap.put(config.Loyalty_Source_Value__c , config.Qualifying_Points_Accrual_Zero_P__c);
            }
        }
        List<TransactionJournal> mismatchedCurrencyList = new List<TransactionJournal>();
        for (TransactionJournal tj : journalList) {
            if (tj.member != null && tj.member.CurrencyIsoCode != null) {
                if (tj.CurrencyIsoCode  != tj.member.CurrencyIsoCode) {
                    Boolean toZeroPoints = countryToZeroPointsMap.get(tj.Source__c);
                    if (tj.JournalSubType.Name == 'Purchase Parts Services' && toZeroPoints){
                        tj.TransactionAmount = 0;
                    }
                }
            }
            mismatchedCurrencyList.add(tj); 
        }
        //Flow Input Variable Formatting
        Map<String, Object> flowInputs = new Map<String, Object>{
            'journalList' => mismatchedCurrencyList
                };
                    
           
                    try{
                        //Call Flow to run based on formatted flowInputs variable
                        if(!Test.isRunningTest()){
                            Flow.Interview flowInterview = Flow.Interview.createInterview('GC_LMP_Qualifying_Points', flowInputs);
                            flowInterview.start();
                        }
                    } Catch (Exception e){
                        System.debug('Exception on flow run');
                    }
    }
    
    public void finish(Database.BatchableContext bc){
        List<GC_RR_Countries_Config__mdt> countryConfig = new List<GC_RR_Countries_Config__mdt>();
        countryConfig = [Select Id, Country__c, Loyalty_Source_Value__c From GC_RR_Countries_Config__mdt Where Qualifying_Points_Accrual__c = true WITH USER_MODE];    
        
        Set<String> targetSources = new Set<String>();
        for (GC_RR_Countries_Config__mdt config : countryConfig) {
            if (String.isNotBlank(config.Loyalty_Source_Value__c)) {
                targetSources.add(config.Loyalty_Source_Value__c);
            }
        }
        Set<String> journalSubTypes = new Set<String>{'Purchase Parts Services', 'Purchase Machines'};
            List<AggregateResult> journalList = [SELECT count(id) FROM TransactionJournal WHERE Status = 'Pending' And JournalSubtype.Name IN :journalSubTypes And Source__c IN :targetSources WITH USER_MODE];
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
        GC_LMP_QualifyingPointsAccrualBatch btch = new GC_LMP_QualifyingPointsAccrualBatch();
        database.executeBatch(btch,150);
    }
}