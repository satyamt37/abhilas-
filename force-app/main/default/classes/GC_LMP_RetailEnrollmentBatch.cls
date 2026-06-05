/**
     * USER STORY: 80997 Lease/Loan CVR Enrollment
     * @description Retail accounts are going to be auto-enrolled into CVR
     * @description Link Retail to exsiting CVR if same CCID exists, otherwise create new CVR and link to retail
     * @description Copy contacts from retail to CVR with role mapping
     */

public with sharing class GC_LMP_RetailEnrollmentBatch implements Database.Batchable<sObject>, Schedulable, Database.Stateful {    
    private static final String CICCode = 'GOVERNMENT (PUBLIC SERVICES)';
    private static final String RECORDTYPE = 'Loyalty_Account_Type';
    private static final String ORIGINATION = 'Lease Loan';
    private static final String MANAGEDBRANCHCODE = '040';
    private static final String REWARDSCONTACT = 'Rewards';
    private static final String ROLE = 'Executive/Owner (Decision Maker)';
    private static List<GC_RR_Countries_Config__mdt> configs;
    private static Set<String> branchCodes;
    private static Datetime rwdCutOff;
    private static Map<String, Datetime> branchToCutOff;
    
    private static Id loyaltyRecordTypeId {
        get {
            if (loyaltyRecordTypeId == null) {
                loyaltyRecordTypeId = Schema.SObjectType.Account
                    .getRecordTypeInfosByDeveloperName().get(RECORDTYPE).getRecordTypeId();
            }
            return loyaltyRecordTypeId;
        }
        set;
    }
    
    @TestVisible private List<Account> retailAccsToUpdate = new List<Account>(); 
    @TestVisible private List<Account> createCVRs = new List<Account>();
    @TestVisible private List<Account> cvrAccsToUpdate = new List<Account>();
    @TestVisible private List<AccountContactRelation> createContactRelations = new List<AccountContactRelation>();
    @TestVisible private List<Contact> createCVRDuplicateContacts = new List<Contact>();
    @TestVisible private Map<String, Id> mapCVRtoRetailAcc = new Map<String, Id>();
    @TestVisible private Map<Integer, ContactRelationInfo> ltyContactRelations = new Map<Integer, ContactRelationInfo>();
    private Map<String, Set<Id>> existingContactRelations = new Map<String, Set<Id>>();

    public GC_LMP_RetailEnrollmentBatch() {}

     @TestVisible
    private static void getConfigs() {
        configs = [SELECT Label, RWDS_CUT_OFF_DT_RTL__c, 
                               RWDS_BR_CD_RTL__c, Country__c 
                           FROM GC_RR_Countries_Config__mdt
                           WITH USER_MODE];
        
        if (configs == null || configs.isEmpty()) {
            if (Test.isRunningTest()) {
                branchCodes = new Set<String>{'040', '005', '702'};
                rwdCutOff = Datetime.now().addDays(-30);
                branchToCutOff = new Map<String, Datetime>();
                for (String branchCode : branchCodes) {
                    branchToCutOff.put(branchCode, rwdCutOff);
                }
                configs = new List<GC_RR_Countries_Config__mdt>();
                return;
            }
        }
        
        // Combine all branch codes and create branch-to-cutoff mapping
        branchCodes = new Set<String>();
        rwdCutOff = null;
        branchToCutOff = new Map<String, Datetime>();
        
        for (GC_RR_Countries_Config__mdt config : configs) {
            // Process branch codes and map each to its cut-off date
            if (String.isNotBlank(config.RWDS_BR_CD_RTL__c)) {
                for (String code : config.RWDS_BR_CD_RTL__c.split(',')) {
                    String trimmedCode = code.trim();
                    if (String.isNotBlank(trimmedCode)) {
                        branchCodes.add(trimmedCode);
                        // Map each branch code to its specific cut-off date
                        branchToCutOff.put(trimmedCode, config.RWDS_CUT_OFF_DT_RTL__c);
                    }
                }
            }
            
            if (config.RWDS_CUT_OFF_DT_RTL__c != null && rwdCutOff == null) {
                rwdCutOff = config.RWDS_CUT_OFF_DT_RTL__c;
            }
        }
    }

    public Database.QueryLocator start(Database.BatchableContext bc) {
        if (configs == null || branchCodes == null || branchToCutOff == null) {
            getConfigs();
        }
        if (configs.isEmpty()) return null; 
    
        return Database.getQueryLocator([
            SELECT Id, Account__c, Account__r.RR_CCID__c, Name, Account__r.CIC_Code__c, Profit_Center_Code__c, 
                    CreatedDate, Booking_Date__c, Commencement_Date__c, Account__r.Source__c, 
                    Branch__c, Dealer_Code__c, Dealer_Name__c
            FROM Contract_c__c
            WHERE Branch__c IN :branchCodes AND Account__r.CIC_Code__c != :CICCode
            AND Account__r.RR_Loyalty_Account_ID__c = null
            AND Account__r.RR_CCID__c != null
            AND Id = 'a0AO2000008wK5HMAU'
            AND CreatedDate >= :rwdCutOff
            WITH USER_MODE
        ]);

    }

    public void execute(Database.BatchableContext bc, List<Contract_c__c> contracts) {
        if (contracts == null || contracts.isEmpty()) return;
        getConfigs();
        
        // Step 1: Filter and prep
        List<Contract_c__c> validContracts = filterContractsByCutOffDate(contracts);
        if (validContracts.isEmpty()) return;
        
        // Step 2: Bulk data collection
        AccountInfo ai = getAccountInfo(validContracts);
        
        // Step 3: Process accounts
        processRetailAccounts(ai);
        
        // Step 4: Execute DML operations
        updateRecords();
    }

    // Filter contracts based on their branch-specific cut-off dates
    @TestVisible
    private List<Contract_c__c> filterContractsByCutOffDate(List<Contract_c__c> contracts) {
        List<Contract_c__c> validContracts = new List<Contract_c__c>();        
        if (branchToCutOff == null) { return contracts; }
        
        for (Contract_c__c contract : contracts) {
            if (String.isNotBlank(contract.Branch__c)) {
                Datetime cutOffDate = branchToCutOff.get(contract.Branch__c);
                // Include contract if no cut-off date defined or contract created after cut-off
                Datetime contractCreatedDate = contract.CreatedDate;
                if (cutOffDate == null || (contractCreatedDate != null && contractCreatedDate >= cutOffDate)) {
                    validContracts.add(contract);
                }
            } else {
                // Include contracts with blank branch codes
                validContracts.add(contract);
            }
        }
        return validContracts;
    }

    @TestVisible
    private Map<String, Account> getExistingCVR(Set<String> ccidsToQuery){
        Map<String, Account> existingCVRsByCCID = new Map<String, Account>();
        if(ccidsToQuery == null || ccidsToQuery.isEmpty()){  return existingCVRsByCCID; }
        
        List<Account> existingCVRs = [SELECT Id, RR_CCID__c, Name, Source__c, RecordType.DeveloperName
                                        FROM Account 
                                        WHERE RR_CCID__c IN :ccidsToQuery 
                                        AND RecordType.DeveloperName = :RECORDTYPE
                                        WITH USER_MODE];
            
        for(Account cvrAccount : existingCVRs){
            existingCVRsByCCID.put(cvrAccount.RR_CCID__c, cvrAccount);
        }
        return existingCVRsByCCID;
    }

    @TestVisible
    private Map<Id, List<Contact>> getContacts(Set<Id> retailAccountIds) {
        Map<Id, List<Contact>> contactsByAccountId = new Map<Id, List<Contact>>();
        
        if (retailAccountIds == null || retailAccountIds.isEmpty()) {
            return contactsByAccountId;
        }

        // Direct contacts only, using a single query to minimize SOQL usage.
        for (Contact con : [
            SELECT Id, FirstName, LastName, Name, Title, Email, Role__c, AccountId
            FROM Contact
            WHERE AccountId IN :retailAccountIds
            WITH USER_MODE
        ]) {
            if (!contactsByAccountId.containsKey(con.AccountId)) {
                contactsByAccountId.put(con.AccountId, new List<Contact>());
            }
            contactsByAccountId.get(con.AccountId).add(con);
        }
        
        return contactsByAccountId;
    }

    @TestVisible
    private void linkRetailToCVR(Account retailAcc, Id existingCVRAccId, List<Contact> retailContacts, 
                                Boolean hasManagedBranch, Account existingCVRForUpdate,
                                Boolean hasRewardsContactOnCVR) {
        
        // link retail to existing CVR
        Account updateRetailAcc = new Account(
            Id = retailAcc.Id, 
            RR_Loyalty_Account_ID__c = existingCVRAccId
        );
        retailAccsToUpdate.add(updateRetailAcc);

        // Check if existing CVR needs managed branch settings
        if (hasManagedBranch != null && hasManagedBranch && existingCVRForUpdate != null) {
            updateExistingManagedBranchCVR(existingCVRForUpdate);
        }

        // Process contacts 
        if (retailContacts != null && !retailContacts.isEmpty()) {
            Contact rewardsContact = isRewardsContact(retailContacts);
            createAccountContactRelation(retailContacts, existingCVRAccId, rewardsContact);
            if (rewardsContact != null && hasRewardsContactOnCVR != true) {
                createDuplicateCVRContact(rewardsContact, existingCVRAccId);
            }
        }
    }

    @TestVisible
    private void createNewCVR(Id retailAccId, Account retailAcc, List<Contract_c__c> accContracts, List<Contact> retailContacts, 
                                String accountNumber, Map<String, Id> dealerLocationsByCode) {
        
            Contract_c__c oldest = getOldestContract(accContracts);
            Account newCVR = createCVRAccount(retailAcc, accountNumber, oldest, dealerLocationsByCode);
            createCVRs.add(newCVR);
            
            Integer cvrIndex = createCVRs.size() - 1;
            mapCVRtoRetailAcc.put(String.valueOf(cvrIndex), retailAccId);
        
            Account updateRetailAcc = new Account(
                Id = retailAccId 
            );
            retailAccsToUpdate.add(updateRetailAcc);
        
            // Store contact info
            if (retailContacts != null && !retailContacts.isEmpty()) {
                Contact rewardsContact = isRewardsContact(retailContacts);
                ltyContactRelations.put(createCVRs.size() - 1, 
                    new ContactRelationInfo(retailContacts, rewardsContact));
            }
    }

    @TestVisible
    private Contract_c__c getOldestContract(List<Contract_c__c> contracts){
        if (contracts == null || contracts.isEmpty()) { return null; }
    
        Contract_c__c oldest = contracts[0];
        for (Contract_c__c con : contracts) {
            if (con.Booking_Date__c != null && oldest.Booking_Date__c != null) {
                if (con.Booking_Date__c < oldest.Booking_Date__c) {
                    oldest = con;
                }
            } else if (con.Booking_Date__c != null && oldest.Booking_Date__c == null) {
                oldest = con;
            }
        }
        return oldest;
    }

    @TestVisible
    private Map<String, Id> getDealerInfo(Set<String> dealerCodes){
        Map<String, Id> dealerLocationIdsByCode = new Map<String, Id>();
        if (dealerCodes == null || dealerCodes.isEmpty()) { return dealerLocationIdsByCode; }

            for (Dealer_Location__c loc : [
                SELECT Id, Name, Dealer_Code__c, Dealer_Name__c 
                FROM Dealer_Location__c 
                WHERE Name IN :dealerCodes
                WITH USER_MODE
            ]) {
                dealerLocationIdsByCode.put(loc.Name, loc.Id);
            }
        return dealerLocationIdsByCode;
    }

    @TestVisible
    private Map<Id, Account> getAccData(Set<Id> retailAccountIds) {
        Map<Id, Account> accDataMap = new Map<Id, Account>();
        
        if (retailAccountIds == null || retailAccountIds.isEmpty()) { 
            return accDataMap; 
        }
    
            List<Account> accounts = [
                SELECT Id, Name, Source__c, Account_Ship_To_Address1__c, Account_Ship_To_Address2__c,
                       Account_Ship_To_City__c, Account_Ship_To_County__c, RR_CCID__c,
                       Account_Ship_To_State_Province__c, Account_Ship_To_Zip_Postal_Code__c,
                       Account_Ship_To_Country__c
                FROM Account 
                WHERE Id IN :retailAccountIds
                WITH USER_MODE
            ];
            
            for (Account acc : accounts) {
                accDataMap.put(acc.Id, acc);
            }
        
        return accDataMap;
    }
    
    @TestVisible
    private void getExistingContactRelations(Set<String> ccids, Map<Id, List<Contact>> contactsByAccountId) {
        if (contactsByAccountId == null || contactsByAccountId.isEmpty()) {
            return;
        }  
        Set<Id> allContactIds = new Set<Id>();
        
        for (List<Contact> contacts : contactsByAccountId.values()) {
            if (contacts != null && !contacts.isEmpty()) {
                for (Contact con : contacts) {
                    allContactIds.add(con.Id);
                }
            }
        }
        
        if (allContactIds.isEmpty()) { return; }
        
        Map<String, Set<Id>> existingRelationsByAccount = new Map<String, Set<Id>>();
        for (AccountContactRelation existing : [
            SELECT AccountId, ContactId FROM AccountContactRelation 
            WHERE ContactId IN :allContactIds
            WITH USER_MODE
        ]) {
            String accountKey = String.valueOf(existing.AccountId);

            if (!existingRelationsByAccount.containsKey(accountKey)) {
                existingRelationsByAccount.put(accountKey, new Set<Id>());
            }
            existingRelationsByAccount.get(accountKey).add(existing.ContactId);
        }
        
        existingContactRelations = existingRelationsByAccount;
    }

    @TestVisible
    private Set<Id> getCVRAccountsWithRewardsContact(Set<Id> cvrAccountIds) {
        Set<Id> cvrAccountsWithRewardsContact = new Set<Id>();
        if (cvrAccountIds == null || cvrAccountIds.isEmpty()) {
            return cvrAccountsWithRewardsContact;
        }

        for (Contact existingRewardsContact : [
            SELECT AccountId
            FROM Contact
            WHERE AccountId IN :cvrAccountIds
            AND Role__c = :REWARDSCONTACT
            WITH USER_MODE
        ]) {
            if (existingRewardsContact.AccountId != null) {
                cvrAccountsWithRewardsContact.add(existingRewardsContact.AccountId);
            }
        }

        return cvrAccountsWithRewardsContact;
    }

    @TestVisible
    private Account createCVRAccount(Account retailAcc, String accountNumber, Contract_c__c oldestCon, Map<String, Id> dealerLocationsByCode){  
        Account newCVR = new Account();
        newCVR.RecordTypeId = loyaltyRecordTypeId;
        newCVR.Source__c = retailAcc.Source__c.left(2) + '_LTY';
        newCVR.RR_CCID__c = retailAcc.RR_CCID__c;
        newCVR.Effective_Start_Date__c = (oldestCon != null) ? oldestCon.Booking_Date__c : null;
        newCVR.RR_Loyalty_Account_Status__c = 'Active';
        newCVR.Name = retailAcc.Name;
        newCVR.Rewards_Enrollment__c = retailAcc.Rewards_Enrollment__c = true; 

        // Use generated AccountNumber
        if (String.isNotBlank(accountNumber)) {
            newCVR.AccountNumber = accountNumber;
        }

        //Managed Branch
        if(oldestCon != null && oldestCon.Branch__c == MANAGEDBRANCHCODE){
            newCVR.GC_CA_ManagedAccount__c = true;
            newCVR.Block_Cat_Card_Earnings__c = true;
            newCVR.RR_Block_Milestone_Rewards__c = true;
        }

        //Address
        newCVR.Account_Ship_To_Address1__c = retailAcc.Account_Ship_To_Address1__c;
        newCVR.Account_Ship_To_Address2__c = retailAcc.Account_Ship_To_Address2__c;
        newCVR.Account_Ship_To_City__c = retailAcc.Account_Ship_To_City__c;
        newCVR.Account_Ship_To_County__c = retailAcc.Account_Ship_To_County__c;
        newCVR.Account_Ship_To_State_Province__c = retailAcc.Account_Ship_To_State_Province__c;
        newCVR.Account_Ship_To_Zip_Postal_Code__c = retailAcc.Account_Ship_To_Zip_Postal_Code__c;
        newCVR.Account_Ship_To_Country__c = retailAcc.Account_Ship_To_Country__c;
        
        // Dealer
        if (oldestCon != null && String.isNotBlank(oldestCon.Dealer_Code__c)) {
            Id dealerLocationId = dealerLocationsByCode?.get(oldestCon.Dealer_Code__c);
            if (dealerLocationId != null) {
                newCVR.Dealer_Code_del__c = dealerLocationId;
            } 
            // set dealer name from contract as fallback
            newCVR.Dealer_Name__c = oldestCon.Dealer_Name__c;
        }

        return newCVR;
    }

    @TestVisible // managed contracts 
    private Map<Id, Boolean> getManagedBranchAccounts(Set<Id> retailAccountIds) {
        Map<Id, Boolean> managedBranchMap = new Map<Id, Boolean>();
        
        if (retailAccountIds == null || retailAccountIds.isEmpty()) {
            return managedBranchMap;
        }

        for (Id accId : retailAccountIds) {
            managedBranchMap.put(accId, false);
        }
        
        // Query for managed branch contracts
        for (Contract_c__c contract : [
            SELECT Account__c 
            FROM Contract_c__c 
            WHERE Account__c IN :retailAccountIds 
            AND Branch__c = :MANAGEDBRANCHCODE
            WITH USER_MODE
        ]) {
            managedBranchMap.put(contract.Account__c, true);
        }
        
        return managedBranchMap;
    }
    
    // Existing CVRs that need managed branch updates
    @TestVisible 
    private Map<Id, Account> getExistingManagedBranchCVR(List<Account> existingCVRs) {
        Map<Id, Account> cvrUpdateMap = new Map<Id, Account>();
        
        if (existingCVRs == null || existingCVRs.isEmpty()) {
            return cvrUpdateMap;
        }
        
        Set<Id> cvrIds = new Set<Id>();
        for (Account cvr : existingCVRs) {
            cvrIds.add(cvr.Id);
        }
        
        for (Account cvr : [
            SELECT Id, GC_CA_ManagedAccount__c, Block_Cat_Card_Earnings__c, RR_Block_Milestone_Rewards__c
            FROM Account 
            WHERE Id IN :cvrIds 
            AND (GC_CA_ManagedAccount__c != true 
                    OR Block_Cat_Card_Earnings__c != true 
                    OR RR_Block_Milestone_Rewards__c != true)
            WITH USER_MODE
        ]) {
            cvrUpdateMap.put(cvr.Id, cvr);
        }
        
        return cvrUpdateMap;
    }
    
    @TestVisible
    private void updateExistingManagedBranchCVR(Account existingCVR) {
        if (existingCVR != null) {
            Account updateCVR = new Account(
                Id = existingCVR.Id,
                GC_CA_ManagedAccount__c = true,
                Block_Cat_Card_Earnings__c = true,
                RR_Block_Milestone_Rewards__c = true
            );
            
            Map<Id, Account> updateMap = new Map<Id, Account>(cvrAccsToUpdate);
            Account existingUpdate = updateMap.get(existingCVR.Id);
            
            if (existingUpdate != null) {
                existingUpdate.GC_CA_ManagedAccount__c = true;
                existingUpdate.Block_Cat_Card_Earnings__c = true;
                existingUpdate.RR_Block_Milestone_Rewards__c = true;
            } else {
                cvrAccsToUpdate.add(updateCVR);
            }
        }
    }

    @TestVisible
    private Contact isRewardsContact(List<Contact> contacts){
        if(contacts == null || contacts.isEmpty()){ return null; }

        // If only one contact exists, set them as rewards contact.
        if (contacts.size() == 1) {
            return contacts[0];
        }

        for (Contact con : contacts) {
            if (con.Role__c == ROLE){
                    return con;
                }
        }
        return null;
    }

    @TestVisible // FUTURE GB and UK are different. Will need to adjust in the future
    private Boolean isMatchingLtySource(Account retailAcc, Account existingCVR) {
        if (retailAcc == null || existingCVR == null) { return false; }
        if (String.isBlank(retailAcc.Source__c) || retailAcc.Source__c.length() < 2) { return false; }
        if (String.isBlank(existingCVR.Source__c)) { return false; }

        String expectedLtySource = retailAcc.Source__c.left(2) + '_LTY';
        return existingCVR.Source__c == expectedLtySource;
    }

    @TestVisible
    private void createAccountContactRelation(List<Contact> retailContacts, Id ltyId, Contact rewardsCon){
        if (retailContacts == null || retailContacts.isEmpty() || ltyId == null) { return; }
    
        String accountKey = String.valueOf(ltyId);
        Set<Id> existingContactIds = existingContactRelations.get(accountKey);
        if (existingContactIds == null) {
            existingContactIds = new Set<Id>();
        }
    
        // Only create relationships for contacts that don't already have them
        for (Contact con : retailContacts){
            if (con.Id != null && !existingContactIds.contains(con.Id)) {
                AccountContactRelation rel = new AccountContactRelation();
                rel.AccountId = ltyId;
                rel.ContactId = con.Id;
                rel.IsActive = true;
                if(con.Id == rewardsCon?.Id){
                    rel.Roles = REWARDSCONTACT;
                }
                createContactRelations.add(rel);
            }
        }
    }

    @TestVisible
    private void updateRecords() {
        final GC_CVA_Utilities.SecureSave secureSave = new GC_CVA_Utilities.SecureSave(System.AccessLevel.USER_MODE);
            
        // Step 1: Create new CVR accounts
        if (!createCVRs.isEmpty()) {       
            List<Database.SaveResult> insertResults = secureSave.DoInsert(createCVRs);
            
            // Update createCVRs with their newly assigned IDs
            for (Integer i = 0; i < insertResults.size() && i < createCVRs.size(); i++) {
                if (insertResults[i].isSuccess()) {
                    createCVRs[i].Id = insertResults[i].getId();
                }
            }
            
            // Step 2: Update CVR origination fields after creation
            updateCVROrigination();
            // Step 3: Link Retail to CVR
            updateRetailAccountLinks(); 
            // Step 4: Create contact relations 
            createCVRContactRelations();
        }
        
        // Step 4: Update retail accounts with CVR linkage
        if (!retailAccsToUpdate.isEmpty()) {
            secureSave.DoUpdate(retailAccsToUpdate);
         }
        
        // Step 5: Update existing CVR accounts
        if (!cvrAccsToUpdate.isEmpty()) {
            secureSave.DoUpdate(cvrAccsToUpdate);
        }
        
        // Step 6: Create contact relationships
        if (!createContactRelations.isEmpty()) {
            secureSave.DoInsert(createContactRelations);
        }

        // Step 7: Create duplicate contacts on new CVR accounts
        if (!createCVRDuplicateContacts.isEmpty()) {
            secureSave.DoInsert(createCVRDuplicateContacts);
        }
    }

    // Update CVR origination field after account creation (when member flow kicks off)
    @TestVisible
    private void updateCVROrigination() {
        if (Test.isRunningTest()) { return; }
        
        List<Account> cvrOriginationUpdates = new List<Account>();
        
        for (Account cvrAcc : createCVRs) {
            if (cvrAcc.Id != null) {
                Account originationUpdate = new Account(
                    Id = cvrAcc.Id,
                    RR_Loyalty_Origination__c = ORIGINATION,
                    RR_Loyalty_Account_Number__c = cvrAcc.AccountNumber
                );
                cvrOriginationUpdates.add(originationUpdate);
            }
        }
        
        if (!cvrOriginationUpdates.isEmpty()) {
            final GC_CVA_Utilities.SecureSave secureSave = new GC_CVA_Utilities.SecureSave(System.AccessLevel.USER_MODE);
            secureSave.DoUpdate(cvrOriginationUpdates);
        }
    }
    
    // Update retail account links after CVR creation
    @TestVisible
    private void updateRetailAccountLinks() {
        Map<Id, Account> retailAccountsMap = new Map<Id, Account>();
        for (Account retailAcc : retailAccsToUpdate) {
            retailAccountsMap.put(retailAcc.Id, retailAcc);
        }
        
        for (String indexStr : mapCVRtoRetailAcc.keySet()) {
            Integer cvrIndex = Integer.valueOf(indexStr);
            Id retailAccId = mapCVRtoRetailAcc.get(indexStr);
            
            if (cvrIndex < createCVRs.size() && createCVRs[cvrIndex].Id != null) {
                Id cvrId = createCVRs[cvrIndex].Id;
                Account retailAccToUpdate = retailAccountsMap.get(retailAccId);
                if (retailAccToUpdate != null) {
                    retailAccToUpdate.RR_Loyalty_Account_ID__c = cvrId;
                } else {
                    // Retail account not found in update map - create new update record
                    Account newUpdate = new Account(
                        Id = retailAccId,
                        RR_Loyalty_Account_ID__c = cvrId
                    );
                    retailAccsToUpdate.add(newUpdate);
                }
            } 
        }
    }

    // Create contact relations after CVR accounts have been inserted and have IDs
    @TestVisible
    private void createCVRContactRelations() {
        for (Integer i : ltyContactRelations.keySet()) {
            if (i < createCVRs.size()) {
                Account insertedCVR = createCVRs[i];
                ContactRelationInfo relationInfo = ltyContactRelations.get(i);
                
                if (insertedCVR.Id != null) {
                    createAccountContactRelation(relationInfo.retailContacts, insertedCVR.Id, relationInfo.rewardsContact);
                    if (relationInfo.rewardsContact != null) {
                        createDuplicateCVRContact(relationInfo.rewardsContact, insertedCVR.Id);
                    }
                }
            }
        }
    }

    // Create a duplicate of the rewards contact directly on the new CVR account with Role set to 'Rewards'
    @TestVisible
    private void createDuplicateCVRContact(Contact rewardsContact, Id cvrAccountId) {
        if (rewardsContact == null || cvrAccountId == null) { return; }

        Contact dupContact = new Contact(
            FirstName = rewardsContact.FirstName,
            LastName = rewardsContact.LastName,
            Title = rewardsContact.Title,
            Email = rewardsContact.Email,
            Role__c = 'Rewards',
            AccountId = cvrAccountId
        );
        createCVRDuplicateContacts.add(dupContact);
    }

    public void execute(SchedulableContext sc) {
        GC_LMP_RetailEnrollmentBatch btch = new GC_LMP_RetailEnrollmentBatch();
        Database.executeBatch(btch, 200);
    }
    
    public void finish(Database.BatchableContext bc) {}

    @TestVisible
    private class ContactRelationInfo {
        public List<Contact> retailContacts;
        public Contact rewardsContact;
        
        @TestVisible
        public ContactRelationInfo(List<Contact> retailContacts, Contact rewardsContact) {
            this.retailContacts = retailContacts;
            this.rewardsContact = rewardsContact;
        }
    }
    

    @TestVisible
    private class AccountInfo {
        public Map<Id, List<Contract_c__c>> retailAccContracts;
        public Map<String, Account> existingCVRsByCCID;
        public Map<Id, List<Contact>> contactsByAccountId;
        public Map<String, Id> dealerLocationsByCode;
        public Map<Id, Account> existingManagedCVRUpdate;
        public Set<Id> cvrAccountsWithRewardsContact;
        public Map<Id, Account> accDataMap;
        public List<String> accountNumbers;
        public Set<Id> retailAccToCVR;
        
        public AccountInfo() {
            this.retailAccContracts = new Map<Id, List<Contract_c__c>>();
            this.existingCVRsByCCID = new Map<String, Account>();
            this.contactsByAccountId = new Map<Id, List<Contact>>();
            this.dealerLocationsByCode = new Map<String, Id>();
            this.existingManagedCVRUpdate = new Map<Id, Account>();
            this.cvrAccountsWithRewardsContact = new Set<Id>();
            this.accDataMap = new Map<Id, Account>();
            this.accountNumbers = new List<String>();
            this.retailAccToCVR = new Set<Id>();
        }
    }
    
    @TestVisible
    private AccountInfo getAccountInfo(List<Contract_c__c> validContracts) {
        AccountInfo info = new AccountInfo();
        Set<String> getCCIDs = new Set<String>();
        Set<Id> retailAccountIds = new Set<Id>();
        Set<String> dealerCodes = new Set<String>();
        
        info.retailAccContracts = groupContractsByAccount(validContracts, getCCIDs, retailAccountIds, dealerCodes);
        info.existingCVRsByCCID = getExistingCVR(getCCIDs);
        info.contactsByAccountId = getContacts(retailAccountIds);
        info.dealerLocationsByCode = getDealerInfo(dealerCodes);
        info.existingManagedCVRUpdate = getExistingManagedBranchCVR(info.existingCVRsByCCID.values());
        info.cvrAccountsWithRewardsContact = getCVRAccountsWithRewardsContact(new Map<Id, Account>(info.existingCVRsByCCID.values()).keySet());
        
        getExistingContactRelations(info.existingCVRsByCCID.keySet(), info.contactsByAccountId);
        
        // Determine new CVRs needed and get account data
        Integer newCVRCount = 0;
        for (Id retailAccId : info.retailAccContracts.keySet()) {
            List<Contract_c__c> accContracts = info.retailAccContracts.get(retailAccId);
            if (!accContracts.isEmpty() && accContracts[0].Account__r != null) {
                String ccid = accContracts[0].Account__r.RR_CCID__c;
                if (info.existingCVRsByCCID.get(ccid) == null) {
                    info.retailAccToCVR.add(retailAccId);
                    newCVRCount++;
                }
            }
        }
        
        info.accDataMap = getAccData(info.retailAccToCVR);
        
        // Generate account numbers in bulk
        if (newCVRCount > 0) {
            info.accountNumbers = GC_RR_GenerateLoyaltyAccountNumber.getBatchNewLoyaltyAccountNumber(newCVRCount, newCVRCount, new List<String>());
        }
        
        return info;
    }
    
    @TestVisible
    private Map<Id, List<Contract_c__c>> groupContractsByAccount(List<Contract_c__c> contracts, Set<String> ccidsOut, Set<Id> retailAccountIdsOut, Set<String> dealerCodesOut) {
        Map<Id, List<Contract_c__c>> grouped = new Map<Id, List<Contract_c__c>>();
        
        for (Contract_c__c contract : contracts) {
            Id retailAccId = contract.Account__c;
            if (retailAccId == null) continue;
            
            List<Contract_c__c> accountContracts = grouped.get(retailAccId);
            if (accountContracts == null) {
                accountContracts = new List<Contract_c__c>();
                grouped.put(retailAccId, accountContracts);
            }
            accountContracts.add(contract);
            
            retailAccountIdsOut.add(retailAccId);
            
            // Collect CCIDs for existing CVRs lookup
            if (String.isNotBlank(contract.Account__r?.RR_CCID__c)) {
                ccidsOut.add(contract.Account__r.RR_CCID__c);
            }
            
            // Collect dealer codes for lookup
            if (String.isNotBlank(contract.Dealer_Code__c)) {
                dealerCodesOut.add(contract.Dealer_Code__c);
            }
        }
        
        return grouped;
    }
    
    // Process retail accounts
    @TestVisible
    private void processRetailAccounts(AccountInfo accInfo) {
        Integer accNum = 0;
        
        for (Id retailAccId : accInfo.retailAccContracts.keySet()) {
            List<Contract_c__c> accContracts = accInfo.retailAccContracts.get(retailAccId);
            if (accContracts.isEmpty() || accContracts[0].Account__r == null) {
                continue;
            }
            
            Account retailAcc = accContracts[0].Account__r;
            String ccid = retailAcc.RR_CCID__c;
            Account existingCVR = accInfo.existingCVRsByCCID.get(ccid);
            Contract_c__c oldestContract = getOldestContract(accContracts);
            Boolean hasManagedBranch = oldestContract != null && oldestContract.Branch__c == MANAGEDBRANCHCODE;
            
            if (existingCVR != null && isMatchingLtySource(retailAcc, existingCVR)) {
                // Link Retail to existing CVR
                linkRetailToCVR(retailAcc, existingCVR.Id, 
                              accInfo.contactsByAccountId.get(retailAccId),
                              hasManagedBranch,
                              accInfo.existingManagedCVRUpdate.get(existingCVR.Id),
                              accInfo.cvrAccountsWithRewardsContact.contains(existingCVR.Id));
            } else {
                // Get account data for new CVR
                Account retail = accInfo.accDataMap.get(retailAccId);
                if (retail != null) {
                    // Create new CVR and link
                    String accountNumber = (accInfo.accountNumbers != null && accNum < accInfo.accountNumbers.size()) ?
                                          accInfo.accountNumbers[accNum++] : null;
                    createNewCVR(retailAccId, retail, accContracts,
                               accInfo.contactsByAccountId.get(retailAccId),
                               accountNumber, accInfo.dealerLocationsByCode);
                }
            }
        }
    }
}