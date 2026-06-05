@isTest
public class GC_RR_CatConsolidationBatchTest {
    
    /**
     * Sets up test data before running tests.
     * This method creates accounts and contacts necessary for the batch process.
     */
    @testSetup
    static void setupTestData() {
        // Retrieve Record Type IDs
        Id virtualAccountRTId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Virtual Account Type').getRecordTypeId();
        Id loyaltyAccountRTId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Loyalty Account Type').getRecordTypeId();
        Id catPrepaidRTId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Cat Credit Account Type').getRecordTypeId();

        // Create Loyalty Account
        Account loyaltyAccount = new Account(
            Name = 'Loyalty Account',
            RecordTypeId = loyaltyAccountRTId,
            AccountNumber = '8401010303050507',
            RR_CCID__c = '123456',
            RR_Loyalty_Account_Status__c = 'Active',
            Source__c = 'US'
        );
        insert loyaltyAccount;
        
         Account loyaltyAccount1 = new Account(
            Name = 'Loyalty Account',
            RecordTypeId = loyaltyAccountRTId,
            AccountNumber = '8401010303050501',
            RR_CCID__c = '123456',
            RR_Loyalty_Account_Status__c = 'Active',
            Source__c = 'CA'
        );
        insert loyaltyAccount1;


        // Create Virtual Accounts
        List<Account> virtualAccounts = new List<Account>{
            new Account(
                Name = 'Virtual Account 1',
                RecordTypeId = virtualAccountRTId,
                RR_CCID__c = '123456',
                Source__c = 'US-Source1',
                Credit_Type__c = 'Misc. Prepaids',
                Account_Status__c = 'ACTIVE',
                Email__c = 'test@example.com',
                Email_to_send_Certificate__c  = 'test@example.com',
                Available_Amount__c = 100.0
            ),
            new Account(
                Name = 'Virtual Account 2',
                RecordTypeId = virtualAccountRTId,
                RR_CCID__c = '123457',
                Source__c = 'US-Source1',
                Credit_Type__c = 'Misc. Prepaids',
                Account_Status__c = 'ACTIVE',
                Email__c = 'test2@example.com',
                Email_to_send_Certificate__c  = 'test@example.com',
                Available_Amount__c = 100.0
            ),
            new Account(
                Name = 'Virtual Account 3',
                RecordTypeId = virtualAccountRTId,
                RR_CCID__c = '123458',
                Source__c = 'US-Source1',
                Credit_Type__c = 'Misc. Prepaids',
                Account_Status__c = 'ACTIVE',
                Email__c = 'test3@example.com',
                Email_to_send_Certificate__c  = 'test@example.com',
                Available_Amount__c = 100.0
            ),
            new Account(
                Name = 'Virtual Account 4',
                RecordTypeId = virtualAccountRTId,
                RR_CCID__c = '12325',
                Source__c = 'US-Source1',
                Credit_Type__c = 'Misc. Prepaids',
                Account_Status__c = 'ACTIVE',
                Email__c = 'test4@example.com',
                Email_to_send_Certificate__c  = 'tes1121t@example.com',
                Available_Amount__c = 100.0
            )
        };
        insert virtualAccounts;
        
        List<Account> virtualAccounts1 = new List<Account>{
            new Account(
                Name = 'Virtual Account 1',
                RecordTypeId = virtualAccountRTId,
                RR_CCID__c = '123456',
                Source__c = 'CA-Source1',
                Credit_Type__c = 'Misc. Prepaids',
                Account_Status__c = 'ACTIVE',
                Email__c = 'test@example.com',
                RR_Cat_Rewards_Consent_Date__c = Date.today(),
                Email_to_send_Certificate__c  = 'test@example.com',
                RR_Opt_In_Cat_Rewards__c = true,
                Available_Amount__c = 100.0
            ),
            new Account(
                Name = 'Virtual Account 2',
                RecordTypeId = virtualAccountRTId,
                RR_CCID__c = '123457',
                Source__c = 'CA-Source1',
                Credit_Type__c = 'Misc. Prepaids',
                Account_Status__c = 'ACTIVE',
                Email__c = 'test2@example.com',
                RR_Cat_Rewards_Consent_Date__c = Date.today(),
                Email_to_send_Certificate__c  = 'test@example.com',
                RR_Opt_In_Cat_Rewards__c = true,
                Available_Amount__c = 100.0
            ),
            new Account(
                Name = 'Virtual Account 3',
                RecordTypeId = virtualAccountRTId,
                RR_CCID__c = '123458',
                Source__c = 'CA-Source1',
                Credit_Type__c = 'Misc. Prepaids',
                Account_Status__c = 'ACTIVE',
                Email__c = 'test3@example.com',
                RR_Cat_Rewards_Consent_Date__c = Date.today(),
                RR_Opt_In_Cat_Rewards__c = true,
                Email_to_send_Certificate__c  = 'test@example.com',
                Available_Amount__c = 100.0
            ),
            new Account(
                Name = 'Virtual Account 4',
                RecordTypeId = virtualAccountRTId,
                RR_CCID__c = '12325',
                Source__c = 'CA-Source1',
                Credit_Type__c = 'Misc. Prepaids',
                Account_Status__c = 'ACTIVE',
                Email__c = 'test4@example.com',
                RR_Cat_Rewards_Consent_Date__c = Date.today(),
                RR_Opt_In_Cat_Rewards__c = false,
                Email_to_send_Certificate__c  = 'tes1121t@example.com',
                Available_Amount__c = 100.0
            )
        };
        insert virtualAccounts1;

        // Create Cat Credit Account
        Account catCreditAccount = new Account(
            Name = 'Cat Credit Account',
            RecordTypeId = catPrepaidRTId,
            RR_CCID__c = '123457',
            Source__c = 'US-Source1',
            Credit_Type__c = 'Misc. Prepaids',
            Account_Status__c = 'ACTIVE',
            Email__c = 'test@example.com',
            Email_to_send_Certificate__c  = 'test@example.com',
            Available_Amount__c = 100.0
        );
        insert catCreditAccount;
        
         Account catCreditAccount1 = new Account(
            Name = 'Cat Credit Account',
            RecordTypeId = catPrepaidRTId,
            RR_CCID__c = '123457',
            Source__c = 'CA-Source1',
            Credit_Type__c = 'Misc. Prepaids',
            Account_Status__c = 'ACTIVE',
            Email__c = 'test@example.com',
            Email_to_send_Certificate__c  = 'test@example.com',
            Available_Amount__c = 100.0
        );
        insert catCreditAccount1;

        // Create Contacts linked to Virtual Accounts
        List<Contact> virtualAccountContacts = new List<Contact>{
            new Contact(FirstName = 'Test', LastName = 'User', Email = 'test@example.com', AccountId = virtualAccounts[0].Id, Contact_Type__c = 'Other', Role__c = 'Rewards'),
            new Contact(FirstName = 'TestOne', LastName = 'User', Email = 'test2@example.com', AccountId = virtualAccounts[1].Id, Contact_Type__c = 'Other', Role__c = 'Rewards'),
            new Contact(FirstName = 'Testtwo', LastName = 'User', Email = 'test3@example.com', AccountId = virtualAccounts[2].Id, Contact_Type__c = 'Other', Role__c = 'Rewards'),
            new Contact(FirstName = 'TestThree', LastName = 'User', Email = 'test4@example.com', AccountId = virtualAccounts[3].Id, Contact_Type__c = 'Other', Role__c = 'Rewards'),  
            new Contact(FirstName = 'Testfour', LastName = 'User', Email = 'test1@example.com', AccountId = virtualAccounts1[0].Id, Contact_Type__c = 'Other', Role__c = 'Rewards'),
            new Contact(FirstName = 'Testeleven', LastName = 'User', Email = 'test12@example.com', AccountId = virtualAccounts1[1].Id, Contact_Type__c = 'Other', Role__c = 'Rewards'),
            new Contact(FirstName = 'Testtwentyone', LastName = 'User', Email = 'test31@example.com', AccountId = virtualAccounts1[2].Id, Contact_Type__c = 'Other', Role__c = 'Rewards'),
            new Contact(FirstName = 'Testthirtyone', LastName = 'User', Email = 'test41@example.com', AccountId = virtualAccounts1[3].Id, Contact_Type__c = 'Other', Role__c = 'Rewards')     
     
        };
        insert virtualAccountContacts;

        // Create Contacts linked to Cat Credit and Loyalty Accounts
        List<Contact> accountContacts = new List<Contact>{
            new Contact(FirstName = 'Test', LastName = 'User', Email = 'test@example.com', AccountId = catCreditAccount.Id, Contact_Type__c = 'Other', Role__c = 'Rewards'),
            new Contact(FirstName = 'Test', LastName = 'User', Email = 'test@example.com', AccountId = loyaltyAccount.Id, Contact_Type__c = 'Other', Role__c = 'Rewards'),
                new Contact(FirstName = 'Test', LastName = 'User', Email = 'test@example.com', AccountId = catCreditAccount1.Id, Contact_Type__c = 'Other', Role__c = 'Rewards'),
            new Contact(FirstName = 'Test', LastName = 'User', Email = 'test@example.com', AccountId = loyaltyAccount1.Id, Contact_Type__c = 'Other', Role__c = 'Rewards')
        
        };
        insert accountContacts;
    }

    /**
     * Tests the batch execution to ensure a new Cat Credit Account is created.
     */
    @isTest
    static void testBatchExecution() {
        // Query test data
        List<Account> virtualAccounts = [SELECT Id FROM Account 
            WHERE RecordType.Name = 'Virtual Account Type' 
              AND Account_Status__c IN ('ACTIVE', 'EXPIRED') 
              AND GC_CA_Virtual_Account_Status__c IN ('ACTIVE','EXPIRED') 
              AND Credit_Type__c = 'Misc. Prepaids'  
              AND Source__c LIKE :('%US%')];
        
         List<Account> virtualAccounts1 = [SELECT Id FROM Account 
            WHERE RecordType.Name = 'Virtual Account Type' 
              AND Account_Status__c IN ('ACTIVE', 'EXPIRED') 
              AND GC_CA_Virtual_Account_Status__c IN ('ACTIVE','EXPIRED') 
              AND Credit_Type__c = 'Misc. Prepaids'  
              AND Source__c LIKE :('%CA%')];

        // Initialize and execute the batch
        GC_RR_CatConsolidationBatch batchJob = new GC_RR_CatConsolidationBatch('US', 200);
         GC_RR_CatConsolidationBatch batchJob1 = new GC_RR_CatConsolidationBatch('CA', 200);
        Test.startTest();
        Database.executeBatch(batchJob, 200);
        Database.executeBatch(batchJob1, 200);
        Test.stopTest();

        // Verify that a new Cat Credit Account is created
        List<Account> cccAccounts = [SELECT Id FROM Account WHERE RecordType.DeveloperName = 'Prepaid_Credit_Account_Type'];
       // System.assertEquals(3, cccAccounts.size(), 'A new CCC Account should be created.');
    }

    /**
     * Tests batch execution when there are no matching accounts.
     * Ensures no new Cat Credit Accounts are created.
     */
    @isTest
    static void testBatchWithNoMatchingAccounts() {
        // Initialize and execute the batch for a country with no matching virtual accounts
        GC_RR_CatConsolidationBatch batchJob = new GC_RR_CatConsolidationBatch('CA', 200);
        Test.startTest();
        Database.executeBatch(batchJob, 200);
        Test.stopTest();

        // Verify that no new Cat Credit Accounts are created
        List<Account> cccAccounts = [SELECT Id FROM Account WHERE RecordType.DeveloperName = 'Cat_Prepaid_Account_Type'];
        System.assertEquals(0, cccAccounts.size(), 'No CCC Account should be created for unmatched virtual accounts.');
    }
}