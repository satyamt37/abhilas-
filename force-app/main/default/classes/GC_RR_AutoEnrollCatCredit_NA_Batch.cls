/*
<!--
- @author : CAT FI Perficient
- @File Name : GC_RR_AutoEnrollCatCredit_NA_Batch.cls
- @date : 12 Feb 2026
- @Last Modified By :  
- @Last Modified On :
- @Modification Log :
-
- @description
- A daily scheduled batch job to create the LTY & share CCC contacts based on the CCID check.
- @log
- =======================================================================================
- Date            Developer                            Description
- =======================================================================================
- 12 FEB 2026     CAT FI Perficient (Sakshi Sayre)     Initial Creation
-->
*/
public with sharing class GC_RR_AutoEnrollCatCredit_NA_Batch implements Database.Batchable<SObject>, Database.Stateful, Schedulable{
	Integer batchSize = 200;
    private final String cycleName;
    private static final string LOYALTY_ACC_RT_DEV_NAME = 'Loyalty_Account_Type';
    private static final String PREPAID_CREDIT_RT_DEV_NAME = 'Prepaid_Credit_Account_Type';
    private static final String VIRTUAL_ACC_RT_NAME = 'Virtual Account Type' ;
    private static final String CREDIT_SOURCE = 'TSYS_VPP_';
    private static final String LTY_SOURCE = '_LTY';
    private static final String CREDIT_TYPE = 'Misc. Prepaids';
    private static final String ACCOUNT_STATUS_ACTIVE = 'Active';
    private static final String LOYALTY_ORIGINATION = 'Cat Credit';
    
    // Stateful member for tracking errors across all batch chunks
    public List<String> errorMessages = new List<String>();
    
    // Initializations
    AccountsDataWrapper result = new AccountsDataWrapper();
    List<String> accountNumbers = new List<String>();
    List<Account> ltyAccToUpdate = new List<Account>();
	Set<String> sources = new Set<String>();
    Set<String> countrySet = new Set<String>();
    
    public void execute(SchedulableContext ctx){
        GC_RR_AutoEnrollCatCredit_NA_Batch batch = new GC_RR_AutoEnrollCatCredit_NA_Batch(this.cycleName);
        Database.executeBatch(batch, this.batchSize);
    }
    
    /**
     * @description Constructor that accepts the cycle name to process.
     * @param cycleName The 'GC_RR_AutoEnrollCatCreditCycle_NA__c' value from country config metadata.
     */
    public GC_RR_AutoEnrollCatCredit_NA_Batch(String cycleName){
        this.cycleName = cycleName;
    }
    
    /*Start Method*/
    /**
     * @description Gathers Account (Misc. Prepaids Virtual Accounts) records.
     * @param BC The BatchableContext.
     * @return A QueryLocator for the records to be processed.
     */
	public Database.QueryLocator start(Database.BatchableContext context) {
       // Query for enabled country sources based on the provided cycle name.
        for(GC_RR_Countries_Config__mdt sourceMdt : [
            SELECT Id, Country__c, Loyalty_Source_Value__c, GC_RR_AutoEnrollCatCreditCycle_NA__c
            FROM GC_RR_Countries_Config__mdt 
            WHERE GC_RR_AutoEnrollCatCreditCycle_NA__c = :cycleName AND IsIntlCountry__c = false
            WITH USER_MODE
        ]) {
            sources.add(CREDIT_SOURCE + sourceMdt.Country__c);
            countrySet.add(sourceMdt.Country__c);
        }
        
		// Collecting Virtual Accounts linked to the consolidated accounts and has no Loyalty Account linked.
        return Database.getQueryLocator([
            SELECT Id, Cat_Credit_Account_ID__r.ID, Cat_Credit_Account_ID__r.Name, Cat_Credit_Account_ID__r.SOURCE__c,
            	Cat_Credit_Account_ID__r.RR_CCID__c
            FROM Account 
            WHERE RecordType.Name = :VIRTUAL_ACC_RT_NAME
            AND Account_Status__c IN ('Active') 
            AND GC_CA_Virtual_Account_Status__c IN ('Active') 
            AND Credit_Type__c = :CREDIT_TYPE 
            AND Source__c IN :sources
            AND RR_Loyalty_Account_ID__c = null
            AND Cat_Credit_Account_ID__c != null
            AND RR_CCID__c != null
            AND Cat_Credit_Account_ID__r.RR_Cat_Rewards_Consent_Date__c != null
			AND RR_Opt_In_Cat_Rewards__c = true
            WITH USER_MODE
        ]);
    }
    
    /*Execute Method*/
    /**
     * @description Processes each chunk of Account records.
     * @param BC The BatchableContext.
     * @param virtualAccounts The list of records for the current chunk.
     */
    public void execute(Database.BatchableContext context, List<Account> virtualAccounts) {
        if (virtualAccounts == null || virtualAccounts.isEmpty()) return;
        
		// Unique Consolidated Accounts (Cat Credit Accounts)
        Set<Id> consolidatedAccountIds = new Set<Id>();
        // Unique CCIDs from Consolidated Accounts
        Set<String> consolidateCCIDs = new Set<String>();
        
        // Collect uniques Consolidated Account IDs and CCIDs
        for (Account acc : virtualAccounts) {
            if (acc.Cat_Credit_Account_ID__r != null) {
                consolidatedAccountIds.add(acc.Cat_Credit_Account_ID__r.Id);
            }
            if (acc.Cat_Credit_Account_ID__r.RR_CCID__c != null) {
            	consolidateCCIDs.add(acc.Cat_Credit_Account_ID__r.RR_CCID__c);
            }
        }

        // Getting a list with brand new account numbers
        accountNumbers = GC_RR_GenerateLoyaltyAccountNumber.getBatchNewLoyaltyAccountNumber(consolidatedAccountIds.size(),consolidatedAccountIds.size(), new List<String>());
        
        // Query the Consolidated Account(CCC) data with all required fields
		Map<String, Account> consolidatedAccToId = new Map<String, Account>();
        for (Account consolidatedAcc : [
            SELECT Id, Name, source__c, RR_CCID__c, RR_Cat_Rewards_Consent_Date__c, Dealer_Code_del__c, Dealer_Name__c, CurrencyIsoCode,
            	Account_Ship_To_Address1__c, Account_Ship_To_Address2__c, Account_Ship_To_City__c, Account_Ship_To_County__c, 
            		Account_Ship_To_Country__c, Account_Ship_To_State_Province__c, Account_Ship_To_Zip_Postal_Code__c
            FROM Account
            WHERE Id IN :consolidatedAccountIds
            AND RecordType.DeveloperName = :PREPAID_CREDIT_RT_DEV_NAME
            WITH USER_MODE
        ]) {
            consolidatedAccToId.put(consolidatedAcc.Id, consolidatedAcc);
        }
        
        // Grab the contact details from CPC ACRs to share same with loyalty account
        List<AccountContactRelation> acrToCcc = new List<AccountContactRelation>();
        Map<Id, Set<Contact>> cccToConMap = new Map<Id, Set<Contact>>();
        acrToCcc = [
                SELECT Id, AccountId, ContactId, Contact.Inactive__c, Account.Account_Country__c 
            	FROM AccountContactRelation
            	WHERE Account.RecordType.DeveloperName = :PREPAID_CREDIT_RT_DEV_NAME 
                    AND Account.Account_Country__c IN :countrySet
            		AND AccountId IN :consolidatedAccountIds
					AND Contact.Inactive__c = false
                WITH USER_MODE
            ];
        
        for (AccountContactRelation acr : acrToCcc) {
            if (!cccToConMap.containsKey(acr.AccountId)) {
                cccToConMap.put(acr.AccountId, new Set<Contact>());
            }
            cccToConMap.get(acr.AccountId).add(acr.Contact);
        }
        
        // Query only loyalty accounts that match Consolidated CCIDs
        Set<String> loyaltyCCIDs = new Set<String>();
        for (Account loyaltyAcc : [
            SELECT Id, RR_CCID__c
            FROM Account
            WHERE RR_CCID__c IN :consolidateCCIDs
            AND RecordType.DeveloperName = :LOYALTY_ACC_RT_DEV_NAME
            WITH USER_MODE
        ]) {
            if (loyaltyAcc.RR_CCID__c != null) {
            	loyaltyCCIDs.add(loyaltyAcc.RR_CCID__c);
            }
        }
        
        Integer iteration = 0;

        for (String consolidatedId : consolidatedAccountIds) {
            // Collect the consolidated account and related contacts
            Account consolidatedAcc = consolidatedAccToId.get(consolidatedId);
            Set<Contact> relatedContactToCcc = cccToConMap.get(consolidatedId);
            // If no Loyalty Account found with matching CCID with CCC Account then process
            if (consolidatedAcc.RR_CCID__c != null && !loyaltyCCIDs.contains(consolidatedAcc.RR_CCID__c)) {
                //Generate a Loyalty Account Number
                //List<String> extList = new List<String>();        
                //List<String> accNumber = GC_RR_GenerateLoyaltyAccountNumber.getBatchNewLoyaltyAccountNumber(1,1,extList);

                // Map the CVR Account to Create
                Account newLoyalty = new Account(
                    Name = consolidatedAcc.Name,
                    AccountNumber = accountNumbers[iteration],
                    RR_Loyalty_Account_Number__c = accountNumbers[iteration],
                    source__c = consolidatedAcc.source__c.left(2) + LTY_SOURCE,
                    Effective_Start_Date__c = consolidatedAcc.RR_Cat_Rewards_Consent_Date__c,
                    RR_Loyalty_Account_Status__c = ACCOUNT_STATUS_ACTIVE,
                    Account_Ship_To_Address1__c = consolidatedAcc.Account_Ship_To_Address1__c,
                    Account_Ship_To_Address2__c = consolidatedAcc.Account_Ship_To_Address2__c,
                    Account_Ship_To_City__c = consolidatedAcc.Account_Ship_To_City__c,
                    Account_Ship_To_County__c = consolidatedAcc.Account_Ship_To_County__c,
                    Account_Ship_To_State_Province__c = consolidatedAcc.Account_Ship_To_State_Province__c,
                    Account_Ship_To_Zip_Postal_Code__c = consolidatedAcc.Account_Ship_To_Zip_Postal_Code__c,
                    Account_Ship_To_Country__c = consolidatedAcc.Account_Ship_To_Country__c,
                    Dealer_Code_del__c = consolidatedAcc.Dealer_Code_del__c,
                    Dealer_Name__c = consolidatedAcc.Dealer_Name__c,
                    RR_CCID__c = consolidatedAcc.RR_CCID__c,
                    RecordTypeId = AdminUtility.getAccountRecordTypeId(LOYALTY_ACC_RT_DEV_NAME),
                    RR_Loyalty_Origination__c = null,
                    CurrencyIsoCode = consolidatedAcc.CurrencyIsoCode
                );
                // Data for DML
                result.accountsToCreate.put(consolidatedAcc.Id, new List<Account>{ newLoyalty });
                result.contactsByCccIdMap.put(consolidatedAcc.Id, relatedContactToCcc);
            }
            iteration +=1;
        }
        handleAccountDml(result);
    }
    
    /*Finish Method*/
    /**
     * @description handle the final update to loyalty.
     * @param BC The BatchableContext.
     */
    public void finish(Database.BatchableContext context) {
        if(result.cccToLtyMap.isEmpty()) return;
		                    
        // Map the Loyalty Origination to update
        for(Id loyaltyId : result.cccToLtyMap.Values()) {
            ltyAccToUpdate.add(new Account(Id = loyaltyId, RR_Loyalty_Origination__c = LOYALTY_ORIGINATION));
        }
         System.debug('GBltyAccToUpdate'+ltyAccToUpdate);
        System.debug('GBlLOYALTY_ORIGINATION'+LOYALTY_ORIGINATION);
        Database.SaveResult[] sr = Database.update(ltyAccToUpdate, true);
        for (Integer i = 0; i < sr.size(); i++) {
            if (!sr[i].isSuccess()) {
                logErrors('CVR origination update', ltyAccToUpdate[i].Id, sr[i].getErrors());
            }
        }
    }
    
    /* Helper Method */
    /**
     * @description Handles the DML operations for creating Loyalty Accounts and ACR.
     * @param result The AccountsDataWrapper containing Data to process for DML.
     */
    private void handleAccountDml(AccountsDataWrapper result) { 
        List<Account> accountsToInsert = new List<Account>();
        List<Id> parentCccIds = new List<Id>(); // parallel list to track CPCs
        
        if (!result.accountsToCreate.isEmpty()) {
            for (Id cccId : result.accountsToCreate.keySet()) {
                for (Account ltyAcc : result.accountsToCreate.get(cccId)) {
                    accountsToInsert.add(ltyAcc);
                    parentCccIds.add(cccId); // same index as ltyAcc
                }
            }
            
            // Insert Loyalty Accounts
            Database.SaveResult[] createResults = Database.insert(accountsToInsert, false);
           	List<AccountContactRelation> acrToCreate = new List<AccountContactRelation>(); // Holds ACR to create
            
            for (Integer i = 0; i < createResults.size(); i++) {
                Database.SaveResult sr = createResults[i];
                Account loyaltyAccount = accountsToInsert[i];
                if (sr.isSuccess()) { 
                    Id loyaltyId = sr.getId();
                    Id cccId = parentCccIds[i]; // same index as the Loyalty record
                    // Build CPC --> Loyalty map after insert
        			result.cccToLtyMap.put(cccId, loyaltyId);
                    
                    // Create the ACR to share the same list of contact from CCC to LTY
					Set<Contact> conForAcr = result.contactsByCccIdMap.get(cccId);
                    for(Contact con : conForAcr){
                        AccountContactRelation acr = new AccountContactRelation(
                        	AccountId = loyaltyId,
                            ContactId = con.Id
                        );
                        acrToCreate.add(acr);
                    }
                } else {
                    logErrors('LTY Account creation', loyaltyAccount.Name, sr.getErrors());
                }
                
            }
            // Perform DML to clone ACRs on LTY
            if(!acrToCreate.isEmpty()){
                Insert acrToCreate;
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
     * @description Inner wrapper class to hold the results.
     */
    private class AccountsDataWrapper {
        Map<Id, List<Account>> accountsToCreate = new Map<Id, List<Account>>();
        Map<Id, Set<Contact>> contactsByCccIdMap = new Map<Id, Set<Contact>>();
    	Map<Id, Id> cccToLtyMap = new Map<Id, Id>();
    }
    
	/*Execution*/
	// Database.executeBatch(new GC_RR_AutoEnrollCatCredit_NA_Batch('Cycle_Name')); Ex: Cycle_1, Cycle_2
}