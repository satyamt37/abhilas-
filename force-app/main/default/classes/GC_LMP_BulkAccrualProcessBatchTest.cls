@IsTest
public class GC_LMP_BulkAccrualProcessBatchTest {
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
        
        LoyaltyProgramMember programMember = new LoyaltyProgramMember();
        programMember.CCID__c = '123456';
        programMember.source__c = 'US_LTY';
        programMember.CurrencyIsoCode = 'USD';
        programMember.AccountId = loyaltyAcct.Id;
        programMember.MembershipNumber = '123456789';
        programMember.MemberStatus = 'Active';
        programMember.MemberType = 'Corporate';
        programMember.EnrollmentDate = System.today();
        programMember.ProgramId = vantageRewardsProgram.Id;
        insert programMember;
        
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
        transJournal.MemberId = programMember.Id;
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
    static void testBatchJob() {
        // Start the batch job
        Profile p = [SELECT Id FROM Profile WHERE Name='System Administrator']; 
        User u1 = new User(Alias = 'standt', Email='standarduser@test.com',FirstName = 'Portal',
                           EmailEncodingKey='UTF-8', LastName='Testing', LanguageLocaleKey='en_US', 
                           LocaleSidKey='en_US', ProfileId = p.Id, FederationIdentifier = 'lalala', 
                           TimeZoneSidKey='America/Los_Angeles', UserName='testusernamebatch@CAT.COM');
        insert u1;
        
        id permissionsetID = [select ParentId from fieldpermissions where parent.name= 'Vantage_Rewards_Admin_LMP' Limit 1].ParentId; 
        PermissionSetAssignment psa = new PermissionSetAssignment
            (PermissionSetId = permissionsetID, AssigneeId = u1.Id);
        insert psa; 
        //user usr = [select Id,LocaleSidKey from user where email = 'standarduser@test.com' Limit 1];
        
        System.runAs(u1){
            Test.startTest();
            GC_LMP_BulkAccrualProcessBatch batch = new GC_LMP_BulkAccrualProcessBatch();
            Database.executeBatch(batch,150);
            Test.stopTest();
        }
    }
    
    public static testMethod void testschedule(){
        Profile p = [SELECT Id FROM Profile WHERE Name='System Administrator']; 
        User u1 = new User(Alias = 'standt', Email='standarduser@test.com',FirstName = 'Portal',
                           EmailEncodingKey='UTF-8', LastName='Testing', LanguageLocaleKey='en_US', 
                           LocaleSidKey='en_US', ProfileId = p.Id, FederationIdentifier = 'lalala', 
                           TimeZoneSidKey='America/Los_Angeles', UserName='testusernamebatch@CAT.COM');
        insert u1;
        
        id permissionsetID = [select ParentId from fieldpermissions where parent.name= 'Vantage_Rewards_Admin_LMP' Limit 1].ParentId; 
        PermissionSetAssignment psa = new PermissionSetAssignment
            (PermissionSetId = permissionsetID, AssigneeId = u1.Id);
        insert psa; 
        System.runAs(u1){
            Test.StartTest();
            GC_LMP_BulkAccrualProcessBatch testsche = new GC_LMP_BulkAccrualProcessBatch();
            String sch = '0 0 23 * * ?';
            system.schedule('Test status Check', sch, testsche );
            Test.stopTest();
        }
    }
    @isTest
    static void testBatchFinishWithPendingAndLedger() {
        LoyaltyProgramMember lpm = [SELECT Id FROM LoyaltyProgramMember LIMIT 1];
        LoyaltyLedger ledger = new LoyaltyLedger(
            LoyaltyProgramMemberId = lpm.Id,
            Points = 500,
            EventType = 'Credit',
            TransactionJournalId = [SELECT Id FROM TransactionJournal LIMIT 1].Id
        );
        insert ledger;
        
        Test.startTest();
        GC_LMP_BulkAccrualProcessBatch batch = new GC_LMP_BulkAccrualProcessBatch();
        batch.finish(null); 
        Test.stopTest();
    }
    @isTest
    static void testFinishLtyLedgerListNotEmpty() {
        
        LoyaltyProgramMember lpm = [SELECT Id FROM LoyaltyProgramMember LIMIT 1];
                
                
                JournalType jt = new JournalType(Name = 'Accrual Reversal');
                insert jt;
                
                JournalSubType jst = new JournalSubType(Name = 'Purchase ECommerce', JournalTypeId = jt.Id);
                insert jst;
                
                
                TransactionJournal tj = new TransactionJournal(
                    MemberId = lpm.Id,
                    JournalTypeId = jt.Id,
                    JournalSubTypeId = jst.Id,
                    Status = 'Pending',
                    TransactionAmount = 100,
                    ActivityDate = System.today()
                );
                insert tj;
                
                
                LoyaltyLedger ledger = new LoyaltyLedger(
                    LoyaltyProgramMemberId = lpm.Id,
                    Points = 500,
                    EventType = 'Credit',
                    TransactionJournalId = tj.Id);
                insert ledger;
                
                Test.startTest();
                GC_LMP_BulkAccrualProcessBatch batch = new GC_LMP_BulkAccrualProcessBatch();
                batch.finish(null);
                Test.stopTest();
         }
    
}