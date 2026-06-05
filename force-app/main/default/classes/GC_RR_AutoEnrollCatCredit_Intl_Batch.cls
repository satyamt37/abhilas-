/**
 * @author CAT FI Perficient
 * @file GC_RR_AutoEnrollCatCredit_INTL_Batch.cls
 * @date 19 Feb 2026
 * @description
 *  A daily scheduled batch job to create the LTY & share CCC contacts based on the CCID check.
 * @log
 *  =======================================================================================
 *  Date            Developer                       Description
 *  =======================================================================================
 *  19 FEB 2026     CAT FI Perficient (SACHIN)      Initial Creation
 */
public with sharing class GC_RR_AutoEnrollCatCredit_Intl_Batch implements Database.Batchable<SObject>, Database.Stateful, Schedulable {
    // Config
    private static final Integer DEFAULT_BATCH_SIZE = 200;
    private static final String LTY_SOURCE_SUFFIX = '_LTY'; 
    private static final String LOYALTY_ORIGINATION = 'Cat Credit'; 
    // RecordType DeveloperNames
    private static final String RT_CPC = 'Prepaid_Credit_Account_Type'; 
    private static final String RT_LTY = 'Loyalty_Account_Type';        
    private static final String INTL_CYCLE_FIELD_API = 'GC_RR_AutoEnrollCatCreditCycle_INTL__c'; 
    private static final String ACCOUNT_STATUS_ACTIVE = 'Active';
    
    // Stateful members across chunks
    private final String cycleName;      
    public List<String> errorMessages = new List<String>();
    private Set<Id> createdLoyaltyIds = new Set<Id>();  
    List<String> accountNumbers = new List<String>();    
    
    public GC_RR_AutoEnrollCatCredit_Intl_Batch(String cycleName) {
        this.cycleName = cycleName;
    }
    
    /**
     * Start:
    */
    public Database.QueryLocator start(Database.BatchableContext context) {
        Set<String> sources = new Set<String>();

            String mdtQuery = '';
            if (String.isNotBlank(cycleName)) {
                mdtQuery = 'SELECT Id, Country__c, Loyalty_Source_Value__c, GC_RR_AutoEnrollCatCreditCycle_INTL__c ' +
                    'FROM GC_RR_Countries_Config__mdt WHERE ' + INTL_CYCLE_FIELD_API + 
                    ' = \'' + String.escapeSingleQuotes(cycleName) + '\' AND IsIntlCountry__c = true WITH USER_MODE';
            }
            if (String.isNotBlank(mdtQuery)) {
                for (GC_RR_Countries_Config__mdt cfg : Database.query(mdtQuery)) {
                    if (String.isNotBlank(cfg.Country__c)) {
                        sources.add(cfg.Country__c + '_CPC');
                    }
                }
            }

        if (sources.isEmpty()) {
            return Database.getQueryLocator('SELECT Id FROM Account WHERE Id = null');
        }

        // CPC query
        return Database.getQueryLocator([
            SELECT Id, Name, SOURCE__c, RR_CCID__c, RR_Opt_In_Cat_Rewards__c, RR_Loyalty_Account_ID__c,
                   Cat_Credit_Account_ID__c, RR_Cat_Rewards_Consent_Date__c,
                   Cat_Credit_Account_ID__r.Id,CurrencyIsoCode,
                   Cat_Credit_Account_ID__r.RR_Cat_Rewards_Consent_Date__c,
                   Account_Ship_To_Address1__c, Account_Ship_To_Address2__c, Account_Ship_To_City__c,
                   Account_Ship_To_County__c, Account_Ship_To_State_Province__c, Account_Ship_To_Zip_Postal_Code__c,
                   Account_Ship_To_Country__c, Dealer_Code_del__c, Dealer_Name__c
            FROM Account
            WHERE RecordType.DeveloperName = :RT_CPC
              AND RR_Loyalty_Account_ID__c = null
              AND SOURCE__c IN :sources
              AND RR_Cat_Rewards_Consent_Date__c != null
              AND RR_Opt_In_Cat_Rewards__c = true
              AND RR_CCID__c != null
            WITH USER_MODE
            ORDER BY SOURCE__c
        ]);
    }
    
    /**
     * Execute:
     * - Build unique CCID -> CPC map (one CPC per CCID by design)
     * - Skip CCIDs that already have a Loyalty (CVR)
     * - Create CVR with mapped fields; Origination left null here
     * - Clone CPC ACRs to new CVR, then link CPC to CVR
     */
    public void execute(Database.BatchableContext context, List<Account> cpcList) {
        if (cpcList == null || cpcList.isEmpty()) return;
        
        // Build unique CCID -> CPC map from the chunk
        Map<String, Account> ccidToCpc = new Map<String, Account>();
        Set<String> ccids = new Set<String>();
        for (Account cpc : cpcList) {
            if (String.isBlank(cpc.RR_CCID__c)) continue;
            if (!ccidToCpc.containsKey(cpc.RR_CCID__c)) {
                ccidToCpc.put(cpc.RR_CCID__c, cpc);
                ccids.add(cpc.RR_CCID__c);
            }
        }
        if (ccids.isEmpty()) return;
        
        // Query existing Loyalty (CVR) by CCID
        Map<String, Account> ccidToExistingLty = new Map<String, Account>();
        for (Account lty : [
            SELECT Id, RR_CCID__c, Source__c
            FROM Account
            WHERE RR_CCID__c IN :ccids
              AND RecordType.DeveloperName = :RT_LTY
            WITH USER_MODE
        ]) {
            if (lty.RR_CCID__c != null && !ccidToExistingLty.containsKey(lty.RR_CCID__c)) {
                ccidToExistingLty.put(lty.RR_CCID__c, lty);
            }
        }
        
        // Build CVRs to insert for CCIDs without existing CVR
        List<Account> ltyToInsert = new List<Account>();
        Map<String, Account> ccidToRepresentativeCpc = new Map<String, Account>();
        // Getting a list with brand new account numbers
        accountNumbers = GC_RR_GenerateLoyaltyAccountNumber.getBatchNewLoyaltyAccountNumber(ccids.size(),ccids.size(), new List<String>());
        Integer iteration = 0;
        for (String ccid : ccidToCpc.keySet()) {
            if (ccidToExistingLty.containsKey(ccid)) {
                continue; 
            }
            Account anyCpc = ccidToCpc.get(ccid);
            ccidToRepresentativeCpc.put(ccid, anyCpc);
            
            Date effStart = anyCpc != null
                ? anyCpc.RR_Cat_Rewards_Consent_Date__c
                : null;
            
            String ltySource = null;
            if (String.isNotBlank(anyCpc.Source__c)) {
                ltySource = anyCpc.Source__c.left(2) + LTY_SOURCE_SUFFIX;
            }
            
            //Generate a Loyalty Account Number
            List<String> extList = new List<String>();        
            
            Account newLty = new Account(
                Name = anyCpc.Name,
                AccountNumber = accountNumbers[iteration],
                Source__c = ltySource,
                Effective_Start_Date__c = effStart,
                Account_Ship_To_Address1__c = anyCpc.Account_Ship_To_Address1__c,
                Account_Ship_To_Address2__c = anyCpc.Account_Ship_To_Address2__c,
                Account_Ship_To_City__c = anyCpc.Account_Ship_To_City__c,
                Account_Ship_To_County__c = anyCpc.Account_Ship_To_County__c,
                Account_Ship_To_State_Province__c = anyCpc.Account_Ship_To_State_Province__c,
                Account_Ship_To_Zip_Postal_Code__c = anyCpc.Account_Ship_To_Zip_Postal_Code__c,
                Account_Ship_To_Country__c = anyCpc.Account_Ship_To_Country__c,
                Dealer_Code_del__c = anyCpc.Dealer_Code_del__c,
                Dealer_Name__c = anyCpc.Dealer_Name__c,
                RR_CCID__c = ccid,
                RecordTypeId = AdminUtility.getAccountRecordTypeId(RT_LTY),
                RR_Loyalty_Account_Status__c = ACCOUNT_STATUS_ACTIVE,
                RR_Loyalty_Account_Number__c = accountNumbers[iteration],
                CurrencyIsoCode = anyCPC.CurrencyIsoCode
            );
            ltyToInsert.add(newLty);
            iteration +=1;
        }
        
        // Insert CVRs
        if (!ltyToInsert.isEmpty()) {
            Database.SaveResult[] srIns = Database.insert(ltyToInsert, false);
            Map<String, Id> ccidToNewLtyId = new Map<String, Id>();
            for (Integer i = 0; i < srIns.size(); i++) {
                Database.SaveResult sr = srIns[i];
                Account srcLty = ltyToInsert[i];
                if (sr.isSuccess()) {
                    Id newId = sr.getId();
                    createdLoyaltyIds.add(newId);
                    if (String.isNotBlank(srcLty.RR_CCID__c)) {
                        ccidToNewLtyId.put(srcLty.RR_CCID__c, newId);
                    }
                } else {
                    logErrors('CVR Account insert', String.valueOf(srcLty.RR_CCID__c), sr.getErrors());
                }
            }
            
            // Clone ACRs from CPCs to new LTY and link CPCs
            if (!ccidToNewLtyId.isEmpty()) {
                Set<Id> cpcIds = new Set<Id>();
                for (String ccid : ccidToNewLtyId.keySet()) {
                    Account cpc = ccidToCpc.get(ccid);
                    if (cpc != null) {
                        cpcIds.add(cpc.Id);
                    }
                }
                
                // Query ACRs from CPCs
                List<AccountContactRelation> acrs = [
                    SELECT Id, AccountId, ContactId, IsActive, Roles, IsDirect
                    FROM AccountContactRelation
                    WHERE AccountId IN :cpcIds
                    WITH USER_MODE
                ];
                
                // Prepare new ACRs for each new CVR
                List<AccountContactRelation> acrToInsert = new List<AccountContactRelation>();
                Map<Id, String> accIdToCcid = new Map<Id, String>();
                for (String ccid : ccidToCpc.keySet()) {
                    Account cpc = ccidToCpc.get(ccid);
                    if (cpc != null) {
                        accIdToCcid.put(cpc.Id, ccid);
                    }
                }
                for (AccountContactRelation acr : acrs) {
                    String ccid = accIdToCcid.get(acr.AccountId);
                    Id targetLtyId = ccidToNewLtyId.get(ccid);
                    if (targetLtyId == null) continue;
                    AccountContactRelation newRel = new AccountContactRelation(
                        AccountId = targetLtyId,
                        ContactId = acr.ContactId
                    );
                    acrToInsert.add(newRel);
                }
                
                // Insert cloned ACRs
                if (!acrToInsert.isEmpty()) {
                    Database.SaveResult[] srAcr = Database.insert(acrToInsert, false);
                    for (Integer i = 0; i < srAcr.size(); i++) {
                        if (!srAcr[i].isSuccess()) {
                            logErrors('ACR clone insert', String.valueOf(acrToInsert[i].ContactId), srAcr[i].getErrors());
                        }
                    }
                }
                
                // Link CPCs to CVR by updating RR_Loyalty_Account_ID__c
                List<Account> cpcToUpdate = new List<Account>();
                for (String ccid : ccidToNewLtyId.keySet()) {
                    Id ltyId = ccidToNewLtyId.get(ccid);
                    Account cpc = ccidToCpc.get(ccid);
                    if (cpc != null) {
                        cpcToUpdate.add(new Account(
                            Id = cpc.Id,
                            RR_Loyalty_Account_ID__c = ltyId
                        ));
                    }
                }
                if (!cpcToUpdate.isEmpty()) {
                    Database.SaveResult[] srUpd = Database.update(cpcToUpdate, false);
                    for (Integer i = 0; i < srUpd.size(); i++) {
                        if (!srUpd[i].isSuccess()) {
                            logErrors('CPC link to CVR update', String.valueOf(cpcToUpdate[i].Id), srUpd[i].getErrors());
                        }
                    }
                }
            }
        }
    }
    
    /**
     * Finish: After all chunks, set RR_Loyalty_Origination__c = 'Cat Credit' on all newly created CVRs
     */
    public void finish(Database.BatchableContext context) {
        if (createdLoyaltyIds.isEmpty()) return;
        List<Account> toUpd = new List<Account>();
        for (Id idVal : createdLoyaltyIds) {
            toUpd.add(new Account(Id = idVal, RR_Loyalty_Origination__c = LOYALTY_ORIGINATION));
        }
        Database.SaveResult[] sr = Database.update(toUpd, false);
        for (Integer i = 0; i < sr.size(); i++) {
            if (!sr[i].isSuccess()) {
                logErrors('CVR origination update', String.valueOf(toUpd[i].Id), sr[i].getErrors());
            }
        }
    }
    
    /**
     * @description Logs DML errors into the stateful errorMessages list for later review.
     */
    private void logErrors(String operation, String recordIdentifier, List<Database.Error> errors) {
        for (Database.Error err : errors) {
            errorMessages.add(
                String.format('Error during {0} for record {1}. Status Code: {2}. Message: {3}. Fields: {4}',
                    new List<String>{
                        operation, recordIdentifier, err.getStatusCode().name(),
                        err.getMessage(), String.join(err.getFields(), ', ')
                    }
                )
            );
        }
    }

    public void execute(SchedulableContext ctx) {
        Database.executeBatch(new GC_RR_AutoEnrollCatCredit_Intl_Batch(this.cycleName), DEFAULT_BATCH_SIZE);
    } 
}