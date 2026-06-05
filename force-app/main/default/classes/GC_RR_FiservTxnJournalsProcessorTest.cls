@IsTest
public class GC_RR_FiservTxnJournalsProcessorTest {
    @TestSetup
    static void testData(){
        // Loyalty Account
        Account loyaltyacc = new Account(
            Name = 'SAN DIGGING HOLDINGS INC',
            RR_CCID__c = '123458967',
            AccountNumber = '566363258',
            RecordTypeId = AdminUtility.getAccountRecordTypeId('Loyalty_Account_Type'),
            RR_Loyalty_Account_Status__c = 'Active',
            SOURCE__c = 'AU_LTY',
            CurrencyIsoCode = 'USD'
        );
        insert loyaltyacc;
        
        // Loyalty Program
        LoyaltyProgram lp = new LoyaltyProgram(
            Name = 'Cat Vantage Rewards',
            Status = 'Active',
            IsPrimary = true,
            CurrencyIsoCode = 'USD'
        );
        insert lp;
        
        // Loyalty Program Member
        LoyaltyProgramMember lpm = new LoyaltyProgramMember(
            CCID__c = loyaltyacc.RR_CCID__c,
            source__c = loyaltyacc.SOURCE__c,
            CurrencyIsoCode = 'USD',
            AccountId = loyaltyacc.Id,
            MembershipNumber = '123456789',
            MemberStatus = 'Active',
            MemberType = 'Corporate',
            EnrollmentDate = System.today()-365,
            ProgramId = lp.Id
        );
        insert lpm;
        
        /*Dealer_Location__c dl = new Dealer_Location__c(
            Dealer_Code__c = 'B010',
            Dealer_Name__c = 'Carter Machinery Company, Inc'
        );
        Insert dl;*/
        // journal Type
        /*JournalType jt = new JournalType(
            Name = 'Accrual'
        );
        insert jt;*/
        
        // Journal Subtype
        /*JournalSubType jst = new JournalSubType(
            Name = 'Purchase Cat Card'
        );
        insert jst;*/
        
        // Contact if MCF User
        // User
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
            LocaleSidKey = 'en_US',
            LanguageLocaleKey = 'en_US',
            TimeZoneSidKey = 'America/Los_Angeles',
            EmailEncodingKey = 'UTF-8',
            Portal_Country__c = 'US',
            Portal_Locale__c = 'en_US',
            FPD_Division__c = 'Support',
            FPD_Office__c = 'Support',
            Business_Division__c = 'Support',
            Country__c = 'US',
            Cat_Affiliation_Org_Code__c='1234567'
        );
        insert u; 
        
        // Commercial Account tied to Loyalty
        Account commercial = new Account(
            RR_Loyalty_Account_ID__c = loyaltyacc.Id,
            AccountNumber = '86753091175308',
            Account_Classification_TSYS__c = 'Corporate',
            Product_Type_TSYS__c = 'Statement Bill',
            CCAN__c = '1234478899874565',
            Available_Credit__c = 0,
            Credit_Limit__c = 10000,
            ACCOUNT_EXT_ID__c = 'PORTAL_CA_13248',
            Cust_Type_of_Business__c = 'F',
            Source__c = 'FISV_AU',
            Name = 'Johan World',
            Legal__c = false,
            SIC_Code__c = 'IBU',
            GC_CA_Email_Certificate_Status__c = 'Certificate Send',
            RecordTypeId = AdminUtility.getAccountRecordTypeId('Commercial_Account_Type')
        );
        insert commercial;
        
        // Transaction History
        Transaction_History__c txnHistory = new Transaction_History__c(
            Account__c = commercial.Id,
            Processing_Date__c = System.Today(),
            CurrencyIsoCode = 'USD',
            VAN__c = '123456',
            Transacting_Dealer_Number_TSYS__c = 'B010',
            Transacting_Account_Number_TSYS__c='123456',
            Original_Amount_TSYS__c = 25,
            Transaction_Code__c = '0001',
            LMP_Transaction_Journal_Upload__c = false
        );
        insert txnHistory; 
    }
    
    @IsTest
    static void filterRecordsTest(){
        User u = [SELECT Id, Name FROM User WHERE FirstName = 'Mario' AND LastName = 'Example' LIMIT 1];
        List<Transaction_History__c> txnlst = [SELECT Id, Name, Account__c, Processing_Date__c, CurrencyIsoCode, VAN__c, Transacting_Dealer_Number_TSYS__c, Transacting_Account_Number_TSYS__c, Original_Amount_TSYS__c, Transaction_Code__c FROM Transaction_History__c WHERE Transacting_Dealer_Number_TSYS__c = 'B010'];
        Test.StartTest();
        System.RunAs(u){
            GC_RR_FiservTxnJournalsProcessor.filterRecords(txnlst);
            System.Assert(txnlst != null);
        }
        Test.StopTest();
    }
}