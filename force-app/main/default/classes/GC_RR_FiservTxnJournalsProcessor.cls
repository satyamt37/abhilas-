public with sharing class GC_RR_FiservTxnJournalsProcessor {
    @InvocableMethod(label='Transactions Processor with Trans Code' description='Creates the journal from transaction history based on found Tran Code metadata values')
    public static void filterRecords(List<Transaction_History__c> transactions) { 
        //Query the transaction with user mode
        Set<Id> transactionIds = new Set<Id>();
        for(Transaction_History__c tran : transactions) {
            transactionIds.add(tran.Id);
        }
        List<Transaction_History__c> transactionList = [SELECT Id, Name, Processing_Date__c, Account__c, Transacting_Dealer_Number_TSYS__c,
                                                        Transaction_Code__c, Original_Amount_TSYS__c, CurrencyIsoCode FROM Transaction_History__c WHERE Id IN: transactionIds WITH USER_MODE];
        
        if(transactionList == null || transactionList.isEmpty()){
            throw new AuraHandledException('No data');
        }
        
        // Process to create the Transaction Journals from the received Transaction Histories
        List<Transaction_History__c> filteredTransactions = new List<Transaction_History__c>();
        Set<String> dealerLocations = new Set<String>();
        Set<String> countries = new Set<String>();

        // Collect Account IDs from the transactions
        Set<Id> accountIds = new Set<Id>();
        for (Transaction_History__c txn : transactionList) {
            accountIds.add(txn.Account__c);
        }

        // Query related Commercial Account records
        Map<Id, Account> accountMap = new Map<Id, Account>(
            [SELECT Id, Account_Classification_TSYS__c, Product_Type_TSYS__c, SOURCE__c, Country__c, RR_Loyalty_Account_ID__c, 
             RR_Loyalty_Account_ID__r.RR_CCID__c, RR_Loyalty_Account_ID__r.SOURCE__c, Block_Code_1__c, Block_Code_2__c  
             FROM Account 
             WHERE Id IN :accountIds WITH USER_MODE]
        );

        // Get the loyalty acount to commercial
        Set<Id> loyaltyAccountIds = new Set<Id>();
        for (Account acc : accountMap.values()) {
            if (acc.RR_Loyalty_Account_ID__c != null) {
                loyaltyAccountIds.add(acc.RR_Loyalty_Account_ID__c);
            }
        }

        // getting Loyalty Program member
        Map<Id, LoyaltyProgramMember> ltyPgmMemMap = new Map<Id, LoyaltyProgramMember>();
        List<LoyaltyProgramMember> ltyPgmMems = [SELECT Id, AccountId FROM LoyaltyProgramMember WHERE AccountId IN :loyaltyAccountIds WITH USER_MODE];
        for(LoyaltyProgramMember lpm : ltyPgmMems){
            ltyPgmMemMap.put(lpm.AccountId, lpm);
        }

		// fetch loyalty Program
		LoyaltyProgram ltyPgm = [SELECT Id, Name FROM LoyaltyProgram WHERE Name = 'Cat Vantage Rewards' WITH USER_MODE];

        // Filter logic: Classification = 'Corporate' && Product Type = 'Statement' or 'Invoice'
        for (Transaction_History__c txn : transactionList) {
            Account acc = accountMap.get(txn.Account__c);
            if (acc != null &&
                acc.Account_Classification_TSYS__c == 'Corporate' &&
                (acc.Product_Type_TSYS__c == 'Statement Bill' || acc.Product_Type_TSYS__c == 'Invoice Bill')) {

                filteredTransactions.add(txn);

                if (String.isNotBlank(acc.SOURCE__c)) {
                    countries.add(acc.SOURCE__c.right(2));
                    dealerLocations.add(txn.Transacting_Dealer_Number_TSYS__c);
                }
            }
        }

        Map <String, GC_RR_Fiserv_Tran_Code__mdt> tranCodeToMetadata = getFieldFilterMapping(countries);

        // Query the journal type and Journal subtype records based on the custom metadata values we received
        List<TransactionJournal> journalsToCreate = new List<TransactionJournal>();
        List<Transaction_History__c> txnToUpdate = new List<Transaction_History__c>();
        Set<String> journalTypeNames = new Set<String>();
        Set<String> journalSubTypeNames = new Set<String>();
       
        // Collect required Journal Type/Subtype names from metadata
        for (GC_RR_Fiserv_Tran_Code__mdt meta : tranCodeToMetadata.values()) {
            if (meta.JournalType__c != null){ 
				journalTypeNames.add(meta.JournalType__c);
            }
            if (meta.JournalSubType__c != null){
                journalSubTypeNames.add(meta.JournalSubType__c);
            }
        }

        Map<String, JournalType> journalTypeMap = new Map<String, JournalType>();
        for (JournalType jt : [SELECT Id, Name FROM JournalType WHERE Name IN :journalTypeNames WITH USER_MODE]){
            journalTypeMap.put(jt.Name, jt);
        }

        Map<String, JournalSubType> journalSubTypeMap = new Map<String, JournalSubType>();
        for (JournalSubType jt : [SELECT Id, Name FROM JournalSubType WHERE Name IN :journalSubTypeNames WITH USER_MODE]) {
            journalSubTypeMap.put(jt.Name, jt);
        }

        // Query the dealer location for code and name
        Map<String, Dealer_Location__c> locationsMap = new Map<String, Dealer_Location__c>();
        for (Dealer_Location__c loc : [SELECT Id, Name, Dealer_Code__c, Dealer_Name__c FROM Dealer_Location__c WHERE Name IN : dealerLocations WITH USER_MODE]) {
            locationsMap.put(loc.Name, loc);
        }
       
        for (Transaction_History__c txn : filteredTransactions) {
            Account acc = accountMap.get(txn.Account__c);
            GC_RR_Fiserv_Tran_Code__mdt txcMdt = tranCodeToMetadata.get(txn.Transaction_Code__c);
            if (txcMdt != null) {
            // Populate Transaction journal
                TransactionJournal journal = new TransactionJournal();
                    //Setting the time 05:01 AM Central in running user as default time such that the date doesn't rollover across the globe.
                    journal.ActivityDate = DateTime.newInstance(txn.Processing_Date__c , Time.newInstance(05, 01, 0, 0));//(postingDate , defaultCentralTimeToSet)
                    journal.CCID__c = acc.RR_Loyalty_Account_ID__r.RR_CCID__c;
                    journal.Cat_Card_Transaction_Number__c = txn.Id;
                    journal.CurrencyIsoCode = txn.CurrencyIsoCode;
                    journal.Dealer_Code__c = locationsMap.containsKey(txn.Transacting_Dealer_Number_TSYS__c) ? locationsMap.get(txn.Transacting_Dealer_Number_TSYS__c).Dealer_Code__c  : '';
                    journal.Dealer_Name__c = locationsMap.containsKey(txn.Transacting_Dealer_Number_TSYS__c) ? locationsMap.get(txn.Transacting_Dealer_Number_TSYS__c).Dealer_Name__c  : '';
                   	journal.JournalTypeId = journalTypeMap.containsKey(txcMdt.JournalType__c) ? journalTypeMap.get(txcMdt.JournalType__c).Id : null;
                    journal.JournalSubTypeId = journalSubTypeMap.containsKey(txcMdt.JournalSubType__c) ? journalSubTypeMap.get(txcMdt.JournalSubType__c).Id : null;
            		journal.LoyaltyProgramId = (ltyPgm != null) ? ltyPgm.Id : null;
                    journal.MemberId = ltyPgmMemMap.containsKey(acc.RR_Loyalty_Account_ID__c) ? ltyPgmMemMap.get(acc.RR_Loyalty_Account_ID__c).Id : null;
                    journal.Original_Transaction_Amount__c = Math.abs(txn.Original_Amount_TSYS__c);
                    journal.Source__c = acc.RR_Loyalty_Account_ID__r.SOURCE__c;
                    journal.Status = 'Pending';
                    journal.TransactionAmount = Math.abs(txn.Original_Amount_TSYS__c);
                    journal.Peg_Rate__c = 1;

                journalsToCreate.add(journal);

                //Populate the transaction history to update
                txn.LMP_Transaction_Journal_Upload__c = true;
                txnToUpdate.add(txn);
			} 
        }
        // Do Secure DML
        final GC_CVA_Utilities.SecureSave secureSave = new GC_CVA_Utilities.SecureSave(System.AccessLevel.SYSTEM_MODE);
        secureSave.DoInsert(journalsToCreate);
        secureSave.DoUpdate(txnToUpdate);
    }

    //Query the all Tran codes Custom metadata records for specific Country
    public static Map <String, GC_RR_Fiserv_Tran_Code__mdt> getFieldFilterMapping(Set<String> countries){
        Map <String, GC_RR_Fiserv_Tran_Code__mdt> fieldFilterMap = new Map <String, GC_RR_Fiserv_Tran_Code__mdt>();
        
        List<GC_RR_Fiserv_Tran_Code__mdt> records = [Select ID, Tran_Code__c, GC_RR_Countries_Config__r.Country__c, JournalType__c, JournalSubType__c, Source__c From GC_RR_Fiserv_Tran_Code__mdt WITH USER_MODE];

        for (GC_RR_Fiserv_Tran_Code__mdt rec : records) {
            String country = rec.GC_RR_Countries_Config__r.Country__c;
            if (countries.contains(country)) {
                fieldFilterMap.put(rec.Tran_Code__c,rec);
            }
        }
        /*
        for(GC_RR_Fiserv_Tran_Code__mdt customMetadataRecord : fieldFilterRecords){
            // It will collect duplicate records if multiple countries with same tran codes
            fieldFilterMap.put(customMetadataRecord.Tran_Code__c, customMetadataRecord);
        }
        */
        return fieldFilterMap; // Result: (Tran_Code__c, RecordDetails)
    }
    
}