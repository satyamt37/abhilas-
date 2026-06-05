/**
* @File Name : GC_LMP_AutoSweepBatchTest.cls
* @Description :
* @Author :
* @Last Modified By :
* @Last Modified On : September 30, 2025
* @Modification Log :
*==============================================================================
* Ver | Date | Author | Modification
*==============================================================================
* 1.0 | September 30, 2025 |   | Initial Version
**/

@isTest
public with sharing class GC_LMP_AutoSweepBatchTest {

    // Mock response for the HTTP callout to the Loyalty Management API
    private class MockHttpResponseGenerator implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setBody('{"Message": "Test Message", "Status": true}');
            res.setStatusCode(200);
            return res;
        }
    }

    // Setup common test data used across multiple test methods
    @testSetup
    static void makeData(){

        LoyaltyProgram loyaltyProgram = new LoyaltyProgram(
            Name = 'Cat Vantage Rewards',
            Status = 'Active'
        );
        insert loyaltyProgram;
        
        LoyaltyTierGroup tierGroup = new LoyaltyTierGroup(
            Name = 'Default Tier Group',
            LoyaltyProgramId = loyaltyProgram.Id,
            IsActive = true,
            QpResetPeriod = 'Years',
            TierModel = 'Anniversary'
        );
        insert tierGroup;

        LoyaltyProgramCurrency loyaltyCurrency = new LoyaltyProgramCurrency(
            LoyaltyProgramId = loyaltyProgram.Id,
            Name = 'Cat Credits',
            IsActive = true,
            LoyaltyTierGroupId = tierGroup.Id
        );
        insert loyaltyCurrency;
        
        JournalType accrualType = new JournalType(
            Name = 'Accrual'
        );
        insert accrualType;
        
        CPC_Prepaid_Program__c program = new CPC_Prepaid_Program__c(
            Name = 'Test Program For Auto Sweep',
            Source__c = 'AU_CPC',
            Country__c = 'AU'
        );
        insert program;
    }
	/*
    @isTest
    static void testNewCpcAccountCreation() {
        LoyaltyProgram loyaltyProgram = [SELECT Id FROM LoyaltyProgram LIMIT 1];
        Id accrualJournalTypeId = [SELECT Id FROM JournalType WHERE Name = 'Accrual' LIMIT 1].Id;
        
        Account loyaltyAccount = new Account(
            Name = 'TestAccount',
            RecordTypeId = AdminUtility.getAccountRecordTypeId('Loyalty_Account_Type'),
            SOURCE__c = 'AU_LTY',
            AccountNumber = '908767899',
            RR_Loyalty_Account_Status__c = 'Active',
            RR_Total_Cat_Rewards_Balance__c = 150.00,
            RR_CCID__c = 'CCID-NEW-001'
        );
        insert loyaltyAccount;
              
        LoyaltyProgram lp = new LoyaltyProgram();
        lp.Name = 'Test Program';
        lp.Status = 'Active';
        lp.IsPrimary = true;
        lp.CurrencyIsoCode = 'USD';
        insert lp;
        
        LoyaltyProgramMember lpm = new LoyaltyProgramMember();
        lpm.CCID__c = '123456';
        lpm.source__c = 'AU_LTY';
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

        TransactionJournal accrualJournal = new TransactionJournal(
            LoyaltyProgramId = lp.Id,
            MemberId = lpm.Id,
            JournalTypeId = accrualJournalTypeId,
            ActivityDate = Date.today(),
            TransactionAmount = 150,
            Status = 'Pending'
        );
        insert accrualJournal;

        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());

        Test.startTest();
            GC_LMP_AutoSweepBatch batch = new GC_LMP_AutoSweepBatch('Cycle_1');
            Database.executeBatch(batch);
        Test.stopTest();

        // Assert that the CPC Account created
        Account createdCpcAccount = [SELECT Id, Name, RR_Loyalty_Account_ID__c, RR_CCID__c FROM Account WHERE RR_Loyalty_Account_ID__c = :loyaltyAccount.Id LIMIT 1];
        System.assertNotEquals(null, createdCpcAccount, 'A new CPC Account should have been created.');

        // Assert that the Prepaid Credit and Transaction were created
        List<CPC_Prepaid_Credit__c> credits = [SELECT Id, CPC_Amount_Issued__c FROM CPC_Prepaid_Credit__c WHERE Account__c = :createdCpcAccount.Id LIMIT 1];
        //System.assertEquals(1, credits.size(), 'A CPC Prepaid Credit record should have been created.');
        //System.assertEquals(150.00, credits[0].CPC_Amount_Issued__c, 'The issued amount on the credit should match the transaction amount.');
    }*/
    
    @isTest
    static void testCpcAccountUpdation() {
        //LoyaltyProgram loyaltyProgram = [SELECT Id FROM LoyaltyProgram LIMIT 1];
        Id accrualJournalTypeId = [SELECT Id FROM JournalType WHERE Name = 'Accrual' LIMIT 1].Id;
        
        Account loyaltyAccount = new Account(
            Name = 'TestAccount',
            RecordTypeId = AdminUtility.getAccountRecordTypeId('Loyalty_Account_Type'),
            SOURCE__c = 'AU_LTY',
            AccountNumber = '908767899',
            RR_Loyalty_Account_Status__c = 'Active',
            RR_Total_Cat_Rewards_Balance__c = 150.00,
            RR_CCID__c = 'CCID-NEW-001',
            CurrencyIsoCode = 'USD'
        );
        insert loyaltyAccount;

        Account prepaidAccount = new Account(
            RR_Loyalty_Account_ID__C = loyaltyAccount.Id,
            Name = 'Test Prepaid Account',
            RecordTypeId = AdminUtility.getAccountRecordTypeId('Prepaid_Credit_Account_Type'),
            SOURCE__c = 'AU_CPC',
            Account_Country__c = 'AU',
            AccountNumber = '789965432',
            CurrencyIsoCode = loyaltyAccount.CurrencyIsoCode,
            RR_CCID__c = loyaltyAccount.RR_CCID__c
      	);
        Insert prepaidAccount;
        
        Account commAccount = new Account(
            AccountNumber = '86753091175309',
            Account_Classification_TSYS__c = 'Corporate',
            Product_Type_TSYS__c = 'Invoice Bill',
            CCAN__c = '1234478899874566',
			RR_Loyalty_Account_ID__c = loyaltyAccount.Id,
            Available_Credit__c = 0,
            Credit_Limit__c = 10000,
            ACCOUNT_EXT_ID__c = 'PORTAL_CA_13249',
            Cust_Type_of_Business__c = 'F',
            Source__c = 'TSYS_AU',
            Name = 'Johan World',
            Legal__c = false,
            SIC_Code__c = 'IBU',
            RecordTypeId = AdminUtility.getAccountRecordTypeId('Commercial_Account_Type'),
            CurrencyIsoCode = loyaltyAccount.CurrencyIsoCode
        );
        Insert commAccount;
        
        LoyaltyProgram lp = new LoyaltyProgram();
        lp.Name = 'Test Program';
        lp.Status = 'Active';
        lp.IsPrimary = true;
        lp.CurrencyIsoCode = 'USD';
        insert lp;
        
        LoyaltyProgramMember lpm = new LoyaltyProgramMember();
        lpm.CCID__c = loyaltyAccount.RR_CCID__c;
        lpm.source__c = 'AU_LTY';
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
        
        TransactionJournal accrualJournal = new TransactionJournal(
            LoyaltyProgramId = lp.Id,
            MemberId = lpm.Id,
            JournalTypeId = accrualJournalTypeId,
            ActivityDate = Date.today(),
            TransactionAmount = 150,
            Status = 'Pending',
            Source__c = 'AU_LTY'
        );
        insert accrualJournal;

        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());

        Test.startTest();
            GC_LMP_AutoSweepBatch batch = new GC_LMP_AutoSweepBatch('Cycle_1');
            Database.executeBatch(batch);
        Test.stopTest();
        
        List<CPC_Prepaid_Credit__c> credits = [SELECT Id, CPC_Amount_Issued__c FROM CPC_Prepaid_Credit__c WHERE Account__c = :prepaidAccount.Id LIMIT 1];
        System.assertEquals(1, credits.size(), 'A CPC Prepaid Credit record should have been created.');
    }
    
    @isTest
    static void testNoCcidCpcAccountUpdation() {
        //LoyaltyProgram loyaltyProgram = [SELECT Id FROM LoyaltyProgram LIMIT 1];
        Id accrualJournalTypeId = [SELECT Id FROM JournalType WHERE Name = 'Accrual' LIMIT 1].Id;
        
        Account loyaltyAccount = new Account(
            Name = 'TestAccount',
            RecordTypeId = AdminUtility.getAccountRecordTypeId('Loyalty_Account_Type'),
            SOURCE__c = 'AU_LTY',
            AccountNumber = '908767899',
            RR_Loyalty_Account_Status__c = 'Active',
            RR_Total_Cat_Rewards_Balance__c = 150.00,
            RR_CCID__c = 'CCID-NEW-001',
            CurrencyIsoCode = 'USD'
        );
        insert loyaltyAccount;

        Account prepaidAccount = new Account(
            //RR_Loyalty_Account_ID__C = loyaltyAccount.Id,
            Name = 'Test Prepaid Account',
            RecordTypeId = AdminUtility.getAccountRecordTypeId('Prepaid_Credit_Account_Type'),
            SOURCE__c = 'AU_CPC',
            Account_Country__c = 'AU',
            AccountNumber = '789965432',
            CurrencyIsoCode = loyaltyAccount.CurrencyIsoCode,
            RR_CCID__c = loyaltyAccount.RR_CCID__c
      	);
        Insert prepaidAccount;
        
        Account commAccount = new Account(
            AccountNumber = '86753091175309',
            Account_Classification_TSYS__c = 'Corporate',
            Product_Type_TSYS__c = 'Invoice Bill',
            CCAN__c = '1234478899874566',
			RR_Loyalty_Account_ID__c = loyaltyAccount.Id,
            Available_Credit__c = 0,
            Credit_Limit__c = 10000,
            ACCOUNT_EXT_ID__c = 'PORTAL_CA_13249',
            Cust_Type_of_Business__c = 'F',
            Source__c = 'TSYS_AU',
            Name = 'Johan World',
            Legal__c = false,
            SIC_Code__c = 'IBU',
            RecordTypeId = AdminUtility.getAccountRecordTypeId('Commercial_Account_Type'),
            CurrencyIsoCode = loyaltyAccount.CurrencyIsoCode
        );
        Insert commAccount;
        
        LoyaltyProgram lp = new LoyaltyProgram();
        lp.Name = 'Test Program';
        lp.Status = 'Active';
        lp.IsPrimary = true;
        lp.CurrencyIsoCode = 'USD';
        insert lp;
        
        LoyaltyProgramMember lpm = new LoyaltyProgramMember();
        lpm.CCID__c = loyaltyAccount.RR_CCID__c;
        lpm.source__c = 'AU_LTY';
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
        
        TransactionJournal accrualJournal = new TransactionJournal(
            LoyaltyProgramId = lp.Id,
            MemberId = lpm.Id,
            JournalTypeId = accrualJournalTypeId,
            ActivityDate = Date.today(),
            TransactionAmount = 150,
            Status = 'Pending',
            Source__c = 'AU_LTY'
        );
        insert accrualJournal;

        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());

        Test.startTest();
            GC_LMP_AutoSweepBatch batch = new GC_LMP_AutoSweepBatch('Cycle_1');
            Database.executeBatch(batch);
        Test.stopTest();
        
        List<CPC_Prepaid_Credit__c> credits = [SELECT Id, CPC_Amount_Issued__c FROM CPC_Prepaid_Credit__c WHERE Account__c = :prepaidAccount.Id LIMIT 1];
        System.assertEquals(1, credits.size(), 'A CPC Prepaid Credit record should have been created.');

    }
}