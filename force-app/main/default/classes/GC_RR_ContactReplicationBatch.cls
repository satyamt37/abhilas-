/*
<!--
- @author : CAT FI Perficient
- @File Name : GC_RR_ContactReplicationBatch.cls
- @date : 24 Feb 2026
- @Last Modified By :  
- @Last Modified On :
- @Modification Log :
-
- @description
- A daily scheduled batch job to Sync the contacts from commercial accounts(Cat Card) and Loyalty to the CPC accounts for Intl countries.
- @log
- =======================================================================================
- Date            Developer                            Description
- =======================================================================================
- 24 FEB 2026     CAT FI Perficient (Sakshi Sayre)     Initial Creation
-->
*/
public with sharing class GC_RR_ContactReplicationBatch implements Database.Batchable<SObject>, Database.Stateful, Schedulable{
	// Initialization
	Integer batchSize = 200;
    private static final string LOYALTY_ACC_RT_DEV_NAME = 'Loyalty_Account_Type';
    private static final String PREPAID_CREDIT_RT_DEV_NAME = 'Prepaid_Credit_Account_Type';
    private static final String COMMERCIAL_RT_DEV_NAME = 'Commercial_Account_Type';
    private static final String COUNTRY_MX = 'MX';
    private static final String COUNTRY_AU = 'AU';
    private static final String CREDIT_SOURCE_MX = 'TSYS_MX';
    private static final String CREDIT_SOURCE_AU = 'FISV_AU';
    
    Set<String> sources = new Set<String>();    
    List<AccountContactRelation> acrToCreate = new List<AccountContactRelation>();
    
    public void execute(SchedulableContext ctx){
        GC_RR_ContactReplicationBatch batch = new GC_RR_ContactReplicationBatch();
        Database.executeBatch(batch, this.batchSize);
    }
    
    /*Start Method*/
    public Database.QueryLocator start(Database.BatchableContext bc) {
        // Query for enabled country sources.
        for(GC_RR_Countries_Config__mdt sourceMdt : [
            SELECT Id, Country__c, Loyalty_Source_Value__c, IsIntlCountry__c
            FROM GC_RR_Countries_Config__mdt 
            WHERE IsIntlCountry__c = True
            WITH USER_MODE
        ]) {
            // Always store the raw Loyalty_Source_Value__c
   			sources.add(sourceMdt.Loyalty_Source_Value__c);
            
            if(sourceMdt.Loyalty_Source_Value__c.left(2) == COUNTRY_MX) {
            	sources.add(CREDIT_SOURCE_MX);
            }
            else if(sourceMdt.Loyalty_Source_Value__c.left(2) == COUNTRY_AU){
                sources.add(CREDIT_SOURCE_AU);
            }
        }
        
        String sourcesStr = '\'' + String.join(new List<String>(sources), '\',\'') + '\'';
        
        List<String> fieldsToQuery = new List<String>{
           'Id',
           'Account.Id',
           'Account.RR_Loyalty_Account_ID__c',
           'Account.RecordType.DeveloperName'
        };
            
        String contacts =
            'SELECT ' + String.join(fieldsToQuery, ', ') +
            ' FROM Contact WHERE ' +
    		'(' +
                '(Account.RecordType.DeveloperName = \'' + COMMERCIAL_RT_DEV_NAME + '\' ' +
                'AND Account.RR_Loyalty_Account_ID__c != null) ' +
                'OR ' +
                '(Account.RecordType.DeveloperName = \'' + LOYALTY_ACC_RT_DEV_NAME + '\')' +
            ') ' +
            'AND Account.SOURCE__c IN (' + sourcesStr + ') ' +
            'AND Email != null ' +
            'AND Inactive__c = false ' +
            'AND Id NOT IN (SELECT ContactId FROM AccountContactRelation ' +
            'WHERE Account.RecordType.DeveloperName = \'' + PREPAID_CREDIT_RT_DEV_NAME + '\') ' +
            'WITH SECURITY_ENFORCED ORDER BY CreatedDate ASC';

        return Database.getQueryLocator(contacts);
    }
    
    /*Execute Method*/
    public void execute(Database.BatchableContext bc, List<Contact> contacts) {
    	// Collect the commercial and loyalty account Id w.r.t contact Ids
        Map<Id, Set<Id>> commercialToContacts = new Map<Id, Set<Id>>();
        Map<Id, Set<Id>> loyaltyToContacts = new Map<Id, Set<Id>>();
        
        // Map to CPC data against Loyalty
        Map<Id, Id> loyaltyCpcMap = new Map<Id, Id>();

        for(Contact con : contacts) {
            // Store the commercial account and Loyalty tied to the contact
            if (con.AccountId != null && con.Account.RecordType.DeveloperName == COMMERCIAL_RT_DEV_NAME) {
                if (!commercialToContacts.containsKey(con.AccountId)) {
                    commercialToContacts.put(con.AccountId, new Set<Id>());
                }
                commercialToContacts.get(con.AccountId).add(con.Id);
            }
			if (con.Account.RR_Loyalty_Account_ID__c != null) {
                if (!loyaltyToContacts.containsKey(con.Account.RR_Loyalty_Account_ID__c)) {
                    loyaltyToContacts.put(con.Account.RR_Loyalty_Account_ID__c, new Set<Id>());
                }
                loyaltyToContacts.get(con.Account.RR_Loyalty_Account_ID__c).add(con.Id);
            }
        }
    
        // Now Query the ACR use comm and loyalty Ids to get ACR (Account Contact Relationship)
        List<AccountContactRelation> acrList = [
            SELECT Id, AccountId, ContactId
            	FROM AccountContactRelation
            		WHERE (AccountId IN :commercialToContacts.keySet()
       					OR AccountId IN :loyaltyToContacts.keySet()) WITH USER_MODE];
        
        Map<Id, Set<Id>> accountToContacts  = new Map<Id, Set<Id>>();

        // Iterate over the ACRs to store the values of ACR for the respective contacts and accounts
        for (AccountContactRelation acr : acrList) {
            if (!accountToContacts.containsKey(acr.AccountId)) {
                accountToContacts.put(acr.AccountId, new Set<Id>());
            }
            accountToContacts.get(acr.AccountId).add(acr.ContactId);
        }

		// Query all accounts referenced in acrList
        Map<Id, Account> accountsById = new Map<Id, Account>(
            [SELECT Id, RecordType.DeveloperName, RR_Loyalty_Account_ID__c
                FROM Account
                    WHERE Id IN :accountToContacts.keySet() WITH USER_MODE]
        );
        
        // Query the CPC Accounts from the loyalty accounts
        for (Account cpc : [
            SELECT Id, Name, RR_Loyalty_Account_ID__c FROM Account WHERE RecordType.DeveloperName = :PREPAID_CREDIT_RT_DEV_NAME AND RR_Loyalty_Account_ID__c IN :loyaltyToContacts.keySet() WITH USER_MODE
        ]) {
            loyaltyCpcMap.put(cpc.RR_Loyalty_Account_ID__c, cpc.Id);
        }
        
        for (Id loyaltyAccId : loyaltyCpcMap.keySet()) {
            // CPC Account for the Loyalty Account
            Id cpcAccId = loyaltyCpcMap.get(loyaltyAccId);
            // First check if we have commercial contacts tied to this Loyalty
    		Set<Id> contactIds = new Set<Id>();
			// Step 1: Find or check commercial accounts tied or point to this loyalty
            for (Id commAccId : commercialToContacts.keySet()) {
                Account commAcc = accountsById.get(commAccId); // accountToContacts queried earlier
                if (commAcc != null && commAcc.RecordType.DeveloperName == COMMERCIAL_RT_DEV_NAME && commAcc.RR_Loyalty_Account_ID__c == loyaltyAccId) {
					contactIds.addAll(accountToContacts.get(commAccId));
                }
            }
            
            // Step 2: fallback to loyalty contacts if no commercial found
            if (contactIds.isEmpty() && accountToContacts.containsKey(loyaltyAccId)) {
                contactIds.addAll(accountToContacts.get(loyaltyAccId));
            }
            
            // Step 3: create ACRs
            for (Id conId : contactIds) {
                acrToCreate.add(new AccountContactRelation(
                    AccountId = cpcAccId,
                    ContactId = conId
                ));
            }
        }
        
        // Create the ACRs on CPC
        if(!acrToCreate.isEmpty() && Schema.SObjectType.AccountContactRelation.isCreateable()){
            try{
                SObjectAccessDecision securityDecision = Security.stripInaccessible(AccessType.CREATABLE, acrToCreate);
                insert securityDecision.getRecords();
                System.debug(acrToCreate);
                System.debug(securityDecision.getRecords());
            } catch(Exception e){
                System.debug('Catch Exception');
            }
        }
    }
    
    /*Finish Method*/
    public void finish(Database.BatchableContext bc) {
        
    }
    
    /*Execution*/
	//Database.executeBatch(new GC_RR_ContactReplicationBatch());
}