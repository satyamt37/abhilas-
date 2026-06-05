/**
 * @File Name : GC_LMP_MilestoneCreditINTLService.cls
 * @Description : An invocable service class designed to be called from Flow. 
 *   It handles the processing of International Milestone Credits by matching CVR (Loyalty) Accounts to Prepaid (CPC) Accounts using ID,
 *   CCID, or Email matching logic. It manages the creation of new CPC Accounts if no match is found and generates the associated 
 *   Prepaid Credit, POS Order, and Transaction records.
 * @Author : 
 * @Last Modified By : 
 * @Last Modified On : Dec 06, 2025
 * @Modification Log : Added the validation to prevent linking CPC accounts already owned by other members and ensuring Country/Source consistency.
 */

public with sharing class GC_LMP_MilestoneCreditINTLService {
    public class FlowInput {
        @InvocableVariable(label='CVR Account ID' required=true)
        public Id cvrAccountId; // The main Member Account ID

        @InvocableVariable(label='Final Credit Amount' required=true)
        public Decimal finalAmount;

        @InvocableVariable(label='Member Benefit Name')
        public String benefitName;

        @InvocableVariable(label='Credit Reason Type')
        public String creditReasonType;

        @InvocableVariable(label='Effective Date' required=true)
        public Date effectiveDate;

        @InvocableVariable(label='Expiration Date' required=true)
        public Date expirationDate;

        @InvocableVariable(label='Intl Program ID' required=true)
        public String intlProgramId;
    }

    @InvocableMethod(label='Create INTL Record Chain' description='Matches CPC Account (ID/CCID/Email) and creates Cat Credit, POS Order, and Transaction')
    public static void createInternationalRecords(List<FlowInput> inputs) {
        Id cpcRecordTypeId = (Id) AdminUtility.getAccountRecordTypeId('Prepaid_Credit_Account_Type');
        
        // 1. Collect CVR IDs
        Set<Id> cvrIds = new Set<Id>();
        for(FlowInput input : inputs) {
            cvrIds.add(input.cvrAccountId);
        }

        // 2. Query CVR Account Details (Consolidated Query)
        Map<Id, Account> cvrAccountMap = new Map<Id, Account>([
            SELECT Id, Name, RR_CCID__c, CurrencyIsoCode, Account_Country__c, 
                   Dealer_Code_del__c, Dealer_Name__c, DCN__c, SOURCE__c, AccountNumber
            FROM Account
            WHERE Id IN :cvrIds
            WITH USER_MODE
        ]);

        // 3. Prepare Matching Data
        Set<String> ccids = new Set<String>();
        Set<String> dealerCodes = new Set<String>();

        for(Account acc : cvrAccountMap.values()) {
            if(String.isNotBlank(acc.RR_CCID__c)) ccids.add(acc.RR_CCID__c);
            if(String.isNotBlank(acc.Dealer_Code_del__c)) dealerCodes.add(acc.Dealer_Code_del__c);
        }

        // 4. Query Existing CPC Accounts (Level 1 Candidates)
        List<Account> existingCPCs = [
            SELECT Id, RR_Loyalty_Account_ID__c, RR_CCID__c, Dealer_Code_del__c, Dealer_Name__c, DCN__c
            FROM Account
            WHERE RecordTypeId = :cpcRecordTypeId
            AND (RR_Loyalty_Account_ID__c IN :cvrIds OR RR_CCID__c IN :ccids)
            WITH USER_MODE
        ];

        Map<Id, Account> cpcByLoyaltyId = new Map<Id, Account>();
        Map<String, Account> cpcByCcid = new Map<String, Account>();
        Set<Id> alreadyMatchedCPCIds = new Set<Id>();

        for(Account cpc : existingCPCs) {
            if(cpc.RR_Loyalty_Account_ID__c != null) cpcByLoyaltyId.put(cpc.RR_Loyalty_Account_ID__c, cpc);
            if(cpc.RR_CCID__c != null) cpcByCcid.put(cpc.RR_CCID__c, cpc);
            alreadyMatchedCPCIds.add(cpc.Id);
        }

        // For handle multiple CPCs with same email but different countries
        Map<String, List<Account>> cpcByEmail = new Map<String, List<Account>>();
        Map<Id, Set<String>> cvrToEmails = new Map<Id, Set<String>>();

        // Identify Unmatched CVR Accounts
        Set<Id> unmatchedCvrIds = new Set<Id>();
        for(Id cvrId : cvrIds) {
            Account cvrAcc = cvrAccountMap.get(cvrId);
            boolean directMatch = cpcByLoyaltyId.containsKey(cvrId);
            boolean ccidMatch = (String.isNotBlank(cvrAcc.RR_CCID__c) && cpcByCcid.containsKey(cvrAcc.RR_CCID__c));
            
            if(!directMatch && !ccidMatch) {
                unmatchedCvrIds.add(cvrId);
            }
        }

        // Bulk Query Emails for Unmatched CVRs and Find CPC Candidates
        if(!unmatchedCvrIds.isEmpty()) {
            
            // Get Emails for CVR
            Set<String> allSearchEmails = new Set<String>();
            for(AccountContactRelation acr : [SELECT AccountId, Contact.Email FROM AccountContactRelation WHERE AccountId IN :unmatchedCvrIds AND Contact.Email != null WITH USER_MODE]) {
                if(!cvrToEmails.containsKey(acr.AccountId)) {
                    cvrToEmails.put(acr.AccountId, new Set<String>());
                }
                cvrToEmails.get(acr.AccountId).add(acr.Contact.Email);
                allSearchEmails.add(acr.Contact.Email);
            }

            // Get CPCs matching those emails (excluding already matched CPCs)
            if(!allSearchEmails.isEmpty()) {
                List<AccountContactRelation> cpcAcrs = [
                    SELECT AccountId, Contact.Email, 
                           Account.Id, Account.RR_Loyalty_Account_ID__c, Account.RR_CCID__c, 
                           Account.Dealer_Code_del__c, Account.Dealer_Name__c, Account.DCN__c, Account.Account_Country__c
                    FROM AccountContactRelation 
                    WHERE Contact.Email IN :allSearchEmails
                    AND Account.RecordTypeId = :cpcRecordTypeId
                    AND AccountId NOT IN :alreadyMatchedCPCIds
                    AND Account.RR_Loyalty_Account_ID__c = NULL
                    WITH USER_MODE
                ];

                for(AccountContactRelation acr : cpcAcrs) {
                    if(!cpcByEmail.containsKey(acr.Contact.Email)) cpcByEmail.put(acr.Contact.Email, new List<Account>());
                    cpcByEmail.get(acr.Contact.Email).add(acr.Account);
                }
            }
        }

        // 5. Get Program IDs
        Map<String, Id> programIdMap = new Map<String, Id>();
        List<GC_RR_Countries_Config__mdt> countriesConfigs = [SELECT Id, MasterLabel, Program_Id__c, Country__c FROM GC_RR_Countries_Config__mdt WITH USER_MODE];
        if(!countriesConfigs.isEmpty()){
            for(GC_RR_Countries_Config__mdt country : countriesConfigs){
                programIdMap.put(country.Country__c, country.Program_Id__c);
            }
        }
        
        // 6. Get Dealer Location IDs
        Map<String, Id> dealerLocationMap = new Map<String, Id>();
        if(!dealerCodes.isEmpty()){
            for(Dealer_Location__c loc : [
                SELECT Id, Name FROM Dealer_Location__c 
                WHERE Name IN :dealerCodes AND Active__c = true
                WITH USER_MODE
            ]){
                dealerLocationMap.put(loc.Name, loc.Id);
            }
        }

        // 7. Match or Create CPC Account
        Set<Account> accountsToUpsert = new Set<Account>();
        Map<FlowInput, Account> inputToAccountMap = new Map<FlowInput, Account>();

        for(FlowInput input : inputs) {
            Account cvrAcc = cvrAccountMap.get(input.cvrAccountId);
            if(cvrAcc == null) continue;

            // BUG FIX 91649: Calculate Effective Country
            String effectiveCountry = String.isNotBlank(cvrAcc.Account_Country__c) ? cvrAcc.Account_Country__c : (cvrAcc.SOURCE__c != null ? cvrAcc.SOURCE__c.left(2) : null);

            Account matchedCpc = null;

            // Priority 1: Match by Direct ID
            if(cpcByLoyaltyId.containsKey(cvrAcc.Id)) {
                matchedCpc = cpcByLoyaltyId.get(cvrAcc.Id);
            } 
            // Priority 2: Match by CCID
            else if(String.isNotBlank(cvrAcc.RR_CCID__c) && cpcByCcid.containsKey(cvrAcc.RR_CCID__c)) {
                matchedCpc = cpcByCcid.get(cvrAcc.RR_CCID__c);
                if(matchedCpc.RR_Loyalty_Account_ID__c == null) matchedCpc.RR_Loyalty_Account_ID__c = cvrAcc.Id;
            }
            // Priority 3: Match by Email
            else if(cvrToEmails.containsKey(cvrAcc.Id)) {
                // Check all emails for this CVR account to see if any match a CPC
                for(String email : cvrToEmails.get(cvrAcc.Id)) {
                    if(cpcByEmail.containsKey(email)) {
                        for(Account candidate : cpcByEmail.get(email)) {
                            if(candidate.Account_Country__c == effectiveCountry) {
                                matchedCpc = candidate;
                                matchedCpc.RR_Loyalty_Account_ID__c = cvrAcc.Id; 
                                break;
                            }
                        }
                    }
                }
            }

            // Create Logic
            if(matchedCpc == null) {
                matchedCpc = new Account();
                matchedCpc.RecordTypeId = cpcRecordTypeId;
                matchedCpc.Name = cvrAcc.Name;
                matchedCpc.AccountNumber = cvrAcc.AccountNumber;
                matchedCpc.CurrencyIsoCode = cvrAcc.CurrencyIsoCode;
                matchedCpc.Account_Country__c = effectiveCountry;
                matchedCpc.Country__c = effectiveCountry;
                matchedCpc.SOURCE__c = effectiveCountry + '_CPC';
                matchedCpc.RR_Loyalty_Account_ID__c = cvrAcc.Id;
                matchedCpc.RR_CCID__c = cvrAcc.RR_CCID__c;
                // Update the map so next iteration finds this new account
                cpcByLoyaltyId.put(cvrAcc.Id, matchedCpc);
            }

            // Update Dealer Info if missing
            if(matchedCpc.Dealer_Code_del__c == null) matchedCpc.Dealer_Code_del__c = cvrAcc.Dealer_Code_del__c;
            if(matchedCpc.Dealer_Name__c == null) matchedCpc.Dealer_Name__c = cvrAcc.Dealer_Name__c;
            if(matchedCpc.DCN__c == null) matchedCpc.DCN__c = cvrAcc.DCN__c;

            accountsToUpsert.add(matchedCpc);
            inputToAccountMap.put(input, matchedCpc);
        }

        if(!accountsToUpsert.isEmpty()) upsert as user new List<Account>(accountsToUpsert);

        // 8. Create Child Records
        List<CPC_Prepaid_Credit__c> creditsToInsert = new List<CPC_Prepaid_Credit__c>();
        List<CPC_Prepaid_Credit_POS_Order__c> ordersToInsert = new List<CPC_Prepaid_Credit_POS_Order__c>();
        
        for(FlowInput input : inputs) {
            Account cpcAcc = inputToAccountMap.get(input);
            Account cvrAcc = cvrAccountMap.get(input.cvrAccountId);

            if(cvrAcc == null || cpcAcc == null) continue;

            String effectiveCountry = String.isNotBlank(cvrAcc.Account_Country__c) ? cvrAcc.Account_Country__c : (cvrAcc.SOURCE__c != null ? cvrAcc.SOURCE__c.left(2) : null);
            String sourceVal = effectiveCountry + '_CPC';

            // A. Create Cat Credit (Matches Flow Mapping)
            CPC_Prepaid_Credit__c cred = new CPC_Prepaid_Credit__c();
            cred.Account__c = cpcAcc.Id;
            cred.CPC_Amount_Issued__c = input.finalAmount;
            cred.CPC_Credit_Type__c = 'Milestone Credit';
            cred.CPC_Status__c = 'Active';
            cred.CPC_Effective_Start_Date__c = input.effectiveDate;
            cred.CPC_Expiration_Date__c = input.expirationDate;
            cred.CurrencyIsoCode = cvrAcc.CurrencyIsoCode;
            cred.Source__c = sourceVal;
            cred.CPC_Member_Benefit_Name__c = input.benefitName;
            cred.CPC_Credit_Reason_Type__c = input.creditReasonType;

            // Priority 1: Use the ID passed from the Flow (from Benefit Config)
            if(String.isNotBlank(input.intlProgramId)) {
                cred.CPC_Prepaid_Program__c = input.intlProgramId;
            } 
            // Priority 2: Fallback to metadata map (Old Logic)
            else if(programIdMap.containsKey(effectiveCountry)) {
                cred.CPC_Prepaid_Program__c = programIdMap.get(effectiveCountry);
            }
            
            // Map Dealer Location (Lookup)
            if(String.isNotBlank(cvrAcc.Dealer_Code_del__c) && dealerLocationMap.containsKey(cvrAcc.Dealer_Code_del__c)) {
                cred.Dealer_Location_Code__c = dealerLocationMap.get(cvrAcc.Dealer_Code_del__c);
            }
            
            creditsToInsert.add(cred);

            // B. Create POS Order
            CPC_Prepaid_Credit_POS_Order__c pos = new CPC_Prepaid_Credit_POS_Order__c();
            pos.Account__c = cpcAcc.Id;
            pos.Source__c = sourceVal;
            pos.CPC_Transacting_Account_Name__c = cvrAcc.Name;
            pos.CPC_Transacting_Account_Number__c = cvrAcc.AccountNumber;
            pos.CurrencyIsoCode = cvrAcc.CurrencyIsoCode;
            
            ordersToInsert.add(pos);
        }

        insert as user creditsToInsert;
        insert as user ordersToInsert;

        // 9. Create Transactions
        List<CPC_Prepaid_Credit_Transaction__c> transToInsert = new List<CPC_Prepaid_Credit_Transaction__c>();
        
        for(Integer i=0; i<inputs.size(); i++) {
            CPC_Prepaid_Credit__c cred = creditsToInsert[i];
            CPC_Prepaid_Credit_POS_Order__c pos = ordersToInsert[i];
            FlowInput input = inputs[i];
            Account cvrAcc = cvrAccountMap.get(input.cvrAccountId);
            
            if(cvrAcc == null) continue;

            String effectiveCountry = String.isNotBlank(cvrAcc.Account_Country__c) ? cvrAcc.Account_Country__c : (cvrAcc.SOURCE__c != null ? cvrAcc.SOURCE__c.left(2) : null);
            String sourceVal = effectiveCountry + '_CPC';
            
            CPC_Prepaid_Credit_Transaction__c txn = new CPC_Prepaid_Credit_Transaction__c();
            txn.CPC_Prepaid_Credit__c = cred.Id;
            txn.CPC_Prepaid_Credit_POS_Order__c = pos.Id;
            txn.CPC_Transaction_Type__c = 'INITIAL_AMT_ISSUED';
            txn.CPC_Transaction_Date__c = Date.today();
            txn.CPC_Transaction_Amount__c = cred.CPC_Amount_Issued__c;
            txn.CPC_Prepaid_Credit_Balance_Remaining__c = cred.CPC_Amount_Issued__c;
            txn.CurrencyIsoCode = cvrAcc.CurrencyIsoCode;
            txn.Source__c = sourceVal;
            txn.CPC_Transacting_Account_Name__c = cvrAcc.Name;
            txn.CPC_Transacting_Account_Number__c = cvrAcc.AccountNumber;
            
            transToInsert.add(txn);
        }

        if(!transToInsert.isEmpty()) insert as user transToInsert;
    }
}