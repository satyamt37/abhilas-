public with sharing class GC_RR_CatConsolidationBatch implements Database.Batchable<SObject>, Database.Stateful, Schedulable {
    Integer batchSize = 200;
    String  source;
    GC_RR_Countries_Config__mdt countyConfig;
    
    public void execute(SchedulableContext ctx){
        GC_RR_CatConsolidationBatch batch = new GC_RR_CatConsolidationBatch(this.source, this.batchSize);
        Database.executeBatch(batch, this.batchSize);
    }
    
    public GC_RR_CatConsolidationBatch(String source, Integer batchSize){
        this.batchSize = batchSize;
        this.source = source;
    }
    
    public Database.QueryLocator start(Database.BatchableContext context) {
        this.countyConfig = [
            SELECT Id, Country__c, Consolidation_Cycle_Value__c, Enable_Email_consolodation_match__c
            FROM GC_RR_Countries_Config__mdt 
            WHERE Country__c = :source 
            WITH USER_MODE
        ];
        
        return Database.getQueryLocator([
            SELECT Id, Name, RecordType.Name, Account_Status__c, GC_CA_Virtual_Account_Status__c, 
            Credit_Type__c, RR_Loyalty_Account_ID__c, RR_CCID__c, Email_to_send_Certificate__c, Phone, 
            Source__c, CurrencyISOCode,Cat_Credit_Account_ID__c,RR_Cat_Rewards_Consent_Date__c,RR_Opt_In_Cat_Rewards__c 
            FROM Account 
            WHERE RecordType.Name = 'Virtual Account Type' 
            AND Account_Status__c IN ('ACTIVE', 'EXPIRED') 
            AND GC_CA_Virtual_Account_Status__c IN ('ACTIVE','EXPIRED') 
            AND Credit_Type__c = 'Misc. Prepaids'  
            AND Source__c LIKE :('%' + countyConfig.Country__c + '%')
            AND RR_Loyalty_Account_ID__c = null
            AND Cat_Credit_Account_ID__c = null
            AND RR_CCID__c != null
            AND Email_to_send_Certificate__c != null
      WITH USER_MODE
            ORDER By RR_CCID__c
        ]);
    }
    
    public void execute(Database.BatchableContext context, List<Account> virtualAccounts) {
        List<Account> virtualAccountsToUpdate = new List<Account>();
        List<Account> CCCAccountsToUpdate = new List<Account>();
        List<Account> newCCCAccounts = new List<Account>();
        List<Contact> contactsToCreate = new List<Contact>();
        List<AccountContactRelation> acrToCreate = new List<AccountContactRelation>();
        List<String> ccids = new List<String>(); 
        Set<Id> virtualAccountIds = new Set<Id>();
        List<Account> accountsRemaining = new List<Account>();
        Boolean  makeAMatch = false;
        Id prepaidRecordTypeId = AdminUtility.getAccountRecordTypeId('Prepaid_Credit_Account_Type');
        for (Account acc : virtualAccounts) {
            virtualAccountIds.add(acc.Id);
            ccids.add(acc.RR_CCID__c);
        }
        
        Map<String, Contact> virtualAccountRelatedContacts = getRelatedContactToVirtualAccount(virtualAccountIds);
        Map<String, Account> loyaltyAccountMap =  queryMatchingLoyaltyAccounts(ccids, this.source);
        Map<String, Account> cpcAccountMap =  queryMatchinCPCAccounts(ccids, this.source);
        Map<String, List<Account>> cpcAccountMapList =  queryMatchinCPCExistinAccounts(ccids, this.source);
        
        if (loyaltyAccountMap != null && !loyaltyAccountMap.isEmpty()) {
            accountsRemaining = processAccountMatches(virtualAccounts, loyaltyAccountMap, cpcAccountMapList, virtualAccountsToUpdate, countyConfig.Enable_Email_consolodation_match__c, 'Loyalty',CCCAccountsToUpdate);
            makeAMatch = true;
        }
        if(countyConfig.Enable_Email_consolodation_match__c &&(cpcAccountMap != null && !cpcAccountMap.isEmpty())){
            Set<Id> cccAccountIds = new Set<Id>();
            for (Account acc : cpcAccountMap.values()) {
                cccAccountIds.add(acc.Id);
            } 
        }
        
        if (cpcAccountMap != null && !cpcAccountMap.isEmpty()) {
            
            List<Account> virtualAccountsRemaining;
            if(!accountsRemaining.isEmpty()){
                virtualAccountsRemaining = new List<Account>(accountsRemaining);
            } else {
                virtualAccountsRemaining = new List<Account>(virtualAccounts);
            }
            accountsRemaining = processAccountMatches(virtualAccountsRemaining, cpcAccountMap,cpcAccountMapList , virtualAccountsToUpdate, countyConfig.Enable_Email_consolodation_match__c, 'CCC',CCCAccountsToUpdate);
            makeAMatch = true;
        }
        
        List<Account> virtualAccountsToCreate = new List<Account>();
        if (!accountsRemaining.isEmpty()){
            virtualAccountsToCreate = new List<Account>(accountsRemaining);
        } else if(accountsRemaining.isEmpty() && !makeAMatch ) {
            virtualAccountsToCreate = new List<Account>(virtualAccounts);
        }
        
        If (countyConfig.Enable_Email_consolodation_match__c && !virtualAccountsToCreate.isEmpty()){
            // Ensure only one CCC account is created per CCID and Email
            Map<String, List<Account>> ccidToVirtualAccount = new Map<String, List<Account>>();
            for (Account acc : virtualAccountsToCreate) {
                String key = acc.RR_CCID__c;
                if (ccidToVirtualAccount.containsKey(key)) {
                    ccidToVirtualAccount.get(key).add(acc);
                } else {
                    ccidToVirtualAccount.put(key, new List<Account>{ acc });
                }
            }
           
            if (!virtualAccountsToCreate.isEmpty()) { 
                // Set to track existing RR_CCID__c values in newCCCAccounts
                Set<String> existingCCIDs = new Set<String>();
                for (String key : ccidToVirtualAccount.keySet()) {
                    Account acc = ccidToVirtualAccount.get(key).get(0);
                    
                    // Check if an account with the same RR_CCID__c already exists
                    if (!existingCCIDs.contains(acc.RR_CCID__c)) {
                        Account newCCCAccount = new Account();
                        newCCCAccount.Name = acc.Name;
                        newCCCAccount.CurrencyIsoCode = acc.CurrencyIsoCode;
                        newCCCAccount.Country__c = acc.Source__c.right(2);
                        newCCCAccount.RR_CCID__c = acc.RR_CCID__c;
                        newCCCAccount.Account_Country__c = acc.Source__c.right(2);
                        newCCCAccount.RecordTypeId = prepaidRecordTypeId;
                        newCCCAccount.GC_Record_Type__c = 'Prepaid_Credit_Account_Type';
                        newCCCAccount.SOURCE__c = acc.Source__c.right(2) + '_CPC';
                        newCCCAccount.Email_to_send_Certificate__c = acc.Email_to_send_Certificate__c;
                        
                        if(acc.RR_Cat_Rewards_Consent_Date__c  != NULL){//change 95977 GEB
                            newCCCAccount.RR_Cat_Rewards_Consent_Date__c = acc.RR_Cat_Rewards_Consent_Date__c;//change 95977 GEB
                            newCCCAccount.RR_Opt_In_Cat_Rewards__c = acc.RR_Opt_In_Cat_Rewards__c;//change 95977 GEB    
                        }
                        // Add the new account to the list of CCC accounts to be created
                        newCCCAccounts.add(newCCCAccount);
                        
                        // Add the CCID to the set to prevent duplicates
                        existingCCIDs.add(acc.RR_CCID__c);
                    }
                }
                // Map the populated CCC accounts to Virtual Accounts based on CCID and Email
                Map<Account, List<Account>> cccToVirtualAccount = new Map<Account, List<Account>>();
                
                for (Account cccAcc : newCCCAccounts) {
                    String key = cccAcc.RR_CCID__c;
                    List<Account> relatedVirtualAccounts = ccidToVirtualAccount.get(key);
                    cccToVirtualAccount.put(cccAcc, relatedVirtualAccounts);
                }
                
                if (!newCCCAccounts.isEmpty()) {
                    // Insert new CCC accounts
                    insert newCCCAccounts;
                    
                    for (Account acc : newCCCAccounts) {
                        String key = acc.RR_CCID__c;
                        List<Account> relatedVirtualAccounts = ccidToVirtualAccount.get(key);
                        Account accin = ccidToVirtualAccount.get(key).get(0);
                        for (Account virtualAcc : relatedVirtualAccounts) {
                            if(acc.Email_to_send_Certificate__c == virtualAcc.Email_to_send_Certificate__c ){
                                Account virtualAccToUpdate = new Account();
                                virtualAccToUpdate.Id = virtualAcc.Id;
                                virtualAccToUpdate.Cat_Credit_Account_ID__c = acc.Id;
                                virtualAccToUpdate.Email_to_send_Certificate__c = virtualAcc.Email_to_send_Certificate__c;
                                virtualAccountsToUpdate.add(virtualAccToUpdate);  
                            } 
                            
                        }
                    }
                }
            }
        } else if (!countyConfig.Enable_Email_consolodation_match__c && !virtualAccountsToCreate.isEmpty()) {
            //Ensure only one CCC account is created per CCID
            Map <String, List<Account>> ccidToVirtualAccount = new Map <String, List<Account>>();
            for (Account acc : virtualAccountsToCreate) {
                List<Account> relatedVirtualAccounts = new List<Account>();
                if(ccidToVirtualAccount.containsKey(acc.RR_CCID__c)) {
                    relatedVirtualAccounts = ccidToVirtualAccount.get(acc.RR_CCID__c);
                    relatedVirtualAccounts.add(acc);
                    ccidToVirtualAccount.remove(acc.RR_CCID__c);
                    ccidToVirtualAccount.put(acc.RR_CCID__c,relatedVirtualAccounts);
                } else{
                    relatedVirtualAccounts.add(acc);
                    ccidToVirtualAccount.put(acc.RR_CCID__c,relatedVirtualAccounts);
                }
            }
            // Set to track existing RR_CCID__c values in newCCCAccounts
            Set<String> existingCCIDs = new Set<String>();
            if (virtualAccountsToCreate != null && !virtualAccountsToCreate.isEmpty()){
                for (String accCCID : ccidToVirtualAccount.keySet()) {
                    Account acc = ccidToVirtualAccount.get(accCCID).get(0);
                    // Check if an account with the same RR_CCID__c already exists
                    if (!existingCCIDs.contains(acc.RR_CCID__c)) {
                        Account newCCCAccount = new Account ();
                        newCCCAccount.Name = acc.Name;
                        newCCCAccount.CurrencyIsoCode = acc.CurrencyIsoCode;
                        newCCCAccount.Country__c = acc.Source__c.right(2);
                        newCCCAccount.RR_CCID__c = acc.RR_CCID__c;
                        newCCCAccount.Account_Country__c= acc.Source__c.right(2);
                        newCCCAccount.RecordTypeId = prepaidRecordTypeId;
                        newCCCAccount.GC_Record_Type__c = 'Prepaid_Credit_Account_Type';
                        newCCCAccount.SOURCE__c = acc.Source__c.right(2)+ '_CPC';
                        if(acc.RR_Cat_Rewards_Consent_Date__c  != NULL){//change 95977 GEB
                            newCCCAccount.RR_Cat_Rewards_Consent_Date__c = acc.RR_Cat_Rewards_Consent_Date__c;//change 95977 GEB
                            newCCCAccount.RR_Opt_In_Cat_Rewards__c = acc.RR_Opt_In_Cat_Rewards__c;//change 95977 GEB    
                        }
                        newCCCAccounts.add(newCCCAccount);
                        
                        // Add the CCID to the set to prevent duplicates
                        existingCCIDs.add(acc.RR_CCID__c);
                    }
                }
                //Map the populated CCC accounts to our Virtual Accounts based on CCID
                
                Map<Account, List<Account>> cccToVirtualAccount = new Map<Account, List<Account>> ();
                for(Account cccAcc : newCCCAccounts){
                    List<Account> relatedVirtualAccounts = ccidToVirtualAccount.get(cccAcc.RR_CCID__c);
                    cccToVirtualAccount.put(cccAcc, relatedVirtualAccounts);
                }
                
                
                if (!newCCCAccounts.isEmpty()) {
                    //Insert our new CCC accounts which have been mapped to virtual accounts
                    insert newCCCAccounts;
                    
                    //Loop through inserted keyset
                    for (Account acc : newCCCAccounts) {
                        //Grab the related Virtual Accounts
                        List<Account> relatedVirtualAccounts = ccidToVirtualAccount.get(acc.RR_CCID__c);
                        Account accin = ccidToVirtualAccount.get(acc.RR_CCID__c).get(0);
                        for(Account virtualAcc : relatedVirtualAccounts){
                            Account virtualAccToUpdate = new Account();
                            virtualAccToUpdate.Id = virtualAcc.Id;
                            virtualAccToUpdate.Cat_Credit_Account_ID__c = acc.Id;
                            virtualAccToUpdate.Email_to_send_Certificate__c = virtualAcc.Email_to_send_Certificate__c;
                            virtualAccountsToUpdate.add(virtualAccToUpdate);
                        }
                    }
                }        
            } 
        }
        Set<Id> ccAccountIds = new Set<Id>();
        Set<Id> lyAccountIds = new Set<Id>();
        for(Account Account : virtualAccountsToUpdate){
            if (Account.Cat_Credit_Account_ID__c != null){
                ccAccountIds.add(Account.Cat_Credit_Account_ID__c);
            }
            if (Account.RR_Loyalty_Account_ID__c != null){
                lyAccountIds.add(Account.RR_Loyalty_Account_ID__c);
            }
            
        }
        /// contacts creation for CCC accounts
        Map<String, set<Id>> cccAccountEmailContacts = getRelatedEmailToVirtualAccount(ccAccountIds);
        Map<String, set<Id>> lyAccountEmailContacts = getRelatedEmailToVirtualAccount(lyAccountIds);
        Map<String, set<Id>> cccACR = getRelatedEmailToVirtualAccount(ccAccountIds);
        Map<String, set<Id>> lytACR = getRelatedEmailToVirtualAccount(lyAccountIds);
        // Fetch existing ACR records for CCC and Loyalty Accounts
       Map<String, Set<Id>> cccExistingACR = getRelatedEmailToVirtualAccount(ccAccountIds);
       Map<String, Set<Id>> loyaltyExistingACR = getRelatedEmailToVirtualAccount(lyAccountIds);
        
        ///
        // Process CCC Accounts if there any ACR to create
       List<AccountContactRelation> cccAcrToCreate = createAccountContactRelationsForVirtualAccounts(virtualAccountsToUpdate, cccExistingACR, virtualAccountRelatedContacts, 'Cat_Credit_Account_ID__c');  

       // Process Loyalty Accounts if there any ACR to create
       List<AccountContactRelation> loyaltyAcrToCreate = createAccountContactRelationsForVirtualAccounts(virtualAccountsToUpdate, loyaltyExistingACR, virtualAccountRelatedContacts,'RR_Loyalty_Account_ID__c');
       if (!cccAcrToCreate.isEmpty()) {
            insert cccAcrToCreate;
       }
       if (!loyaltyAcrToCreate.isEmpty()) {
            insert loyaltyAcrToCreate;
        }    
       
       if (!virtualAccountsToUpdate.isEmpty()) {
            update virtualAccountsToUpdate;
        } 
       if (!CCCAccountsToUpdate.isEmpty()) {
            update CCCAccountsToUpdate;
        }     
        
    }
    
    private Map<String, Contact> getRelatedContactToVirtualAccount(Set<Id> virtualAccounts) { 
        Map<String, Contact> virtualAccountRelatedContacts = new Map<String, Contact>();
        
        if (!virtualAccounts.isEmpty()) {
            List<AccountContactRelation> relations = [
                SELECT Contact.Id, Contact.Name, Contact.Email, ContactId, AccountId, IsDirect, Contact.FirstName, Contact.LastName,
                       Contact.MobilePhone, Contact.Mobile_Country_Code__c, Contact.Reason_for_No_Mobile_Number__c, Contact.Fax, Contact.Preferred_Language__c
                FROM AccountContactRelation
                WHERE AccountId IN :virtualAccounts
                AND Contact.Contact_Type__c = 'Other'
                AND Contact.Role__c = 'Rewards'
                AND Contact.Email <> null
                AND Contact.Inactive__c = false
                WITH USER_MODE
                ORDER By CreatedDate asc
            ];
            
            for (AccountContactRelation acr : relations) {
                if (acr.ContactId != null && !virtualAccountRelatedContacts.containsKey(acr.AccountId)) {
                    virtualAccountRelatedContacts.put(acr.AccountId, acr.Contact);
                }
            }
        }
        return virtualAccountRelatedContacts;
    }
    
    private Map<String, set<Id>> getRelatedEmailToVirtualAccount(Set<Id> Accounts) { 
        Map<String, set<Id>> emailAccountCCCRelatedContacts = new Map<String, set<Id>>();
        
        if (!Accounts.isEmpty()) {
            List<AccountContactRelation> relations = [
                SELECT Contact.Id, Contact.Name, Contact.Email, ContactId, AccountId, IsDirect, Contact.FirstName, 
                       Contact.LastName, Contact.MobilePhone, Contact.Mobile_Country_Code__c
                FROM AccountContactRelation
                WHERE AccountId IN :Accounts
                AND Contact.Contact_Type__c = 'Other'
                AND Contact.Role__c = 'Rewards'
                AND Contact.Email <> null
                AND Contact.Inactive__c = false
                WITH USER_MODE
                ORDER By CreatedDate asc
            ];
            
            for (AccountContactRelation acr : relations) {
                if (acr.ContactId != null && !emailAccountCCCRelatedContacts.containsKey(acr.AccountId)) {
                    emailAccountCCCRelatedContacts.put(acr.Contact.Email,   new set<Id>());
                }
                emailAccountCCCRelatedContacts.get(acr.Contact.Email).add(acr.AccountId);
            }
        }
        return emailAccountCCCRelatedContacts;
    }
    
    private List<Account> processAccountMatches(List<Account> accountsList,Map<String, Account> accountMap, Map<String, List<Account>> cpcAccountMapList ,List<Account> virtualAccountsToUpdate, Boolean matchEmail, String loyaltyOrCCC,List<Account> CCCAccountsToUpdate) {
        List<Account> accountsRemaining = new List<Account>();
        Set<Id> accountIds = new Set<Id>();
        for (Account acc : accountMap.values()) {
            accountIds.add(acc.Id);
        }
        //acrMap Grabs contatcs related to either loyaty or CCC accounts
        Map<String, AccountContactRelation> acrMap = matchEmail 
            ? queryMatchingACR(accountIds)
            : new Map<String, AccountContactRelation>();
        
        Map<String, List<AccountContactRelation>> acrMapList = matchEmail 
            ? queryMatchinCPCExistinAcrRecrods(accountIds)
            : new Map<String, List<AccountContactRelation>>();
        
        for (Account acc : accountsList) {
            boolean isMatched = false;
            if(loyaltyOrCCC == 'Loyalty'){
                //Target account is Loyalty account whit the maching CCID 
                Account targetAccount = accountMap.get(acc.RR_CCID__c);
                List<AccountContactRelation> acrTargetList = acrMapList.get(acc.RR_CCID__c);
                // If matchEmail is Enable and We find a contact related to the Loyalty account that have the same email to the virtual account
                if (matchEmail && acrMapList.containsKey(acc.RR_CCID__c)) {
                    //AccountContactRelation acr = acrMap.get(acc.Email_to_send_Certificate__c);
                    for (AccountContactRelation acrAc : acrTargetList) {
                        if (acrAc.Contact.Email ==  acc.Email_to_send_Certificate__c ){
                            acc.RR_Loyalty_Account_ID__c = acrAc.AccountId;  
                            virtualAccountsToUpdate.add(acc);
                            
                        }
                        isMatched = true;
                        break;
                    }
                } else if(accountMap.containsKey(acc.RR_CCID__c)) {
                    acc.RR_Loyalty_Account_ID__c = targetAccount.Id;  
                    virtualAccountsToUpdate.add(acc);
                    isMatched = true;
                }
            }
            if(loyaltyOrCCC == 'CCC'){
                List<Account> targetAccountList = cpcAccountMapList.get(acc.RR_CCID__c);
                Account targetAccount = accountMap.get(acc.RR_CCID__c);
                List<AccountContactRelation> acrTargetList = acrMapList.get(acc.RR_CCID__c);
                if (matchEmail && cpcAccountMapList.containsKey(acc.RR_CCID__c)) {
                    for (AccountContactRelation acrAc : acrTargetList) {
                        if (acrAc.Contact.Email ==  acc.Email_to_send_Certificate__c ){
                            acc.Cat_Credit_Account_ID__c = acrAc.AccountId;  
                            virtualAccountsToUpdate.add(acc);
                             if(acc.RR_Cat_Rewards_Consent_Date__c  != NULL){//change 95977 GEB
                              Account CCCaccount  =  new Account  (id = acrAc.AccountId, RR_Cat_Rewards_Consent_Date__c = acc.RR_Cat_Rewards_Consent_Date__c,RR_Opt_In_Cat_Rewards__c =acc.RR_Opt_In_Cat_Rewards__c);
                              CCCAccountsToUpdate.add(CCCaccount);
                            }
                        }
                    }
                    isMatched = true;
                    break;
                } else if(cpcAccountMapList.containsKey(acc.RR_CCID__c)) {
                    acc.Cat_Credit_Account_ID__c = targetAccount.Id;  
                    virtualAccountsToUpdate.add(acc);
                    isMatched = true;
                    if(acc.RR_Cat_Rewards_Consent_Date__c  != NULL){//change 95977 GEB
                              Account CCCaccount  =  new Account  (id = targetAccount.Id, RR_Cat_Rewards_Consent_Date__c = acc.RR_Cat_Rewards_Consent_Date__c,RR_Opt_In_Cat_Rewards__c =acc.RR_Opt_In_Cat_Rewards__c);
                              CCCAccountsToUpdate.add(CCCaccount);
                            }
                }
            }
            if (!isMatched) {
                accountsRemaining.add(acc);
            }
        }
        return  accountsRemaining;
    }
    
    private Map<String, Account> queryMatchingLoyaltyAccounts(List<String> ccids, String country) {
        Map<String, Account> loyaltyAccounts = new Map<String, Account>(); 
        
        if (ccids.isEmpty()) {
            return loyaltyAccounts;
        }
        country = '%' + country + '%';
        
        List<Account> accounts = [
            SELECT Id, Name, RR_CCID__c 
            FROM Account
            WHERE RecordType.Name = 'Loyalty Account Type' 
            AND RR_CCID__c IN :ccids
            AND Source__c LIKE: country
            WITH USER_MODE
        ];
        
        for (Account acc : accounts) {
            loyaltyAccounts.put(acc.RR_CCID__c, acc);
        }
        
        return loyaltyAccounts;
    }
    private Map<String, Account> queryMatchinCPCAccounts(List<String> ccids, String country) {
        Map<String, Account> loyaltyAccounts = new Map<String, Account>(); 
        
        if (ccids.isEmpty()) {
            return loyaltyAccounts;
        }
        country = '%' + country + '%';
        List<Account> accounts = [
            SELECT Id, Name, RR_CCID__c 
            FROM Account
            WHERE RecordType.Name = 'Cat Credit Account Type' 
            AND RR_CCID__c IN :ccids
            AND Source__c LIKE: country
            WITH USER_MODE
        ];
        for (Account acc : accounts) {
            loyaltyAccounts.put(acc.RR_CCID__c, acc);
        }
        
        return loyaltyAccounts;
    }
    private Map<String, List<Account>> queryMatchinCPCExistinAccounts(List<String> ccids, String country) {
        Map<String, List<Account>> loyaltyAccounts = new Map<String, List<Account>>();
        
        if (ccids.isEmpty()) {
            return loyaltyAccounts;
        }
        
        country = '%' + country + '%';
        List<Account> accounts = [
            SELECT Id, Name, RR_CCID__c,Email_to_send_Certificate__c 
            FROM Account
            WHERE RecordType.Name = 'Cat Credit Account Type' 
            AND RR_CCID__c IN :ccids
            AND Source__c LIKE :country
            WITH USER_MODE
        ];
        
        for (Account acc : accounts) {
            if (!loyaltyAccounts.containsKey(acc.RR_CCID__c)) {
                loyaltyAccounts.put(acc.RR_CCID__c, new List<Account>());
            }
            loyaltyAccounts.get(acc.RR_CCID__c).add(acc);
        }
        
        return loyaltyAccounts;
    }
    private Map<String, List<AccountContactRelation>> queryMatchinCPCExistinAcrRecrods(Set <Id> accountIds) {
        Map<String, List<AccountContactRelation>> ExistinAcrRecrods = new Map<String, List<AccountContactRelation>>();
        
        if (accountIds.isEmpty()) {
            return ExistinAcrRecrods;
        }
        List<AccountContactRelation> contacsByAccounts = [
            SELECT Id, Contact.Email, ContactId, AccountId, Account.RR_CCID__c  
            FROM AccountContactRelation
            WHERE AccountId IN :accountIds
            AND Contact.Contact_Type__c = 'Other'
            AND Contact.Role__c = 'Rewards'
            AND Contact.Email <> null
            AND Contact.Inactive__c = false
            WITH USER_MODE];
        
        for (AccountContactRelation acr : contacsByAccounts) {
            if (!ExistinAcrRecrods.containsKey(acr.Account.RR_CCID__c)) {
                ExistinAcrRecrods.put(acr.Account.RR_CCID__c, new List<AccountContactRelation>());
            }
            ExistinAcrRecrods.get(acr.Account.RR_CCID__c).add(acr);
        }
        
        return ExistinAcrRecrods;
    }
    private Map<String, AccountContactRelation> queryMatchingACR(Set<Id> accountIds) {
        Map<String, AccountContactRelation> acrMap = new Map<String, AccountContactRelation>();
        
        if (accountIds.isEmpty()) {
            return acrMap;
        }
        
        List<AccountContactRelation> acrList = [
            SELECT Id, Contact.Email, ContactId, AccountId 
            FROM AccountContactRelation
            WHERE AccountId IN :accountIds
            AND Contact.Contact_Type__c = 'Other'
            AND Contact.Role__c = 'Rewards'
            AND Contact.Email <> null
            AND Contact.Inactive__c = false
            WITH USER_MODE
        ];
        for (AccountContactRelation acr : acrList) {
            acrMap.put(acr.Contact.Email, acr);
        }
        
        return acrMap;
    }
    
    private List<AccountContactRelation> createAccountContactRelationsForVirtualAccounts(List<Account> virtualAccountsToUpdate, Map<String, Set<Id>> existingACRByEmail, Map<String, Contact> virtualAccountRelatedContacts, String accountField) {
        List<AccountContactRelation> acrToCreate = new List<AccountContactRelation>();

        for (Account virtualAccount : virtualAccountsToUpdate) {
            // Get accountId from the specified field (Cat_Credit_Account_ID__c or RR_Loyalty_Account_ID__c)
            Id accountId = (Id) virtualAccount.get(accountField);
            if (accountId == null) {
                continue; // Skip if no related account
            }
    
            String contactEmail = virtualAccount.Email_to_send_Certificate__c;
            if (String.isEmpty(contactEmail) || !virtualAccountRelatedContacts.containsKey(virtualAccount.Id)) {
                continue; // Skip if no email or related contact
            }
    
            Contact relatedContact = virtualAccountRelatedContacts.get(virtualAccount.Id);
    
            // Check if an ACR already exists for this Contact and Account
            if (!existingACRByEmail.containsKey(contactEmail) || !existingACRByEmail.get(contactEmail).contains(accountId)) {
                // Create new AccountContactRelation
                AccountContactRelation acr = new AccountContactRelation(
                    AccountId = accountId,
                    ContactId = relatedContact.Id
                );
                acrToCreate.add(acr);
    
                // Update tracking map
                if (!existingACRByEmail.containsKey(contactEmail)) {
                    existingACRByEmail.put(contactEmail, new Set<Id>());
                }
                existingACRByEmail.get(contactEmail).add(accountId);
            }
        }
        return acrToCreate;
    }
    
    public void finish(Database.BatchableContext context) {
    }
}