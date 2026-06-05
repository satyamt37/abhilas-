@isTest
public with sharing class GC_RR_AutoEnrollCatCredit_Intl_BatchTest {
    @testSetup
    static void setupTestData() {
        // Retrieve Record Type IDs
        Id prePaidRTID = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Cat Credit Account Type').getRecordTypeId();
        Id loyaltyAccountRTId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Loyalty Account Type').getRecordTypeId();
        Id catPrepaidRTId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Cat Credit Account Type').getRecordTypeId();

        // Loyalty Account
        Account loyaltyAccount = new Account(
            Name = 'Loyalty Account',
            RecordTypeId = loyaltyAccountRTId,
            AccountNumber = '8401010303050507',
            RR_CCID__c = '123456',
            RR_Loyalty_Account_Status__c = 'Active',
            Source__c = 'AU_LTY'
        );
        insert loyaltyAccount;
        
        Account loyaltyAccount1 = new Account(
            Name = 'Loyalty Account 1',
            RecordTypeId = loyaltyAccountRTId,
            AccountNumber = '8401010303050507',
            RR_CCID__c = '123456',
            RR_Loyalty_Account_Status__c = 'Active',
            Source__c = 'AU_LTY'
        );
        insert loyaltyAccount1;
        
        // Create Cat Credit Account
        Account catCreditAccount = new Account(
            Name = 'Cat Credit Account',
            RecordTypeId = catPrepaidRTId,
            RR_CCID__c = '123457',
            Source__c = 'AU_CPC',
            Account_Status__c = 'ACTIVE',
            Email__c = 'test@example.com',
            Email_to_send_Certificate__c  = 'test@example.com',
            Available_Amount__c = 100.0,
            RR_Cat_Rewards_Consent_Date__c = System.Today(),
            RR_Opt_In_Cat_Rewards__c = True
        );
        insert catCreditAccount;
        
        Account catCreditAccount1 = new Account(
            Name = 'Cat Credit Account 1',
            RecordTypeId = catPrepaidRTId,
            RR_CCID__c = '123456',
            Source__c = 'AU_CPC',
            Account_Status__c = 'ACTIVE',
            Email__c = 'test@example.com',
            Email_to_send_Certificate__c  = 'test@example.com',
            Available_Amount__c = 100.0,
            RR_Cat_Rewards_Consent_Date__c = System.Today(),
            RR_Opt_In_Cat_Rewards__c = True
        );
        insert catCreditAccount1;
        
        
        
        // Create Contacts linked to CPC Accounts (batch clones ACRs from CPCs)
        List<Contact> cccAccountContacts = new List<Contact>{
            new Contact(FirstName = 'Test', LastName = 'User1', Email = 'test@example.com', AccountId = catCreditAccount.Id, Contact_Type__c = 'Other', Role__c = 'Rewards'),
            new Contact(FirstName = 'TestOne', LastName = 'User2', Email = 'test2@example.com', AccountId = catCreditAccount.Id, Contact_Type__c = 'Other', Role__c = 'Rewards'),
            new Contact(FirstName = 'Test', LastName = 'User3', Email = 'test3@example.com', AccountId = catCreditAccount1.Id, Contact_Type__c = 'Other', Role__c = 'Rewards'),
            new Contact(FirstName = 'Test', LastName = 'User4', Email = 'test4@example.com', AccountId = catCreditAccount1.Id, Contact_Type__c = 'Other', Role__c = 'Rewards')
        };
        insert cccAccountContacts;
	}
    
    @isTest
   	static void testBatchExecution1() {
    	// Fetch Loyalty Account, Cat Credit Account and its related CPC accounts
    	Account lty = [SELECT Id, Name, RR_CCID__c FROM Account WHERE RecordType.DeveloperName = 'Loyalty_Account_Type' AND Name = 'Loyalty Account 1' LIMIT 1];
    	Account ccc = [SELECT Id, Name, RR_CCID__c FROM Account WHERE RecordType.DeveloperName = 'Prepaid_Credit_Account_Type' AND Name = 'Cat Credit Account 1' LIMIT 1];
		Test.StartTest();
        	GC_RR_AutoEnrollCatCredit_Intl_Batch batch = new GC_RR_AutoEnrollCatCredit_Intl_Batch('Cycle_1');
        	Database.executeBatch(batch);
        Test.StopTest();
         Integer relatedLtyCount = [
            SELECT COUNT()
            FROM Account
            WHERE RecordType.DeveloperName = 'Loyalty_Account_Type'
              AND RR_CCID__c = :ccc.RR_CCID__c
        ];
        System.assert(relatedLtyCount > 0, 'Expected Loyalty Accounts linked by CCID ' + ccc.RR_CCID__c + ' after batch execution');
    
    }
}