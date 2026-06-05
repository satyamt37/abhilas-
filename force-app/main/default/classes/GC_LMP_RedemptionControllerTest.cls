@isTest
public with sharing class GC_LMP_RedemptionControllerTest {
    public static final string CERTIFICATE_SEND='Certificate Send';
    public static final string CERTIFICATE_RESEND='Certificate Resend';
    public static final string EMAIL_TO_SEND='test@test.com';
    @TestSetup
    static void setupTestData() {
        TA_Country__c usSettings = new TA_Country__c();
        usSettings.Name = 'US';
        usSettings.Country_Code__c ='US';
        usSettings.GP_Telephone1__c = '0445632145';
        usSettings.GP_ContactUs_EMail__c = 'testcountry@cat.com';
        usSettings.GP_Available_Language_Codes__c ='en_US';
        usSettings.GP_Case_List__c = true;
        usSettings.GP_Contact_US_Purpose__c = 'Account Information;Early Termination;Charges, Penalties or Fees;Interest Letter;Forms or Documents;Other';
        usSettings.GC_CA_ContactUsPurpose__c = 'Account Information;Charges, Penalties, or Fees;Interest Letter, Forms, or Documents;Dispute a Charge;Request for Credit Increase;Rewards;Other';
        usSettings.GC_InquiryTypes__c = 'Lease/Loan Account Inquiry;Cat Card Inquiry';
        usSettings.GP_CorpAddress1__c = '123 Street, Some City, SS 44444';
        usSettings.GP_Currency_Code__c ='USD';
        usSettings.GP_Currency_Format__c = 'USD : ###,##0.00;CAD : ###,##0.00';
        usSettings.GC_RR_Cat_Vantage_Support_Phone_Number__c = '1-877-373-9567';
        usSettings.GC_CA_PAN__c = '8675309';
        insert usSettings;
        
        //Loyalty Account
        Account loyaltyAcct = new Account(
            Name='testLtyAccount',
            RecordTypeId = AdminUtility.getAccountRecordTypeId('Loyalty_Account_Type'),
            SOURCE__c='US_LTY',
            Account_Country__c='US',
            AccountNumber='908767890',
            RR_Total_Cat_Rewards_Balance__c = 500,
            ACCOUNT_EXT_ID__c='908767890_US_LTY',
            RR_Loyalty_Account_Status__c='Active'
        );
        insert loyaltyAcct;
        
        List<Account> accList=new List<Account>();
        Account acct1 = new Account(
            AccountNumber = '86753091175309',
            Account_Classification_TSYS__c = 'Corporate',
            CCAN__c = '1234478899874566',
            RR_Loyalty_Account_ID__c = loyaltyAcct.Id,
            Available_Credit__c = 0,
            Credit_Limit__c = 10000,
            ACCOUNT_EXT_ID__c = 'PORTAL_CA_13249',
            Cust_Type_of_Business__c='F',
            Source__c='US',
            Name='Johan World',
            Legal__c=false,
            SIC_Code__c = 'IBU',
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
        insert accList;
        
        Account virtualAcct = new Account(
            AccountNumber = '67753091175005',
            Account_Classification_TSYS__c = 'Virtual',
            ParentId = acct1.Id,
            CCAN__c = '67753091175005',
            //RR_Loyalty_Account_ID__c = loyaltyAcct.Id,
            Available_Credit__c = 0,
            Credit_Limit__c = 10000,
            ACCOUNT_EXT_ID__c = 'PORTAL_CA_94213',
            VAN__c = '123456',
            PAN__c = '123456',
            Cust_Type_of_Business__c='F',
            SOURCE__c ='US',
            Name='Joye World',
            Customer_Contact_Name__c='Joye World',
            Legal__c=false,
            SIC_Code__c = 'IBU',
            GC_CA_Email_Certificate_Status__c = CERTIFICATE_SEND
        );
        insert virtualAcct; 
        
        Transaction_History__c transactionHistory1 = new Transaction_History__c(
            Account__c = acct2.Id,
            //Virtual_Account__c = virtualAcct.Id,
            VAN__c = '123456',
            Transacting_Account_Number_TSYS__c='123456'
        );
        insert transactionHistory1;
        
        Account loyaltyAccMX = new Account(
            Name = 'Loyalty Account MX',
            RecordTypeId = AdminUtility.getAccountRecordTypeId('Loyalty_Account_Type'),
            AccountNumber = '123456789',
            RR_Loyalty_Account_Status__c = 'Active',
            SOURCE__c = 'MX_LTY',
            CurrencyIsoCode = 'MXN'
        );
        Insert loyaltyAccMX;
        
        Contact con = new Contact();
        con.AccountId = loyaltyAccMX.ID;
        con.FirstName = 'test';
        con.LastName = 'test';
        con.Email = 'test@test.com';
        con.Role__c='Rewards';
        con.Contact_Type__c = 'Other';
        con.Inactive__c = false;
        Insert con;
        
        Contact con1 = new Contact();
        con1.AccountId = loyaltyAcct.ID;
        con1.FirstName = 'George';
        con1.LastName = 'Ruphus';
        con1.Email = 'george@test.com';
        con1.Role__c='Rewards';
        con1.Contact_Type__c = 'Other';
        con1.Inactive__c = false;
        Insert con1;
        
        
        
        // Create GP_Properties__c records
        GP_Properties__c adminProfileProperty = new GP_Properties__c(Name = 'Admin Profile ID', value__c = '00e1I0000008i2iQAA');
        GP_Properties__c nacbProfileProperty = new GP_Properties__c(Name = 'NABC Profile ID', value__c = '00e1I0000008i2jQAA');
        GP_Properties__c portalProfileProperty = new GP_Properties__c(Name = 'Portal Manager Overage ID', value__c = '00e1I0000008i2iQAA');
        insert new List<GP_Properties__c>{adminProfileProperty, nacbProfileProperty, portalProfileProperty};
            
            ///
            id recordtype =  AdminUtility.getAccountRecordTypeId('Loyalty_Account_Type');
        Account ltyAccTT = new Account(Name = 'Loyalty Account Parent', 
                                       SOURCE__c = 'MX_LTY', 
                                       Credit_Type__c = 'Rewards',
                                       AccountNumber = '840101030305050',
                                       RR_Loyalty_Account_Status__c = 'Active',
                                       RR_CCID__c = '123458967',
                                       RecordTypeId = recordtype); 
        insert ltyAccTT;
        
        Account ltyAcc = new Account(Name = 'Loyalty Account', SOURCE__c = 'TSYS_VPP_MX', 
                                     RR_Loyalty_Account_ID__c = ltyAccTT.id, Account_Status__c = 'ACTIVE',
                                     Credit_Type__c = 'Rewards',
                                     RR_CCID__c = '123458967',
                                     AccountNumber = '840101030305051',
                                     Available_Amount__c = 150);
        insert ltyAcc;
        
        Account catCardAcc = new Account(Name = 'CatCard Account', CurrencyIsoCode = 'MXN');
        insert catCardAcc;
        
        LoyaltyProgram lp = new LoyaltyProgram();
        lp.Name = 'Cat Vantage Rewards';
        lp.Status = 'Active';
        lp.IsPrimary = true;
        lp.CurrencyIsoCode = 'USD';
        insert lp;
        LoyaltyProgram lpymx = new LoyaltyProgram();
        lpymx.Name = 'Cat Vantage Rewards MX';
        lpymx.Status = 'Active';
        lpymx.CurrencyIsoCode = 'MXN';
        insert lpymx;
        
        LoyaltyProgramMember lpm = new LoyaltyProgramMember();
        lpm.CCID__c = '1234567';
        lpm.source__c = 'US_LTY';
        lpm.CurrencyIsoCode = 'USD';
        lpm.AccountId = ltyAcc.Id;
        lpm.MembershipNumber = '123456789';
        lpm.MemberStatus = 'Active';
        lpm.MemberType = 'Corporate';
        lpm.CCID__c = '123458967';
        lpm.EnrollmentDate = System.today();
        lpm.ProgramId = lp.Id;
        insert lpm;
        
        LoyaltyProgramMember lpmMX = new LoyaltyProgramMember();
        lpmMX.CCID__c = '1234567';
        lpmMX.source__c = 'MX_LTY';
        lpmMX.CurrencyIsoCode = 'MXN';
        lpmMX.AccountId = loyaltyAccMX.Id;
        lpmMX.MembershipNumber = '123456782';
        lpmMX.MemberStatus = 'Active';
        lpmMX.MemberType = 'Corporate';
        lpmMX.EnrollmentDate = System.today();
        lpmMX.ProgramId = lpymx.Id;
        insert lpmMX;
        
        Contact testContact = new Contact(
            LastName = 'Test Contact',
            AccountId = loyaltyAccMX.ID,
            Email = 'cpc_test@cat.com.invalid'
        );
        insert testContact;
        DateTime now = DateTime.now();
        // = '1234567890_' + String.valueOf(now).replaceAll('[^0-9]', '');
        
        TransactionJournal tj = new TransactionJournal(
            CCID__c = lpm.CCID__c,
            ActivityDate = now,
            TransactionAmount = 100,
            Source__c = lpm.Source__c,
            CurrencyIsoCode = 'USD',
            MemberId = lpm.Id,
            Status = 'Pending');
        insert tj;
        
        String expectedExtTransNumber = String.valueOf('123458967') + '_' + String.valueOf(tj.ActivityDate).replaceAll('[^0-9]', '');
        tj.ExternalTransactionNumber = expectedExtTransNumber;
        System.debug('GB expectedExtTransNumber'+ expectedExtTransNumber);
        update tj;
        
        //
        
    }
    private class MockLMPRedemptionCallout implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setBody('{"Status": true}');
            res.setStatusCode(200);
            return res;
        }
    }
    @isTest
    static void testLmpRedemptionProcess_INT() {
        Account ltyAcc = [Select Id,Name  from Account where Name = 'Loyalty Account MX' WITH USER_MODE lIMIT 1];
        Account catCardAcc = [Select Id  from Account where Name = 'CatCard Account' WITH USER_MODE lIMIT 1];
        Test.setMock(HttpCalloutMock.class, new MockLMPRedemptionCallout());
        User testCustomer = GC_TestUtil.createUser(ltyAcc);
        GC_RR_Countries_Config__mdt InternationalProgramData = [SELECT Id, MasterLabel, Program_Id__c FROM GC_RR_Countries_Config__mdt WHERE Country__c = 'MX' WITH USER_MODE LIMIT 1];
        
        System.runAs(testCustomer) {
            Test.startTest();
            
            String result = GC_LMP_RedemptionController.lmpRedemptionProcess(
                ltyAcc.Id,
                catCardAcc.Id,
                100.0,
                50.0,
                true // isINT
            );
            GC_LMP_RedemptionController.sharingUtil util = new GC_LMP_RedemptionController.sharingUtil();
            Account returnedAcc = util.queryCatCreditAccount();
            util.insertCatCreditRecord(returnedAcc, 100.0, 50.0,InternationalProgramData.Program_Id__c);
            Test.stopTest();
        }
        
    }
    @isTest
    static void testLmpRedemptionProcessShareAccount() {
        Account ltyAcc = [Select Id,Name,CurrencyIsoCode  from Account where Name = 'Loyalty Account MX' WITH USER_MODE lIMIT 1];
        List<CVR_API_Settings__mdt> countrydata = new List<CVR_API_Settings__mdt>();
        countrydata = [SELECT Label, Country_Name__c, Default_language__c FROM CVR_API_Settings__mdt];
        
        Account prospectacc = new Account();
        prospectacc.Name = 'SAN DIGGING HOLDINGS';
        prospectacc.RR_CCID__c = '297200001';
        prospectacc.AccountNumber = '566363259';
        prospectacc.RecordTypeId = AdminUtility.getAccountRecordTypeId('Prospect_Account_Type');
        insert prospectacc;
        
        Contact contact = new Contact();
        contact.FirstName = 'John';
        contact.LastName = 'Doe';
        contact.Email = 'cat.customer@example.com';
        contact.AccountId = prospectacc.Id;
        insert contact;
        
        Integer randomNumber = Integer.valueof((Math.random() * 100));
        String username = 'cat.cu' + String.valueOf(randomNumber) + 'stomer@example.com';
        String profileId = [SELECT Id FROM Profile WHERE Name = 'FPD-Global Portal Manager Overage'][0].Id;
        
        User testUser = new user(
            CCID__C = prospectacc.RR_CCID__C,
            Cat_Top_Level_Organization_Code__c = prospectacc.RR_CCID__C,
            Company_Associated_in_B2C__c = prospectacc.Name,
            Cat_Affiliation_Org_Code__c = '297200000',            
            username = username,
            CommunityNickname = 'john',
            alias = 'john',
            firstName = 'John',
            lastName = 'Doe',
            localesidkey = 'en_US',
            languagelocalekey = 'en_US',
            DefaultCurrencyIsoCode = 'USD',
            CurrencyIsoCode = 'USD',
            timeZoneSidKey = 'GMT',
            FederationIdentifier = 'PSP-78965215',
            ContactId = contact.Id,
            Email = username,
            emailEncodingKey = 'UTF-8', //ISO-8859-1
            IsActive = true,
            Portal_Country__c = 'US',
            Portal_Language__c = 'en_US',
            Portal_Locale__c = 'en_US',
            profileId = profileId,
            AlertsEmail6__c = true,
            FPD_Division__c = 'FPD',
            FPD_Office__c = 'Support',
            Business_Division__c = 'Support',
            MCF_Home__c = 'Home',
            CWS_ID__c = username,
            AlertsEmail1__c = true,
            AlertsEmail2__c = true,
            AlertsEmail4__c = true,
            AlertsEmail5__c = true,
            AlertsEmail7__c = true
        );
        insert testUser;
        System.runAs(testUser) {
            Account TestAccount = new Account(
                Name = 'Test Account',
                AccountNumber = '8401010303050506',
                CurrencyIsoCode = 'MXN',
                Source__c = 'MX_CPC',
                RR_CCID__c = '123458967',
                //RR_Loyalty_Account_ID__c = ltyAcc.Id,
                GC_Record_Type__c = 'Prepaid_Credit_Account_Type',
                RecordTypeID = AdminUtility.getAccountRecordTypeId('Prepaid_Credit_Account_Type'));
            insert TestAccount;   
            Test.startTest();
            GC_LMP_RedemptionController.sharingUtil util = new GC_LMP_RedemptionController.sharingUtil();
            util.shareAccDetails(ltyAcc);
            Test.stopTest();
        }
        
        
    }
    @isTest
    static void testLmpRedemptionProcess_INTWithPrepaid() {
        Account ltyAcc = [Select Id,Name,CurrencyIsoCode  from Account where Name = 'Loyalty Account MX' WITH USER_MODE lIMIT 1];
        Account catCardAcc = [Select Id,CurrencyIsoCode  from Account where Name = 'CatCard Account' WITH USER_MODE lIMIT 1];
        Test.setMock(HttpCalloutMock.class, new MockLMPRedemptionCallout());
        User testCustomer = GC_TestUtil.createUser(ltyAcc);
        GC_RR_Countries_Config__mdt InternationalProgramData = [SELECT Id, MasterLabel, Program_Id__c FROM GC_RR_Countries_Config__mdt WHERE Country__c = 'MX' WITH USER_MODE LIMIT 1];
        system.debug('########'+ltyAcc.Id);   
        System.runAs(testCustomer) {
            Test.startTest();
            Account TestAccount = new Account(
                Name = 'Test Account',
                AccountNumber = '8401010303050506',
                CurrencyIsoCode = 'MXN',
                Source__c = 'MX_CPC',
                RR_CCID__c = '123458967',
                RR_Loyalty_Account_ID__c = ltyAcc.Id,
                GC_Record_Type__c = 'Prepaid_Credit_Account_Type',
                RecordTypeID = AdminUtility.getAccountRecordTypeId('Prepaid_Credit_Account_Type'));
            insert TestAccount;
            
            Account prepaidAccount = new Account(
                RR_Loyalty_Account_ID__C = ltyAcc.Id,
                Name='Test Prepaid Account',
                RecordTypeId = AdminUtility.getAccountRecordTypeId('Prepaid_Credit_Account_Type'),
                SOURCE__c='MX_CPC',
                Account_Country__c='MX',
                AccountNumber='789965432',
                CurrencyIsoCode = ltyAcc.CurrencyIsoCode
            );
            Insert prepaidAccount;
            
            /*CPC_Prepaid_Program__c prepaidProgram = new CPC_Prepaid_Program__c(
Name = 'MX CPC Program',
SOURCE__c = 'MX_CPC',
Country__c = 'Mexico'
);
Insert prepaidProgram;*/
            CPC_Prepaid_Program__c prepaidProgram = new CPC_Prepaid_Program__c(
                Name = 'MX CPC Program',
                Source__c = 'MX_CPC',
                Country__c = 'MX',
                Program_Owner__c = 'Cat Financial',
                Facility_Code__c = 'SB',
                FPD_Legal_Entity__c = 'XYZ',
                //Distribution_Expense_Code_Fees__c = 'Test',
                Distribution_Expense_Code__c ='Test'
                
            );
            insert prepaidProgram;
            
            
            
            CPC_Prepaid_Credit__c catCredit = new CPC_Prepaid_Credit__c(
                Account__c = prepaidAccount.Id,
                Source__c = 'MX_CPC',
                CPC_Credit_Type__c	= 'Rewards',
                CPC_Amount_Issued__c = 200,
                CPC_Prepaid_Program__c = prepaidProgram.Id,
                CPC_Expiration_Date__c	= System.Today() + 365,
                CurrencyIsoCode = 'MXN',
                CPC_Email_Certificate_Status__c = ''
            );
            Insert catCredit;
            
            CPC_Prepaid_Credit_POS_Order__c creditPOSOrder = new CPC_Prepaid_Credit_POS_Order__c(
                Account__c = prepaidAccount.Id,
                CPC_Dealer_Invoice_Number__c = '123456789',
                CPC_Dealer_Code__c = 'D020',
                Dealer_Name__c = 'TRACSA MX',
                CurrencyIsoCode =  catCredit.CurrencyIsoCode,
                Source__c = catCredit.Source__c
            );
            Insert creditPOSOrder;
            
            CPC_Prepaid_Credit_Transaction__c prepaidTransaction = new CPC_Prepaid_Credit_Transaction__c(
                CPC_Prepaid_Credit__c = catCredit.Id,
                Source__c = catCredit.SOURCE__c,
                CPC_Transacting_Account_Name__c = 'Test Prepaid Account',
                CPC_Prepaid_Credit_POS_Order__c = creditPOSOrder.Id,
                CPC_Transaction_Amount__c = -2,
                CPC_Transaction_Type__c	= 'PURCHASE',
                CPC_Transaction_Date__c = System.Today(),
                CurrencyIsoCode = catCredit.CurrencyIsoCode
            );
            Insert prepaidTransaction;
            
            String result = GC_LMP_RedemptionController.lmpRedemptionProcess(
                ltyAcc.Id,
                catCardAcc.Id,
                100.0,
                50.0,
                true // isINT
            );
            GC_LMP_RedemptionController.sharingUtil util = new GC_LMP_RedemptionController.sharingUtil();
            Account returnedAcc = util.queryCatCreditAccount();
            util.insertCatCreditRecord(returnedAcc, 100.0, 50.0,InternationalProgramData.Program_Id__c);
            Test.stopTest();
        }
        
    }
    @isTest
    static void testLmpRedemptionProcess_INTWithNoPrepaid() {
        Account ltyAcc = [Select Id,Name  from Account where Name = 'Loyalty Account MX' WITH USER_MODE lIMIT 1];
        Account catCardAcc = [Select Id  from Account where Name = 'CatCard Account' WITH USER_MODE lIMIT 1];
        Test.setMock(HttpCalloutMock.class, new MockLMPRedemptionCallout());
        User testCustomer = GC_TestUtil.createUser(ltyAcc);
        GC_RR_Countries_Config__mdt InternationalProgramData = [SELECT Id, MasterLabel, Program_Id__c FROM GC_RR_Countries_Config__mdt WHERE Country__c = 'MX' WITH USER_MODE LIMIT 1];
        system.debug('########'+ltyAcc.Id);   
        System.runAs(testCustomer) {
            Test.startTest();
            String result = GC_LMP_RedemptionController.lmpRedemptionProcess(
                ltyAcc.Id,
                catCardAcc.Id,
                100.0,
                50.0,
                true // isINT
            );
            GC_LMP_RedemptionController.sharingUtil util = new GC_LMP_RedemptionController.sharingUtil();
            Account returnedAcc = util.queryCatCreditAccount();
            util.insertCatCreditRecord(returnedAcc, 100.0, 50.0,InternationalProgramData.Program_Id__c);
            Test.stopTest();
        }
        
    }
    @isTest
    static void testLmpRedemptionProcess_INTWithPrepaidCCID() {
        Account ltyAcc = [Select Id,Name  from Account where Name = 'Loyalty Account MX' WITH USER_MODE lIMIT 1];
        Account catCardAcc = [Select Id  from Account where Name = 'CatCard Account' WITH USER_MODE lIMIT 1];
        Test.setMock(HttpCalloutMock.class, new MockLMPRedemptionCallout());
        User testCustomer = GC_TestUtil.createUser(ltyAcc);
        GC_RR_Countries_Config__mdt InternationalProgramData = [SELECT Id, MasterLabel, Program_Id__c FROM GC_RR_Countries_Config__mdt WHERE Country__c = 'MX' WITH USER_MODE LIMIT 1];
        system.debug('########'+ltyAcc.Id);   
        Account TestAccount = new Account(
            Name = 'Test Account',
            AccountNumber = '8401010303050506',
            CurrencyIsoCode = 'MXN',
            Source__c = 'MX_CPC',
            RR_CCID__c = '1234567',
            GC_Record_Type__c = 'Prepaid_Credit_Account_Type',
            RecordTypeID = AdminUtility.getAccountRecordTypeId('Prepaid_Credit_Account_Type'));
        insert TestAccount;
        
        System.runAs(testCustomer) {
            Test.startTest();
            String result = GC_LMP_RedemptionController.lmpRedemptionProcess(
                ltyAcc.Id,
                catCardAcc.Id,
                100.0,
                50.0,
                true // isINT
            );
            GC_LMP_RedemptionController.sharingUtil util = new GC_LMP_RedemptionController.sharingUtil();
            Account returnedAcc = util.queryCatCreditAccount();
            util.insertCatCreditRecord(returnedAcc, 100.0, 50.0,InternationalProgramData.Program_Id__c);
            Test.stopTest();
        }
        
    }
    @isTest
    static void testLmpRedemptionProcess_NA() {
        
        Account ltyAcc = [Select Id  from Account where Name = 'Loyalty Account'  And AccountNumber = '840101030305051' WITH USER_MODE lIMIT 1];
        Contact con1 = new Contact();
        con1.AccountId = ltyAcc.ID;
        con1.FirstName = 'George';
        con1.LastName = 'Second';
        con1.Email = 'georgeSecond@test.com';
        con1.Role__c='Rewards';
        con1.Contact_Type__c = 'Other';
        con1.Inactive__c = false;
        Insert con1;
        List<TA_Country__c> countryList = [Select Id, GC_CA_PAN__c, GC_CA_Rewards_Source_DB__c FROM TA_Country__c WITH USER_MODE];
        Account catCardAcc = [Select Id  from Account where Name = 'CatCard Account' WITH USER_MODE lIMIT 1];
        Test.startTest();
        
        String result = GC_LMP_RedemptionController.lmpRedemptionProcess(
            ltyAcc.Id,
            catCardAcc.Id,
            100.0,
            50.0,
            false // isINT
        );
        
        Test.stopTest();
        
    }
    
    @isTest
    static void testInsertRedemptionDetailSuccess() {
        
        Account catCard = new Account(
            Name = 'Cat Card',
            CurrencyIsoCode = 'USD'
        );
        insert catCard;
        RR_Rewards_Redemption_Detail__c detail = new RR_Rewards_Redemption_Detail__c(
            RR_Redemption_Date__c = Date.today(),
            RR_Redemption_Bucket__c ='Cat Card Rewards', 
            RR_Cat_Card_Corp_Account__c = catCard.Id
            
        );
        List<RR_Rewards_Redemption_Detail__c> detailList = new List<RR_Rewards_Redemption_Detail__c>{ detail };
            
       GC_LMP_RedemptionController.sharingUtil controller = new GC_LMP_RedemptionController.sharingUtil();
        
        Test.startTest();
        List<RR_Rewards_Redemption_Detail__c> result = controller.insertRedemptionDetail(detailList);
        Test.stopTest();
        
        
    }
    
    @isTest
    static void testInsertRedemptionDetailExceptionHandling() {
        RR_Rewards_Redemption_Detail__c invalidDetail = new RR_Rewards_Redemption_Detail__c();
        List<RR_Rewards_Redemption_Detail__c> detailList = new List<RR_Rewards_Redemption_Detail__c>{ invalidDetail };
        GC_LMP_RedemptionController.sharingUtil controller = new GC_LMP_RedemptionController.sharingUtil();
        
        Test.startTest();
        List<RR_Rewards_Redemption_Detail__c> result = controller.insertRedemptionDetail(detailList);
        Test.stopTest();
        
        System.assertEquals(null, result, 'Should be null');
        
    }
    @isTest
    static void testcreateRewardsRedemptionDetailShare() {
        
        Account ltyAcc = [Select Id  from Account where Name = 'Loyalty Account'  And AccountNumber = '840101030305051' WITH USER_MODE lIMIT 1];
        Contact con1 = new Contact();
        con1.AccountId = ltyAcc.ID;
        con1.FirstName = 'George';
        con1.LastName = 'Second';
        con1.Email = 'georgeSecond@test.com';
        con1.Role__c='Rewards';
        con1.Contact_Type__c = 'Other';
        con1.Inactive__c = false;
        Insert con1;
        List<TA_Country__c> countryList = [Select Id, GC_CA_PAN__c, GC_CA_Rewards_Source_DB__c FROM TA_Country__c WITH USER_MODE];
        Account catCardAcc = [Select Id  from Account where Name = 'CatCard Account' WITH USER_MODE lIMIT 1];
        
        RR_Rewards_Redemption_Detail__c detail = new RR_Rewards_Redemption_Detail__c(
            RR_Redemption_Date__c = Date.today(),
            RR_Redemption_Bucket__c ='Cat Card Rewards', 
            RR_Cat_Card_Corp_Account__c = catCardAcc.Id
            
        );
        List<RR_Rewards_Redemption_Detail__c> detailList = new List<RR_Rewards_Redemption_Detail__c>{ detail };
        Test.startTest();
        //GC_LMP_RedemptionController.sharingUtil controller = new GC_LMP_RedemptionController.sharingUtil();
        GC_LMP_RedemptionController.sharingUtil.createRewardsRedemptionDetailShare(ltyAcc.Id, detailList);
        
        Test.stopTest();
        
    }
     
 @isTest
    static void testCreateRedemptionDetailRecords_failure() {
        Account vppAccount = [Select Id,CurrencyIsoCode  from Account where AccountNumber = '67753091175005' WITH USER_MODE lIMIT 1];
        Account ltyAcc = [Select Id,CurrencyIsoCode  from Account where Name = 'Loyalty Account'  And AccountNumber = '840101030305051' WITH USER_MODE lIMIT 1];
        Account catCardAcc = [Select Id,CurrencyIsoCode  from Account where Name = 'CatCard Account' WITH USER_MODE lIMIT 1];
        TransactionJournal xjournal = [Select Id  from TransactionJournal  WITH USER_MODE lIMIT 1];

        Decimal loyaltyAmount = 100;
        Decimal catCardAmount = 0;
        String catCardAccountId = null;

        Test.startTest();
        String result =  GC_LMP_RedemptionController.sharingUtil.createRedemptionDetailRecords(
            loyaltyAmount,
            catCardAmount,
            catCardAcc.Id,
            xjournal,
            vppAccount,
            null
        );
        Test.stopTest();

        // Validate result
        System.assertEquals('Failure', result, 'Expected a failure result due to missing journal');
    }
    @isTest
    static void testCreateRedemptionDetailRecords_failure2() {
        Account vppAccount = [Select Id,CurrencyIsoCode  from Account where AccountNumber = '67753091175005' WITH USER_MODE lIMIT 1];
        Account ltyAcc = [Select Id,CurrencyIsoCode  from Account where Name = 'Loyalty Account'  And AccountNumber = '840101030305051' WITH USER_MODE lIMIT 1];
        Account catCardAcc = [Select Id,CurrencyIsoCode  from Account where Name = 'CatCard Account' WITH USER_MODE lIMIT 1];
        TransactionJournal xjournal = [Select Id  from TransactionJournal  WITH USER_MODE lIMIT 1];

        Decimal loyaltyAmount = 100;
        Decimal catCardAmount = 1;
        String catCardAccountId = null;

        Test.startTest();
        String result =  GC_LMP_RedemptionController.sharingUtil.createRedemptionDetailRecords(
            loyaltyAmount,
            catCardAmount,
            catCardAcc.Id,
            xjournal,
            vppAccount,
            null
        );
        Test.stopTest();

        // Validate result
        System.assertEquals('Failure', result, 'Expected a failure result due to missing journal');
    }

}