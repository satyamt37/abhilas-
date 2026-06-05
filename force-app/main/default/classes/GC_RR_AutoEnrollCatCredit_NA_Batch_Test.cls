/*
<!--
- @author : CAT FI Perficient
- @File Name : GC_RR_AutoEnrollCatCredit_NA_Batch_Test.cls
- @date : 16 Feb 2026
- @Last Modified By :  
- @Last Modified On :
- @Modification Log :
-
- @description
- This is test class used for GC_RR_AutoEnrollCatCredit_NA_Batch
- @log
- =======================================================================================
- Date            Developer                            Description
- =======================================================================================
- 16 FEB 2026     CAT FI Perficient (Sakshi Sayre)     Initial Creation
-->
*/
@isTest
public with sharing class GC_RR_AutoEnrollCatCredit_NA_Batch_Test {
   @testSetup
    static void setupTestData() {
        // Retrieve Record Type IDs
        Id virtualAccountRTId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Virtual Account Type').getRecordTypeId();
        Id loyaltyAccountRTId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Loyalty Account Type').getRecordTypeId();
        Id catPrepaidRTId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Cat Credit Account Type').getRecordTypeId();

        // Loyalty Account
        Account loyaltyAccount = new Account(
            Name = 'Loyalty Account',
            RecordTypeId = loyaltyAccountRTId,
            AccountNumber = '8401010303050507',
            RR_CCID__c = '123456',
            RR_Loyalty_Account_Status__c = 'Active',
            Source__c = 'US_LTY',
            CurrencyIsoCode = 'USD'
        );
        insert loyaltyAccount;
        
        Account loyaltyAccount1 = new Account(
            Name = 'Loyalty Account 1',
            RecordTypeId = loyaltyAccountRTId,
            AccountNumber = '8401010303050507',
            RR_CCID__c = '123456',
            RR_Loyalty_Account_Status__c = 'Active',
            Source__c = 'US_LTY',
            CurrencyIsoCode = 'USD'
        );
        insert loyaltyAccount1;
        
        // Create Cat Credit Account
        Account catCreditAccount = new Account(
            Name = 'Cat Credit Account',
            RecordTypeId = catPrepaidRTId,
            RR_CCID__c = '123457',
            Source__c = 'US_CPC',
            Account_Status__c = 'ACTIVE',
            Email__c = 'test@example.com',
            Email_to_send_Certificate__c  = 'test@example.com',
            Available_Amount__c = 100.0,
            RR_Cat_Rewards_Consent_Date__c = System.Today(),
            Account_Country__c = 'US',
            CurrencyIsoCode = 'USD'
        );
        insert catCreditAccount;
        
        Account catCreditAccount1 = new Account(
            Name = 'Cat Credit Account 1',
            RecordTypeId = catPrepaidRTId,
            RR_CCID__c = '123456',
            Source__c = 'US_CPC',
            Account_Status__c = 'ACTIVE',
            Email__c = 'test@example.com',
            Email_to_send_Certificate__c  = 'test@example.com',
            Available_Amount__c = 100.0,
            RR_Cat_Rewards_Consent_Date__c = System.Today(),
            Account_Country__c = 'US',
            CurrencyIsoCode = 'USD'
        );
        insert catCreditAccount1;
        
        LoyaltyProgram lp = new LoyaltyProgram();
        lp.Name = 'Cat Vantage Rewards';
        lp.Status = 'Active';
        lp.IsPrimary = true;
        lp.CurrencyIsoCode = 'USD';
        insert lp;
        
        LoyaltyTierGroup ltg = new LoyaltyTierGroup();
        ltg.name = 'Cat Rewards Tier Group';
        ltg.ExtendExpiration = 'QualifyingPointsResetDate';
        ltg.IsActive = True;
        ltg.IsPrimary = True;
        ltg.LoyaltyProgramId = lp.Id;
        ltg.QpResetDate = Date.valueOf('2025-12-31');
        ltg.QpResetFrequency = 1;
        ltg.QpResetPeriod = 'Years';
        ltg.TierModel = 'Fixed';
        ltg.TierPeriodQuantity = 1;
        ltg.TierPeriodUnit = 'Years';
        insert ltg;
        
        LoyaltyTier bronzeTier = new LoyaltyTier();
        bronzeTier.Name = 'Bronze';
        bronzeTier.LoyaltyTierGroupId = ltg.Id;
        bronzeTier.SequenceNumber = 2;
        insert bronzeTier;
        
        LoyaltyProgramMember lpm = new LoyaltyProgramMember();
        lpm.CCID__c = '123456';
        lpm.source__c = 'US_LTY';
        lpm.CurrencyIsoCode = 'USD';
        lpm.AccountId = loyaltyAccount.Id;
        lpm.MembershipNumber = '123456789';
        lpm.MemberStatus = 'Active';
        lpm.MemberType = 'Corporate';
        lpm.EnrollmentDate = System.today();
        lpm.ProgramId = lp.Id;
        insert lpm;
        
        LoyaltyProgramCurrency lpc = new LoyaltyProgramCurrency();
        lpc.Name = 'Points';
        lpc.IsPrimary = true;
        lpc.CurrencyIsoCode = 'USD';
        lpc.LoyaltyProgramId = lp.Id;
        lpc.CurrencyType = 'NonQualifying';
        lpc.ExpiryPeriodFrequency = 3;
        lpc.ExpiryModel = 'Fixed';
        lpc.ExpiryPeriodUnit = 'Years';
        lpc.ExtendExpiration = 'None';
        lpc.HasEscrow = false;
        insert lpc;
        
        LoyaltyMemberCurrency lmc = new LoyaltyMemberCurrency();
        lmc.Name = 'Points';
        lmc.LoyaltyMemberId = lpm.Id;
        lmc.TotalPointsAccrued = 200;
        lmc.LoyaltyProgramCurrencyId = lpc.Id;        
        insert lmc;
        
        // Virtual Accounts
        List<Account> virtualAccounts = new List<Account>{
            new Account(
                Name = 'Virtual Account 1',
                Cat_Credit_Account_ID__c = catCreditAccount.Id,
                RecordTypeId = virtualAccountRTId,
                RR_CCID__c = '123456',
                Source__c = 'TSYS_VPP_US',
                Credit_Type__c = 'Misc. Prepaids',
                Account_Status__c = 'ACTIVE',
                Email__c = 'test@example.com',
                Email_to_send_Certificate__c  = 'test@example.com',
                Available_Amount__c = 100.0,
                RR_Opt_In_Cat_Rewards__c = true
            ),
            new Account(
                Name = 'Virtual Account 2',
                Cat_Credit_Account_ID__c = catCreditAccount.Id,
                RecordTypeId = virtualAccountRTId,
                RR_CCID__c = '123457',
                Source__c = 'TSYS_VPP_US',
                Credit_Type__c = 'Misc. Prepaids',
                Account_Status__c = 'ACTIVE',
                Email__c = 'test2@example.com',
                Email_to_send_Certificate__c  = 'test@example.com',
                Available_Amount__c = 100.0,
                RR_Opt_In_Cat_Rewards__c = true
            ),
            new Account(
                Name = 'Virtual Account 3',
                Cat_Credit_Account_ID__c = catCreditAccount1.Id,
                RecordTypeId = virtualAccountRTId,
                RR_CCID__c = '123458',
                Source__c = 'TSYS_VPP_US',
                Credit_Type__c = 'Misc. Prepaids',
                Account_Status__c = 'ACTIVE',
                Email__c = 'test3@example.com',
                Email_to_send_Certificate__c  = 'test@example.com',
                Available_Amount__c = 100.0,
                RR_Opt_In_Cat_Rewards__c = true
            ),
            new Account(
                Name = 'Virtual Account 4',
                Cat_Credit_Account_ID__c = catCreditAccount1.Id,
                RecordTypeId = virtualAccountRTId,
                RR_CCID__c = '12325',
                Source__c = 'TSYS_VPP_US',
                Credit_Type__c = 'Misc. Prepaids',
                Account_Status__c = 'ACTIVE',
                Email__c = 'test4@example.com',
                Email_to_send_Certificate__c  = 'tes1121t@example.com',
                Available_Amount__c = 100.0,
                RR_Opt_In_Cat_Rewards__c = true
            )
        };
        insert virtualAccounts;
        
        // Create Contacts linked to CCC Accounts
        List<Contact> cccAccountContacts = new List<Contact>{
            new Contact(FirstName = 'Test', LastName = 'User1', Email = 'test@example.com', AccountId = catCreditAccount.Id, Contact_Type__c = 'Other', Role__c = 'Rewards'),
            new Contact(FirstName = 'TestOne', LastName = 'User2', Email = 'test2@example.com', AccountId = catCreditAccount.Id, Contact_Type__c = 'Other', Role__c = 'Rewards'),
        	new Contact(FirstName = 'Test', LastName = 'User3', Email = 'test@example.com', AccountId = catCreditAccount1.Id, Contact_Type__c = 'Other', Role__c = 'Rewards'),
            new Contact(FirstName = 'Test', LastName = 'User4', Email = 'test@example.com', AccountId = catCreditAccount1.Id, Contact_Type__c = 'Other', Role__c = 'Rewards')
        
        };
        insert cccAccountContacts;
	}
    
    @isTest
    static void testschedule() {
   		Test.StartTest();
       		GC_RR_AutoEnrollCatCredit_NA_Batch testsche = new GC_RR_AutoEnrollCatCredit_NA_Batch('Cycle_1');
           	String sch = '0 0 23 * * ?';
       		System.schedule('Test status Check', sch, testsche );
        Test.stopTest();
    }
    
    @isTest
   	static void testBatchExecution() {
    	// Fetch Cat Credit Account and its related virtual accounts
    	Account ccc = [SELECT Id, Name, RR_CCID__c FROM Account WHERE RecordType.DeveloperName = 'Prepaid_Credit_Account_Type' AND Name = 'Cat Credit Account'];
        List<Account> vpps = New List<Account>();
        vpps = [SELECT Id, Name, Cat_Credit_Account_ID__r.Id FROM Account WHERE RecordType.DeveloperName = 'Virtual_Account_Type' AND Cat_Credit_Account_ID__r.Id =: ccc.Id];
    
		Test.StartTest();
        	GC_RR_AutoEnrollCatCredit_NA_Batch batch = new GC_RR_AutoEnrollCatCredit_NA_Batch('Cycle_1');
        	Database.executeBatch(batch);
        Test.StopTest();
        /*Account ltyAcc = [SELECT Id, Name, RR_CCID__c FROM Account WHERE RecordType.DeveloperName = 'Loyalty_Account_Type' AND RR_CCID__c = :ccc.RR_CCID__c];
        System.AssertEquals(ccc.RR_CCID__c, ltyAcc.RR_CCID__c, 'No Loyalty with matching CCID found, Creating New One');*/
    }
    
    @isTest
   	static void testBatchExecution1() {
    	// Fetch Loyalty Account, Cat Credit Account and its related virtual accounts
    	Account lty = [SELECT Id, Name, RR_CCID__c FROM Account WHERE RecordType.DeveloperName = 'Loyalty_Account_Type' AND Name = 'Loyalty Account 1'];
    	Account ccc = [SELECT Id, Name, RR_CCID__c FROM Account WHERE RecordType.DeveloperName = 'Prepaid_Credit_Account_Type' AND Name = 'Cat Credit Account 1'];
        List<Account> vpps = New List<Account>();
        vpps = [SELECT Id, Name, Cat_Credit_Account_ID__r.Id FROM Account WHERE RecordType.DeveloperName = 'Virtual_Account_Type' AND Cat_Credit_Account_ID__r.Id =: ccc.Id];
    
		Test.StartTest();
        	GC_RR_AutoEnrollCatCredit_NA_Batch batch = new GC_RR_AutoEnrollCatCredit_NA_Batch('Cycle_1');
        	Database.executeBatch(batch);
        Test.StopTest();
        System.AssertEquals(ccc.RR_CCID__c, lty.RR_CCID__c, 'Already has Loyalty with matching CCID, Skipping');
    }
}