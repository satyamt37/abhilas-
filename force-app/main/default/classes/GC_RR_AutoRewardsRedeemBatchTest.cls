@isTest
public class GC_RR_AutoRewardsRedeemBatchTest {
    public static final string CERTIFICATE_SEND='Certificate Send';
    public static final string CERTIFICATE_RESEND='Certificate Resend';
    
    @TestSetup
    static void setupTestData() {
        TA_Country__c countryUS = new TA_Country__c(
            Name = 'US',
            Country_Code__c = 'US', 
            GC_CA_PAN__c = '8675309'
        );
        insert countryUS;
        
        Id loyaltyRecdId = [select Id from recordtype where name = 'Loyalty Account Type'].Id;
        Account loyaltyAcc = new Account(
            AccountNumber = '86753091170000',
            Account_Classification_TSYS__c = 'Individual',
            recordtypeId = loyaltyRecdId,
            CCAN__c = '1234478899871111',
            Available_Credit__c = 0,
            Credit_Limit__c = 10000,
            ACCOUNT_EXT_ID__c = 'PORTAL_CA_13222',
            Cust_Type_of_Business__c='F',
            Source__c='US_LTY',
            Name='Johan World2',
            Legal__c=false,
            SIC_Code__c = 'IBU',
            RR_Total_Cat_Card_Rewards_Balance__c = 30,
            RR_Total_Cat_Rewards_Balance__c = 100,
            RR_Loyalty_Account_Status__c= 'Active',
            RR_CCID__c = '2974606145',
            GC_CA_Email_Certificate_Status__c=CERTIFICATE_SEND
        );
        insert loyaltyAcc;
        
        Account loyaltyAcc2 = new Account(
            AccountNumber = '86753091170011',
            Account_Classification_TSYS__c = 'Individual',
            recordtypeId = loyaltyRecdId,
            CCAN__c = '1234478899872222',
            Available_Credit__c = 0,
            Credit_Limit__c = 10000,
            ACCOUNT_EXT_ID__c = 'PORTAL_CA_13333',
            Cust_Type_of_Business__c='F',
            Source__c='US_LTY',
            Name='Johan World3',
            Legal__c=false,
            SIC_Code__c = 'IBU',
            RR_Total_Cat_Card_Rewards_Balance__c = 30,
            RR_Total_Cat_Rewards_Balance__c = 100,
            RR_Loyalty_Account_Status__c= 'Active',
            RR_CCID__c = '2974606144',
            GC_CA_Email_Certificate_Status__c=CERTIFICATE_SEND
        );
        insert loyaltyAcc2;
        
        Account loyaltyAcc3 = new Account(
            AccountNumber = '86753091170022',
            Account_Classification_TSYS__c = 'Individual',
            recordtypeId = loyaltyRecdId,
            CCAN__c = '1234478899873333',
            Available_Credit__c = 0,
            Credit_Limit__c = 10000,
            ACCOUNT_EXT_ID__c = 'PORTAL_CA_13444',
            Cust_Type_of_Business__c='F',
            Source__c='US_LTY',
            Name='Johan World6',
            Legal__c=false,
            SIC_Code__c = 'IBU',
            RR_Total_Cat_Card_Rewards_Balance__c = 30,
            RR_Total_Cat_Rewards_Balance__c = 100,
            RR_Loyalty_Account_Status__c= 'Active',
            RR_CCID__c = '2974606146',
            GC_CA_Email_Certificate_Status__c=CERTIFICATE_SEND
        );
        insert loyaltyAcc3;
        
        List<Account> accList=new List<Account>();
        Id recdId = [select Id from recordtype where name = 'Commercial Account Type'].Id;
        Account acct1 = new Account(
            AccountNumber = '86753091175309',
            Account_Classification_TSYS__c = 'Corporate',
            CCAN__c = '1234478899874566',
            recordtypeId = recdId,
            Available_Credit__c = 0,
            Credit_Limit__c = 10000,
            ACCOUNT_EXT_ID__c = 'PORTAL_CA_13249',
            Cust_Type_of_Business__c='F',
            Actual_Days_Past_Due_TSYS__c = 0,
            Rewards_Balance__c = 150 ,
            Source__c='TSYS_US',
            Name='Johan World',
            Legal__c=false,
            SIC_Code__c = 'IBU',
            RR_Loyalty_Account_ID__c = loyaltyAcc.id,
            GC_CA_Email_Certificate_Status__c=CERTIFICATE_SEND
        );
        accList.add(acct1);
                
        Account acct2 = new Account(
            AccountNumber = '86753091175308',
            Account_Classification_TSYS__c = 'Individual',
            CCAN__c = '1234478899874565',
            Available_Credit__c = 0,
            Credit_Limit__c = 10000,
            ACCOUNT_EXT_ID__c = 'PORTAL_CA_13248',
            Cust_Type_of_Business__c='F',
            Source__c='US',
            Name='Johan World2',
            Legal__c=false,
            SIC_Code__c = 'IBU',
            GC_CA_Email_Certificate_Status__c=CERTIFICATE_SEND
        );
        accList.add(acct2);
        
        Account acct3 = new Account(
            AccountNumber = '86753091175311',
            Account_Classification_TSYS__c = 'Corporate',
            CCAN__c = '1234478899874522',
            recordtypeId = recdId,
            Available_Credit__c = 0,
            Credit_Limit__c = 10000,
            ACCOUNT_EXT_ID__c = 'PORTAL_CA_13233',
            Cust_Type_of_Business__c='F',
            Actual_Days_Past_Due_TSYS__c = 0,
            Rewards_Balance__c = 350 ,
            Source__c='TSYS_US',
            Name='Johan World',
            Legal__c=false,
            SIC_Code__c = 'IBU',
            RR_Loyalty_Account_ID__c = loyaltyAcc2.id,
            GC_CA_Email_Certificate_Status__c=CERTIFICATE_SEND
        );
        accList.add(acct3);
        
        Account acct4 = new Account(
            AccountNumber = '86753091175322',
            Account_Classification_TSYS__c = 'Corporate',
            CCAN__c = '1234478899874533',
            recordtypeId = recdId,
            Available_Credit__c = 0,
            Credit_Limit__c = 10000,
            ACCOUNT_EXT_ID__c = 'PORTAL_CA_13244',
            Cust_Type_of_Business__c='F',
            Actual_Days_Past_Due_TSYS__c = 0,
            Rewards_Balance__c = 250 ,
            Source__c='TSYS_US',
            Name='Johan World',
            Legal__c=false,
            SIC_Code__c = 'IBU',
            RR_Loyalty_Account_ID__c = loyaltyAcc2.id,
            GC_CA_Email_Certificate_Status__c=CERTIFICATE_SEND
        );
        accList.add(acct4);
        
        insert accList;
        
        contact con = new contact();
        con.AccountId = acct3.Id;
        con.lastName = 'TestCon';
        con.Role__c = 'Rewards';
        con.Email = 'test@t.com';
        con.Mobile_Country_Code__c ='CA (+1)';
        con.MobilePhone ='001-969-808-9146';
        con.Contact_Type__c = 'Other';
        con.Inactive__c = false;
        
        contact con1 = new contact();
        con1.AccountId = loyaltyAcc.Id;
        con1.lastName = 'TestCon';
        con1.Role__c = 'Rewards';
        con1.Email = 'test@t.com';
        con1.Mobile_Country_Code__c ='CA (+1)';
        con1.MobilePhone ='001-969-808-9146';
        con1.Contact_Type__c = 'Other';
        con1.Inactive__c = false;
        
        contact con2 = new contact();
        con2.AccountId = loyaltyAcc2.Id;
        con2.lastName = 'TestCon';
        con2.Role__c = 'Rewards';
        con2.Email = 'test@t.com';
        con2.Mobile_Country_Code__c ='CA (+1)';
        con2.MobilePhone ='001-969-808-9146';
        con2.Contact_Type__c = 'Other';
        con2.Inactive__c = false;
        
        contact con3 = new contact();
        con3.AccountId = loyaltyAcc3.Id;
        con3.lastName = 'TestCon';
        con3.Role__c = 'Rewards';
        con3.Email = 'test@t.com';
        con3.Mobile_Country_Code__c ='CA (+1)';
        con3.MobilePhone ='001-969-808-9146';
        con3.Contact_Type__c = 'Other';
        con3.Inactive__c = false;
        
        insert new List<Contact>{con,con1,con2,con3};
        
        Account virtualAcct = new Account(
            AccountNumber = '67753091175005',
            Account_Classification_TSYS__c = 'Virtual',
            ParentId = acct3.Id,
            CCAN__c = '67753091175005',
            Available_Credit__c = 0,
            Credit_Limit__c = 10000,
            ACCOUNT_EXT_ID__c = 'PORTAL_CA_94213',
            VAN__c = '123456',
            PAN__c = '123456',
            Cust_Type_of_Business__c='F',
            Source__c='US',
            Name='Joye World',
            Legal__c=false,
            SIC_Code__c = 'IBU',
            GC_CA_Email_Certificate_Status__c=CERTIFICATE_SEND
        );
        insert virtualAcct; 
    }
    /*
     static testMethod void testAutoRewardsRedeemBatch() {
        List<Account> accountList = new List<Account>();
        List<GP_Properties__c> propLst = new List<GP_Properties__c>();
        
        GP_Properties__c prop1 = new GP_Properties__c();
        prop1.Name = 'GC_CA_Web_DPENV';
        prop1.Long_Value__c = '/TST';
        
        GP_Properties__c prop2 = new GP_Properties__c();
        prop2.Name = 'GC_CA_Web_SubmitRedemptionURL';
        prop2.Long_Value__c = '/externallyfulfilledredemptionbycard';
        
        propLst.add(prop1);
        propLst.add(prop2);
        insert propLst;
        
        String rewardsBalance ='{"transactionId":"Test1234","status":"Success","confirmationNumber" : "123"}';
        test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(rewardsBalance,200));
        Test.startTest();
        try{   
              Database.executeBatch(new GC_RR_AutoRewardsRedeemBatch('Cycle_1', false,200,'Test'));
           }catch(Exception e){
            System.debug('Catch Exception');
           }
        Test.stopTest();
    }
    */
    @isTest
    static void testBatchExecutionFullRun() {
        Test.startTest();
        GC_RR_AutoRewardsRedeemBatch batch = new GC_RR_AutoRewardsRedeemBatch('Monthly', false,200,'Test');
        Database.executeBatch(batch, 10);
        Test.stopTest();
    }

    @isTest
    static void testBatchExecutionLimitedRun() {
        Test.startTest();
        GC_RR_AutoRewardsRedeemBatch batch = new GC_RR_AutoRewardsRedeemBatch('Monthly', true,200,'Test');
        Database.executeBatch(batch, 5);
        Test.stopTest();
    }

   
    @isTest
    static void testErrorHandling() {
        Test.startTest();
        try {
            GC_RR_AutoRewardsRedeemBatch batch = new GC_RR_AutoRewardsRedeemBatch('InvalidCycle', false,200,'Test');
            Database.executeBatch(batch, 10);
        } catch (Exception e) {
            System.assert(e.getMessage().contains('Error'), 'Expected error during invalid batch execution');
        }
        Test.stopTest();
    }

    @isTest
    static void testBatchCompletion() {
        Test.startTest();
        GC_RR_AutoRewardsRedeemBatch batch = new GC_RR_AutoRewardsRedeemBatch('Monthly', false,200,'Test');
        batch.finish(null);
        Test.stopTest();
    }

    @isTest
    static void testBatchWithNoEligibleData() {
        Test.startTest();
        GC_RR_AutoRewardsRedeemBatch batch = new GC_RR_AutoRewardsRedeemBatch('EmptyBatch', false,200,'Test');
        Database.executeBatch(batch, 5);
        Test.stopTest();
    }
    
    @isTest
    static void testBatchScheduling1() {
        Id loyaltyRecdId = [select Id from recordtype where name = 'Loyalty Account Type'].Id;
        Account loyaltyAcc = new Account(
            AccountNumber = '86753091170000',
            Account_Classification_TSYS__c = 'Individual',
            recordtypeId = loyaltyRecdId,
            CCAN__c = '1234478899871111',
            Available_Credit__c = 0,
            Credit_Limit__c = 10000,
            Cust_Type_of_Business__c='F',
            Source__c='US_LTY',
            Name='Johan World2',
            Legal__c=false,
            SIC_Code__c = 'IBU',
            RR_Total_Cat_Card_Rewards_Balance__c = 30,
            RR_Total_Cat_Rewards_Balance__c = 100,
            RR_Loyalty_Account_Status__c= 'Active',
            RR_CCID__c = '2974606145',
            CS_CustomerNo__c = '1234',
            ACCOUNT_EXT_ID__c = '234',
            Cat_Cred_Int_EXT_ID__c = 'rtew',
            CPC_Cat_INC_Account_Number_EXT_ID__c = 'test12',
            RR_Loyalty_Account_Number__c = 'test01',
            RR_Loyalty_External_ID__c = 'test23',
            SF2SF_MST_ID__c = 'test34',
            GC_CA_Email_Certificate_Status__c=CERTIFICATE_SEND
        );
        insert loyaltyAcc;
        
        Id recdId = [select Id from recordtype where name = 'Commercial Account Type'].Id;
        Account acct1 = new Account(
            AccountNumber = '86753091175309',
            Account_Classification_TSYS__c = 'Corporate',
            CCAN__c = '1234478899874566',
            recordtypeId = recdId,
            Available_Credit__c = 0,
            Credit_Limit__c = 10000,
            Cust_Type_of_Business__c='F',
            Actual_Days_Past_Due_TSYS__c = 0,
            Rewards_Balance__c = 150 ,
            Source__c='TSYS_US',
            Name='Johan World',
            Legal__c=false,
            SIC_Code__c = 'IBU',
            RR_Loyalty_Account_ID__c = loyaltyAcc.id,
            CS_CustomerNo__c = '12344',
            ACCOUNT_EXT_ID__c = '2344',
            Cat_Cred_Int_EXT_ID__c = 'rtew4',
            CPC_Cat_INC_Account_Number_EXT_ID__c = 'test124',
            RR_Loyalty_Account_Number__c = 'test014',
            RR_Loyalty_External_ID__c = 'test234',
            SF2SF_MST_ID__c = 'test344',
            GC_CA_Email_Certificate_Status__c=CERTIFICATE_SEND
        );
        Insert acct1;
        
        Account acct3 = new Account(
            AccountNumber = '86753091175311',
            Account_Classification_TSYS__c = 'Corporate',
            CCAN__c = '1234478899874522',
            recordtypeId = recdId,
            Available_Credit__c = 0,
            Credit_Limit__c = 10000,
            Cust_Type_of_Business__c='F',
            Actual_Days_Past_Due_TSYS__c = 0,
            Rewards_Balance__c = 350 ,
            Source__c='TSYS_US',
            Name='Johan World',
            Legal__c=false,
            SIC_Code__c = 'IBU',
            CS_CustomerNo__c = '123424',
            ACCOUNT_EXT_ID__c = '23424',
            Cat_Cred_Int_EXT_ID__c = 'rtew24',
            CPC_Cat_INC_Account_Number_EXT_ID__c = 'test1224',
            RR_Loyalty_Account_Number__c = 'test0124',
            RR_Loyalty_External_ID__c = 'test2324',
            SF2SF_MST_ID__c = 'test3424',
            RR_Loyalty_Account_ID__c = loyaltyAcc.id,
            GC_CA_Email_Certificate_Status__c=CERTIFICATE_SEND
        );
        
        Insert acct3;
        
        Id recdVAId = [select Id from recordtype where name = 'Virtual Account Type'].Id;
        Account virtualAcct = new Account(
            AccountNumber = '67753091175005',
            Account_Classification_TSYS__c = 'Virtual',
            ParentId = acct3.Id,
            CCAN__c = '67753091175005',
            Available_Credit__c = 0,
            Credit_Limit__c = 10000,
            VAN__c = '123456',
            PAN__c = '123456',
            Cust_Type_of_Business__c='F',
            Source__c='US',
            Name='Joye World',
            Legal__c=false,
            SIC_Code__c = 'IBU',
            CS_CustomerNo__c = '123414',
            ACCOUNT_EXT_ID__c = '23414',
            Cat_Cred_Int_EXT_ID__c = 'rtew14',
            CPC_Cat_INC_Account_Number_EXT_ID__c = 'test1214',
            RR_Loyalty_Account_Number__c = 'test0114',
            RR_Loyalty_External_ID__c = 'test2314',
            SF2SF_MST_ID__c = 'test3414',
            GC_CA_Email_Certificate_Status__c=CERTIFICATE_SEND,
            recordtypeid = recdVAId
        );
        insert virtualAcct; 

        
        RR_Rewards_Transaction__c objRR = new RR_Rewards_Transaction__c();
        objRR.RR_Loyalty_Account_ID__c = loyaltyAcc.Id;
        objRR.RR_Transaction_Date__c = System.today();
        objRR.RR_CCID__c = '2974606145';
        objRR.Source__c= 'US_LTY';
        objRR.RR_Reward_Transaction_Type__c = 'Redemption';
        insert objRR;
        
        RR_Rewards_Redemption_Detail__c obj = new RR_Rewards_Redemption_Detail__c();
        obj.Source__c = 'US_LTY';
        obj.RR_Virtual_Account__c = virtualAcct.Id;
        obj.RR_Redemption_Bucket_Amount__c = 34;
        obj.RR_Redemption_Bucket__c = 'Cat Rewards';
        obj.RR_Redemption_Date__c = System.today();
        obj.RR_Cat_Reward_Transaction_ID__c = objRR.Id;
        //obj.RR_Cat_Card_Corp_Account__c = acct1.Id;
        insert obj;
        
    
        Test.startTest();
        String rewardsBalance ='{"transactionId":"Test1234","status":true,"confirmationNumber" : "123"}';
        //String rewardsBalance = '{"customerOrganization":{"customerOrganizationBusinessName":"DIY HOLE DIGGING TEST2","customerOrganizationAlternateName":"DIY DIGGING TEST2","topLevelIndicator":true,"internalCustomer":"N","status":"ACTIVE"},"customerAddresses":[{"addressType":"PRIMARY","address1":"1213 ATHENS BLVD","address2":"BLOCK 4","address3":"SOUTH WING","cityName":"IRVING","postalCode":"37203","subdivisionCode":"US-IL","countryCode":"USA"}],"customerEmails":[{"emailType":"PRIMARY","emailAddress":"AAAABC@CAT.COM"}],"customerPhones":[{"phoneType":"PRIMARY","phoneNumber":"+1 770-825-7141"}]}';
         test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(rewardsBalance,200));
         
        Database.executeBatch(new GC_RR_AutoRewardsRedeemBatch('Cycle_3', false,200,'Test'));
        //System.schedule('Auto Rewards Redeem Cycle 1', '0 30 0 1 JAN ? *', new GC_RR_AutoRewardsRedeemBatch_Schedule('Cycle_3'));

        Test.stopTest();
    }

    @isTest
    static void testBatchScheduling() {
        Id loyaltyRecdId = [select Id from recordtype where name = 'Loyalty Account Type'].Id;
        Account loyaltyAcc = new Account(
            AccountNumber = '86753091170000',
            Account_Classification_TSYS__c = 'Individual',
            recordtypeId = loyaltyRecdId,
            CCAN__c = '1234478899871111',
            Available_Credit__c = 0,
            Credit_Limit__c = 10000,
            Cust_Type_of_Business__c='F',
            Source__c='US_LTY',
            Name='Johan World2',
            Legal__c=false,
            SIC_Code__c = 'IBU',
            RR_Total_Cat_Card_Rewards_Balance__c = 30,
            RR_Total_Cat_Rewards_Balance__c = 100,
            RR_Loyalty_Account_Status__c= 'Active',
            RR_CCID__c = '2974606145',
            CS_CustomerNo__c = '1234',
            ACCOUNT_EXT_ID__c = '234',
            Cat_Cred_Int_EXT_ID__c = 'rtew',
            CPC_Cat_INC_Account_Number_EXT_ID__c = 'test12',
            RR_Loyalty_Account_Number__c = 'test01',
            RR_Loyalty_External_ID__c = 'test23',
            SF2SF_MST_ID__c = 'test34',
            GC_CA_Email_Certificate_Status__c=CERTIFICATE_SEND
        );
        insert loyaltyAcc;
        
        Id recdId = [select Id from recordtype where name = 'Commercial Account Type'].Id;
        Account acct1 = new Account(
            AccountNumber = '86753091175309',
            Account_Classification_TSYS__c = 'Corporate',
            CCAN__c = '1234478899874566',
            recordtypeId = recdId,
            Available_Credit__c = 0,
            Credit_Limit__c = 10000,
            Cust_Type_of_Business__c='F',
            Actual_Days_Past_Due_TSYS__c = 0,
            Rewards_Balance__c = 150 ,
            Source__c='TSYS_US',
            Name='Johan World',
            Legal__c=false,
            SIC_Code__c = 'IBU',
            RR_Loyalty_Account_ID__c = loyaltyAcc.id,
            CS_CustomerNo__c = '12344',
            ACCOUNT_EXT_ID__c = '2344',
            Cat_Cred_Int_EXT_ID__c = 'rtew4',
            CPC_Cat_INC_Account_Number_EXT_ID__c = 'test124',
            RR_Loyalty_Account_Number__c = 'test014',
            RR_Loyalty_External_ID__c = 'test234',
            SF2SF_MST_ID__c = 'test344',
            GC_CA_Email_Certificate_Status__c=CERTIFICATE_SEND
        );
        Insert acct1;
        
        Account acct3 = new Account(
            AccountNumber = '86753091175311',
            Account_Classification_TSYS__c = 'Corporate',
            CCAN__c = '1234478899874522',
            recordtypeId = recdId,
            Available_Credit__c = 0,
            Credit_Limit__c = 10000,
            Cust_Type_of_Business__c='F',
            Actual_Days_Past_Due_TSYS__c = 0,
            Rewards_Balance__c = 350 ,
            Source__c='TSYS_US',
            Name='Johan World',
            Legal__c=false,
            SIC_Code__c = 'IBU',
            CS_CustomerNo__c = '123424',
            ACCOUNT_EXT_ID__c = '23424',
            Cat_Cred_Int_EXT_ID__c = 'rtew24',
            CPC_Cat_INC_Account_Number_EXT_ID__c = 'test1224',
            RR_Loyalty_Account_Number__c = 'test0124',
            RR_Loyalty_External_ID__c = 'test2324',
            SF2SF_MST_ID__c = 'test3424',
            RR_Loyalty_Account_ID__c = loyaltyAcc.id,
            GC_CA_Email_Certificate_Status__c=CERTIFICATE_SEND
        );
        
        Insert acct3;
        
        Id recdVAId = [select Id from recordtype where name = 'Virtual Account Type'].Id;
        Account virtualAcct = new Account(
            AccountNumber = '67753091175005',
            Account_Classification_TSYS__c = 'Virtual',
            ParentId = acct3.Id,
            CCAN__c = '67753091175005',
            Available_Credit__c = 0,
            Credit_Limit__c = 10000,
            VAN__c = '123456',
            PAN__c = '123456',
            Cust_Type_of_Business__c='F',
            Source__c='US',
            Name='Joye World',
            Legal__c=false,
            SIC_Code__c = 'IBU',
            CS_CustomerNo__c = '123414',
            ACCOUNT_EXT_ID__c = '23414',
            Cat_Cred_Int_EXT_ID__c = 'rtew14',
            CPC_Cat_INC_Account_Number_EXT_ID__c = 'test1214',
            RR_Loyalty_Account_Number__c = 'test0114',
            RR_Loyalty_External_ID__c = 'test2314',
            SF2SF_MST_ID__c = 'test3414',
            GC_CA_Email_Certificate_Status__c=CERTIFICATE_SEND,
            recordtypeid = recdVAId
        );
        insert virtualAcct; 

        
        RR_Rewards_Transaction__c objRR = new RR_Rewards_Transaction__c();
        objRR.RR_Loyalty_Account_ID__c = loyaltyAcc.Id;
        objRR.RR_Transaction_Date__c = System.today();
        objRR.RR_CCID__c = '2974606145';
        objRR.Source__c= 'US_LTY';
        objRR.RR_Reward_Transaction_Type__c = 'Redemption';
        insert objRR;
        
        /*Account acct = new Account(Name='test');
        insert acct;
        
        Contact cont = new Contact();
        cont.AccountId = acct.id;
        cont.lastName = 'test';
        insert cont;
        
         LoyaltyProgram lp = new LoyaltyProgram();
        lp.Name = 'Cat Vantage Rewards';
        lp.Status = 'Active';
        lp.IsPrimary = true;
        lp.CurrencyIsoCode = 'USD';
        insert lp;
        
        LoyaltyProgramMember lpm = new LoyaltyProgramMember();
        lpm.CCID__c = '123456';
        lpm.source__c = 'US_LTY';
        lpm.CurrencyIsoCode = 'USD';
        lpm.AccountId = loyaltyacc.Id;
        lpm.MembershipNumber = '123456789';
        lpm.MemberStatus = 'Active';
        lpm.MemberType = 'Corporate';
        lpm.EnrollmentDate = System.today();
        lpm.ProgramId = lp.Id;
        insert lpm;
        
        TransactionJournal singleJournalRecord = new TransactionJournal();
        singleJournalRecord.CCID__c = loyaltyAcc.RR_CCID__c;
        singleJournalRecord.ActivityDate = System.now();
        singleJournalRecord.TransactionAmount = loyaltyAcc.RR_Total_Cat_Rewards_Balance__c;
        singleJournalRecord.Source__c = loyaltyAcc.source__c;
        singleJournalRecord.CurrencyIsoCode = loyaltyAcc.CurrencyIsoCode;
        singleJournalRecord.LoyaltyProgramId = lp.id;
        singleJournalRecord.MemberId = lpm.id;
        singleJournalRecord.Status = 'Pending';
        insert singleJournalRecord;*/
        
        RR_Rewards_Redemption_Detail__c obj = new RR_Rewards_Redemption_Detail__c();
        obj.Source__c = 'US_LTY';
        obj.RR_Virtual_Account__c = virtualAcct.Id;
        obj.RR_Redemption_Bucket_Amount__c = 34;
        obj.RR_Redemption_Bucket__c = 'Cat Rewards';
        obj.RR_Redemption_Date__c = System.today();
        obj.RR_Cat_Reward_Transaction_ID__c = objRR.Id;
        //obj.RR_Cat_Card_Corp_Account__c = acct1.Id;
        //obj.RR_Transaction_Journal_ID__c = singleJournalRecord.Id;
        insert obj;
        
    
        Test.startTest();
        //String rewardsBalance ='{"transactionId":"Test1234","status":true,"confirmationNumber" : "123"}';
        String rewardsBalance = '{"customerOrganization":{"customerOrganizationBusinessName":"DIY HOLE DIGGING TEST2","customerOrganizationAlternateName":"DIY DIGGING TEST2","topLevelIndicator":true,"internalCustomer":"N","status":"ACTIVE"},"customerAddresses":[{"addressType":"PRIMARY","address1":"1213 ATHENS BLVD","address2":"BLOCK 4","address3":"SOUTH WING","cityName":"IRVING","postalCode":"37203","subdivisionCode":"US-IL","countryCode":"USA"}],"customerEmails":[{"emailType":"PRIMARY","emailAddress":"AAAABC@CAT.COM"}],"customerPhones":[{"phoneType":"PRIMARY","phoneNumber":"+1 770-825-7141"}]}';
         test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(rewardsBalance,200));
         
        Database.executeBatch(new GC_RR_AutoRewardsRedeemBatch('Cycle_3', false,200,'Test'));
        //System.schedule('Auto Rewards Redeem Cycle 1', '0 30 0 1 JAN ? *', new GC_RR_AutoRewardsRedeemBatch_Schedule('Cycle_3'));

        Test.stopTest();
    }
    /*
    static testMethod void testAutoRewardsRedeemBatch1() {
        List<Account> accountList = new List<Account>();
        List<GP_Properties__c> propLst = new List<GP_Properties__c>();
        
        GP_Properties__c prop1 = new GP_Properties__c();
        prop1.Name = 'GC_CA_Web_DPENV';
        prop1.Long_Value__c = '/TST';
        
        GP_Properties__c prop2 = new GP_Properties__c();
        prop2.Name = 'GC_CA_Web_SubmitRedemptionURL';
        prop2.Long_Value__c = '/externallyfulfilledredemptionbycard';
        
        propLst.add(prop1);
        propLst.add(prop2);
        insert propLst;
        
        String rewardsBalance ='{"transactionId":"Test1234","status":"Success","confirmationNumber" : "123"}';
        test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(rewardsBalance,200));
        Test.startTest();
        try{   
              Database.executeBatch(new GC_RR_AutoRewardsRedeemBatch('Cycle_1', false,200,'Test'));
           }catch(Exception e){
            System.debug('Catch Exception');
           }
        Test.stopTest();
    }*/
    
}