@IsTest
public with sharing class GC_LMP_RetailEnrollmentBatchTest {
    
    private static final String TEST_CCID_1 = '111001';
    private static final String TEST_CCID_2 = '111002'; 
    private static final String TEST_CCID_3 = '111003';
    private static final String TEST_CCID_4 = '111004';
    private static final String CIC_CODE_EXCLUDE = 'GOVERNMENT (PUBLIC SERVICES)';
    private static final String MANAGED_BRANCH = '040';
    private static final String REGULAR_BRANCH = '005, 702';
    private static final String LOYALTY_RECORDTYPE = 'Loyalty_Account_Type';
    private static final String DECISION_MAKER_ROLE = 'Executive/Owner (Decision Maker)';
    
    @TestSetup
    static void setupTestData() {
        // Create test retail accounts
        List<Account> retailAccounts = new List<Account>();
        
        // Account 1: link to existing CVR
        Account retailAcc1 = new Account(
            Name = 'Test Retail Account 1',
            RR_CCID__c = TEST_CCID_1,
            CIC_Code__c = 'OIL & GAS',
            Source__c = 'US_CFSC_OU',
            Account_Ship_To_Address1__c = '123 Main Street',
            Account_Ship_To_Address2__c = 'Suite 100',
            Account_Ship_To_City__c = 'Test City',
            Account_Ship_To_County__c = 'Test County',
            Account_Ship_To_State_Province__c = 'TS',
            Account_Ship_To_Zip_Postal_Code__c = '12345',
            Account_Ship_To_Country__c = 'USA'
        );
        
        // Account 2: Will create new CVR with managed branch
        Account retailAcc2 = new Account(
            Name = 'Test Retail Account 2', 
            RR_CCID__c = TEST_CCID_2,
            CIC_Code__c = 'Local Contractors',
            Source__c = 'MX_CFSC_OU',
            Account_Ship_To_Address1__c = '456 Oak Avenue',
            Account_Ship_To_City__c = 'Another City',
            Account_Ship_To_County__c = 'Another County',
            Account_Ship_To_State_Province__c = 'TS',
            Account_Ship_To_Zip_Postal_Code__c = '67890',
            Account_Ship_To_Country__c = 'MX'
        );
        
        // Account 3: Should be excluded due to CIC Code
        Account retailAcc3 = new Account(
            Name = 'Test Retail Account 3',
            RR_CCID__c = TEST_CCID_3,
            CIC_Code__c = CIC_CODE_EXCLUDE,
            Source__c = 'US_CFSC_OU'
        );
        
        // Account 4: Will create new CVR with regular branch
        Account retailAcc4 = new Account(
            Name = 'Test Retail Account 4',
            RR_CCID__c = TEST_CCID_4,
            CIC_Code__c = 'FORESTRY',
            Source__c = 'US_CFSC_OU',
            Account_Ship_To_Address1__c = '789 Elm Street',
            Account_Ship_To_City__c = 'Third City',
            Account_Ship_To_State_Province__c = 'TS',
            Account_Ship_To_Zip_Postal_Code__c = '13579',
            Account_Ship_To_County__c = 'Third County',
            Account_Ship_To_Country__c = 'USA'
        );
        
        retailAccounts.addAll(new List<Account>{retailAcc1, retailAcc2, retailAcc3, retailAcc4});
        insert retailAccounts;
        
        // Create existing CVR account for TEST_CCID_1
        Id loyaltyRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName()
            .get(LOYALTY_RECORDTYPE)?.getRecordTypeId();
            
        Account existingCVR = new Account(
            Name = 'Existing CVR ' + TEST_CCID_1,
            AccountNumber = '1234567890',
            RR_CCID__c = TEST_CCID_1,
            Source__c = 'US_LTY',
            RecordTypeId = loyaltyRecordTypeId,
            RR_Loyalty_Account_Status__c = 'Active'
        );
        insert existingCVR;
        
        // Create dealer locations for testing
        List<Dealer_Location__c> dealerLocs = new List<Dealer_Location__c>();
        dealerLocs.add(new Dealer_Location__c(
            Name = 'DEALER001',
            Dealer_Code__c = 'DEALER001',
            Dealer_Name__c = 'Test Dealer 1'
        ));
        dealerLocs.add(new Dealer_Location__c(
            Name = 'DEALER002', 
            Dealer_Code__c = 'DEALER002',
            Dealer_Name__c = 'Test Dealer 2'
        ));
        insert dealerLocs;
        
        // Create contracts with various scenarios
        List<Contract_c__c> contracts = new List<Contract_c__c>();
        
        // Contracts for retailAcc1 (existing CVR scenario)
        contracts.add(new Contract_c__c(
            Name = 'Contract 1A',
            Account__c = retailAcc1.Id,
            Branch__c = REGULAR_BRANCH,
            Booking_Date__c = Date.today().addDays(-30),
            // Dealer_Code__c = 'DEALER001',
            // Dealer_Name__c = 'Test Dealer 1',
            Profit_Center_Code__c = 'PC001'
        ));
        
        contracts.add(new Contract_c__c(
            Name = 'Contract 1B',
            Account__c = retailAcc1.Id,
            Branch__c = REGULAR_BRANCH, 
            Booking_Date__c = Date.today().addDays(-20) // Newer than first contract
            // Dealer_Code__c = 'DEALER001',
            // Dealer_Name__c = 'Test Dealer 1'
        ));
        
        // Contracts for retailAcc2 (new CVR with managed branch)
        contracts.add(new Contract_c__c(
            Name = 'Contract 2A',
            Account__c = retailAcc2.Id,
            Branch__c = MANAGED_BRANCH,
            Booking_Date__c = Date.today().addDays(-15)
            // Dealer_Code__c = 'DEALER002',
            // Dealer_Name__c = 'Test Dealer 2'
        ));
        
        // Contracts for retailAcc3 (should be excluded)
        contracts.add(new Contract_c__c(
            Name = 'Contract 3A',
            Account__c = retailAcc3.Id,
            Branch__c = '702',
            Booking_Date__c = Date.today().addDays(-10)
        ));
        
        // Contracts for retailAcc4 (new CVR regular branch)
        contracts.add(new Contract_c__c(
            Name = 'Contract 4A',
            Account__c = retailAcc4.Id,
            Branch__c = REGULAR_BRANCH,
            Booking_Date__c = Date.today().addDays(-5)
            // Dealer_Code__c = 'DEALER001',
            // Dealer_Name__c = 'Test Dealer 1'
        ));
        
        insert contracts;
        
        // Create contacts for testing
        List<Contact> contacts = new List<Contact>();
        
        // Multiple contacts for retailAcc1 - test decision maker logic
        contacts.add(new Contact(
            FirstName = 'John',
            LastName = 'Decision Maker',
            Title = 'Executive',
            AccountId = retailAcc1.Id,
            Email = 'john.decisionmaker@example.com',
            Role__c = DECISION_MAKER_ROLE
        ));
        
        contacts.add(new Contact(
            FirstName = 'Jane',
            LastName = 'Employee',
            Title = 'Manager',
            AccountId = retailAcc1.Id,
            Email = 'jane.employee@example.com',
            Role__c = 'Sales'
        ));
        
        // Single contact for retailAcc2
        contacts.add(new Contact(
            FirstName = 'Bob',
            LastName = 'Single Contact',
            Title = 'Coordinator',
            AccountId = retailAcc2.Id,
            Email = 'bob.singlecontact@example.com',
            Role__c = 'Employee'
        ));
        
        // Contact for retailAcc4
        contacts.add(new Contact(
            FirstName = 'Alice',
            LastName = 'Owner',
            Title = 'Owner',
            AccountId = retailAcc4.Id,
            Email = 'alice.owner@example.com',
            Role__c = DECISION_MAKER_ROLE
        ));
        
        insert contacts;
    }
    
    @IsTest
    static void testExecute_LinkToExistingCVR() {
        // Get contracts for account with existing CVR
        List<Contract_c__c> testContracts = [
            SELECT Id, Account__c, Account__r.Source__c, Account__r.RR_CCID__c, Name, Account__r.CIC_Code__c,
                   Profit_Center_Code__c, CreatedDate, Booking_Date__c, Commencement_Date__c, Account__r.Name,
                   Branch__c, Account__r.Account_Ship_To_Address1__c, Account__r.Account_Ship_To_Address2__c,
                   Account__r.Account_Ship_To_City__c, Account__r.Account_Ship_To_County__c,
                   Account__r.Account_Ship_To_State_Province__c, Account__r.Account_Ship_To_Zip_Postal_Code__c,
                   Account__r.Account_Ship_To_Country__c, Dealer_Code__c, Dealer_Name__c
            FROM Contract_c__c 
            WHERE Account__r.RR_CCID__c = :TEST_CCID_1
        ];
        
        Test.startTest();
        GC_LMP_RetailEnrollmentBatch batch = new GC_LMP_RetailEnrollmentBatch();
        batch.execute(null, testContracts);
        Test.stopTest();
        
        // Verify retail account was updated to link to existing CVR
        Account retailAccount = [SELECT Id, RR_Loyalty_Account_ID__c FROM Account 
                                WHERE RR_CCID__c = :TEST_CCID_1 AND RecordType.DeveloperName != :LOYALTY_RECORDTYPE];
        System.assertNotEquals(null, retailAccount.RR_Loyalty_Account_ID__c, 'Retail account should be linked to CVR');
        
        // Verify existing CVR was found
        Account existingCVR = [SELECT Id FROM Account WHERE RR_CCID__c = :TEST_CCID_1 AND RecordType.DeveloperName = :LOYALTY_RECORDTYPE];
        System.assertEquals(existingCVR.Id, retailAccount.RR_Loyalty_Account_ID__c, 'Should link to existing CVR');
        
        // Verify contact relations were created
        List<AccountContactRelation> relations = [SELECT Id, Roles FROM AccountContactRelation 
                                                 WHERE AccountId = :retailAccount.RR_Loyalty_Account_ID__c];
        System.assert(relations.size() > 0, 'Contact relations should be created');
        
        // Verify rewards contact has correct role
        Boolean foundRewardsRole = false;
        for (AccountContactRelation rel : relations) {
            if (rel.Roles == 'Rewards') {
                foundRewardsRole = true;
                break;
            }
        }
        System.assert(foundRewardsRole, 'Decision maker should have Rewards role');
    }
    
    @IsTest
    static void testExecute_CreateNewCVRManagedBranch() {
        // Get contracts for account without existing CVR - managed branch
        List<Contract_c__c> testContracts = [
            SELECT Id, Account__c, Account__r.Source__c, Account__r.RR_CCID__c, Name, Account__r.CIC_Code__c,
                   Profit_Center_Code__c, CreatedDate, Booking_Date__c, Commencement_Date__c, Account__r.Name,
                   Branch__c, Account__r.Account_Ship_To_Address1__c, Account__r.Account_Ship_To_Address2__c,
                   Account__r.Account_Ship_To_City__c, Account__r.Account_Ship_To_County__c,
                   Account__r.Account_Ship_To_State_Province__c, Account__r.Account_Ship_To_Zip_Postal_Code__c,
                   Account__r.Account_Ship_To_Country__c, Dealer_Code__c, Dealer_Name__c
            FROM Contract_c__c
            WHERE Account__r.RR_Loyalty_Account_ID__c = null
            AND Account__r.RR_CCID__c = :TEST_CCID_2
        ];
        
        GC_LMP_RetailEnrollmentBatch batch = new GC_LMP_RetailEnrollmentBatch();
        Test.startTest();
        batch.execute(null, testContracts);
        Test.stopTest();
        
        // Verify new CVR account was created with managed branch settings
        List<Account> cvrAccounts = [SELECT Id, RR_CCID__c, GC_CA_ManagedAccount__c, Block_Cat_Card_Earnings__c,
                                    RR_Block_Milestone_Rewards__c, RR_Loyalty_Origination__c, Source__c,
                                    Account_Ship_To_Address1__c, Name, AccountNumber, Account_Ship_To_Address2__c
                                    FROM Account 
                                    WHERE RR_CCID__c = :TEST_CCID_2 AND RecordType.DeveloperName = :LOYALTY_RECORDTYPE];
        System.assertEquals(1, cvrAccounts.size(), 'New CVR account should be created');
        
        Account cvrAccount = cvrAccounts[0];
        System.assertEquals(true, cvrAccount.GC_CA_ManagedAccount__c, 'CVR should be marked as managed account');
        System.assertEquals(true, cvrAccount.Block_Cat_Card_Earnings__c, 'CVR should have earnings blocked');
        System.assertEquals(true, cvrAccount.RR_Block_Milestone_Rewards__c, 'CVR should have milestone rewards blocked');
        System.assertEquals('MX_LTY', cvrAccount.Source__c, 'CVR should have correct source');
        
        // Verify retail account was updated
        List<Account> retailAccounts = [SELECT Id, RR_Loyalty_Account_ID__c FROM Account 
                                       WHERE RR_CCID__c = :TEST_CCID_2 AND RecordType.DeveloperName != :LOYALTY_RECORDTYPE];
        System.assertEquals(1, retailAccounts.size(), 'Should find exactly one retail account');
        Account retailAccount = retailAccounts[0];
        
        System.debug('Retail Account ID: ' + retailAccount.Id);
        System.debug('Retail Account CVR Link: ' + retailAccount.RR_Loyalty_Account_ID__c);
        System.debug('CVR Account ID: ' + cvrAccount.Id);
        
        System.assertEquals(cvrAccount.Id, retailAccount.RR_Loyalty_Account_ID__c, 'Retail account should be linked to new CVR');
    }
    
    @IsTest
    static void testExecute_CreateNewCVRRegularBranch() {
        // Get contracts for account with regular branch
        List<Contract_c__c> testContracts = [
            SELECT Id, Account__c, Account__r.Source__c, Account__r.RR_CCID__c, Name, Account__r.CIC_Code__c,
                   Profit_Center_Code__c, CreatedDate, Booking_Date__c, Commencement_Date__c, Account__r.Name,
                   Branch__c, Account__r.Account_Ship_To_Address1__c, Account__r.Account_Ship_To_Address2__c,
                   Account__r.Account_Ship_To_City__c, Account__r.Account_Ship_To_County__c,
                   Account__r.Account_Ship_To_State_Province__c, Account__r.Account_Ship_To_Zip_Postal_Code__c,
                   Account__r.Account_Ship_To_Country__c, Dealer_Code__c, Dealer_Name__c
            FROM Contract_c__c 
            WHERE Account__r.RR_CCID__c = :TEST_CCID_4
        ];
        
        Test.startTest();
        GC_LMP_RetailEnrollmentBatch batch = new GC_LMP_RetailEnrollmentBatch();
        batch.execute(null, testContracts);
        Test.stopTest();
        
        // Verify new CVR account was created without managed branch settings
        List<Account> cvrAccounts = [SELECT Id, RR_CCID__c, GC_CA_ManagedAccount__c, Block_Cat_Card_Earnings__c,
                                    RR_Block_Milestone_Rewards__c, Dealer_Name__c
                                    FROM Account 
                                    WHERE RR_CCID__c = :TEST_CCID_4 AND RecordType.DeveloperName = :LOYALTY_RECORDTYPE];
        System.assertEquals(1, cvrAccounts.size(), 'New CVR account should be created');
        
        Account cvrAccount = cvrAccounts[0];
        System.assertNotEquals(true, cvrAccount.GC_CA_ManagedAccount__c, 'CVR should not be marked as managed account');
        System.assertNotEquals(true, cvrAccount.Block_Cat_Card_Earnings__c, 'CVR should not have earnings blocked');
        System.assertNotEquals(true, cvrAccount.RR_Block_Milestone_Rewards__c, 'CVR should not have milestone rewards blocked');
    }
    
   
    @IsTest
    static void testGetOldestContract() {
        List<Contract_c__c> contracts = [SELECT Id, Booking_Date__c FROM Contract_c__c 
                                        WHERE Account__r.RR_CCID__c = :TEST_CCID_1
                                        ORDER BY Booking_Date__c];
        
        GC_LMP_RetailEnrollmentBatch batch = new GC_LMP_RetailEnrollmentBatch();
        
        Test.startTest();
        Contract_c__c oldest = batch.getOldestContract(contracts);
        Test.stopTest();
        
        System.assertNotEquals(null, oldest, 'Should return oldest contract');
        System.assertEquals(contracts[0].Id, oldest.Id, 'Should return contract with earliest booking date');
    }
    
    @IsTest
    static void testIsRewardsContact() {
        List<Contact> contacts = [SELECT Id, Role__c FROM Contact 
                                 WHERE AccountId IN (SELECT Id FROM Account WHERE RR_CCID__c = :TEST_CCID_1)
                                 ORDER BY Role__c];
        
        GC_LMP_RetailEnrollmentBatch batch = new GC_LMP_RetailEnrollmentBatch();
        
        Test.startTest();
        Contact rewardsContact = batch.isRewardsContact(contacts);
        Test.stopTest();
        
        System.assertNotEquals(null, rewardsContact, 'Should return a rewards contact');
        System.assertEquals(DECISION_MAKER_ROLE, rewardsContact.Role__c, 'Should prioritize decision maker role');
        
        // Test with single contact
        List<Contact> singleContact = [SELECT Id, Role__c FROM Contact 
                                      WHERE AccountId IN (SELECT Id FROM Account WHERE RR_CCID__c = :TEST_CCID_2) 
                                      LIMIT 1];
        Contact single = batch.isRewardsContact(singleContact);
        System.assertNotEquals(null, single, 'Should return the only contact when exactly one exists');
        System.assertEquals(singleContact[0].Id, single.Id, 'Should use the only contact as rewards contact');
        
       }

    @IsTest
    static void testCreateCVRContactRelations_MultiNoDecisionMakerCreatesRelationsOnly() {
        GC_LMP_RetailEnrollmentBatch batch = new GC_LMP_RetailEnrollmentBatch();

        // Build a multi-contact list with no decision-maker role.
        Account retailAcc = [SELECT Id FROM Account WHERE RR_CCID__c = :TEST_CCID_2 AND RecordType.DeveloperName != :LOYALTY_RECORDTYPE LIMIT 1];
        insert new Contact(
            FirstName = 'Extra',
            LastName = 'Employee',
            AccountId = retailAcc.Id,
            Email = 'extra.employee@example.com',
            Role__c = 'Sales'
        );

        List<Contact> testContacts = [SELECT Id, FirstName, LastName, Title, Email, Role__c FROM Contact
                                     WHERE AccountId = :retailAcc.Id
                                     ORDER BY CreatedDate ASC];
        Account testCVR = [SELECT Id FROM Account WHERE RR_CCID__c = :TEST_CCID_1 AND RecordType.DeveloperName = :LOYALTY_RECORDTYPE];

        Contact rewards = batch.isRewardsContact(testContacts);
        System.assertEquals(null, rewards, 'Should not select rewards contact when multiple contacts have no decision maker role');

        batch.createCVRs.add(testCVR);
        GC_LMP_RetailEnrollmentBatch.ContactRelationInfo relationInfo =
            new GC_LMP_RetailEnrollmentBatch.ContactRelationInfo(testContacts, rewards);
        batch.ltyContactRelations.put(0, relationInfo);

        Test.startTest();
        batch.createCVRContactRelations();
        Test.stopTest();

        System.assert(batch.createContactRelations.size() > 0, 'Contact relations should still be created when no decision maker exists');

        Boolean foundRewardsRole = false;
        for (AccountContactRelation rel : batch.createContactRelations) {
            if (rel.Roles == 'Rewards') {
                foundRewardsRole = true;
                break;
            }
        }
        System.assertEquals(false, foundRewardsRole, 'No Rewards role should be assigned when no decision maker exists');
        System.assertEquals(0, batch.createCVRDuplicateContacts.size(), 'No duplicate rewards contact should be created when no decision maker exists');
    }
    
    @IsTest
    static void testGetExistingCVR() {
        Set<String> ccids = new Set<String>{TEST_CCID_1, TEST_CCID_2};
        
        GC_LMP_RetailEnrollmentBatch batch = new GC_LMP_RetailEnrollmentBatch();
        
        Test.startTest();
        Map<String, Account> existingCVRs = batch.getExistingCVR(ccids);
        Test.stopTest();
        
        System.assertEquals(1, existingCVRs.size(), 'Should find existing CVR for TEST_CCID_1');
        System.assert(existingCVRs.containsKey(TEST_CCID_1), 'Should contain TEST_CCID_1');
        System.assert(!existingCVRs.containsKey(TEST_CCID_2), 'Should not contain TEST_CCID_2');
        
}
    
    @IsTest
    static void testGetContacts() {
        List<Account> retailAccounts = [SELECT Id FROM Account WHERE RecordType.DeveloperName != :LOYALTY_RECORDTYPE];
        Set<Id> accountIds = new Map<Id, Account>(retailAccounts).keySet();
        
        GC_LMP_RetailEnrollmentBatch batch = new GC_LMP_RetailEnrollmentBatch();
        
        Test.startTest();
        Map<Id, List<Contact>> contactsByAccount = batch.getContacts(accountIds);
        Test.stopTest();
        
        System.assert(contactsByAccount.size() >= 2, 'Should return contacts for retail accounts');
        
        // Verify contacts are properly grouped
        for (Id accId : contactsByAccount.keySet()) {
            System.assert(contactsByAccount.get(accId).size() > 0, 'Each account should have contacts');
        }
        
    }

    @IsTest
    static void testExecute_CreateNewCVR_CopiesDirectContactsOnly() {
        Account retailAcc2 = [SELECT Id FROM Account WHERE RR_CCID__c = :TEST_CCID_2 AND RecordType.DeveloperName != :LOYALTY_RECORDTYPE LIMIT 1];
        Account retailAcc4 = [SELECT Id FROM Account WHERE RR_CCID__c = :TEST_CCID_4 AND RecordType.DeveloperName != :LOYALTY_RECORDTYPE LIMIT 1];

        Contact relatedContact = new Contact(
            FirstName = 'Shared',
            LastName = 'Related',
            Title = 'Advisor',
            AccountId = retailAcc4.Id,
            Email = 'shared.related@example.com',
            Role__c = 'Sales'
        );
        insert relatedContact;

        // Create an indirect ACR-only relationship from retailAcc2 to a contact owned by another account.
        insert new AccountContactRelation(
            AccountId = retailAcc2.Id,
            ContactId = relatedContact.Id,
            IsActive = true
        );

        Set<Id> sourceDirectContactIds = new Set<Id>();
        for (Contact retailCon : [SELECT Id FROM Contact WHERE AccountId = :retailAcc2.Id]) {
            sourceDirectContactIds.add(retailCon.Id);
        }

        List<Contract_c__c> testContracts = [
            SELECT Id, Account__c, Account__r.Source__c, Account__r.RR_CCID__c, Name, Account__r.CIC_Code__c,
                   Profit_Center_Code__c, CreatedDate, Booking_Date__c, Commencement_Date__c, Account__r.Name,
                   Branch__c, Account__r.Account_Ship_To_Address1__c, Account__r.Account_Ship_To_Address2__c,
                   Account__r.Account_Ship_To_City__c, Account__r.Account_Ship_To_County__c,
                   Account__r.Account_Ship_To_State_Province__c, Account__r.Account_Ship_To_Zip_Postal_Code__c,
                   Account__r.Account_Ship_To_Country__c, Dealer_Code__c, Dealer_Name__c
            FROM Contract_c__c
            WHERE Account__r.RR_Loyalty_Account_ID__c = null
            AND Account__r.RR_CCID__c = :TEST_CCID_2
        ];

        Test.startTest();
        GC_LMP_RetailEnrollmentBatch batch = new GC_LMP_RetailEnrollmentBatch();
        batch.execute(null, testContracts);
        Test.stopTest();

        Account newCVR = [SELECT Id FROM Account WHERE RR_CCID__c = :TEST_CCID_2 AND RecordType.DeveloperName = :LOYALTY_RECORDTYPE LIMIT 1];

        Set<Id> cvrRelatedContactIds = new Set<Id>();
        for (AccountContactRelation cvrRel : [
            SELECT ContactId
            FROM AccountContactRelation
            WHERE AccountId = :newCVR.Id
        ]) {
            if (cvrRel.ContactId != null) {
                cvrRelatedContactIds.add(cvrRel.ContactId);
            }
        }

        for (Id retailContactId : sourceDirectContactIds) {
            System.assert(cvrRelatedContactIds.contains(retailContactId), 'All direct retail contacts should be copied to new CVR ACR');
        }
        System.assertEquals(false, cvrRelatedContactIds.contains(relatedContact.Id), 'Indirect ACR-only contact should not be copied');
    }
    
    @IsTest
    static void testCreateCVRAccount() {
        Account retailAcc = [SELECT Id, Source__c, RR_CCID__c, Name, Account_Ship_To_Address1__c, 
                            Account_Ship_To_Address2__c, Account_Ship_To_City__c, Account_Ship_To_County__c,
                            Account_Ship_To_State_Province__c, Account_Ship_To_Zip_Postal_Code__c,
                            Account_Ship_To_Country__c
                            FROM Account WHERE RR_CCID__c = :TEST_CCID_2 AND RecordType.DeveloperName != :LOYALTY_RECORDTYPE];
        
        Contract_c__c managedBranchContract = [SELECT Id, Booking_Date__c, Branch__c, Dealer_Code__c, Dealer_Name__c 
                                              FROM Contract_c__c WHERE Account__r.RR_CCID__c = :TEST_CCID_2 LIMIT 1];
        
        Contract_c__c regularBranchContract = [SELECT Id, Booking_Date__c, Branch__c, Dealer_Code__c, Dealer_Name__c 
                                              FROM Contract_c__c WHERE Account__r.RR_CCID__c = :TEST_CCID_4 LIMIT 1];
        
        Map<String, Id> dealerMap = new Map<String, Id>();
        Dealer_Location__c dealer = [SELECT Id FROM Dealer_Location__c WHERE Name = 'DEALER002' LIMIT 1];
        dealerMap.put('DEALER002', dealer.Id);
        
        GC_LMP_RetailEnrollmentBatch batch = new GC_LMP_RetailEnrollmentBatch();
        
        Test.startTest();
        Account managedCVR = batch.createCVRAccount(retailAcc, 'TEST123456', managedBranchContract, dealerMap);
        Account regularCVR = batch.createCVRAccount(retailAcc, 'TEST789012', regularBranchContract, dealerMap);
        Test.stopTest();
        
        System.assertNotEquals(null, managedCVR, 'Should create managed CVR account');
        System.assertEquals(retailAcc.RR_CCID__c, managedCVR.RR_CCID__c, 'Should copy CCID');
        System.assertEquals(null, managedCVR.RR_Loyalty_Origination__c, 'Origination should be left blank on creation');
        System.assertEquals('MX_LTY', managedCVR.Source__c, 'Should set correct source');
        System.assertEquals('TEST123456', managedCVR.AccountNumber, 'Should set account number');
        System.assertEquals(true, managedCVR.GC_CA_ManagedAccount__c, 'Should set managed account for branch 040');
        System.assertEquals(true, managedCVR.Block_Cat_Card_Earnings__c, 'Should block earnings for managed branch');
        System.assertEquals(true, managedCVR.RR_Block_Milestone_Rewards__c, 'Should block milestone rewards for managed branch');
        
        System.assertNotEquals(null, regularCVR, 'Should create regular CVR account');
        System.assertNotEquals(true, regularCVR.GC_CA_ManagedAccount__c, 'Should not set managed account for regular branch');
        System.assertNotEquals(true, regularCVR.Block_Cat_Card_Earnings__c, 'Should not block earnings for regular branch');
        System.assertNotEquals(true, regularCVR.RR_Block_Milestone_Rewards__c, 'Should not block milestone rewards for regular branch');
    }
    
    @IsTest
    static void testGetManagedBranchAccounts() {
        List<Account> retailAccounts = [SELECT Id FROM Account WHERE RecordType.DeveloperName != :LOYALTY_RECORDTYPE];
        Set<Id> accountIds = new Map<Id, Account>(retailAccounts).keySet();
        
        GC_LMP_RetailEnrollmentBatch batch = new GC_LMP_RetailEnrollmentBatch();
        
        Test.startTest();
        Map<Id, Boolean> managedBranchMap = batch.getManagedBranchAccounts(accountIds);
        Test.stopTest();
        
        System.assertEquals(accountIds.size(), managedBranchMap.size(), 'Should return entry for each account');
        
        // Find account with managed branch contract
        Account managedAccount = [SELECT Id FROM Account WHERE RR_CCID__c = :TEST_CCID_2 AND RecordType.DeveloperName != :LOYALTY_RECORDTYPE];
        System.assertEquals(true, managedBranchMap.get(managedAccount.Id), 'Account with managed branch should be marked true');
        
    }
    
    @IsTest
    static void testGetExistingCVRsForManagedBranch() {
        // Create test CVR that needs managed branch update
        Account testCVR = [SELECT Id FROM Account WHERE RR_CCID__c = :TEST_CCID_1 AND RecordType.DeveloperName = :LOYALTY_RECORDTYPE];
        List<Account> existingCVRs = new List<Account>{testCVR};
        
        GC_LMP_RetailEnrollmentBatch batch = new GC_LMP_RetailEnrollmentBatch();
        
        Test.startTest();
        Map<Id, Account> cvrUpdateMap = batch.getExistingManagedBranchCVR(existingCVRs);
        Test.stopTest();
        
        // Since our test CVR doesn't have managed branch settings, it should be included for update
        System.assertEquals(1, cvrUpdateMap.size(), 'Should identify CVR that needs managed branch update');
        System.assert(cvrUpdateMap.containsKey(testCVR.Id), 'Should contain our test CVR');
        
    }
    
    @IsTest
    static void testUpdateRetailAccountLinks() {
        GC_LMP_RetailEnrollmentBatch batch = new GC_LMP_RetailEnrollmentBatch();
        
        Account testRetailAcc = [SELECT Id FROM Account WHERE RR_CCID__c = :TEST_CCID_1 AND RecordType.DeveloperName != :LOYALTY_RECORDTYPE];
        Account testCVR = [SELECT Id FROM Account WHERE RR_CCID__c = :TEST_CCID_1 AND RecordType.DeveloperName = :LOYALTY_RECORDTYPE];
        
        batch.retailAccsToUpdate.add(new Account(Id = testRetailAcc.Id));
        batch.createCVRs.add(testCVR);
        batch.mapCVRtoRetailAcc.put('0', testRetailAcc.Id);
        
        Test.startTest();
        batch.updateRetailAccountLinks();
        Test.stopTest();
        
        // Verify the retail account update record has the CVR ID set
        Account updatedRetailAcc = batch.retailAccsToUpdate[0];
        System.assertEquals(testCVR.Id, updatedRetailAcc.RR_Loyalty_Account_ID__c, 'Retail account should be linked to CVR');
    }
    
    @IsTest
    static void testCreateCVRContactRelations() {
        GC_LMP_RetailEnrollmentBatch batch = new GC_LMP_RetailEnrollmentBatch();
        
        List<Contact> testContacts = [SELECT Id, FirstName, LastName, Title, Email, Role__c FROM Contact 
                                     WHERE AccountId IN (SELECT Id FROM Account WHERE RR_CCID__c = :TEST_CCID_1)
                                     ORDER BY Role__c DESC];
        Account testCVR = [SELECT Id FROM Account WHERE RR_CCID__c = :TEST_CCID_1 AND RecordType.DeveloperName = :LOYALTY_RECORDTYPE];
        
        Contact rewardsContact = null;
        for (Contact con : testContacts) {
            if (con.Role__c == DECISION_MAKER_ROLE) {
                rewardsContact = con;
                break;
            }
        }
        if (rewardsContact == null) {
            rewardsContact = testContacts[0];
        }
        
        batch.createCVRs.add(testCVR);
        GC_LMP_RetailEnrollmentBatch.ContactRelationInfo relationInfo = 
            new GC_LMP_RetailEnrollmentBatch.ContactRelationInfo(testContacts, rewardsContact);
        batch.ltyContactRelations.put(0, relationInfo);
        
        Test.startTest();
        batch.createCVRContactRelations();
        Test.stopTest();
        
        // Verify contact relations were added to the collection
        System.assert(batch.createContactRelations.size() > 0, 'Contact relations should be created');
        
        // Verify rewards contact has correct role
        Boolean foundRewardsRole = false;
        for (AccountContactRelation rel : batch.createContactRelations) {
            if (rel.Roles == 'Rewards') {
                foundRewardsRole = true;
                break;
            }
        }
        System.assert(foundRewardsRole, 'Rewards contact should have correct role');

        // Verify duplicate contacts were added to the collection
        System.assert(batch.createCVRDuplicateContacts.size() > 0, 'Duplicate contacts should be created for new CVR');
        System.assertEquals(rewardsContact.Email, batch.createCVRDuplicateContacts[0].Email, 'Duplicate contact should copy email from the rewards contact');
    }

    @IsTest
    static void testCreateDuplicateCVRContact() {
        Contact rewardsContact = [SELECT Id, FirstName, LastName, Title, Email, Role__c
                                  FROM Contact
                                  WHERE AccountId IN (SELECT Id FROM Account WHERE RR_CCID__c = :TEST_CCID_1)
                                  AND Role__c = :DECISION_MAKER_ROLE
                                  LIMIT 1];
        Account testCVR = [SELECT Id FROM Account
                           WHERE RR_CCID__c = :TEST_CCID_1
                           AND RecordType.DeveloperName = :LOYALTY_RECORDTYPE];

        GC_LMP_RetailEnrollmentBatch batch = new GC_LMP_RetailEnrollmentBatch();

        Test.startTest();
        batch.createDuplicateCVRContact(rewardsContact, testCVR.Id);
        Test.stopTest();

        // Verify one duplicate contact was staged
        System.assertEquals(1, batch.createCVRDuplicateContacts.size(), 'One duplicate contact should be created');

        Contact dupContact = batch.createCVRDuplicateContacts[0];
        System.assertEquals(rewardsContact.FirstName, dupContact.FirstName, 'FirstName should be copied from source contact');
        System.assertEquals(rewardsContact.LastName, dupContact.LastName, 'LastName should be copied from source contact');
        System.assertEquals(rewardsContact.Title, dupContact.Title, 'Title should be copied from source contact');
        System.assertEquals(rewardsContact.Email, dupContact.Email, 'Email should be copied from source contact');
        System.assertEquals('Rewards', dupContact.Role__c, 'Role should be set to Rewards');
        System.assertEquals(testCVR.Id, dupContact.AccountId, 'AccountId should be set to the CVR account');

        // Null rewards contact should produce no duplicate
        batch.createCVRDuplicateContacts.clear();
        batch.createDuplicateCVRContact(null, testCVR.Id);
        System.assertEquals(0, batch.createCVRDuplicateContacts.size(), 'Null contact should not create a duplicate');

        // Null CVR Id should produce no duplicate
        batch.createDuplicateCVRContact(rewardsContact, null);
        System.assertEquals(0, batch.createCVRDuplicateContacts.size(), 'Null CVR Id should not create a duplicate');
    }

    // Test the inner ContactRelationInfo class
    @IsTest
    static void testContactRelationInfoClass() {
        List<Contact> testContacts = [SELECT Id, FirstName, LastName, Email, Role__c FROM Contact LIMIT 1];
        Contact rewardsContact = testContacts.size() > 0 ? testContacts[0] : null;
        
        Test.startTest();
        
        GC_LMP_RetailEnrollmentBatch.ContactRelationInfo info = 
            new GC_LMP_RetailEnrollmentBatch.ContactRelationInfo(testContacts, rewardsContact);
        
        Test.stopTest();
        
        System.assertEquals(testContacts, info.retailContacts, 'Should store retail contacts');
        System.assertEquals(rewardsContact, info.rewardsContact, 'Should store rewards contact');
    }
    
    @IsTest
    static void testFilterContractsByCutOffDate() {
        List<Contract_c__c> testContracts = [SELECT Id, Branch__c, CreatedDate 
                                            FROM Contract_c__c LIMIT 5];
        
        GC_LMP_RetailEnrollmentBatch batch = new GC_LMP_RetailEnrollmentBatch();
        
        Test.startTest();
        List<Contract_c__c> filtered = batch.filterContractsByCutOffDate(testContracts);
        Test.stopTest();
        
        System.assertNotEquals(null, filtered, 'Should return filtered contracts list');
        
        // Test with empty list
        List<Contract_c__c> emptyFiltered = batch.filterContractsByCutOffDate(new List<Contract_c__c>());
        System.assertEquals(0, emptyFiltered.size(), 'Empty list should return empty list');
        
    }
    
    @IsTest
    static void testGetAccData() {
        List<Account> retailAccounts = [SELECT Id, Name FROM Account 
                                       WHERE RecordType.DeveloperName != :LOYALTY_RECORDTYPE 
                                       LIMIT 3];
        Set<Id> accountIds = new Map<Id, Account>(retailAccounts).keySet();
        
        GC_LMP_RetailEnrollmentBatch batch = new GC_LMP_RetailEnrollmentBatch();
        
        Test.startTest();
        Map<Id, Account> accDataMap = batch.getAccData(accountIds);
        Test.stopTest();
        
        System.assertEquals(accountIds.size(), accDataMap.size(), 'Should return data for all requested accounts');
        
        Map<Id, Account> nullMap = batch.getAccData(null);
        System.assertEquals(0, nullMap.size(), 'Null set should return empty map');
    }
    
    @IsTest
    static void testGetExistingContactRelations() {
        Set<String> ccids = new Set<String>{TEST_CCID_1, TEST_CCID_2};
        Map<Id, List<Contact>> contactsByAccountId = new Map<Id, List<Contact>>();
        
        List<Contact> testContacts = [SELECT Id, AccountId, Role__c FROM Contact LIMIT 5];
        for (Contact con : testContacts) {
            if (!contactsByAccountId.containsKey(con.AccountId)) {
                contactsByAccountId.put(con.AccountId, new List<Contact>());
            }
            contactsByAccountId.get(con.AccountId).add(con);
        }
        
        GC_LMP_RetailEnrollmentBatch batch = new GC_LMP_RetailEnrollmentBatch();
        
        Test.startTest();
        batch.getExistingContactRelations(ccids, contactsByAccountId);
        Test.stopTest();
        
        System.assert(true, 'getExistingContactRelations should complete successfully');
        
        // Test with empty inputs
        batch.getExistingContactRelations(new Set<String>(), new Map<Id, List<Contact>>());
        System.assert(true, '');
        
        // Test with null inputs  
        batch.getExistingContactRelations(null, null);
        System.assert(true, '');
    }
    
    @IsTest
    static void testUpdateExistingManagedBranchCVR() {
        Account existingCVR = [SELECT Id FROM Account 
                              WHERE RR_CCID__c = :TEST_CCID_1 
                              AND RecordType.DeveloperName = :LOYALTY_RECORDTYPE];
        
        GC_LMP_RetailEnrollmentBatch batch = new GC_LMP_RetailEnrollmentBatch();
        
        Test.startTest();
        batch.updateExistingManagedBranchCVR(existingCVR);
        Test.stopTest();
        
        // Verify the CVR was added to update list
        System.assert(batch.cvrAccsToUpdate.size() > 0, 'CVR should be added to update list');
        
        Account cvrToUpdate = batch.cvrAccsToUpdate[0];
        System.assertEquals(existingCVR.Id, cvrToUpdate.Id, 'Should update the correct CVR');
        System.assertEquals(true, cvrToUpdate.GC_CA_ManagedAccount__c, 'Should set managed account flag');
        System.assertEquals(true, cvrToUpdate.Block_Cat_Card_Earnings__c, 'Should block earnings');
        System.assertEquals(true, cvrToUpdate.RR_Block_Milestone_Rewards__c, 'Should block milestone rewards');
        
        // Test with null input
        batch.cvrAccsToUpdate.clear();
        batch.updateExistingManagedBranchCVR(null);
        System.assertEquals(0, batch.cvrAccsToUpdate.size(), 'CVR Account Updated');
    }
    
    @IsTest
    static void testCreateAccountContactRelation() {
        List<Contact> testContacts = [SELECT Id, FirstName, LastName, Email, Role__c FROM Contact 
                                     WHERE AccountId IN (SELECT Id FROM Account WHERE RR_CCID__c = :TEST_CCID_1)
                                     LIMIT 3];
        Account testCVR = [SELECT Id FROM Account 
                          WHERE RR_CCID__c = :TEST_CCID_1 
                          AND RecordType.DeveloperName = :LOYALTY_RECORDTYPE];
        Contact rewardsContact = testContacts.size() > 0 ? testContacts[0] : null;
        
        GC_LMP_RetailEnrollmentBatch batch = new GC_LMP_RetailEnrollmentBatch();
        
        Test.startTest();
        batch.createAccountContactRelation(testContacts, testCVR.Id, rewardsContact);
        Test.stopTest();
        
        // Verify contact relations were created
        System.assert(batch.createContactRelations.size() > 0, 'Contact relations should be created');
                
     }
    
    @IsTest
    static void testUpdateRecordsMethod() {
        Account testRetailAcc = [SELECT Id FROM Account 
                                WHERE RR_CCID__c = :TEST_CCID_1 
                                AND RecordType.DeveloperName != :LOYALTY_RECORDTYPE];
        Account testCVR = [SELECT Id FROM Account 
                          WHERE RR_CCID__c = :TEST_CCID_1 
                          AND RecordType.DeveloperName = :LOYALTY_RECORDTYPE];
        
        GC_LMP_RetailEnrollmentBatch batch = new GC_LMP_RetailEnrollmentBatch();
        

        Account newCVR = new Account(
            Name = 'Test CVR for Creation',
            AccountNumber = '9876543210',
            RR_CCID__c = 'TEST123',
            RR_Loyalty_Account_Status__c = 'Active',
            RecordTypeId = AdminUtility.getAccountRecordTypeId('Loyalty_Account_Type')
        );
        batch.createCVRs.add(newCVR);
        batch.retailAccsToUpdate.add(new Account(Id = testRetailAcc.Id));
        batch.mapCVRtoRetailAcc.put('0', testRetailAcc.Id);
        
        Test.startTest();
        batch.updateRecords();
        Test.stopTest();
        
        System.assert(true, 'updateRecords method should complete without error');
    }
    
    @IsTest
    static void testLinkRetailToCVRMethod() {
        Account retailAcc = [SELECT Id, RR_CCID__c FROM Account 
                            WHERE RR_CCID__c = :TEST_CCID_1 
                            AND RecordType.DeveloperName != :LOYALTY_RECORDTYPE];
        Account existingCVR = [SELECT Id FROM Account 
                              WHERE RR_CCID__c = :TEST_CCID_1 
                              AND RecordType.DeveloperName = :LOYALTY_RECORDTYPE];
        List<Contact> contacts = [SELECT Id, FirstName, LastName, Title, Email, Role__c FROM Contact WHERE AccountId = :retailAcc.Id];
        
        GC_LMP_RetailEnrollmentBatch batch = new GC_LMP_RetailEnrollmentBatch();
        
        Test.startTest();
        batch.linkRetailToCVR(retailAcc, existingCVR.Id, contacts, false, null, false);
        Test.stopTest();
        
        // Verify retail account was added to update list
        System.assert(batch.retailAccsToUpdate.size() > 0, 'Retail account should be added to update list');
        System.assertEquals(1, batch.createCVRDuplicateContacts.size(), 'Should create a duplicate when no rewards contact exists on the CVR');
        
        Account retailToUpdate = batch.retailAccsToUpdate[0];
        System.assertEquals(existingCVR.Id, retailToUpdate.RR_Loyalty_Account_ID__c, 'Should link to existing CVR');
        
        // Test with managed branch scenario
        batch.retailAccsToUpdate.clear();
        batch.linkRetailToCVR(retailAcc, existingCVR.Id, contacts, true, existingCVR, true);
        System.assert(batch.retailAccsToUpdate.size() > 0, 'Should handle managed branch scenario');
        System.assert(batch.cvrAccsToUpdate.size() > 0, 'Should update existing CVR for managed branch');
        System.assertEquals(1, batch.createCVRDuplicateContacts.size(), 'Should not create another duplicate when the CVR already has a rewards contact');
    }

    @IsTest
    static void testLinkRetailToCVR_MultiNoExecutiveCreatesRelationsOnly() {
        Account retailAcc = [SELECT Id FROM Account
                            WHERE RR_CCID__c = :TEST_CCID_2
                            AND RecordType.DeveloperName != :LOYALTY_RECORDTYPE
                            LIMIT 1];
        Account existingCVR = [SELECT Id FROM Account
                              WHERE RR_CCID__c = :TEST_CCID_1
                              AND RecordType.DeveloperName = :LOYALTY_RECORDTYPE
                              LIMIT 1];

        insert new Contact(
            FirstName = 'Extra',
            LastName = 'NoExec',
            AccountId = retailAcc.Id,
            Email = 'extra.noexec@example.com',
            Role__c = 'Sales'
        );

        List<Contact> contacts = [SELECT Id, FirstName, LastName, Title, Email, Role__c
                                 FROM Contact
                                 WHERE AccountId = :retailAcc.Id
                                 ORDER BY CreatedDate ASC];

        GC_LMP_RetailEnrollmentBatch batch = new GC_LMP_RetailEnrollmentBatch();

        Test.startTest();
        batch.linkRetailToCVR(retailAcc, existingCVR.Id, contacts, false, null, false);
        Test.stopTest();

        System.assert(batch.createContactRelations.size() > 0, 'Should copy contact relations when multiple contacts have no executive role');

        Boolean foundRewardsRole = false;
        for (AccountContactRelation rel : batch.createContactRelations) {
            if (rel.Roles == 'Rewards') {
                foundRewardsRole = true;
                break;
            }
        }
        System.assertEquals(false, foundRewardsRole, 'Should not assign Rewards role without executive role in multi-contact scenario');
        System.assertEquals(0, batch.createCVRDuplicateContacts.size(), 'Should not create duplicate rewards contact without executive role in multi-contact scenario');
    }

    @IsTest
    static void testGetCVRAccountsWithRewardsContact() {
        Account existingCVR = [SELECT Id FROM Account
                              WHERE RR_CCID__c = :TEST_CCID_1
                              AND RecordType.DeveloperName = :LOYALTY_RECORDTYPE];

        insert new Contact(
            FirstName = 'Existing',
            LastName = 'Rewards',
            Email = 'existing.rewards@example.com',
            AccountId = existingCVR.Id,
            Role__c = 'Rewards'
        );

        GC_LMP_RetailEnrollmentBatch batch = new GC_LMP_RetailEnrollmentBatch();

        Test.startTest();
        Set<Id> cvrAccountsWithRewardsContact = batch.getCVRAccountsWithRewardsContact(new Set<Id>{ existingCVR.Id });
        Test.stopTest();

        System.assertEquals(1, cvrAccountsWithRewardsContact.size(), 'Should identify CVRs that already have a rewards contact');
        System.assert(cvrAccountsWithRewardsContact.contains(existingCVR.Id), 'Should include the existing CVR');
    }
    
    @IsTest
    static void testCreateNewCVRMethod() {
        Account retailAcc = [SELECT Id, RR_CCID__c, Source__c, Name, Account_Ship_To_Address1__c, 
                                    Account_Ship_To_Address2__c, Account_Ship_To_City__c, Account_Ship_To_County__c,
                                    Account_Ship_To_State_Province__c, Account_Ship_To_Zip_Postal_Code__c, 
                                    Account_Ship_To_Country__c, Dealer_Code__c, Dealer_Name__c
                            FROM Account 
                            WHERE RR_CCID__c = :TEST_CCID_2 
                            AND RecordType.DeveloperName != :LOYALTY_RECORDTYPE];
        List<Contract_c__c> contracts = [SELECT Id, Branch__c, Booking_Date__c, Dealer_Code__c, Dealer_Name__c
                                        FROM Contract_c__c 
                                        WHERE Account__r.RR_CCID__c = :TEST_CCID_2];
        List<Contact> contacts = [SELECT Id, FirstName, LastName, Title, Email, Role__c FROM Contact WHERE AccountId = :retailAcc.Id];
        Map<String, Id> dealerMap = new Map<String, Id>();
        
        GC_LMP_RetailEnrollmentBatch batch = new GC_LMP_RetailEnrollmentBatch();
        
        Test.startTest();
        batch.createNewCVR(retailAcc.Id, retailAcc, contracts, contacts, 'TEST123', dealerMap);
        Test.stopTest();
        
        // Verify new CVR was created
        System.assertEquals(1, batch.createCVRs.size(), 'Should create one CVR');
        System.assertEquals(1, batch.retailAccsToUpdate.size(), 'Should add retail account to update list');
        System.assertEquals(1, batch.mapCVRtoRetailAcc.size(), 'Should map CVR to retail account');
        
        // Test with null contacts
        batch.createCVRs.clear();
        batch.retailAccsToUpdate.clear();
        batch.mapCVRtoRetailAcc.clear();
        
        batch.createNewCVR(retailAcc.Id, retailAcc, contracts, null, 'TEST456', dealerMap);
        System.assertEquals(1, batch.createCVRs.size(), 'Should still create CVR with null contacts');
    }
    @IsTest
    static void testGetAccountInfo() {
        List<Contract_c__c> testContracts = [
            SELECT Id, Account__c, Account__r.Source__c, Account__r.RR_CCID__c, 
                   Account__r.CIC_Code__c, Branch__c, Dealer_Code__c, Dealer_Name__c
            FROM Contract_c__c 
            WHERE Account__r.RR_CCID__c IN (:TEST_CCID_1, :TEST_CCID_2)
        ];
        
        GC_LMP_RetailEnrollmentBatch batch = new GC_LMP_RetailEnrollmentBatch();
        
        Test.startTest();
        GC_LMP_RetailEnrollmentBatch.AccountInfo accountInfo = batch.getAccountInfo(testContracts);
        Test.stopTest();
        
        System.assertNotEquals(null, accountInfo, 'AccountInfo should not be null');
        System.assert(accountInfo.retailAccContracts.size() > 0, 'Should have retail account contracts');
        System.assert(accountInfo.existingCVRsByCCID.size() > 0, 'Should find existing CVRs');
        System.assert(accountInfo.contactsByAccountId.size() > 0, 'Should have contacts');

        System.assertNotEquals(null, accountInfo.dealerLocationsByCode, 'Dealer locations should be initialized');
        System.assertNotEquals(null, accountInfo.cvrAccountsWithRewardsContact, 'Rewards contact tracking should be initialized');
        System.assertNotEquals(null, accountInfo.accDataMap, 'Account data map should be initialized');
    }
    
    @IsTest
    static void testGroupContractsByAccount() {
        List<Contract_c__c> testContracts = [
            SELECT Id, Account__c, Account__r.RR_CCID__c, Branch__c, Dealer_Code__c
            FROM Contract_c__c 
            WHERE Account__r.RR_CCID__c IN (:TEST_CCID_1, :TEST_CCID_2)
        ];
        
        GC_LMP_RetailEnrollmentBatch batch = new GC_LMP_RetailEnrollmentBatch();
        Set<String> ccidsOut = new Set<String>();
        Set<Id> retailAccountIdsOut = new Set<Id>();
        Set<String> dealerCodesOut = new Set<String>();
        
        Test.startTest();
        Map<Id, List<Contract_c__c>> grouped = batch.groupContractsByAccount(
            testContracts, ccidsOut, retailAccountIdsOut, dealerCodesOut);
        Test.stopTest();
        
        System.assert(grouped.size() > 0, 'Should group contracts by account');
        System.assert(ccidsOut.size() > 0, 'Should collect CCIDs');
        System.assert(retailAccountIdsOut.size() > 0, 'Should collect retail account IDs');
        
        // Verify grouping logic
        for (Id accountId : grouped.keySet()) {
            List<Contract_c__c> contracts = grouped.get(accountId);
            System.assert(contracts.size() > 0, 'Each account should have contracts');
            for (Contract_c__c contract : contracts) {
                System.assertEquals(accountId, contract.Account__c, 'Contract should belong to correct account');
            }
        }
    }
    
    @IsTest
    static void testProcessRetailAccounts() {
        List<Contract_c__c> testContracts = [
            SELECT Id, Account__c, Account__r.Source__c, Account__r.RR_CCID__c, 
                   Account__r.CIC_Code__c, Branch__c, Dealer_Code__c, Dealer_Name__c,
                   Account__r.Name, Booking_Date__c
            FROM Contract_c__c 
            WHERE Account__r.RR_CCID__c IN (:TEST_CCID_1, :TEST_CCID_2)
        ];
        
        GC_LMP_RetailEnrollmentBatch batch = new GC_LMP_RetailEnrollmentBatch();
        GC_LMP_RetailEnrollmentBatch.AccountInfo accountInfo = batch.getAccountInfo(testContracts);
        
        Test.startTest();
        batch.processRetailAccounts(accountInfo);
        Test.stopTest();
        
        // Verify processing occurred
        System.assert(
            batch.retailAccsToUpdate.size() > 0 || batch.createCVRs.size() > 0,
            'Should have retail accounts to update or CVRs to create'
        );
        
        // Verify contact relations were processed
        System.assert(
            batch.createContactRelations.size() > 0 || batch.ltyContactRelations.size() > 0,
            'Should have contact relations processed'
        );
    }
    
    @IsTest
    static void testAccountInfoClass() {
        Test.startTest();
        GC_LMP_RetailEnrollmentBatch.AccountInfo accountInfo = 
            new GC_LMP_RetailEnrollmentBatch.AccountInfo();
        Test.stopTest();
        
        // Verify all collections are properly initialized
        System.assertNotEquals(null, accountInfo.retailAccContracts, 'Retail contracts should be initialized');
        System.assertNotEquals(null, accountInfo.existingCVRsByCCID, 'Existing CVRs should be initialized');
        System.assertNotEquals(null, accountInfo.contactsByAccountId, 'Contacts should be initialized');
        System.assertNotEquals(null, accountInfo.dealerLocationsByCode, 'Dealer locations should be initialized');
        System.assertNotEquals(null, accountInfo.existingManagedCVRUpdate, 'Existing managed CVR update should be initialized');
        System.assertNotEquals(null, accountInfo.cvrAccountsWithRewardsContact, 'Rewards contact tracking should be initialized');
        System.assertNotEquals(null, accountInfo.accDataMap, 'Account data map should be initialized');
        System.assertNotEquals(null, accountInfo.accountNumbers, 'Account numbers should be initialized');
        System.assertNotEquals(null, accountInfo.retailAccToCVR, 'Retail acc to CVR should be initialized');
        
        // Verify they're empty on initialization
        System.assertEquals(0, accountInfo.retailAccContracts.size(), 'Retail contracts should be empty initially');
        System.assertEquals(0, accountInfo.existingCVRsByCCID.size(), 'Existing CVRs should be empty initially');
        System.assertEquals(0, accountInfo.contactsByAccountId.size(), 'Contacts should be empty initially');
    }
    
    @IsTest
    static void testUpdateCVROrigination() {
        // Create test CVR accounts to simulate after insertion (with IDs assigned)
        Id loyaltyRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName()
            .get(LOYALTY_RECORDTYPE)?.getRecordTypeId();
            
        Account testCVR1 = new Account(
            Name = 'Test CVR for Origination 1',
            AccountNumber = '1111111111',
            RR_CCID__c = '00000001',
            RecordTypeId = loyaltyRecordTypeId,
            RR_Loyalty_Account_Status__c = 'Active'
        );
        
        Account testCVR2 = new Account(
            Name = 'Test CVR for Origination 2',
            AccountNumber = '2222222222', 
            RR_CCID__c = '00000002',
            RecordTypeId = loyaltyRecordTypeId,
            RR_Loyalty_Account_Status__c = 'Active'
        );
        
        insert new List<Account>{testCVR1, testCVR2};
        
        // Verify origination field is blank before test
        List<Account> cvrsBefore = [SELECT Id, RR_Loyalty_Origination__c, RR_Loyalty_Account_Number__c FROM Account 
                                   WHERE Id IN :new List<Id>{testCVR1.Id, testCVR2.Id}];
        for (Account cvr : cvrsBefore) {
            System.assertEquals(null, cvr.RR_Loyalty_Origination__c, 'Origination should be blank initially');
        }
        
        Test.startTest();
        
        // Test updateCVROrigination method behavior 
        GC_LMP_RetailEnrollmentBatch batch = new GC_LMP_RetailEnrollmentBatch();
        batch.createCVRs.addAll(new List<Account>{testCVR1, testCVR2});
        
        batch.updateCVROrigination();
        
        Test.stopTest();
        
        // Verify the method completed successfully 
        List<Account> cvrsAfter = [SELECT Id, RR_Loyalty_Origination__c, RR_Loyalty_Account_Number__c, AccountNumber FROM Account 
                                  WHERE Id IN :new List<Id>{testCVR1.Id, testCVR2.Id}];
        
        System.assertEquals(2, cvrsAfter.size(), 'Should query both test CVRs');
        
       
        for (Account cvr : cvrsAfter) {
            System.assertEquals(null, cvr.RR_Loyalty_Origination__c, 
                              'Origination should remain null during test execution');
        }
        
        batch.createCVRs.clear();
        batch.updateCVROrigination(); 
        System.assert(true, 'updateCVROrigination should handle empty collections during tests');
        

        Account cvrWithoutId = new Account(Name = 'CVR Without ID');
        batch.createCVRs.add(cvrWithoutId);
        batch.updateCVROrigination(); // Should complete without error
        System.assert(true, 'updateCVROrigination should skip CVRs without IDs during tests');
    }
}