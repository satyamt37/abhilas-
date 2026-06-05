public with sharing class GC_RR_TSYSTxnJournalsProcessor {

    @InvocableMethod(label='Create Journal from Configured Rules For TSYS' description='Creates the journal from transaction history based on configured rules for TSYS metadata values')
    public static void createTSYSTransactionJournals(List<Transaction_History__c> transactions){
        
        // Input validation
        if(transactions == null || transactions.isEmpty()) {
            return;
        }

        // Collect unique Source values from input transactions
        // Transaction Account Ids
        Set<Id> accIds = new Set<Id>();
        for(Transaction_History__c trnsHist : transactions) {
            if(trnsHist.Account__c != null) {
                accIds.add(trnsHist.Account__c);
            }
        }
        
        if(accIds.isEmpty()) {
            return;
        }

    // Query Commercial Accounts (both Corporate and Sub Account)
    Map<Id, Account> accMap = new Map<Id, Account>([
        SELECT Id, Account_Classification_TSYS__c, Source__c, RR_Loyalty_Account_ID__c, RR_CCID__c,
                Parent.RR_Loyalty_Account_ID__c, Parent.RR_CCID__c,
                RR_Loyalty_Account_ID__r.Source__c, Parent.RR_Loyalty_Account_ID__r.Source__c
        FROM Account 
        WHERE Id IN :accIds
        WITH USER_MODE
    ]);

        // Use input transactions directly instead of re-querying
        List<Transaction_History__c> transactionList = new List<Transaction_History__c>();
        for(Transaction_History__c txn : transactions) {
            if(txn.Account__c != null && txn.Processing_Date__c != null && txn.Original_Amount_TSYS__c != null) {
                transactionList.add(txn);
            }
        }    
        // Pre-query and lookup maps for JournalType, JournalSubType, and Dealer Location
        Set<String> journalTypes = new Set<String>();
        Set<String> journalSubTypes = new Set<String>();
        Set<String> dealerLocations = new Set<String>();
        Set<String> srcs = new Set<String>();

        for(Transaction_History__c trns : transactionList){
            Account txnAcc = accMap.get(trns.Account__c);
            if(txnAcc != null && String.isNotBlank(txnAcc.Source__c)) {
                srcs.add(txnAcc.Source__c);
                if(String.isNotBlank(trns.Transacting_Dealer_Number_TSYS__c)) {
                    dealerLocations.add(trns.Transacting_Dealer_Number_TSYS__c);
                }
            }
        }
        
        // Query metadata rules for the sources, ordered by sequence
        List<GC_RR_Fiserv_Tran_Code__mdt> metadataRules = [
            SELECT Id, Source__c, Tran_Code__c, Credit_Tran_Type_Code_TSYS__c, 
                   Tran_Category_Bill_Code_TSYS__c, Sequence_Number__c, JournalType__c, 
                   JournalSubType__c
            FROM GC_RR_Fiserv_Tran_Code__mdt
            WHERE Source__c IN :srcs
            WITH USER_MODE
            ORDER BY Sequence_Number__c ASC
        ];
        
        // both rule map and collect journal types
        Map<String, List<GC_RR_Fiserv_Tran_Code__mdt>> srcRuleMap = new Map<String, List<GC_RR_Fiserv_Tran_Code__mdt>>();
        for(GC_RR_Fiserv_Tran_Code__mdt rule : metadataRules) {
            if(!srcRuleMap.containsKey(rule.Source__c)) {
                srcRuleMap.put(rule.Source__c, new List<GC_RR_Fiserv_Tran_Code__mdt>());
            }
            srcRuleMap.get(rule.Source__c).add(rule);
            
            // Collect journal types and subtypes
            if(String.isNotBlank(rule.JournalType__c)) {
                journalTypes.add(rule.JournalType__c);
            }
            if(String.isNotBlank(rule.JournalSubType__c)) {
                journalSubTypes.add(rule.JournalSubType__c);
            }
        }        
        
        // lookup maps
        Map<String, Id> journalTypeMap = new Map<String, Id>();
        Map<String, Id> journalSubTypeMap = new Map<String, Id>();
        Map<String, Dealer_Location__c> dealerLocationMap = new Map<String, Dealer_Location__c>();
        
        // JournalType 
         for (JournalType journalType : [SELECT Id, Name FROM JournalType WHERE Name IN :journalTypes WITH USER_MODE]){
            journalTypeMap.put(journalType.Name, journalType.Id);
        }
        
        // JournalSubType   
        for (JournalSubType journalSubType : [SELECT Id, Name FROM JournalSubType WHERE Name IN :journalSubTypes WITH USER_MODE]){
            journalSubTypeMap.put(journalSubType.Name, journalSubType.Id);
        }
        
        // the Dealer Location code and name
        for(Dealer_Location__c dealerLoc : [SELECT Id, Name, Dealer_Code__c, Dealer_Name__c FROM Dealer_Location__c WHERE Name IN :dealerLocations WITH USER_MODE]) {
            dealerLocationMap.put(dealerLoc.Name, dealerLoc);
        }
        

        // Collect Loyalty Account IDs based on account classification
        Set<Id> loyaltyAccountIds = new Set<Id>();
        for(Account acc : accMap.values()) {
            if(acc.Account_Classification_TSYS__c == 'Corporate' && acc.RR_Loyalty_Account_ID__c != null) {
                loyaltyAccountIds.add(acc.RR_Loyalty_Account_ID__c);
            } else if(acc.Account_Classification_TSYS__c == 'Sub Account' && acc.Parent != null && acc.Parent.RR_Loyalty_Account_ID__c != null) {
                loyaltyAccountIds.add(acc.Parent.RR_Loyalty_Account_ID__c);
            }
        }

        // Loyalty Program
        LoyaltyProgram ltyPrgm = [SELECT Id FROM LoyaltyProgram WHERE Name = 'Cat Vantage Rewards' WITH USER_MODE LIMIT 1];

        // Query Loyalty Program Members based on the conditional logic
        Map<Id, LoyaltyProgramMember> ltyPrgmMemMap = new Map<Id, LoyaltyProgramMember>();
        List<LoyaltyProgramMember> ltyPrgmMembers = [
            SELECT Id, AccountId, MembershipNumber
            FROM LoyaltyProgramMember
            WHERE AccountId IN :loyaltyAccountIds
            WITH USER_MODE
        ];
        
        // Create map for quick lookup
        for(LoyaltyProgramMember member : ltyPrgmMembers) {
            ltyPrgmMemMap.put(member.AccountId, member);
        }
        
        // Create transaction journals based on the matched rule
        List<TransactionJournal> createdJournals = new List<TransactionJournal>();
        
        for(Transaction_History__c trns : transactionList){
                GC_RR_Fiserv_Tran_Code__mdt matchedRule = null;
                
                // Get the account for this transaction to access the Source__c
                Account txnAcc = accMap.get(trns.Account__c);
                if(txnAcc == null || String.isBlank(txnAcc.Source__c)) continue;
                
                // iterate through the list of sorted metadata rules
                for(GC_RR_Fiserv_Tran_Code__mdt rule : metadataRules) {
                    // Compare the Source__c first
                    if(rule.Source__c == txnAcc.Source__c) {
                        // The rule qualifies if ALL three metadata fields are either 'ANY' or exactly match the transaction values
                        
                        // Transaction_Code__c: 'ANY' OR exact match
                        Boolean tranCodeMatch = (rule.Tran_Code__c == 'ANY' || rule.Tran_Code__c == trns.Transaction_Code__c);
                        
                        // Credit_Tran_Type_Code_TSYS__c: 'ANY' OR exact match
                        Boolean creditTranTypeMatch = (rule.Credit_Tran_Type_Code_TSYS__c == 'ANY' || rule.Credit_Tran_Type_Code_TSYS__c == trns.Credit_Tran_Type_Code_TSYS__c);
                        
                        // Tran_Category_Bill_Code_TSYS__c: 'ANY' OR exact match
                        Boolean tranCategoryMatch = (rule.Tran_Category_Bill_Code_TSYS__c == 'ANY' || rule.Tran_Category_Bill_Code_TSYS__c == trns.Tran_Category_Bill_Code_TSYS__c);
                        
                        // First Match Wins - all three conditions must be true
                        if(tranCodeMatch && creditTranTypeMatch && tranCategoryMatch) {
                            matchedRule = rule;
                            break; // lowest sequence number wins
                        }
                    }
                }
                
                if(matchedRule != null){
                    TransactionJournal jrnl = new TransactionJournal();       
                    
                    //loyalty member lookup - get loyaltyAccountId first
                    Id loyaltyAccountId = null;
                    String ccid = null;
                        
                    if(txnAcc.Account_Classification_TSYS__c == 'Corporate') {
                        loyaltyAccountId = txnAcc.RR_Loyalty_Account_ID__c;
                        ccid = txnAcc.RR_CCID__c;
                    } else if(txnAcc.Account_Classification_TSYS__c == 'Sub Account' && txnAcc.Parent != null) {
                        loyaltyAccountId = txnAcc.Parent.RR_Loyalty_Account_ID__c;
                        ccid = txnAcc.Parent.RR_CCID__c;
                    }
                    
                    // Get the Loyalty Account Source based on account classification
                    String loyaltySource = null;
                    if(txnAcc.Account_Classification_TSYS__c == 'Corporate' && txnAcc.RR_Loyalty_Account_ID__r != null) {
                        loyaltySource = txnAcc.RR_Loyalty_Account_ID__r.Source__c;
                    } else if(txnAcc.Account_Classification_TSYS__c == 'Sub Account' && txnAcc.Parent != null && txnAcc.Parent.RR_Loyalty_Account_ID__r != null) {
                        loyaltySource = txnAcc.Parent.RR_Loyalty_Account_ID__r.Source__c;
                    }
                    
                    // Now use pre-queried data
                    Dealer_Location__c dealerLoc = dealerLocationMap.get(trns.Transacting_Dealer_Number_TSYS__c);
                    LoyaltyProgramMember member = ltyPrgmMemMap.get(loyaltyAccountId);
                        
                        jrnl.LoyaltyProgramId = (ltyPrgm != null) ? ltyPrgm.Id : null;
                        jrnl.MemberId = (member != null) ? member.Id : null;
                        jrnl.JournalTypeId = journalTypeMap.get(matchedRule.JournalType__c);
                        jrnl.JournalSubTypeId = journalSubTypeMap.get(matchedRule.JournalSubType__c);
                        //Ref: FisverTJProcessor - Setting the time 05:01 AM Central in running user as default time such that the date doesn't rollover across the globe.
                        jrnl.ActivityDate = DateTime.newInstance(trns.Processing_Date__c , Time.newInstance(05, 01, 0, 0));
                        jrnl.Status = 'Pending';
                        jrnl.TransactionAmount = Math.abs(trns.Original_Amount_TSYS__c);
                        jrnl.Original_Transaction_Amount__c = Math.abs(trns.Original_Amount_TSYS__c);
                        jrnl.PEG_Rate__c = 1;
                        // jrnl.Lty_Currency_Rewards_Eligible_Amt__c = jrnl.TransactionAmount * jrnl.PEG_Rate__c;
                        jrnl.CCID__c = ccid;
                        jrnl.Source__c = loyaltySource;
                        jrnl.Cat_Card_Transaction_Number__c = trns.Id;
                        jrnl.Dealer_Code__c = (dealerLoc != null) ? dealerLoc.Dealer_Code__c : null;
                        jrnl.Dealer_Name__c = (dealerLoc != null) ? dealerLoc.Dealer_Name__c : null;       
                        jrnl.CurrencyIsoCode	= trns.CurrencyIsoCode;
                        
                        createdJournals.add(jrnl);
                    }
        }
         // Perform DML operations if there are journals to create
        if(!createdJournals.isEmpty()) {
            // Insert transaction journals
            final GC_CVA_Utilities.SecureSave secureSave = new GC_CVA_Utilities.SecureSave(System.AccessLevel.SYSTEM_MODE);
            secureSave.DoInsert(createdJournals);
            
            // Update Transaction_History__c records to mark them as processed
            List<Transaction_History__c> txnToUpdate = new List<Transaction_History__c>();
            for(Transaction_History__c txn : transactions) {
                txn.LMP_Transaction_Journal_Upload__c = true;
                txnToUpdate.add(txn);
            }
            
            if(!txnToUpdate.isEmpty()) {
                secureSave.DoUpdate(txnToUpdate);
            }
        }

    }
       
}