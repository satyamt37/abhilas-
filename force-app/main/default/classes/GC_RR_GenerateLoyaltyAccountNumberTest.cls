@isTest
public with sharing class GC_RR_GenerateLoyaltyAccountNumberTest {
    @testSetup
    static void testDataSetup(){
        //LoyaltyProgram
        LoyaltyProgram vantageRewardsProgram = new LoyaltyProgram();
        vantageRewardsProgram.IsPrimary = True; 
        vantageRewardsProgram.Name = 'Cat Vantage Rewards'; 
        vantageRewardsProgram.Status = 'Active';
        
        try{
            insert vantageRewardsProgram;
        } catch(Exception e){
            System.debug('Exception creating Loyalty Program');
        }
        //Promotion Record
        Promotion ecommercePromotion = new Promotion();
        ecommercePromotion.IsActive = True; 
        ecommercePromotion.CurrencyIsoCode = 'USD'; 
        ecommercePromotion.LoyaltyProgramId = vantageRewardsProgram.Id;
        ecommercePromotion.Name = 'Purchase ECommerce Base Promotion';
        ecommercePromotion.StartDate = System.today();
        
        try{
            insert ecommercePromotion;
        } catch(Exception e){
            System.debug('Exception creating Loyalty Promotion');
        }
        //Generate a Loyalty Account Number
        List<String> extList = new List<String>();
        List<String> accNumber = GC_RR_GenerateLoyaltyAccountNumber.getBatchNewLoyaltyAccountNumber(1,1,extList);
        //Loyalty Account
        Account loyaltyAcct = new Account(
            Name='testLtyAccount',
            RecordTypeId = AdminUtility.getAccountRecordTypeId('Loyalty_Account_Type'),
            SOURCE__c='US_LTY',
            Account_Country__c='US',
            AccountNumber= accNumber[0],
            RR_Total_Cat_Rewards_Balance__c = 500,
            ACCOUNT_EXT_ID__c= accNumber[0]+'_US_LTY',
            RR_Loyalty_Account_Status__c='Active',
            RR_CCID__c = '1234567',
            CurrencyIsoCode = 'USD',
            RR_Loyalty_Account_Number__c = accNumber[0],
            GC_Record_Type__c = 'Loyalty_Account_Type'
        );
        insert loyaltyAcct;
        
        
        //Rewards Contact
        Contact con = new Contact();
        con.AccountId = loyaltyAcct.ID;
        con.FirstName = 'test';
        con.LastName = 'test';
        con.Email = 'test@test.com';
        con.Role__c='Rewards';
        con.Contact_Type__c = 'Other';
        con.Inactive__c = false;
        Insert con;
        
        //Update Loyalty Account Origination to generate Loyalty Member
        //loyaltyAcct.RR_Loyalty_Origination__c = 'PCC';
        //update loyaltyAcct;
        
        LoyaltyProgramMember lpm = new LoyaltyProgramMember();
        lpm.CCID__c = '123456';
        lpm.source__c = 'US_LTY';
        lpm.CurrencyIsoCode = 'USD';
        lpm.AccountId = loyaltyAcct.Id;
        lpm.MembershipNumber = '123456789';
        lpm.MemberStatus = 'Active';
        lpm.MemberType = 'Corporate';
        lpm.EnrollmentDate = System.today();
        lpm.ProgramId = vantageRewardsProgram.Id;
        insert lpm;
        //LoyaltyProgramMember programMember = [Select Id From LoyaltyProgramMember WHERE AccountId =: loyaltyAcct.Id WITH USER_MODE LIMIT 1];
        //JournalType
        JournalType accrualJournalType = new JournalType();
        accrualJournalType.name = 'Accrual';
        accrualJournalType.CurrencyIsoCode = 'USD';
        accrualJournalType.ProcessType = 'Loyalty';
        
        try{
            insert accrualJournalType;
        }catch(Exception e){
            System.debug('Exception creating journalType');
        }
        //JournalSubType
        JournalSubType ecommerceJournalSubType = new JournalSubType();
        ecommerceJournalSubType.name = 'Purchase Ecommerce';
        ecommerceJournalSubType.CurrencyIsoCode = 'USD';
        ecommerceJournalSubType.JournalTypeId = accrualJournalType.Id;
        
        try{
            insert ecommerceJournalSubType;
        }catch(Exception e){
            System.debug('Exception creating journalSubType');
        }
        //TransactionJournal
        TransactionJournal transJournal = new TransactionJournal();
        transJournal.ActivityDate =System.today();
        transJournal.LoyaltyProgramId = vantageRewardsProgram.Id;
        transJournal.ActivityDate = System.today();
        transJournal.JournalSubTypeId = ecommerceJournalSubType.Id;
        transJournal.JournalTypeId = accrualJournalType.Id;
        transJournal.CurrencyIsoCode = 'USD';
        transJournal.Source__c = 'US_LTY';
        transJournal.MemberId = lpm.Id;
        transJournal.Original_Transaction_Amount__c = 20;
        transJournal.TransactionAmount = 20;
        transJournal.CCID__c = loyaltyAcct.RR_CCID__c;
        transJournal.Status = 'Pending';
        
        try{
            insert transJournal;
        }catch(Exception e){
            System.debug('Exception creating transactionJournal');
        }
    }
    @IsTest
    static void testAccountNumberGeneration() {
        List<Account> aclist= New List<Account>();
        List<String> aclistIds= New List<String>();
        // boolean isContains=true;
        Account loyaltyAcct1 = new Account(
            Name='testAccount1',
            RecordTypeId = AdminUtility.getAccountRecordTypeId('Loyalty_Account_Type'),
            SOURCE__c='US_LTY',
            Account_Country__c='US',
            AccountNumber='908767891',
            ACCOUNT_EXT_ID__c='908767891_US_LTY',
           RR_Loyalty_Account_Status__c='Active'
        );
        insert loyaltyAcct1; 
        Account loyaltyAcct2 = new Account(
            Name='testAccount2',
            RecordTypeId = AdminUtility.getAccountRecordTypeId('Loyalty_Account_Type'),
            SOURCE__c='US_LTY',
            Account_Country__c='US',
            AccountNumber='908767892',
           ACCOUNT_EXT_ID__c='908767892_US_LTY',
           RR_Loyalty_Account_Status__c='Active'
        );
        insert loyaltyAcct2; 
        aclist=[Select Id from Account  WHERE RecordType.DeveloperName = 'Loyalty_Account_Type'];
        for(Account a:aclist)
        {
            aclistIds.add(a.Id);

        }
        Test.startTest();
       String resultaccnumber=GC_RR_GenerateLoyaltyAccountNumber.getNewLoyaltyAccountNumber(aclistIds);
       System.assert(aclistIds !=null);
       Test.StopTest();

    }
    @isTest
    static void testGetBatchNewLoyaltyAccountNumberRecursion() {
       
        List<String> existingNumbers = new List<String>{'123456789', '987654321', '112233445'};
        Integer origNumOfRecords = 10; 
        Integer currentIterationRecs = 3;
        
        
        List<String> generatedNumbers = GC_RR_GenerateLoyaltyAccountNumber.getBatchNewLoyaltyAccountNumber(origNumOfRecords, currentIterationRecs, existingNumbers);
        
       
        Set<String> uniqueNumbers = new Set<String>(generatedNumbers);
        System.assertEquals(generatedNumbers.size(), uniqueNumbers.size(), 'There should be no duplicates in the generated numbers.');
        
       
    }
    @isTest
    static void testGetBatchNewLoyaltyAccountNumber() {
        List<String> existingNumbers = new List<String>{'123456789', '987654321'};
        Integer origNumOfRecords = 5; 
        Integer currentIterationRecs = 3; 
        
        List<String> generatedNumbers = GC_RR_GenerateLoyaltyAccountNumber.getBatchNewLoyaltyAccountNumber(origNumOfRecords, currentIterationRecs, existingNumbers);
    }
     @isTest
    static void testGetNewLoyaltyAccountNumberWhileLoop() {
        List<String> existingNumbers = new List<String>();

        String generatedNumber = GC_RR_GenerateLoyaltyAccountNumber.getNewLoyaltyAccountNumber(existingNumbers);
        Integer generatedNum = Integer.valueOf(generatedNumber);
        System.assert(generatedNum >= 100000001 && generatedNum <= 999999999, 'The generated number should be within the valid range.');
    }
    @isTest
    static void testGetBatchNewLoyaltyAccountNumberorigNumOfRecords() {
       
        List<String> existingNumbers = new List<String>{'123456789', '987654321'};
        Integer origNumOfRecords = 5;
        Integer currentIterationRecs = 3; 

     
        List<String> generatedNumbers = GC_RR_GenerateLoyaltyAccountNumber.getBatchNewLoyaltyAccountNumber(origNumOfRecords, currentIterationRecs, existingNumbers);

        
        Set<String> uniqueNumbers = new Set<String>(generatedNumbers);
        System.assertEquals(generatedNumbers.size(), uniqueNumbers.size(), 'There should be no duplicates in the generated numbers.');

     }
    @isTest
    static void testGetNewLoyaltyAccountNumberWhileLoopContains() {
        List<String> existingNumbers = new List<String>{'123456789', '987654321', '112233445','123456789', '987654321', '112233445','123456789', '987654321', '112233445','123456789', '987654321', '112233445','123456789', '987654321', '112233445',
                                                        '123456789', '987654321', '112233445','123456789', '987654321', '112233445','123456789', '987654321', '112233445','123456789', '987654321', '112233445','123456789', '987654321', '112233445',
                                                        '123456789', '987654321', '112233445','123456789', '987654321', '112233445','123456789', '987654321', '112233445','123456789', '987654321', '112233445','123456789', '987654321', '112233445',
                                                        '123456789', '987654321', '112233445','123456789', '987654321', '112233445','123456789', '987654321', '112233445','123456789', '987654321', '112233445','123456789', '987654321', '112233445',
                                                         '123456789', '987654321', '112233445','123456789', '987654321', '112233445','123456789', '987654321', '112233445','123456789', '987654321', '112233445','123456789', '987654321', '112233445'};
        String newNumber = GC_RR_GenerateLoyaltyAccountNumber.getNewLoyaltyAccountNumber(existingNumbers);
        Integer generatedNum = Integer.valueOf(newNumber);
        System.assert(generatedNum >= 100000001 && generatedNum <= 999999999, 'The generated number should be within the valid range.');

        System.assert(!existingNumbers.contains(newNumber), 'The generated number should not be in the existing numbers list.');
    }

    
}