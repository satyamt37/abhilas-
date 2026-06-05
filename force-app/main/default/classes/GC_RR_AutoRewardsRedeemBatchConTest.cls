@isTest
public class GC_RR_AutoRewardsRedeemBatchConTest {
    public static final string CERTIFICATE_SEND='Certificate Send';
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
            RR_Total_Cat_Rewards_Balance__c = 100,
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
 
    private static GC_RR_AutoRewardsRedeemBatch.cmAccount makeCmWrapper(Account catCardAcc, Decimal redeemAmt) {
        GC_RR_AutoRewardsRedeemBatch.cmAccount cm = new GC_RR_AutoRewardsRedeemBatch.cmAccount();
        cm.cmmAcc = catCardAcc;    
        cm.redeemAmt = redeemAmt;
        return cm;
    }

    private static GC_RR_AutoRewardsRedeemBatch.RedeemptionWrapper makeRedeemWrapper(
        Account loyaltyAcc,
        Decimal loyaltyAmt,
        List<GC_RR_AutoRewardsRedeemBatch.cmAccount> cmms,
        Map<String,TA_Country__c> countryMap,
        Map<String,String> accNameMap
    ){
        GC_RR_AutoRewardsRedeemBatch.RedeemptionWrapper w = new GC_RR_AutoRewardsRedeemBatch.RedeemptionWrapper();
        w.ltyAccount = loyaltyAcc;  
        w.ltyAmount  = loyaltyAmt;  
        w.cmmAccountList = cmms;
        w.countryMap = countryMap;
        w.accNameMap = accNameMap;
            
        return w;
    }
    @IsTest
    static void test_CreateRewardsTransaction_Legacy_SingleCmm() {
        Account loyalty = [select Id,RR_Total_Cat_Card_Rewards_Balance__c,RR_Total_Cat_Rewards_Balance__c,RR_CCID__c,SOURCE__c,CurrencyIsoCode,Name,Dealer_Name__c,Dealer_code__c,Dealer_code_Del__c,DCN__c
                           from Account where AccountNumber = '86753091170000' WITH USER_MODE];
        Account catCard = [select Id, RR_Total_Cat_Rewards_Balance__c,RR_CCID__c,SOURCE__c,CurrencyIsoCode,Name,Dealer_Name__c,Dealer_code__c,Dealer_code_Del__c,DCN__c
                           from Account where AccountNumber = '86753091175309' WITH USER_MODE];
        
        
           List<Account> AccListForPan = [Select Id, Name, AccountNumber From Account];
        
           Map<String,String> accNumberVsName = new Map<String,String>();
            for(Account acc: AccListForPan){
            	accNumberVsName.put(acc.AccountNumber, acc.Name);
        	}
        
        
        List<GC_RR_AutoRewardsRedeemBatch.cmAccount> cmms = new List<GC_RR_AutoRewardsRedeemBatch.cmAccount>{
            makeCmWrapper(catCard, 150) 
        };
        
            
       List<TA_Country__c> countries = [SELECT Id, Name, Country_Code__c, GC_CA_PAN__c,GC_CA_Rewards_Source_DB__c FROM TA_Country__c WITH USER_MODE];

        Map<String, TA_Country__c> countryMap = new Map<String, TA_Country__c>();
        for (TA_Country__c country : countries) {
            countryMap.put(country.Country_Code__c, country);
        }

        
        GC_RR_AutoRewardsRedeemBatch.RedeemptionWrapper wrap =
            makeRedeemWrapper(loyalty, 50, cmms,countryMap,accNumberVsName);

        List<GC_RR_AutoRewardsRedeemBatch.RedeemptionWrapper> wraps = new List<GC_RR_AutoRewardsRedeemBatch.RedeemptionWrapper>{ wrap };

        Test.startTest();
        GC_RR_AutoRewardsRedeemBatchController.RewardsTransactionResultWrapper res =
            GC_RR_AutoRewardsRedeemBatchController.createRewardsTransaction(wraps, /*isLMPEnabled*/ false);
        Test.stopTest();

        System.assertNotEquals(null, res, 'Wrapper must be returned');
        System.assertEquals(true, res.isSuccess, 'Expected success=true on happy path (legacy)');
    }

    @IsTest
    static void test_CreateRewardsTransaction_LMP_MultiCmm_MatchOnVPP() {
        // Arrange
        Account loyalty = [select Id, RR_Total_Cat_Card_Rewards_Balance__c,RR_Total_Cat_Rewards_Balance__c,RR_CCID__c,SOURCE__c,CurrencyIsoCode,Name,Dealer_Name__c,Dealer_code__c,Dealer_code_Del__c,DCN__c
                           from Account where AccountNumber = '86753091170000' WITH USER_MODE];
        Account catCardA = [select Id,RR_Total_Cat_Rewards_Balance__c,RR_CCID__c,SOURCE__c,CurrencyIsoCode,Name,Dealer_Name__c,Dealer_code__c,Dealer_code_Del__c,DCN__c
                            from Account where AccountNumber = '86753091175309' WITH USER_MODE];
        Account catCardB = [select Id,RR_Total_Cat_Rewards_Balance__c,RR_CCID__c,SOURCE__c,CurrencyIsoCode,Name,Dealer_Name__c,Dealer_code__c,Dealer_code_Del__c,DCN__c
                            from Account where AccountNumber = '86753091175308' WITH USER_MODE];

        List<GC_RR_AutoRewardsRedeemBatch.cmAccount> cmms = new List<GC_RR_AutoRewardsRedeemBatch.cmAccount>{
            makeCmWrapper(catCardA, 200),
            makeCmWrapper(catCardB, 80)
        };
            List<TA_Country__c> countries = [SELECT Id, Name, Country_Code__c, GC_CA_PAN__c,GC_CA_Rewards_Source_DB__c FROM TA_Country__c];
        
        Map<String, TA_Country__c> countryMap = new Map<String, TA_Country__c>();
        for (TA_Country__c country : countries) {
            countryMap.put(country.Country_Code__c, country);
        }
        List<Account> AccListForPan = [Select Id, Name, AccountNumber From Account];
        
           Map<String,String> accNumberVsName = new Map<String,String>();
            for(Account acc: AccListForPan){
            	accNumberVsName.put(acc.AccountNumber, acc.Name);
            }
        
        GC_RR_AutoRewardsRedeemBatch.RedeemptionWrapper wrap =
            makeRedeemWrapper(loyalty, 120, cmms, countryMap,accNumberVsName);

        List<GC_RR_AutoRewardsRedeemBatch.RedeemptionWrapper> wraps =
            new List<GC_RR_AutoRewardsRedeemBatch.RedeemptionWrapper>{ wrap };

        Test.startTest();
        GC_RR_AutoRewardsRedeemBatchController.RewardsTransactionResultWrapper res =
            GC_RR_AutoRewardsRedeemBatchController.createRewardsTransaction(wraps, true);
        Test.stopTest();

        System.assertNotEquals(null, res, 'Wrapper must be returned');
        System.assertEquals(true, res.isSuccess, 'Expected success=true on LMP path');

    }

    @IsTest
    static void test_CreateRewardsTransaction_NoVPP_ReturnsFalse() {
       Account loyalty = [select Id, RR_Total_Cat_Card_Rewards_Balance__c,RR_Total_Cat_Rewards_Balance__c,RR_CCID__c,SOURCE__c,CurrencyIsoCode,Name,Dealer_Name__c,Dealer_code__c,Dealer_code_Del__c,DCN__c
                          from Account where AccountNumber = '86753091170000' WITH USER_MODE];
        
        List<GC_RR_AutoRewardsRedeemBatch.cmAccount> cmms = new List<GC_RR_AutoRewardsRedeemBatch.cmAccount>();
        List<TA_Country__c> countries = [SELECT Id, Name, Country_Code__c, GC_CA_PAN__c,GC_CA_Rewards_Source_DB__c FROM TA_Country__c WITH USER_MODE];

        Map<String, TA_Country__c> countryMap = new Map<String, TA_Country__c>();
        for (TA_Country__c country : countries) {
            countryMap.put(country.Country_Code__c, country);
        }
         List<Account> AccListForPan = [Select Id, Name, AccountNumber From Account];
        
           Map<String,String> accNumberVsName = new Map<String,String>();
            for(Account acc: AccListForPan){
            	accNumberVsName.put(acc.AccountNumber, acc.Name);
            }
        
        
        GC_RR_AutoRewardsRedeemBatch.RedeemptionWrapper wrap =
            makeRedeemWrapper(loyalty, 0, cmms,countryMap,accNumberVsName);

        List<GC_RR_AutoRewardsRedeemBatch.RedeemptionWrapper> wraps =
            new List<GC_RR_AutoRewardsRedeemBatch.RedeemptionWrapper>{ wrap };

        Test.startTest();
        GC_RR_AutoRewardsRedeemBatchController.RewardsTransactionResultWrapper res =
            GC_RR_AutoRewardsRedeemBatchController.createRewardsTransaction(wraps, /*isLMPEnabled*/ false);
        Test.stopTest();

        System.assertNotEquals(null, res, 'Wrapper must be returned');
        
    }

}