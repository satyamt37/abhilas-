@IsTest
public with sharing class GC_LMP_FisvBulkAccrualProcessBatchTest {
    @testSetup
    static void testDataSetup(){    
        //LoyaltyProgram
        LoyaltyProgram vantageRewardsProgram = new LoyaltyProgram();
        vantageRewardsProgram.IsPrimary = True; 
        vantageRewardsProgram.Name = 'Cat Vantage Rewards'; 
        vantageRewardsProgram.Status = 'Active';
        insert vantageRewardsProgram;
        
        //Promotion Record
        Promotion catcardPromotion = new Promotion();
        catcardPromotion.IsActive = True; 
        catcardPromotion.CurrencyIsoCode = 'AUD'; 
        catcardPromotion.LoyaltyProgramId = vantageRewardsProgram.Id;
        catcardPromotion.Name = 'Purchase Cat Card Base Promotion';
        catcardPromotion.StartDate = System.today();
        insert catcardPromotion;

        //Generate a Loyalty Account Number
        List<String> extList = new List<String>();
        List<String> accNumber = GC_RR_GenerateLoyaltyAccountNumber.getBatchNewLoyaltyAccountNumber(1,1,extList);
        
        //Loyalty Account
        Account loyaltyAcct = new Account(
            Name='testLtyAccount',
            RecordTypeId = AdminUtility.getAccountRecordTypeId('Loyalty_Account_Type'),
            SOURCE__c='AU_LTY',
            Account_Country__c='AU',
            AccountNumber= accNumber[0],
            RR_Total_Cat_Rewards_Balance__c = 500,
            ACCOUNT_EXT_ID__c= accNumber[0]+'_AU_LTY',
            RR_Loyalty_Account_Status__c='Active',
            RR_CCID__c = '1234567',
            CurrencyIsoCode = 'AUD',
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
        
        // Create AU user
        String profileId = [SELECT Id FROM Profile WHERE Name = 'System Administrator'][0].Id;
        User u = new User(
            Username = 'testuser' + System.currentTimeMillis() + '@example.com',
            Email = 'us@example.com',
            FederationIdentifier = 'paradise',
            FirstName = 'Mario',
            LastName = 'Example',
            Alias = 'Mario',
            CommunityNickname = 'a' + Math.random(),
            ProfileID = profileId,
            PortalRole = 'Manager',
            LocaleSidKey = 'en_AU',
            LanguageLocaleKey = 'en_AU',
            TimeZoneSidKey = 'America/Los_Angeles',
            EmailEncodingKey = 'UTF-8',
            Portal_Country__c = 'AU',
            Portal_Locale__c = 'en_AU',
            FPD_Division__c = 'Support',
            FPD_Office__c = 'Support',
            Business_Division__c = 'Support',
            Country__c = 'AU',
            Cat_Affiliation_Org_Code__c='1234567'
        );
        insert u; 
        
        //Commercial Account
        Account commrcAcct = new Account(
            Name='testAccountAU',
            RecordTypeId = AdminUtility.getAccountRecordTypeId('Commercial_Account_Type'),
            SOURCE__c = 'FISV_AU',
            ccan__c = '12233444',
            Account_Country__c = 'AU',
            AccountNumber = '908767891',
            RR_Loyalty_Account_ID__c = loyaltyAcct.Id,
            CurrencyIsoCode = 'AUD',
            Legal__c = false,
            Bankruptcy__c = false,
            Charge_Off__c = false,
            Closed_TSYS__c = false,
            Fraud__c = false,
            Past_Due_TSYS__c = false,
            Watch_Reason__c = 'HOLD',
            Actual_Days_Past_Due_TSYS__c = null,
            Account_Classification_TSYS__c = 'Corporate',
            Product_Type_TSYS__c = 'Statement Bill'
        );
        Insert commrcAcct;
        
        // Transaction History
        Transaction_History__c transactionHistory = new Transaction_History__c(
            Account__c = commrcAcct.Id,
            Processing_Date__c = System.Today(),
            CurrencyIsoCode = 'AUD',
            VAN__c = '123456',
            Transacting_Dealer_Number_TSYS__c = 'B010',
            Transacting_Account_Number_TSYS__c='123456',
            Original_Amount_TSYS__c = 25,
            Transaction_Code__c = '0001',
            LMP_Transaction_Journal_Upload__c = true
        );
        insert transactionHistory;
        //Give permission to custom metadata to system admin and Delegated BT and may be to FPD global portal manager overage
       
        //Update Loyalty Account Origination to generate Loyalty Member
        loyaltyAcct.RR_Loyalty_Origination__c = 'PCC';
        try{
            update loyaltyAcct;
        }catch(Exception e){
            System.debug('Exception updating Loyalty Account');
        }
        
        //LoyaltyProgramMember -> Generated by flow
        LoyaltyProgramMember programMember = new LoyaltyProgramMember();
        programMember.AccountId = loyaltyAcct.Id;
        programMember.ContactId = con.Id;
        programMember.MembershipNumber = '457896322';
        programMember.MemberType = 'Corporate';
        programMember.ProgramId = vantageRewardsProgram.Id;
        programMember.EnrollmentDate = System.Today();
        programMember.MemberStatus = 'Active';
        programMember.CurrencyIsoCode = loyaltyAcct.CurrencyIsoCode;
        insert programMember;
        
        //JournalType
        JournalType accrualJournalType = new JournalType();
        accrualJournalType.name = 'Accrual';
        accrualJournalType.CurrencyIsoCode = 'AUD';
        accrualJournalType.ProcessType = 'Loyalty';
        insert accrualJournalType;
       
        //JournalSubType
        JournalSubType catCardJournalSubType = new JournalSubType();
        catCardJournalSubType.name = 'Purchase Cat Card';
        catCardJournalSubType.CurrencyIsoCode = 'AUD';
        catCardJournalSubType.JournalTypeId = accrualJournalType.Id;
        insert catCardJournalSubType;
        
        //TransactionJournal
        TransactionJournal transJournal = new TransactionJournal();
        transJournal.ActivityDate = System.today();
        transJournal.LoyaltyProgramId = vantageRewardsProgram.Id;
        transJournal.JournalSubTypeId = catCardJournalSubType.Id;
        transJournal.JournalTypeId = accrualJournalType.Id;
        transJournal.CurrencyIsoCode = 'AUD';
        transJournal.Source__c = 'AU_LTY';
        transJournal.MemberId = programMember.Id;
        transJournal.Original_Transaction_Amount__c = 20;
        transJournal.TransactionAmount = 20;
        transJournal.CCID__c = loyaltyAcct.RR_CCID__c;
        transJournal.Status = 'Pending';
        transJournal.Cat_Card_Transaction_Number__c = transactionHistory.Id;
        //transJournal.Cat_Card_Transaction_Number__r.Account__c = commrcAcct.Id;
        insert transJournal;
    }
    
    @IsTest
    static void testBatchJob() {
        User u = [SELECT Id, Name FROM User WHERE FirstName = 'Mario' AND LastName = 'Example' LIMIT 1];
        Account comm = [SELECT Id, Name, Legal__c FROM Account WHERE Name = 'testAccountAU'];
        // Start the batch job
        System.runAs(u){
            Test.startTest();
            GC_LMP_FisvBulkAccrualProcessBatch batch = new GC_LMP_FisvBulkAccrualProcessBatch();
            Database.executeBatch(batch,150);          
            Test.stopTest();
        }
    }
    
    @IsTest
    static void testOrphanJournalProcessing() {
        // Retrieve setup data
        User u = [SELECT Id FROM User WHERE FirstName = 'Mario' AND LastName = 'Example' LIMIT 1];
        LoyaltyProgramMember member = [SELECT Id FROM LoyaltyProgramMember LIMIT 1];
        LoyaltyProgram program = [SELECT Id FROM LoyaltyProgram LIMIT 1];
        JournalSubType subtype = [SELECT Id FROM JournalSubType WHERE Name = 'Purchase Cat Card' LIMIT 1];
        JournalType type = [SELECT Id FROM JournalType WHERE Name = 'Accrual' LIMIT 1];

        // Create an "Orphan" Transaction Journal
        TransactionJournal orphanJournal = new TransactionJournal();
        orphanJournal.ActivityDate = System.today();
        orphanJournal.LoyaltyProgramId = program.Id;
        orphanJournal.JournalSubTypeId = subtype.Id;
        orphanJournal.JournalTypeId = type.Id;
        orphanJournal.CurrencyIsoCode = 'AUD';
        orphanJournal.Source__c = 'AU_LTY';
        orphanJournal.MemberId = member.Id;
        orphanJournal.TransactionAmount = 50;
        orphanJournal.Status = 'Pending';
        orphanJournal.Cat_Card_Transaction_Number__c = null; // Ensuring it is an orphan
        insert orphanJournal;

        System.runAs(u) {
            Test.startTest();
            GC_LMP_FisvBulkAccrualProcessBatch batch = new GC_LMP_FisvBulkAccrualProcessBatch();
            Database.executeBatch(batch, 150);
            Test.stopTest();
        }

        // Assert 1: Status should be updated to Processed
        TransactionJournal updatedJournal = [SELECT Id, Status FROM TransactionJournal WHERE Id = :orphanJournal.Id];
        System.assertEquals('Processed', updatedJournal.Status, 'Orphan Journal should be marked as Processed');

        // Assert 2: A 0-point Loyalty Ledger should be created
        List<LoyaltyLedger> ledgers = [SELECT Id, Points FROM LoyaltyLedger WHERE TransactionJournalId = :orphanJournal.Id];
        System.assertEquals(1, ledgers.size(), 'A LoyaltyLedger record should be created');
        System.assertEquals(0, ledgers[0].Points, 'Points awarded should be 0');
    }
    
    //Negative Case
    @IsTest
    static void testBatchJobBooleanNegative() {
        User u = [SELECT Id, Name FROM User WHERE FirstName = 'Mario' AND LastName = 'Example' LIMIT 1];
        // Transaction History
        Account comm = [SELECT Id, Name, Legal__c FROM Account WHERE Name = 'testAccountAU'];
        comm.Legal__c = true;
        update comm;
        
        // Start the batch job
        System.runAs(u){
            Test.startTest();
            GC_LMP_FisvBulkAccrualProcessBatch batch = new GC_LMP_FisvBulkAccrualProcessBatch();
            Database.executeBatch(batch,150);
            Test.stopTest();
            List<TransactionJournal> updatedRecords = [SELECT Id, Status FROM TransactionJournal WHERE Status = 'Processed'];
            System.assertEquals(0, updatedRecords.size());  
        }
    }
   
    @IsTest
    static void testBatchJobTextNegative() {
        User u = [SELECT Id, Name FROM User WHERE FirstName = 'Mario' AND LastName = 'Example' LIMIT 1];
        // Transaction History
        Account comm = [SELECT Id, Name, Watch_Reason__c FROM Account WHERE Name = 'testAccountAU'];
        comm.Watch_Reason__c = 'CUSTOMER HOLD';
        update comm;
        
        // Start the batch job
        System.runAs(u){
            Test.startTest();
            GC_LMP_FisvBulkAccrualProcessBatch batch = new GC_LMP_FisvBulkAccrualProcessBatch();
            Database.executeBatch(batch,150);
            Test.stopTest();
            List<TransactionJournal> updatedRecords = [SELECT Id, Status FROM TransactionJournal WHERE Status = 'Processed'];
            System.assertEquals(0, updatedRecords.size());  
        }
    }
    
    @IsTest
    static void testBatchJobTextNull() {
        User u = [SELECT Id, Name FROM User WHERE FirstName = 'Mario' AND LastName = 'Example' LIMIT 1];
        // Transaction History
        Account comm = [SELECT Id, Name, Watch_Reason__c FROM Account WHERE Name = 'testAccountAU'];
        comm.Watch_Reason__c = '';
        update comm;
        
        // Start the batch job
        System.runAs(u){
            Test.startTest();
            GC_LMP_FisvBulkAccrualProcessBatch batch = new GC_LMP_FisvBulkAccrualProcessBatch();
            Database.executeBatch(batch,150);
            Test.stopTest();
            List<TransactionJournal> updatedRecords = [SELECT Id, Status FROM TransactionJournal WHERE Status = 'Processed'];
            System.assertEquals(0, updatedRecords.size());  
        }
    }
    /*
    @IsTest
    static void testBatchJobNumberNegative() {
        User u = [SELECT Id, Name FROM User WHERE FirstName = 'Mario' AND LastName = 'Example' LIMIT 1];
        // Transaction History
        Account comm = [SELECT Id, Name, Actual_Days_Past_Due_TSYS__c FROM Account WHERE Name = 'testAccountAU'];
        comm.Actual_Days_Past_Due_TSYS__c = 0;
        update comm;
        
        // Start the batch job
        System.runAs(u){
            Test.startTest();
            GC_LMP_FisvBulkAccrualProcessBatch batch = new GC_LMP_FisvBulkAccrualProcessBatch();
            Database.executeBatch(batch,150);
            Test.stopTest();
        }
    }*/

    public static testMethod void testschedule(){
        User u = [SELECT Id, Name FROM User WHERE FirstName = 'Mario' AND LastName = 'Example' LIMIT 1];
        System.runAs(u){
            Test.StartTest();
            GC_LMP_FisvBulkAccrualProcessBatch testsche = new GC_LMP_FisvBulkAccrualProcessBatch();
            String sch = '0 0 23 * * ?';
            system.schedule('Test status Check', sch, testsche);
            Test.stopTest();
        }
    }
}