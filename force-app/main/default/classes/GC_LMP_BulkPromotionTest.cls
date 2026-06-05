@isTest
private class GC_LMP_BulkPromotionTest {
    
    @testSetup
    static void setupData() {
        journalType jt = new journalType();
        jt.Name = 'Accrual';
        insert jt;
        
        LoyaltyProgram lp = new LoyaltyProgram(Name = 'Test LP');
        insert lp;
        
        Promotion promo = new Promotion(
            Name = 'Test Promotion',
            StartDate = Date.today().addDays(-5),
            EndDate = Date.today().addDays(5),
            IsActive = True,
            LoyaltyProgramId =  lp.Id
        );
        insert promo;
        
        
        
        id recordtype =  AdminUtility.getAccountRecordTypeId('Loyalty_Account_Type');
        Account ltyAccTT = new Account(Name = 'Loyalty Account Parent', 
                                       SOURCE__c = 'MX_LTY', 
                                       Credit_Type__c = 'Rewards',
                                       AccountNumber = '840101030305050',
                                       RR_Loyalty_Account_Status__c = 'Active',
                                       RR_CCID__c = '123458967',
                                       RecordTypeId = recordtype); 
        insert ltyAccTT;
        
        Account acc = new Account(Name = 'Loyalty Account', SOURCE__c = 'TSYS_VPP_MX', 
                                  RR_Loyalty_Account_ID__c = ltyAccTT.id, Account_Status__c = 'ACTIVE',
                                  Credit_Type__c = 'Rewards',
                                  RR_CCID__c = '123458967',
                                  Available_Amount__c = 150);
        insert acc;
        LoyaltyProgramMember lpm = new LoyaltyProgramMember();
        lpm.CCID__c = '1234567';
        lpm.source__c = 'US_LTY';
        lpm.CurrencyIsoCode = 'USD';
        lpm.AccountId = acc.Id;
        lpm.MembershipNumber = '123456789';
        lpm.MemberStatus = 'Active';
        lpm.MemberType = 'Corporate';
        lpm.EnrollmentDate = System.today();
        lpm.ProgramId = lp.Id;
        insert lpm;
        
        JournalSubType jst = new JournalSubType(Name = 'Promotion Adjustment',
                                                JournalTypeId = jt.id
                                               );
        insert jst;
        List<TransactionJournal> journals = new List<TransactionJournal>();
        for (Integer i = 0; i < 5; i++) {
            journals.add(new TransactionJournal(
                Status = 'Pending',
                JournalTypeId = jt.Id,
                JournalSubTypeId = jst.Id,
                MemberId = lpm.Id,
                CurrencyIsoCode = 'USD',
                ActivityDate = Date.today(),
                TransactionAmount = 100,
                PromotionId = promo.Id 
            ));
        }
        insert journals;
    }
    
    @isTest
    static void testBatchExecution() {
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
        
        Id PromotionId = [select Id from Promotion where name = 'Test Promotion'].Id;  
        System.runAs(u1){
            Test.startTest();
            
            GC_LMP_BulkPromotion batch = new GC_LMP_BulkPromotion(PromotionId);
            Database.executeBatch(batch, 200);
            
            Test.stopTest();
        }
        
        
    }
    
    @isTest
    static void testSchedulableExecution() {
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
        
        Id PromotionId = [select Id from Promotion where name = 'Test Promotion'].Id;  
        System.runAs(u1){
        Test.startTest();
        
        GC_LMP_BulkPromotion sched = new GC_LMP_BulkPromotion(PromotionId);
        String jobId = System.schedule('Test Scheduled Job', '0 0 0 1 1 ? 2050', sched);
        
        Test.stopTest();
        }
        
        
    }
}