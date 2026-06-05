/*
<!--
- @author : CAT FI Perficient
- @File Name : GC_LMP_CpcLoyaltyReconcilerBatch.cls
- @date : 24 Dec 2025
- @Last Modified By :  
- @Last Modified On :
- @Modification Log :
-
- @description
- A daily scheduled batch job to create the CPC account based on the CCID & Source match on commercial accounts CCID and Source DB.
- @log
- =======================================================================================
- Date            Developer                            Description
- =======================================================================================
- 24 DEC 2025     CAT FI Perficient (Sakshi Sayre)     Initial Creation
-->
*/
public with sharing class GC_LMP_CpcLoyaltyReconcilerBatch implements Database.Batchable<SObject>, Database.Stateful, Database.AllowsCallouts{ // Add batch in the class name
    
    // Use constants for strings and developer names to avoid magic strings and improve maintainability.
    private static final string LOYALTY_ACC_RT_DEV_NAME = 'Loyalty_Account_Type';
    private static final String PREPAID_CREDIT_RT_DEV_NAME = 'Prepaid_Credit_Account_Type';
    private static final String COMMERCIAL_ACC_RT_DEV_NAME = 'Commercial_Account_Type';
    private static final String CONTACT_ROLE= 'Rewards';
    private static final String CREDIT_SOURCE = '_CPC';
    private final String createdDateBandStart;
    private final String createdDateBandEnd;
    
    // Hold parsed values for binding
    private DateTime startDateTime;
    private DateTime endDateTime;
    private Date startDate;
    private Date endDate;
    
    // Stateful member for tracking errors across all batch chunks
    public List<String> errorMessages = new List<String>();

    public GC_LMP_CpcLoyaltyReconcilerBatch(String createdDateBandStart, String createdDateBandEnd) {
        //map the input params to be passed in start query
        this.createdDateBandStart = createdDateBandStart;
        this.createdDateBandEnd = createdDateBandEnd;
    }

    // Static variables to cache data for the entire batch job execution, reducing redundant queries.
    private static final String CPC_RECORD_TYPE_ID;
    private static final Map<String, GC_RR_Countries_Config__mdt> COUNTRY_CONFIG_MAP = new Map<String, GC_RR_Countries_Config__mdt>();

    // Static initializer block runs once when the class is loaded, And A single query for the entire transaction.
    static {
        CPC_RECORD_TYPE_ID = AdminUtility.getAccountRecordTypeId(PREPAID_CREDIT_RT_DEV_NAME);
        for (GC_RR_Countries_Config__mdt config : [SELECT MasterLabel, Country__c, Program_Id__c FROM GC_RR_Countries_Config__mdt WITH USER_MODE]) {
            COUNTRY_CONFIG_MAP.put(config.Country__c, config);
        }
    }

    // Start Method
    public Database.QueryLocator start(Database.BatchableContext BC) {
        Set<String> sources = new Set<String>();
        // Query for enabled country sources based on the provided cycle name.
        for(GC_RR_Countries_Config__mdt sourceMdt : [
            SELECT Loyalty_Source_Value__c 
            FROM GC_RR_Countries_Config__mdt 
            WHERE IsIntlCountry__c = true
              AND Loyalty_Source_Value__c != null WITH USER_MODE
        ]) {
            sources.add(sourceMdt.Loyalty_Source_Value__c); // Expected sourcse (MX_LTY, AU_LTY)
        }
		System.debug('Building a query');
        // We may receive Created dates in string literals, other formates with/without timestamp    
        String query = 'SELECT Id, Name, CreatedDate, Source__c, RR_CCID__c ' +
                   	   'FROM Account ' +
                       'WHERE Source__c IN :sources ' +
            		   'AND Id IN (\'001O200000pGigvIAC\',\'001O200000usCIYIA2\',\'001O200000vO2OPIA0\',\'001O200000pGiiFIAS\') ' +
                       'AND RecordType.DeveloperName = :LOYALTY_ACC_RT_DEV_NAME ';

         // Add date conditions dynamically
        query += buildDateCondition('CreatedDate', '>=', createdDateBandStart, true);
        query += buildDateCondition('CreatedDate', '<', createdDateBandEnd, false);

        query += 'WITH USER_MODE ORDER BY CreatedDate';
        return Database.getQueryLocator(query);
    }

    // Execute Method
    public void execute(Database.BatchableContext BC, List<Account> scope) {
        
        Set<Id> fullLoyaltyAccountIds = new Set<Id>();
        Set<String> ccids = new Set<String>();
        List<Id> loyaltyAccountIdsToBlock = new List<Id>();
        Set<Id> loyaltyAccountIds = new Set<Id>();

        for(Account ltyAcc : scope) {
            if (ltyAcc != null) {
                fullLoyaltyAccountIds.add(ltyAcc.Id);
            }
        }
        
        if (fullLoyaltyAccountIds.isEmpty()) return; // Nothing to process in this chunk
        
        // Collecting Loyalty accounts to be blocked from processing
		for (Account prepaidAccount : [
            SELECT Id, RR_CCID__c, RR_Loyalty_Account_ID__c, Dealer_Code_del__c 
            	FROM Account 
            		WHERE RR_Loyalty_Account_ID__c IN :fullLoyaltyAccountIds
                    	AND RecordType.DeveloperName = :PREPAID_CREDIT_RT_DEV_NAME
                        	WITH USER_MODE 
        ]){
            loyaltyAccountIdsToBlock.add(prepaidAccount.RR_Loyalty_Account_ID__c);
        }
        
        for(Account ltyAcc : scope){
            if(ltyAcc != null && !loyaltyAccountIdsToBlock.contains(ltyAcc.Id)){
                // loyaltyAccountIds contains the eligible loyalty accounts for processing
                loyaltyAccountIds.add(ltyAcc.Id);
            }
        }

        // 2. Match or identify CPC Accounts to be created/linked
        CpcMatchingResult matchingResult = matchCpcAccounts(loyaltyAccountIds);
        
        // 3. Perform DML for CPC Accounts (Create/Link)
        handleCpcAccountDml(matchingResult);
    }

    // Finish Method
    public void finish(Database.BatchableContext BC) {
        if (!errorMessages.isEmpty()) {
            System.debug('GC_LMP_CpcLoyaltyReconcilerBatch completed with errors: ' + String.join(errorMessages, '\n'));
        } else {
            System.debug('GC_LMP_CpcLoyaltyReconcilerBatch Batch job completed successfully.');
        }
    }
    
    // Utility method to handle literals vs dates
    private String buildDateCondition(String field, String operator, String rawValue, Boolean isStart) {
        if (String.isBlank(rawValue)) return '';

        // Case 1: SOQL literal (LAST_N_DAYS, NEXT_N_DAYS, YESTERDAY, etc.)
        if (rawValue.startsWith('LAST_N_DAYS') || rawValue.startsWith('NEXT_N_DAYS') 
            || rawValue.equalsIgnoreCase('YESTERDAY') 
            || rawValue.equalsIgnoreCase('TODAY') 
            || rawValue.equalsIgnoreCase('TOMORROW')) {
            return 'AND ' + field + ' ' + operator + ' ' + rawValue + ' ';
        }

        // Case 2: ISO 8601 UTC with T and Z (with or without milliseconds)
        if (rawValue.contains('T') && rawValue.endsWith('Z')) {
            // Replace T with space, strip Z so that apex can parse the value
			rawValue = rawValue.replace('T',' ').replace('Z','');
            DateTime dt = DateTime.valueOfGmt(rawValue);
            if (isStart) startDateTime = dt; else endDateTime = dt;
            return 'AND ' + field + ' ' + operator + ' :' + (isStart ? 'startDateTime' : 'endDateTime') + ' ';
        }

        // Case 3: ISO with timezone offset (e.g. 2025-05-30T14:30:00+05:30)
        if (rawValue.contains('T') && (rawValue.contains('+') || rawValue.contains('-'))) {
            String normalized = rawValue.replace('T',' ');
            if (normalized.contains('+')) {
                normalized = normalized.substringBefore('+');
            } else {
                normalized = normalized.substringBeforeLast('-');
            }
            DateTime dt = DateTime.valueOf(normalized);
            if (isStart) startDateTime = dt; else endDateTime = dt;
            return 'AND ' + field + ' ' + operator + ' :' + (isStart ? 'startDateTime' : 'endDateTime') + ' ';
        }
    
        // Case 4: Space-separated DateTime (yyyy-MM-dd HH:mm:ss)
        if (rawValue.contains(' ')) {
            DateTime dt = DateTime.valueOf(rawValue);
            if (isStart) startDateTime = dt; else endDateTime = dt;
            return 'AND ' + field + ' ' + operator + ' :' + (isStart ? 'startDateTime' : 'endDateTime') + ' ';
        }

        // Case 5: Date-only string (yyyy-MM-dd)
        Date d = Date.valueOf(rawValue);
        if (isStart) startDate = d; else endDate = d;
        return 'AND ' + field + ' ' + operator + ' :' + (isStart ? 'startDate' : 'endDate') + ' ';
    }
    
    /**
     * @description Finds or prepares CPC Account records corresponding to Loyalty Accounts.
     * @param loyaltyAccountIds A set of Loyalty Account IDs.
     * @return A CpcMatchingResult wrapper containing lists of accounts to create, link, and maps of existing relationships.
     */
    private CpcMatchingResult matchCpcAccounts(Set<Id> loyaltyAccountIds) {
        CpcMatchingResult result = new CpcMatchingResult();
        // Step 1: Fetch Loyalty Accounts
        result.loyaltyAccountsById = new Map<Id, Account>([SELECT Id, Name, RR_CCID__c, CurrencyIsoCode, SOURCE__c, Dealer_Code_del__c, Dealer_Name__c, DCN__c, Account_Country__c
                                                            	FROM Account 
                                                            		WHERE Id IN :loyaltyAccountIds WITH USER_MODE]);
        
        Map<Id, Account> cpcAccountsById = new Map<Id, Account>();
        // Step 2: Split Loyalty Accounts into two lists and collect ccidSet & countrySet
		// Note: If CPC-CCID is null in such case Splitting loyalty list with/without ccid and using them to get CPC from ACR won't return anything.
		// It will always execute a query with CCID since loyalty have it and will return those CPC which has CCID and later will fail to found contact.
		// will need to remove splitting into list and combine the query for getting CPC from ACR else
		// will need to remove check of ltyAccountWithCcid/ltyAccountWithoutCcid so that it will take all CPC irrespective of CCID present or not. Utimately no pupose of spillitng ltys into lists.
        List<Account> ltyAccountWithCcid = new List<Account>();
        List<Account> ltyAccountWithoutCcid = new List<Account>();
        List<AccountContactRelation> acrWithCcid = new List<AccountContactRelation>();
        List<AccountContactRelation> acrWithoutCcid = new List<AccountContactRelation>();
        // Collect CCIDs and Countries into sets
        Set<String> ccidSet = new Set<String>();
        Set<String> countrySet = new Set<String>();

        for(Account acc : result.loyaltyAccountsById.Values()){
            if(acc.RR_CCID__c != null){
                //ltyAccountWithCcid.add(acc);
                ccidSet.add(acc.RR_CCID__c);
            }
            /*else{
                ltyAccountWithoutCcid.add(acc);
            }*/
            if (acc.Account_Country__c != null) {
            	countrySet.add(acc.Account_Country__c);
        	}
        }

        // Get the commercial accounts as well for Ids - loyaltyAccountsById
        Map<Id, Account> commercials = new Map<Id, Account>([SELECT Id FROM Account 
                                                WHERE RecordType.DeveloperName = :COMMERCIAL_ACC_RT_DEV_NAME
                                                    AND RR_CCID__c IN :ccidSet WITH USER_MODE]);
       
        // Step 3: Query CPC ACRs for Loyalty Accounts with CCID
        /*if(!ltyAccountWithCcid.isEmpty()){
            acrWithCcid = [
                SELECT Id, AccountId, ContactId, Contact.Email, Account.Account_Country__c, Account.RR_CCID__c
                    FROM AccountContactRelation
                    WHERE Account.RecordType.DeveloperName = :PREPAID_CREDIT_RT_DEV_NAME
                      AND Account.RR_CCID__c IN :ccidSet
                      AND Account.Account_Country__c IN :countrySet
                      AND Account.RR_Loyalty_Account_ID__c = null
                	  AND Contact.Inactive__c = false
                WITH SECURITY_ENFORCED
            ];
        }*/
        
        // Step 4: Query CPC ACRs for Loyalty Accounts without CCID
        //if(!ltyAccountWithoutCcid.isEmpty()){
            acrWithoutCcid = [
                SELECT Id, AccountId, ContactId, Contact.Email, Account.Account_Country__c, Account.RR_CCID__c, Account.SOURCE__c
                    FROM AccountContactRelation
                    WHERE Account.RecordType.DeveloperName = :PREPAID_CREDIT_RT_DEV_NAME
                    AND Account.Account_Country__c IN :countrySet
                    AND Account.RR_Loyalty_Account_ID__c = null
					AND Contact.Inactive__c = false
                WITH SECURITY_ENFORCED
            ];
        //}
		
        // Step 5: Query Loyalty ACRs (Rewards contacts)
        List<AccountContactRelation> loyaltyAcrs = [
            SELECT Id, AccountId, ContactId, Contact.Email, Contact.Contact_Type__c, Account.RR_CCID__c, Account.Dealer_Code_del__c,
            	Account.Dealer_Name__c, Account.DCN__c, Account.Account_Country__c, Contact.Role__c, Account.SOURCE__c
                FROM AccountContactRelation
                WHERE (AccountId IN :loyaltyAccountIds OR Account.RR_Loyalty_Account_ID__c IN :loyaltyAccountIds)
              	AND Contact.Role__c = :CONTACT_ROLE
            	AND Contact.Inactive__c = false
            WITH SECURITY_ENFORCED
        ];

        // Step 6: Query Commercial ACRs (Rewards contacts)
        List<AccountContactRelation> commAcrs = [
            SELECT Id, AccountId, ContactId, Contact.Email, Contact.Contact_Type__c, Account.RR_CCID__c, Account.Dealer_Code_del__c,
            	Account.Dealer_Name__c, Account.DCN__c, Account.Account_Country__c, Contact.Role__c
                FROM AccountContactRelation
                WHERE Account.RecordType.DeveloperName = :COMMERCIAL_ACC_RT_DEV_NAME
                AND Account.RR_CCID__c IN :ccidSet
              	AND Contact.Role__c = :CONTACT_ROLE
            	AND Contact.Inactive__c = false
            WITH SECURITY_ENFORCED
        ];
        
        // Step 7: Build maps of AccountId -> Contacts
        Map<Id, Set<Contact>> loyaltyToConMap = new Map<Id, Set<Contact>>();
        Map<Id, Set<Contact>> commToConMap = new Map<Id, Set<Contact>>();
        Map<Id, Set<Contact>> cpcToConMap = new Map<Id, Set<Contact>>();
    
        for (AccountContactRelation acr : loyaltyAcrs) {
            if (!loyaltyToConMap.containsKey(acr.AccountId)) {
                loyaltyToConMap.put(acr.AccountId, new Set<Contact>());
            }
            loyaltyToConMap.get(acr.AccountId).add(acr.Contact);
        }

        for (AccountContactRelation acr : commAcrs) {
            if (!commToConMap.containsKey(acr.AccountId)) {
                commToConMap.put(acr.AccountId, new Set<Contact>());
            }
            commToConMap.get(acr.AccountId).add(acr.Contact);
        }
        
        for (AccountContactRelation acr : acrWithoutCcid) {
            if (!cpcToConMap.containsKey(acr.AccountId)) {
                cpcToConMap.put(acr.AccountId, new Set<Contact>());
                cpcAccountsById.put(acr.AccountId, acr.Account);
            }
            cpcToConMap.get(acr.AccountId).add(acr.Contact);
        }
    	/*
        for (AccountContactRelation acr : acrWithCcid) {
            if (!cpcToConMap.containsKey(acr.AccountId)) {
                cpcToConMap.put(acr.AccountId, new List<Contact>());
                cpcAccountsById.put(acr.AccountId, acr.Account);
            }
            cpcToConMap.get(acr.AccountId).add(acr.Contact);
            System.debug('cpcToConMap with CCID: '+cpcToConMap);
        }*/
        
        // Step 8: Matching loop - Match by CCID/email and prepare accounts to link
        for (Account loyaltyAcc : result.loyaltyAccountsById.values()) {
            List<Contact> loyaltyContacts = new List<Contact>();
            // Add loyalty contacts
            Set<Contact> ltyCons = loyaltyToConMap.get(loyaltyAcc.Id);
            if (ltyCons != null) {
                loyaltyContacts.addAll(ltyCons);
            }
            
            // Add commercial contacts
            for (Account commAcc : commercials.values()) {
                Set<Contact> commCons = commToConMap.get(commAcc.Id);
                if (commCons != null) {
                    loyaltyContacts.addAll(commCons);
                }
            }
            if (loyaltyContacts == null) continue;
            
            Boolean matched = false;
            
            for (Contact lc : loyaltyContacts) {
                for (Id cpcAccId : cpcToConMap.keySet()) {
                    Account cpcAcc = cpcAccountsById.get(cpcAccId);
                    if(loyaltyAcc.SOURCE__c.left(2) == cpcAcc.SOURCE__c.left(2)){
                    // Case 1: Loyalty has CCID - match CPC by CCID + Email
            	        if (loyaltyAcc.RR_CCID__c != null && cpcAcc.RR_CCID__c == loyaltyAcc.RR_CCID__c) {
                            for (Contact cc : cpcToConMap.get(cpcAccId)) {
                                if (lc.Email == cc.Email) {
                                    // Map the Value
                                    cpcAcc.RR_Loyalty_Account_ID__c = loyaltyAcc.Id;
                                    cpcAcc.Dealer_Code_del__c = (loyaltyAcc.Dealer_Code_del__c != null) ? loyaltyAcc.Dealer_Code_del__c : null;
                                    cpcAcc.Dealer_Name__c = (loyaltyAcc.Dealer_Name__c != '') ? loyaltyAcc.Dealer_Name__c : '';
                                    cpcAcc.DCN__c = (loyaltyAcc.DCN__c != null) ? loyaltyAcc.DCN__c : null;
                                    result.accountsToLink.add(cpcAcc);
                                    result.loyaltyIdToExistingCpcId.put(loyaltyAcc.Id, cpcAcc.Id);
                                    matched = true;
                                    break;
                                }
                            }
                        }
                        // Case 2: Loyalty has no CCID - match CPC by Email only
                        if (!matched && loyaltyAcc.RR_CCID__c == null) {
                            for (Contact cc : cpcToConMap.get(cpcAccId)) {
                                if (lc.Email == cc.Email) {
                                     // Map the Value
                                    cpcAcc.RR_Loyalty_Account_ID__c = loyaltyAcc.Id;
                                    cpcAcc.Dealer_Code_del__c = (loyaltyAcc.Dealer_Code_del__c != null) ? loyaltyAcc.Dealer_Code_del__c : null;
                                    cpcAcc.Dealer_Name__c = (loyaltyAcc.Dealer_Name__c != '') ? loyaltyAcc.Dealer_Name__c : '';
                                    cpcAcc.DCN__c = (loyaltyAcc.DCN__c != null) ? loyaltyAcc.DCN__c : null;
                                    result.accountsToLink.add(cpcAcc);
                                    result.loyaltyIdToExistingCpcId.put(loyaltyAcc.Id, cpcAcc.Id);
                                    matched = true;
                                    break;
                                }
                            }
                        }
                    }
                    if (matched) break;
                }
                // If no CPC matched at all - create new CPC instantly
                if (!matched) {
                    Account newCpc = createCpcAccount(loyaltyAcc);
                    if (newCpc != null) {
                        result.accountsToCreate.add(newCpc);
                        result.acrToCreate.put(newCpc.RR_Loyalty_Account_ID__c, lc);                       
                    }
                }
                break;
            }
        }
        return result;
    }
    
    /**
     * @description Factory method to construct a new CPC Account sObject.
     * @param loyaltyAcc The corresponding Loyalty Account record.
     * @return A new Account sObject ready for insertion.
     */
    private Account createCpcAccount(Account loyaltyAcc) {
        String countryCode = loyaltyAcc.Source__c?.left(2);
        if (countryCode == null) return null;

        GC_RR_Countries_Config__mdt countryConfig = COUNTRY_CONFIG_MAP.get(countryCode);
        if (countryConfig == null) {
            errorMessages.add('Warning: No country metadata found for code: ' + countryCode + ' for Loyalty Account ' + loyaltyAcc.Id);
            return null;
        }

        return new Account(
            Name = loyaltyAcc.Name, 
            CurrencyIsoCode = loyaltyAcc.CurrencyIsoCode,
            Country__c = countryCode, 
            Account_Country__c = countryCode, 
            RecordTypeId = CPC_RECORD_TYPE_ID,
            GC_Record_Type__c = PREPAID_CREDIT_RT_DEV_NAME, 
            SOURCE__c = countryCode + CREDIT_SOURCE,
            RR_Loyalty_Account_ID__c = loyaltyAcc.Id, 
            RR_CCID__c = loyaltyAcc.RR_CCID__c,
            Program_Name__c = countryConfig.MasterLabel,
            Dealer_Code_del__c = (loyaltyAcc.Dealer_Code_del__c != null) ? loyaltyAcc.Dealer_Code_del__c : null,
            Dealer_Name__c = (loyaltyAcc.Dealer_Name__c != '') ? loyaltyAcc.Dealer_Name__c : '',
            DCN__c = (loyaltyAcc.DCN__c != null) ? loyaltyAcc.DCN__c : null
        );
    }
    
    /**
     * @description Handles the DML operations for creating and linking CPC Accounts.
     * @param result The CpcMatchingResult containing accounts to process.
     */
    private void handleCpcAccountDml(CpcMatchingResult result) { 
        if (!result.accountsToCreate.isEmpty()) {
            Database.SaveResult[] createResults = Database.insert(result.accountsToCreate, false);
            for (Integer i = 0; i < createResults.size(); i++) {
                Database.SaveResult sr = createResults[i];
                Account originalAccount = result.accountsToCreate[i];
                if (sr.isSuccess()) {
                    result.newlyCreatedCpcMap.put(originalAccount.RR_Loyalty_Account_ID__c, sr.getId());
                    Contact conForAcr = result.acrToCreate.get(originalAccount.RR_Loyalty_Account_ID__c);
                    
                    AccountContactRelation acr = new AccountContactRelation(
                        AccountId = originalAccount.Id,
                        ContactId = conForAcr.Id
                    );
        			Insert acr;
                } else {
                    logErrors('CPC Account creation', originalAccount.Name, sr.getErrors());
                }
            }
        }

        if (!result.accountsToLink.isEmpty()) {
            Map<Id, Account> uniqueAccountsToLink = new Map<Id, Account>();
            for (Account acc : result.accountsToLink) {
                uniqueAccountsToLink.put(acc.Id, acc); // overwrites duplicates instead of throwing error
            }
            
            Database.SaveResult[] updateResults = Database.update(uniqueAccountsToLink.values(), false);
            
            for (Integer i = 0; i < updateResults.size(); i++) {
                if (!updateResults[i].isSuccess()) {
                    logErrors('CPC Account linking', result.accountsToLink[i].Id, updateResults[i].getErrors());
                }
            }
        }
    }
    

    /**
     * @description Logs DML errors to the stateful errorMessages list.
     * @param operation A string describing the DML operation (e.g., 'CPC Account creation').
     * @param recordIdentifier An ID or Name of the record that failed.
     * @param errors The list of Database.Error objects.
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
    
    /**
     * @description Inner wrapper class to hold the results of the CPC matching logic.
     */
    private class CpcMatchingResult {
        List<Account> accountsToCreate = new List<Account>();
        Map<Id, Contact> acrToCreate = new Map<Id, Contact>();
        List<Account> accountsToLink = new List<Account>();
        Map<Id, Account> loyaltyAccountsById = new Map<Id, Account>();
        Map<Id, Id> loyaltyIdToExistingCpcId = new Map<Id, Id>();
        Map<Id, Id> newlyCreatedCpcMap = new Map<Id, Id>(); // Maps Loyalty Account ID -> New CPC Account ID
    }
    
    /*Executions:-
     
        // Date-only (yyyy-MM-dd)
        Database.executeBatch(new GC_LMP_CpcLoyaltyReconcilerBatch('2025-05-30','2025-05-31'));
         
        // Full DateTime with space (yyyy-MM-dd HH:mm:ss)
        Database.executeBatch(new GC_LMP_CpcLoyaltyReconcilerBatch('2025-05-30 00:00:00','2025-05-31 23:59:59'));
         
        // SOQL literal
        Database.executeBatch(new GC_LMP_CpcLoyaltyReconcilerBatch('LAST_N_DAYS:20','TODAY'));
     
        // ISO UTC with T and Z (yyyy-MM-ddTHH:mm:ssZ)
        Database.executeBatch(new GC_LMP_CpcLoyaltyReconcilerBatch('2025-05-30T00:00:00Z','2025-05-31T23:59:59Z'));
     
        // ISO UTC with milliseconds (yyyy-MM-ddTHH:mm:ss.SSSZ)
        Database.executeBatch(new GC_LMP_CpcLoyaltyReconcilerBatch('2025-05-30T00:00:00.000Z','2025-05-31T23:59:59.000Z'));
         
        // ISO with timezone offset (yyyy-MM-ddTHH:mm:ss±hh:mm)
        Database.executeBatch(new GC_LMP_CpcLoyaltyReconcilerBatch('2025-05-30T14:30:00+05:30','2025-05-31T14:30:00+05:30'));
 
	*/
}