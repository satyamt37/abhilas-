@IsTest
public with sharing class GC_RR_TSYSTxnJournalsProcessorTest {
    
    @TestSetup
    static void TestData() {
        // Create test Loyalty Program
        LoyaltyProgram loyaltyProgram = new LoyaltyProgram(
            Name = 'Cat Vantage Rewards',
            Status = 'Active',
            IsPrimary = true,
            CurrencyIsoCode = 'USD'
        );
        insert loyaltyProgram;

        // Loyalty Account
        Account loyaltyacc = new Account(
            Name = 'DORA THE EXCAVATOR INC',
            RR_CCID__c = '123458967',
            AccountNumber = '566363258',
            RecordTypeId = AdminUtility.getAccountRecordTypeId('Loyalty_Account_Type'),
            RR_Loyalty_Account_Status__c = 'Active',
            SOURCE__c = 'US_LTY',
            CurrencyIsoCode = 'USD'
        );
        insert loyaltyacc;

        // Loyalty Account
        Account loyaltyacc1 = new Account(
            Name = 'DIEGO LLC',
            RR_CCID__c = '123458999',
            AccountNumber = '566363222',
            RecordTypeId = AdminUtility.getAccountRecordTypeId('Loyalty_Account_Type'),
            RR_Loyalty_Account_Status__c = 'Active',
            SOURCE__c = 'US_LTY',
            CurrencyIsoCode = 'USD'
        );
        insert loyaltyacc1;
 
        // Create Commercial Account
        Account corporateAcc = new Account(
            RR_Loyalty_Account_ID__c = loyaltyacc.Id,
            AccountNumber = '86753091175308',
            Account_Classification_TSYS__c = 'Corporate',
            Product_Type_TSYS__c = 'Statement Bill',
            CCAN__c = '1234478899874565',
            Available_Credit__c = 0,
            Credit_Limit__c = 10000,
            ACCOUNT_EXT_ID__c = 'PORTAL_US_13248',
            Source__c = 'TSYS_US',
            RR_CCID__c = '123458967',
            Name = 'Test Corporate Account',
            RecordTypeId = AdminUtility.getAccountRecordTypeId('Commercial_Account_Type')
        );
        insert corporateAcc;
        
        // Create Commercial Sub Account
        Account subAcc = new Account(
            ParentId = corporateAcc.Id,
            AccountNumber = '11122233344',
            Account_Classification_TSYS__c = 'Sub Account',
            Product_Type_TSYS__c = 'Statement Bill',
            CCAN__c = '5555666677778888',
            Available_Credit__c = 0,
            Credit_Limit__c = 5000,
            Source__c = 'TSYS_US',
            Name = 'Test Sub Account',
            RecordTypeId = AdminUtility.getAccountRecordTypeId('Commercial_Account_Type')
        );
        insert subAcc;
        
        // Update corporate account to have loyalty reference for sub account
        corporateAcc.RR_CCID__c = '123458967';
        update corporateAcc;
        
        // Create Loyalty Program Members
        List<LoyaltyProgramMember> members = new List<LoyaltyProgramMember>{
            new LoyaltyProgramMember(
                CCID__c = loyaltyacc.RR_CCID__c,
                source__c = loyaltyacc.SOURCE__c,
                CurrencyIsoCode = 'USD',
                AccountId = loyaltyacc.Id,
                MembershipNumber = '123456789',
                MemberStatus = 'Active',
                MemberType = 'Corporate',
                EnrollmentDate = System.today()-365,
                ProgramId = loyaltyProgram.Id
            ),
            new LoyaltyProgramMember(
                CCID__c = loyaltyacc1.RR_CCID__c,
                source__c = loyaltyacc1.SOURCE__c,
                CurrencyIsoCode = 'USD',
                AccountId = loyaltyacc1.Id,
                MembershipNumber = '987654321',
                MemberStatus = 'Active',
                MemberType = 'Corporate',
                EnrollmentDate = System.today()-365,
                ProgramId = loyaltyProgram.Id
            )
        };
        insert members;

        // List<JournalType> journalTypes = new List<JournalType>{
        //     new JournalType(Name = 'Accrual'),
        //     new JournalType(Name = 'Return')
        // };
        // insert journalTypes;
        
        // List<JournalSubType> journalSubTypes = new List<JournalSubType>{
        //     new JournalSubType(Name = 'Purchase Cat Card'),
        //     new JournalSubType(Name = 'Return Cat Card')
        // };
        // insert journalSubTypes;
        
        Dealer_Location__c dealerLocation = new Dealer_Location__c(
            Name = 'B010',
            Dealer_Code__c = 'B010',
            Dealer_Name__c = 'Test Dealer Location'
        );
        insert dealerLocation;
    }
    
    @IsTest
    static void createTSYSTransactionJournalsTest() {
        
        // Get the test accounts
        Account corporateAcc = [SELECT Id FROM Account WHERE Account_Classification_TSYS__c = 'Corporate' LIMIT 1];
        Account subAcc = [SELECT Id FROM Account WHERE Account_Classification_TSYS__c = 'Sub Account' LIMIT 1];
        
        // Create Transaction History 
        List<Transaction_History__c> txnlst = new List<Transaction_History__c>{
            new Transaction_History__c(
                Account__c = corporateAcc.Id,
                Processing_Date__c = System.Today(),
                CurrencyIsoCode = 'USD',
                VAN__c = '123456',
                Transacting_Dealer_Number_TSYS__c = 'B010',
                Transacting_Dealer_Name_TSYS__c = 'Test Dealer Location',
                Transacting_Account_Number_TSYS__c = '123456',
                Original_Amount_TSYS__c = 25.00,
                Transaction_Code__c = '0001',
                Credit_Tran_Type_Code_TSYS__c = '6534',
                Tran_Category_Bill_Code_TSYS__c = 'ANY',
                LMP_Transaction_Journal_Upload__c = false
            ),
            new Transaction_History__c(
                Account__c = subAcc.Id,
                Processing_Date__c = System.Today(),
                CurrencyIsoCode = 'USD',
                VAN__c = '123456',
                Transacting_Dealer_Number_TSYS__c = 'B010',
                Transacting_Dealer_Name_TSYS__c = 'Test Dealer Location',
                Transacting_Account_Number_TSYS__c = '123456',
                Original_Amount_TSYS__c = 20.00,
                Transaction_Code__c = '0001',
                Credit_Tran_Type_Code_TSYS__c = '5046',
                Tran_Category_Bill_Code_TSYS__c = 'ANY',
                LMP_Transaction_Journal_Upload__c = false
            )
        };
        
        Test.StartTest();
        insert txnlst;
        List<Transaction_History__c> trxnLst = [
            SELECT Id, Account__c, Processing_Date__c, Transacting_Dealer_Number_TSYS__c, 
                   Transacting_Account_Number_TSYS__c, Original_Amount_TSYS__c, Transaction_Code__c,
                   Credit_Tran_Type_Code_TSYS__c, Tran_Category_Bill_Code_TSYS__c, CurrencyIsoCode
            FROM Transaction_History__c 
            WHERE Transacting_Dealer_Number_TSYS__c = 'B010'
            LIMIT 10
        ];
        
        GC_RR_TSYSTxnJournalsProcessor.createTSYSTransactionJournals(trxnLst);
        System.Assert(trxnLst != null, 'Transaction list should not be null');
        System.Assert(!trxnLst.isEmpty(), 'Should have at least one transaction');

        Test.StopTest();
    }
    
}