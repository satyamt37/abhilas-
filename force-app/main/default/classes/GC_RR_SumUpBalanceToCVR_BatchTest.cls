@isTest
public with sharing class GC_RR_SumUpBalanceToCVR_BatchTest {
    @TestSetup
    static void setupTestData(){
        Id ltyRecdId = [select Id from recordtype where name = 'Loyalty Account Type'].Id;  
        Id vppRecdId = [select Id from recordtype where name = 'Virtual Account Type'].Id;
        Id commRecdId = [select Id from recordtype where name = 'Commercial Account Type'].Id;
        Id cpcRecdId = [select Id from recordtype where name = 'Cat Credit Account Type'].Id;
        
        Account ltyAcc = new Account(
            AccountNumber = '86753091170000',
            recordtypeId = ltyRecdId,
            CCAN__c = '1234478899871112',
            Available_Credit__c = 0,
            ACCOUNT_EXT_ID__c = 'PORTAL_CA_13224',
            Source__c='US_LTY',
            Name='Johan World2',
            RR_CCID__c = '2974606111',
            RR_Loyalty_Account_Status__c = 'Active'
        );
        insert ltyAcc;
        
        LoyaltyProgram lp = new LoyaltyProgram();
        lp.Name = 'Cat Vantage Rewards';
        lp.Status = 'Active';
        lp.IsPrimary = true;
        lp.CurrencyIsoCode = 'USD';
        insert lp;
        
        Promotion promotion = new Promotion(
            Name = 'Purchase ECommerce Base Promotion',
            IsActive = true,
            LoyaltyProgramId = lp.Id,
            StartDate = System.today()
        );
        insert promotion;
        
        LoyaltyProgramMember lpm = new LoyaltyProgramMember();
        lpm.CCID__c = '2974606111';
        lpm.source__c = 'US_LTY';
        lpm.CurrencyIsoCode = 'USD';
        lpm.AccountId = ltyAcc.Id;
        lpm.MembershipNumber = '123456789';
        lpm.MemberStatus = 'Active';
        lpm.MemberType = 'Corporate';
        lpm.EnrollmentDate = System.today();
        lpm.ProgramId = lp.Id;
        insert lpm;
        
        RR_Rewards_Points_Tracker__c pointTracker = new RR_Rewards_Points_Tracker__c(
            LoyaltyProgramMemberId__c = lpm.Id,
            RR_YTD_Points_Earned__c = 110,
            RR_Previous_Year_Points_Earned__c = 120,
            RR_Lifetime_Points_Earned__c = 130,
            PromotionId__c = promotion.Id
        );
        insert pointTracker;
        
        Account vppAcc = new Account(
            AccountNumber = '86753091170001',
            recordtypeId = vppRecdId,
            CCAN__c = '1234478899871111',
            Available_Credit__c = 0,
            ACCOUNT_EXT_ID__c = 'PORTAL_CA_13222',
            Source__c='TSYS_VPP_US',
            Name='Johan World2',
            RR_CCID__c = '2974606112',
            RR_Loyalty_Account_ID__c = ltyAcc.Id,
            GC_CA_Email_Certificate_Status__c = '',
            Account_Status__c = 'Active',
            Credit_Type__c = 'rewards',
            VAN__c = '123456711',
            Available_Amount__c = 100
        );
        insert vppAcc;
        
        Account vppAcc2 = new Account(
            AccountNumber = '86753091170002',
            recordtypeId = vppRecdId,
            CCAN__c = '1234478899871113',
            Available_Credit__c = 0,
            ACCOUNT_EXT_ID__c = 'PORTAL_CA_13223',
            Source__c='TSYS_VPP_US',
            Name='Johan World2',
            RR_CCID__c = '2974606113',
            RR_Loyalty_Account_ID__c = ltyAcc.Id,
            GC_CA_Email_Certificate_Status__c = '',
            Account_Status__c = 'Active',
            Credit_Type__c = 'rewards',
            VAN__c = '123456712',
            Available_Amount__c = 150
        );
        insert vppAcc2;
        
        Account commAcc = new Account(
            AccountNumber = '86753091170009',
            recordtypeId = commRecdId,
            CCAN__c = '1234478899871110',
            Available_Credit__c = 0,
            ACCOUNT_EXT_ID__c = 'PORTAL_CA_13220',
            Source__c='TSYS_US',
            Name='Johan World2',
            RR_CCID__c = '2974606114',
            RR_Loyalty_Account_ID__c = ltyAcc.Id,
            Account_Classification_TSYS__c = 'Corporate',
            Product_Type_TSYS__c = 'Statement Bill',
            Rewards_Balance__c = 200
        );
        insert commAcc;
        
        Account commAcc2 = new Account(
            AccountNumber = '86753091170008',
            recordtypeId = commRecdId,
            CCAN__c = '1234478899871114',
            Available_Credit__c = 0,
            ACCOUNT_EXT_ID__c = 'PORTAL_CA_13225',
            Source__c='TSYS_US',
            Name='Johan World2',
            RR_CCID__c = '2974606115',
            RR_Loyalty_Account_ID__c = ltyAcc.Id,
            Account_Classification_TSYS__c = 'Corporate',
            Product_Type_TSYS__c = 'Statement Bill',
            Rewards_Balance__c = 250
        );
        insert commAcc2;
        
        Account cpcAcc = new Account(
            AccountNumber = '86753091170007',
            recordtypeId = cpcRecdId,
            CCAN__c = '1234478899871112',
            Available_Credit__c = 0,
            ACCOUNT_EXT_ID__c = 'PORTAL_CA_13221',
            Source__c='US_CPC',
            Name='Johan World2',
            RR_CCID__c = '2974606116',
            RR_Loyalty_Account_ID__c = ltyAcc.Id
        );
        insert cpcAcc;
    }
    
     static testMethod void testGC_RR_SumUpBalanceToCVR_BatchTest() {                        
        Test.startTest();
        try{   
              Database.executeBatch(new GC_RR_SumUpBalanceToCVR_Batch());
           }catch(Exception e){
               System.debug('Test Class - Error Executing Batch');
           }
        Test.stopTest();
    }
    
@isTest
    static void testScheduledBatchExecution() {
       
        Test.startTest();

        GC_RR_SumUpBalanceToCVR_Batch_Schedule scheduledJob = new GC_RR_SumUpBalanceToCVR_Batch_Schedule();

        scheduledJob.execute(null);

        Test.stopTest();

        
    }

}