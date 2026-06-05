public with sharing class GC_RR_FiservTransactionsProcessor {

    public static List<TransactionJournal> filterRecords(List<TransactionJournal> records, String sourceProcess) {
        // Query the records with user mode
        Set<Id> journalIds = new Set<Id>();
        for(TransactionJournal journal : records) {
            journalIds.add(journal.Id);
        }
        List<TransactionJournal> journalList = [SELECT Id, MemberId, Source__c, LoyaltyProgramId,CurrencyIsoCode, LoyaltyProgram.Name, Cat_Card_Transaction_Number__r.Transacting_Dealer_Name_TSYS__c,
                                                    ActivityDate, JournalTypeId, JournalType.Name, JournalSubTypeId, JournalSubType.Name, Cat_Card_Transaction_Number__r.Transaction_Description_TSYS__c,
                                                    	Status, TransactionAmount, Cat_Card_Transaction_Number__c, Cat_Card_Transaction_Number__r.Account__c, Cat_Card_Transaction_Number__r.Transacting_Dealer_Number_TSYS__c, Lty_Currency_Rewards_Eligible_Amt__c
                                                			FROM TransactionJournal WHERE Id IN: journalIds WITH USER_MODE];
        
        if(journalList == null || journalList.isEmpty()){
            return new List<TransactionJournal>();
        }

        // Initializations
        Set<Id> accountIds = new Set<Id>();
        Set<String> countries = new Set<String>();
        
        //Loop records and Grab Unique Set of Commercial Account Details if necessary for filtering
        for(TransactionJournal journal : journalList){
            accountIds.add(journal.Cat_Card_Transaction_Number__r.Account__c); //Represents our Cat Card
            if(String.isNotBlank(journal.Source__c)) countries.add(journal.Source__c.left(2));
        }
        
        Map<Id, Account> accountMap = new Map<Id, Account>(
            [SELECT Id, Account_Classification_TSYS__c, ParentId, Product_Type_TSYS__c, SOURCE__c, Country__c, RR_Loyalty_Account_ID__c, 
             RR_Loyalty_Account_ID__r.RR_CCID__c, RR_Loyalty_Account_ID__r.SOURCE__c, RR_Loyalty_Account_ID__r.Block_Cat_Card_Earnings__c, Legal__c, Bankruptcy__c, Charge_Off__c,
             Closed_TSYS__c, Fraud__c, Watch_Reason__c, Past_Due_TSYS__c, Actual_Days_Past_Due_TSYS__c, Credit_Revoked_TSYS__c, Bankruptcy_Case_Open__c, Block_Code_1__c, Block_Code_2__c,
             Block_Cat_Card_Earnings__c, Parent.RR_Loyalty_Account_ID__r.Block_Cat_Card_Earnings__c, Parent.RR_Loyalty_Account_ID__r.RR_Loyalty_Account_Status__c, RR_Loyalty_Account_ID__r.RR_Loyalty_Account_Status__c  
             FROM Account 
             WHERE Id IN :accountIds WITH USER_MODE]
        );

        // Read All Rules from Metadata
        List<GC_RR_Fiserv_BlockCode_fields__mdt> rules = new List<GC_RR_Fiserv_BlockCode_fields__mdt>();
        if (sourceProcess == 'Accrual') {
            rules = [SELECT ID, GC_RR_SObject_Source__c, GC_RR_Object_API_Name__c, GC_RR_Is_For_Purchase__c, GC_RR_Is_For_Return__c, GC_RR_Fiserv_BlockCode_country__c, GC_RR_Field_API_Name__c, GC_RR_Data_Type__c, GC_RR_Validation_Type__c, GC_RR_Validation_Value__c, GC_RR_Fiserv_BlockCode_country__r.Country_Code__c
                        FROM GC_RR_Fiserv_BlockCode_fields__mdt
                        WHERE GC_RR_Fiserv_BlockCode_country__r.Country_Code__c IN :countries AND GC_RR_Is_For_Purchase__c = true WITH USER_MODE
                    ];
        } else if (sourceProcess == 'Return') {
            rules = [SELECT ID, GC_RR_SObject_Source__c, GC_RR_Object_API_Name__c, GC_RR_Is_For_Purchase__c, GC_RR_Is_For_Return__c, GC_RR_Fiserv_BlockCode_country__c, GC_RR_Field_API_Name__c, GC_RR_Data_Type__c, GC_RR_Validation_Type__c, GC_RR_Validation_Value__c, GC_RR_Fiserv_BlockCode_country__r.Country_Code__c
                        FROM GC_RR_Fiserv_BlockCode_fields__mdt
                        WHERE GC_RR_Fiserv_BlockCode_country__r.Country_Code__c IN :countries AND GC_RR_Is_For_Return__c = true WITH USER_MODE
                    ];
        	}
        

        Map<String, List<GC_RR_Fiserv_BlockCode_fields__mdt>> countryRulesMap = new Map<String, List<GC_RR_Fiserv_BlockCode_fields__mdt>>();
        // Dynamically Build the Schema Map
        Map<String, Map<String, Schema.SObjectField>> schemaMap = new Map<String, Map<String, Schema.SObjectField>>();

        for (GC_RR_Fiserv_BlockCode_fields__mdt rule : rules) {
            // Organize by Country
            String countryCode = rule.GC_RR_Fiserv_BlockCode_country__r.Country_Code__c;
            if (!countryRulesMap.containsKey(countryCode)) countryRulesMap.put(countryCode, new List<GC_RR_Fiserv_BlockCode_fields__mdt>());
            countryRulesMap.get(countryCode).add(rule);
            if (String.isNotBlank(rule.GC_RR_Object_API_Name__c) && !schemaMap.containsKey(rule.GC_RR_Object_API_Name__c)) {
                if (Schema.getGlobalDescribe().containsKey(rule.GC_RR_Object_API_Name__c)) {
                    schemaMap.put(rule.GC_RR_Object_API_Name__c, Schema.getGlobalDescribe().get(rule.GC_RR_Object_API_Name__c).getDescribe().fields.getMap());
                }
            }
        }

        Set<TransactionJournal> filteredJournals = new Set<TransactionJournal>();
        List<Sobject> filteredRecords = new List<Sobject>();

        // Get the Correct Record to Check & Safely Check the Field
        for (TransactionJournal journal : journalList) {
            Boolean blockedJournal = false;

            Account acct = accountMap.get(journal.Cat_Card_Transaction_Number__r?.Account__c);
            if (acct == null) {
                filteredJournals.add(journal);
                continue;
            }

            String currentJournalCountry = (String.isNotBlank(journal.Source__c)) ? journal.Source__c.left(2) : null;
            List<GC_RR_Fiserv_BlockCode_fields__mdt> rulesForThisJournal = null;
            if(String.isNotBlank(currentJournalCountry) && countryRulesMap.containsKey(currentJournalCountry)) rulesForThisJournal = countryRulesMap.get(currentJournalCountry);
            
            // Only proceed if we actually found block code rules for this country
            if (rulesForThisJournal != null && !rulesForThisJournal.isEmpty()) {
                for (GC_RR_Fiserv_BlockCode_fields__mdt rule : rulesForThisJournal) {
                    SObject objectToCheck;
                    switch on rule.GC_RR_SObject_Source__c {
                        when 'Account' {
                            objectToCheck = acct;
                        }
                        when 'LoyaltyAccount' {
                            objectToCheck = acct.RR_Loyalty_Account_ID__r;
                        }
                        when 'LoyaltyAccountFromParent' {
                            objectToCheck = acct.ParentId != null ? acct.Parent.RR_Loyalty_Account_ID__r : null;
                        }
                        when 'TransactionHistory' {
                            objectToCheck = journal.Cat_Card_Transaction_Number__r;
                        }
                    }

                    if (objectToCheck == null) continue;

                    String objectApiName = rule.GC_RR_Object_API_Name__c;
                    String fieldApiName = rule.GC_RR_Field_API_Name__c;
                    Object fieldValue;

                    if (schemaMap.containsKey(objectApiName) && schemaMap.get(objectApiName).containsKey(fieldApiName)) {
                        fieldValue = objectToCheck.get(fieldApiName);
                        // proceed with validation as it is

                        String recordValue = String.valueOf(fieldValue);
                        if(String.isBlank(recordValue)) continue;
                        //We now have custom metadata defined filtering and a record mapping to filter against
                        if(rule.GC_RR_Data_Type__c == 'Text'){
                            if(rule.GC_RR_Validation_Type__c == 'Contains'){
                                String valuesStr = String.isNotBlank(rule.GC_RR_Validation_Value__c) ? rule.GC_RR_Validation_Value__c : '';
                                List<String> allowedValues = valuesStr.toLowerCase().split(';');

                                for(String metadataValue : allowedValues){
                                    if(recordValue.toLowerCase().contains(metadataValue)){
                                        blockedJournal = true;
                                    }
                                }
                                if(allowedValues.contains(recordValue.toLowerCase())){
                                    blockedJournal = true;
                                }
                            }
                            else if(rule.GC_RR_Validation_Type__c == 'isNull'){
                                if(recordValue == null){
                                    blockedJournal = true;
                                }
                            }
                        }
                        else if(rule.GC_RR_Data_Type__c == 'Checkbox'){
                            if(rule.GC_RR_Validation_Type__c == 'Check True'){
                                if(Boolean.ValueOf(recordValue) == True){
                                    blockedJournal = true;
                                }
                            } else if(rule.GC_RR_Validation_Type__c == 'Check False'){
                                if(Boolean.ValueOf(recordValue) == False){
                                    blockedJournal = true;
                                }
                            }
                        }
                        else if(rule.GC_RR_Data_Type__c == 'Picklist'){
                            String configValidationValue = String.isNotBlank(rule.GC_RR_Validation_Value__c) ? rule.GC_RR_Validation_Value__c : '';
                            if(rule.GC_RR_Validation_Type__c == 'Not Equals' && !recordValue.equals(configValidationValue)){
                                blockedJournal = true;
                            } else if(rule.GC_RR_Validation_Type__c == 'Equals' && recordValue.equals(configValidationValue)){
                                blockedJournal = true;
                            }
                        }
                    }
                    
                    // If one rule blocks it, we can stop checking rules for this journal
                    if (blockedJournal) break;
                }
            }

            if (!blockedJournal) {
                filteredJournals.add(journal);
            } else {
                journal.TransactionAmount = 0;
                filteredJournals.add(journal);
            }
        }
        List<TransactionJournal> fullListOfRecords = new List<TransactionJournal>(filteredJournals);
        return fullListOfRecords;
    }
}