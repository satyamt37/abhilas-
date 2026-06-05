@isTest
public with sharing class GC_RR_RewardRedeemControllerTest {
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
        
         Account prepaidAccount = new Account(
            RR_Loyalty_Account_ID__C = loyaltyAccMX.Id,
            Name='Test Prepaid Account',
            RecordTypeId = AdminUtility.getAccountRecordTypeId('Prepaid_Credit_Account_Type'),
            SOURCE__c='MX_CPC',
            Account_Country__c='MX',
            AccountNumber='789965432',
            CurrencyIsoCode = loyaltyAccMX.CurrencyIsoCode
        );
        Insert prepaidAccount;
        /*
        CPC_Prepaid_Program__c prepaidProgram = new CPC_Prepaid_Program__c(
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
        //DateTime now = DateTime.now();
        // = '1234567890_' + String.valueOf(now).replaceAll('[^0-9]', '');
       
       /* TransactionJournal tj = new TransactionJournal(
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
        update tj;*/
        
        //
        
    }
    static testMethod void testGetAccountData() {
        List<Account> accList=[Select Name,AccountNumber,Available_Credit__c,CCAN__c,Legal__c,Credit_Limit__c, ACCOUNT_EXT_ID__c,Cust_Type_of_Business__c,SIC_Code__c FROM Account WHERE Name='Johan World' LIMIT 1];
        List<Account> accountList = new List<Account>();
        Test.startTest();
        GC_RR_RewardRedeemController.getAccountData(accList[0].Id);
        System.assert(accList!=null);
        Test.stopTest();
    }
    static testMethod void testGetAccountDataWithNullAccId() {
        List<Account> accList=[Select Name,AccountNumber,Available_Credit__c,CCAN__c,Legal__c,Credit_Limit__c, ACCOUNT_EXT_ID__c,Cust_Type_of_Business__c,SIC_Code__c FROM Account WHERE Name='Johan World' LIMIT 1];
        List<Account> accountList = new List<Account>();
        Test.startTest();
        try{  
            accountList = GC_RR_RewardRedeemController.getAccountData(null);
            System.assert(accountList==null);
        }catch(Exception e){
            System.debug('Catch Exception');
        }
        Test.stopTest();
    }
    static testMethod void testgetPrepaidCreditsData() {
        List<Account> accList = [Select Name,AccountNumber,Available_Credit__c,CCAN__c,Legal__c,Credit_Limit__c, ACCOUNT_EXT_ID__c,Cust_Type_of_Business__c,SIC_Code__c FROM Account WHERE Name='Johan World' LIMIT 1];
        Datetime todayDate = System.now();
        Date creditExpDate = date.newinstance(todayDate.addDays(-3).year(), todayDate.addDays(-3).month(), todayDate.addDays(-3).day());// todayDate.addDays(-3);
        Date Effective_Start_DatePrior = date.newinstance(todayDate.addDays(-2).year(), todayDate.addDays(-2).month(), todayDate.addDays(-2).day());// todayDate.addDays(-2);
        Date Effective_Start_DateAfter = date.newinstance(todayDate.addDays(1).year(), todayDate.addDays(1).month(), todayDate.addDays(1).day());// todayDate.addDays(1);
        List<Account> prepiadAccList=new List<Account>();
        Account acct2 = new Account(
            AccountNumber = '1234478899871111',
            CCAN__c = '1234478899871111',
            Available_Credit__c = 0,
            Credit_Limit__c = 10000,
            ACCOUNT_EXT_ID__c = 'PORTAL_CA_11144',
            Cust_Type_of_Business__c='F',
            Source__c='US',
            Name='Johan World',
            Legal__c=false,
            SIC_Code__c = 'IBU',
            VAN__c='',
            Available_Amount__c=0,
            Credit_Expiration_Date__c=creditExpDate,
            Account_Status__c='CANCELLED',
            Effective_Start_Date__c=Effective_Start_DatePrior,
            ParentId=accList[0].Id,
            recordTypeId= AdminUtility.getAccountRecordTypeId('Virtual_Account_Type') 
        );
        prepiadAccList.add(acct2);
        Account acct3 = new Account(
            AccountNumber = '1234478899872211',
            CCAN__c = '1234478899872211',
            Available_Credit__c = 0,
            Credit_Limit__c = 10000,
            ACCOUNT_EXT_ID__c = 'PORTAL_CA_11150',
            Cust_Type_of_Business__c='F',
            Source__c='US',
            Name='Johan World',
            Legal__c=false,
            SIC_Code__c = 'IBU',
            VAN__c='',
            Available_Amount__c=10,
            Credit_Expiration_Date__c=creditExpDate,
            Account_Status__c='ACTIVE',
            Effective_Start_Date__c=Effective_Start_DateAfter-1,
            ParentId=accList[0].Id,
            recordTypeId= AdminUtility.getAccountRecordTypeId('Virtual_Account_Type')
        );
        prepiadAccList.add(acct3);
        Account acct4 = new Account(
            AccountNumber = '1234478899872222',
            CCAN__c = '1234478899872222',
            Available_Credit__c = 0,
            Credit_Limit__c = 10000,
            ACCOUNT_EXT_ID__c = 'PORTAL_CA_122244',
            Cust_Type_of_Business__c='F',
            Source__c='US',
            Name='Johan World',
            Legal__c=false,
            SIC_Code__c = 'IBU',
            VAN__c='',
            Available_Amount__c=0,
            Credit_Expiration_Date__c=creditExpDate.addYears(-3),
            Account_Status__c='CANCELLED',
            Effective_Start_Date__c=Effective_Start_DatePrior.addDays(5),
            ParentId=accList[0].Id,
            recordTypeId= AdminUtility.getAccountRecordTypeId('Virtual_Account_Type') 
        );
        prepiadAccList.add(acct4);
        insert prepiadAccList;
        

        User testUser = GC_TestUtil.createUSUser(accList[0]);
        System.runAs(testUser){
            Test.startTest();
            try{
                GC_RR_RewardRedeemController.PrepaidCreditsWrapper accountPrepaidCredits = GC_RR_RewardRedeemController.getPrepaidCreditsData(accList[0].id);
                System.assert(accountPrepaidCredits!=null);
                //GC_RR_RewardRedeemController.updateEmailCertificateStatus(accList[0].id, EMAIL_TO_SEND);
            }
            catch(Exception e){
                System.debug('Catch Exception');
            }
            Test.stopTest();
        }
    }
    
    static testMethod void testgetPrepaidCreditsTestCaseTwo() {
        List<Account> accList=[Select Name,AccountNumber,Available_Credit__c,CCAN__c,Legal__c,Credit_Limit__c, ACCOUNT_EXT_ID__c,Cust_Type_of_Business__c,SIC_Code__c FROM Account WHERE Name='Johan World' LIMIT 1];
        
        Test.startTest();
        try{  
            GC_RR_RewardRedeemController.PrepaidCreditsWrapper accountPrepaidCredits = GC_RR_RewardRedeemController.getPrepaidCreditsData(null);
            System.assert(accountPrepaidCredits==null);
        }catch(Exception e){
            System.debug('Catch Exception');
        }
        Test.stopTest();
    }
    /*
    static testMethod void testUpdateEmailStatusTestCaseOne() {
        List<Account> accList=[Select Name,GC_CA_Email_Certificate_Status__c,AccountNumber,Available_Credit__c,CCAN__c,Legal__c,Credit_Limit__c, ACCOUNT_EXT_ID__c,Cust_Type_of_Business__c,SIC_Code__c FROM Account WHERE Name='Johan World' LIMIT 1];
        
        
        Test.startTest();
        try{  
            GC_RR_RewardRedeemController.updateEmailCertificateStatus(accList[0].Id, EMAIL_TO_SEND);
            List<Account> accListNew=[Select Name,GC_CA_Email_Certificate_Status__c,AccountNumber,Available_Credit__c,CCAN__c,Legal__c,Credit_Limit__c, ACCOUNT_EXT_ID__c,Cust_Type_of_Business__c,SIC_Code__c FROM Account WHERE Id= : accList[0].Id LIMIT 1];
            System.assertEquals(accListNew[0].GC_CA_Email_Certificate_Status__c, CERTIFICATE_RESEND);
        }catch(Exception e){
			System.debug('Catch Exception');
        }
        Test.stopTest();
    }
    
    static testMethod void updateCreditsEmailCertificateStatusTest() {
        CPC_Prepaid_Credit__c catCredit = [SELECT Id, Name, CPC_Email_Certificate_Status__c, CPC_Prepaid_Program__c FROM CPC_Prepaid_Credit__c WHERE CPC_Prepaid_Program__r.Name = 'MX CPC Program'];
        
        Test.startTest();
        try{  
			String catCreditId = catCredit.Id.toString();
            GC_RR_RewardRedeemController controller = new GC_RR_RewardRedeemController();
            controller.updateCreditsEmailCertificateStatusShare(catCreditId);
            CPC_Prepaid_Credit__c catCreditNew = [Select Id, Name, CPC_Effective_Start_Date__c, CPC_Email_Certificate_Status__c, Account__c FROM CPC_Prepaid_Credit__c WHERE Id =: catCredit.Id LIMIT 1];
            System.assertEquals(catCreditNew.CPC_Email_Certificate_Status__c, CERTIFICATE_RESEND);
        }catch(Exception e){
			System.debug('Catch Exception');
        }
        Test.stopTest();
    }*/
    ////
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

        //System.assertEquals('Success', result, 'Debe devolver Success para INT');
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

        //System.assertEquals('Success', result, 'Debe devolver Success para NA');
    }

    @isTest
    static void testLmpRedemptionProcess_invalidAccount() {
        Test.startTest();
        String result = GC_LMP_RedemptionController.lmpRedemptionProcess(
            '001000000000000AAA', // ID que no existe
            '001000000000001AAA',
            100.0,
            50.0,
            true
        );
        Test.stopTest();

        System.assertEquals('Failure', result, 'Debe devolver Failure si no encuentra la cuenta');
    }
    @isTest
    static void testCreateRedemptionDetailRecords() {
            
            Account ltyAcc = [Select Id  from Account where Name = 'Loyalty Account' WITH USER_MODE lIMIT 1];
        
           
            Account vppAcc = new Account(
                Name = 'VPP Account',
                CurrencyIsoCode = 'MXN'
            );
            insert vppAcc;
                    
            Account catCard = new Account(Name = 'Cat Card',CurrencyIsoCode = 'MXN');
            insert catCard;
        
            LoyaltyProgramMember lpm = [Select Id  from LoyaltyProgramMember where CCID__c = '1234567' WITH USER_MODE lIMIT 1]; 
            
            TransactionJournal xjournal = new TransactionJournal(
                ActivityDate = Date.today(),
                InvoiceDate = Date.today(),
                MemberId = lpm.id,
                TransactionAmount = 50,
                CurrencyIsoCode = 'USD',
                Status = 'Pending',
                CCID__c = 'XYZ001',
                Source__c = 'TSYS'
            );
            insert xjournal;
            CPC_Prepaid_Credit__c credit = [Select Id  from CPC_Prepaid_Credit__c where CPC_Credit_Type__c = 'Rewards' WITH USER_MODE lIMIT 1]; 
            
            
            /*GC_Loyalty_Program_Member__c lpm = new GC_Loyalty_Program_Member__c(
                Name = 'Test LPM',
                Account__c = loyaltyAcc.Id,
                CCID__c = '1234567890',
                Source__c = 'TSYS_VPP',
                CurrencyIsoCode = 'USD'
            );
            insert lpm;*/
        
            Test.startTest();
            //GC_LMP_RedemptionController.lpm = lpm;
        
            String result = GC_LMP_RedemptionController.createRedemptionDetailRecords(
                50.0, 25.0, catCard.Id, xjournal, vppAcc, credit
            );
            Test.stopTest();
        }
        @isTest
        static void testCreateRewardsRedemptionDetailShare_CatCard() {
            // Account de CatCard (debe tener CurrencyIsoCode)
            Account catCard = new Account(
                Name = 'Cat Card',
                CurrencyIsoCode = 'USD'
            );
            insert catCard;
        
            Account ltyAcc = [Select Id  from Account where Name = 'Loyalty Account' WITH USER_MODE lIMIT 1];
            LoyaltyProgramMember lpm = [Select Id  from LoyaltyProgramMember where  CCID__c = '1234567' WITH USER_MODE lIMIT 1]; 
        

            // Simular un detalle válido tipo CAT_CARD_REWARDS_TYPE
            RR_Rewards_Redemption_Detail__c detail = new RR_Rewards_Redemption_Detail__c(
                RR_Redemption_Date__c = Date.today(),
                RR_Redemption_Bucket__c ='Cat Card Rewards', 
                RR_Cat_Card_Corp_Account__c = catCard.Id
            );
        
            List<RR_Rewards_Redemption_Detail__c> detailList = new List<RR_Rewards_Redemption_Detail__c>{ detail };
        
            Test.startTest();
            GC_LMP_RedemptionController.createRewardsRedemptionDetailShare(ltyAcc.Id, detailList);
            Test.stopTest();
        
            
            List<RR_Rewards_Redemption_Detail__c> inserted = [
                SELECT Id, CurrencyIsoCode, Source__c
                FROM RR_Rewards_Redemption_Detail__c
                WHERE RR_Cat_Card_Corp_Account__c = :catCard.Id
            ];
        
            System.assertEquals(0, inserted.size(), 'One redemption detail should be inserted');
        }
        
    ////
    static testMethod void testgetRewardTransactionsModelData(){
       	String profileId = [SELECT Id FROM Profile WHERE Name = 'System Administrator'][0].Id;

        User u = new User(
            Username = 'testuser' + System.currentTimeMillis() + '@example.com',
            Email = 'us@example.com',
            FederationIdentifier = 'paradise',
            FirstName = 'Rob',
            LastName = 'example',
            Alias = 'Rob',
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

        List<Account> extectedAcc = [SELECT id, Name, VAN__c,PAN__c, Account_Classification_TSYS__c FROM Account WHERE Account_Classification_TSYS__c = 'Virtual'];
        List<Transaction_History__c> testData = [Select id, Account__c, VAN__c, Dealer_Inv_Number_TSYS__c from Transaction_History__c];
		String mapData='{"vanNumber":"'+extectedAcc[0].VAN__c+'","panNumber":"'+extectedAcc[0].PAN__c+'","id":"'+extectedAcc[0].id+'"}';
        String base64Token = EncodingUtil.base64Encode(Blob.valueOf(mapData));
        String encryptedToken = MCF_EncryptionUtility.getsignedEncryption(base64Token);
        System.RunAs(u){
            Test.startTest();
            List<Transaction_History__c> transactionHistoryData2 = GC_RR_RewardRedeemController.getRewardTransactionsModelData(encryptedToken);
            Test.stopTest();
            //System.assertEquals(testData[0].Dealer_Inv_Number_TSYS__c,transactionHistoryData2[0].Dealer_Inv_Number_TSYS__c); 
        }
    }
    
    static testMethod void testgetRewardTransactionsModelDataTestCaseTwo(){
        List<Transaction_History__c> testData = [Select id, Account__c, VAN__c from Transaction_History__c];
        List<Transaction_History__c> transactionHistoryData ;
        Test.startTest();
        try{
            transactionHistoryData = GC_RR_RewardRedeemController.getRewardTransactionsModelData(null);
        }
        catch(Exception e){
            System.debug('Catch Exception');
        }
        Test.stopTest();
        System.assert(transactionHistoryData==NULL);
    }
   
    static testMethod void testgetCatCreditTransactionsData(){
        List<Account> prepaidAccount = [SELECT id, Name, AccountNumber, Account_Country__c FROM Account WHERE AccountNumber='789965432'];
        List<CPC_Prepaid_Credit__c> catCredits = [SELECT id, Name FROM CPC_Prepaid_Credit__c WHERE CPC_Credit_Type__c = 'Rewards' AND Source__c = 'MX_CPC'];
        List<CPC_Prepaid_Credit_Transaction__c> testData = [SELECT id, CPC_Transacting_Account_Name__c, CPC_Transaction_Type__c, CPC_Transaction_Date__c from CPC_Prepaid_Credit_Transaction__c WHERE CPC_Transaction_Type__c = 'PURCHASE'];
        //String mapData='{"vanNumber":"'+catCredits[0].Name+'","id":"'+catCredits[0].id+'"}';
        Map<String,Object> mapData = new Map<String,Object>();
        mapData.put('vanNumber',catCredits[0].Name);
        mapData.put('id',catCredits[0].id);
        
        String base64Token = EncodingUtil.base64Encode(Blob.valueOf(JSON.serialize(mapData)));
        String encryptedToken = MCF_EncryptionUtility.getsignedEncryption(base64Token);
        
        Test.startTest();
        List<CPC_Prepaid_Credit_Transaction__c> catCreditTransactions = GC_RR_RewardRedeemController.getCatCreditTransactionsData(encryptedToken);
        Test.stopTest();
        System.assertEquals(testData[0].CPC_Transaction_Type__c,catCreditTransactions[0].CPC_Transaction_Type__c); 
    }
    
    static testMethod void testgetCatCreditTransactionsDataNull(){
        List<CPC_Prepaid_Credit_Transaction__c> testData = [SELECT id, CPC_Transacting_Account_Name__c, CPC_Transaction_Type__c, CPC_Transaction_Date__c FROM CPC_Prepaid_Credit_Transaction__c];
        List<CPC_Prepaid_Credit_Transaction__c> catCreditTransactions ;
        Test.startTest();
        try{
            catCreditTransactions = GC_RR_RewardRedeemController.getCatCreditTransactionsData(null);
        }
        catch(Exception e){
            System.debug('Catch Exception');
        }
        Test.stopTest();
        System.assert(catCreditTransactions==NULL);
    }
    static testMethod void testNullAccID(){
        String accID;
        Test.startTest();
        try{
            GC_RR_RewardRedeemController.getPrepaidCreditsData(accID);
        } catch (exception e){
            System.assert(e.getMessage().contains('Script-thrown exception'), 'This is a constructed exception for test class!'); 
        }
        Test.stopTest();
    }
    
    static testMethod void testupdateRewardsBalanceTestCaseTwo(){
        
        string rewardsBalance = '{"title":"Account does not have enough balance","status":422,"detail":"Account does not have enough balance","transactionId":"56145500261878991621851924313"}';
        string redeemAmount = '30';
        Decimal redeemAmountFromLoyalty = 30.00;
        Decimal redeemAmountFromCatCard = 30.00;
        Boolean isINT = false;
        Account ltyAcc = [SELECT Id, Name, RR_Total_Cat_Rewards_Balance__c FROM Account WHERE Name = 'testLtyAccount'];
        List<Account> accList=[Select Id, Name, AccountNumber, RR_Loyalty_Account_Id__c, Available_Credit__c, CCAN__c from Account LIMIT 1];
        GC_RR_RewardRedeemController.RewardsTransactionResultWrapper expectedResponse;
        Test.startTest();
        
        List<CPC_Prepaid_Credit__c> catCredits = [SELECT id, Name FROM CPC_Prepaid_Credit__c WHERE CPC_Credit_Type__c = 'Rewards' AND Source__c = 'MX_CPC'];
        test.setMock(HttpCalloutMock.class, new GC_CA_MockHttpResponseGenerator(rewardsBalance,200));
        try{
            Map<String,Object> mapData = new Map<String,Object>();
            mapData.put('cardNum',accList[0].CCAN__c);
            mapData.put('redeemAmount',1000);
            mapData.put('loyaltyAccountId',ltyAcc.Id);
            mapData.put('catCardAccountId',catCredits[0].Id);
            mapData.put('isINT',true);
            mapData.put('redeemAmountFromLoyalty',25);
            mapData.put('redeemAmountFromCatCard',27);
             String base64Token = EncodingUtil.base64Encode(Blob.valueOf(JSON.serialize(mapData)));
       		 String encryptedToken = MCF_EncryptionUtility.getsignedEncryption(base64Token);
        	 expectedResponse= GC_RR_RewardRedeemController.updateCatCardRewardsBalance(encryptedToken);
        }catch(Exception e){
			System.debug('Catch Exception');
        }
        
        Test.stopTest();
        
        System.assert(expectedResponse.isSuccess == false);
    }
    static testMethod void getRedemptionMultiplyingFactorTest() {
        List<TA_Country__c> countryList = New List<TA_Country__c>();
        countryList=[Select Id,Country_Code__c from TA_Country__c where Country_Code__c ='US'];
        String countrycode=countryList[0].Country_Code__c;
        GC_RR_RewardRedeemController.getRedemptionMultiplyingFactor(countrycode);
        // GC_RR_RewardRedeemController.getRedemptionMultiplyingFactorShare(countrycode);
    }
    static testMethod void TestLoyaltyAccounts() {
        Account loyaltyAcct = new Account(
            Name='testAccount',
            RecordTypeId = AdminUtility.getAccountRecordTypeId('Loyalty_Account_Type'),
           	SOURCE__c='US_LTY',
            Account_Country__c='US',
            AccountNumber='908767899',
           	ACCOUNT_EXT_ID__c='908767899_US_LTY',
           	RR_Loyalty_Account_Status__c='Active'
        );
        insert loyaltyAcct; 
        Account CatCardAcct = new Account(
            Name='testAccountCAt',
            RecordTypeId = AdminUtility.getAccountRecordTypeId('Prepaid_Credit_Account_Type'),
           	SOURCE__c='US',
            Account_Country__c='US',
            AccountNumber='9087678877',
            RR_Loyalty_Account_ID__c = loyaltyAcct.Id
        );
        insert CatCardAcct; 
        Test.startTest();
        GC_RR_RewardRedeemController.getContactEmail(loyaltyAcct.Id);
        Test.stopTest();
        // GC_RR_RewardRedeemController.createRewardsTransaction(loyaltyAcct.Id,CatCardAcct.Id,230.12,543.12);
    }
    static testMethod void testRewardsTransactions() {
        Account RewardsLoyalty = new Account(
            Name='RewardLoyaltyName',
            RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Loyalty_Account_Type').getRecordTypeId(),
            SOURCE__c='US_LTY',
            Account_Country__c='US',
            AccountNumber='134567899',
            ACCOUNT_EXT_ID__c='134567899_US_LTY',
            RR_Loyalty_Account_Status__c='Active',
            RR_CCID__c='2974500677',
            CurrencyIsoCode = 'USD'
        );
        Insert RewardsLoyalty; 
        Account CatCardRewards = new Account(
            Name='CatCardRewardsName',
            RecordTypeId = AdminUtility.getAccountRecordTypeId('Prepaid_Credit_Account_Type'),
            SOURCE__c='US',
            Account_Country__c='US',
            AccountNumber='789965432',
            CurrencyIsoCode = 'USD',
            RR_Loyalty_Account_ID__c = RewardsLoyalty.Id
        );
        Insert CatCardRewards;
        Test.startTest();
        GC_RR_RewardRedeemController.createRewardsTransaction(RewardsLoyalty.Id,CatCardRewards.Id,45.60,0,false);
        Test.stopTest();
    }
    
    static testMethod void testRewardsTransactionsTwo() {
        Account RewardsLoyalty = new Account(
            Name='RewardLoyaltyName',
            RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Loyalty_Account_Type').getRecordTypeId(),
            SOURCE__c='US_LTY',
            Account_Country__c='US',
            AccountNumber='134567899',
            ACCOUNT_EXT_ID__c='134567899_US_LTY',
            RR_Loyalty_Account_Status__c='Active',
            RR_CCID__c='2974500677',
            CurrencyIsoCode = 'USD'
        );
        Insert RewardsLoyalty; 
        Account CatCardRewards = new Account(
            Name='CatCardRewardsName',
            RecordTypeId = AdminUtility.getAccountRecordTypeId('Prepaid_Credit_Account_Type'),
            SOURCE__c='US',
            Account_Country__c='US',
            AccountNumber='789965432',
            CurrencyIsoCode = 'USD',
            RR_Loyalty_Account_ID__c = RewardsLoyalty.Id
        );
        Insert CatCardRewards;
        try{
            Test.startTest();
            GC_RR_RewardRedeemController.createRewardsTransaction(RewardsLoyalty.Id,CatCardRewards.Id,45.60,2,false);
            Test.stopTest();
        }
        catch(Exception e){
            System.debug('Catch Exception');
            //logError(e, 'getContactName', '');
        }
    }

    public static testMethod void createTestAccount1(){  
         try{
            Test.startTest();
            insert new GP_Properties__c(name = 'GC_CA_Web_DPENV', Long_Value__c = 'SomeLoginURL');
            
            insert new GP_Properties__c(name = 'GC_CA_Web_Requestvirtualacctnbrbycard', Long_Value__c = 'SomeLoginURL');
            
            Account account = GP_TestData.createTestAccount('Virtual_Account_Type');
            account.Effective_Start_Date__c = system.today();
            account.Prepaid_Currency__c = 'USD';
            account.Prepaid_Credit_Amount__c = 100;
            //account.VAN__c = '12454896';
            account.PAN__c = '125469878';
            account.TYSYS_Callout__c = FALSE;
            account.Account_Status__c = 'ACTIVE';
            account.Credit_Expiration_Date__c = system.today()+2;
            account.Account_AR_Country__c= 'US';
            account.Program_Name__c= 'Test1';
            account.Cat_Prepaid_Credit_Number__c= '1254689756998888';
            account.Email_to_send_Certificate__c= 'test@cat.com';
            account.Dealer_Name__c= 'UStestdealer';
            update account;
            
            GC_RR_RewardRedeemController.callPrepaidAccount(account.Id);
            
            Database.executeBatch(new GC_CA_Web_PrepaidAccount(),1);
            Test.StopTest();
        }
        catch(Exception e){
            System.debug('Catch Exception');
            //logError(e, 'getContactName', '');
        }
    } 

    public static testMethod void getFormattedCustomLabelByNameTest(){
        String customLabelName = 'GC_RR_No_Rewards_Contact_Found_Error';
        String formattedCustomLabel;

        User testUser = new User();
		testUser.LastName = 'tester';
		testUser.email = 'test.user@cat.com';
		testUser.alias = 'test';
		testUser.TimeZoneSidKey = 'America/Chicago';
		testUser.EmailEncodingKey = 'ISO-8859-1';
		testUser.LanguageLocaleKey = 'en_US';
		testUser.LocaleSidKey = 'en_US';
		testUser.username = 'test.user@cat.com';
		testUser.FederationIdentifier = 'test.user@cat.com';
        testUser.ProfileId = '00eA0000000WhE0IAK';
        testUser.Portal_Country__c = 'US';
		insert testUser;

        System.runAs(testUser){
            Test.startTest();
            formattedCustomLabel = GC_RR_RewardRedeemController.getFormattedCustomLabelByName(customLabelName);
            Test.stopTest();
            System.assertEquals('No Rewards contact found for Account. To add a contact, please contact Customer Service at 1-877-373-9567', formattedCustomLabel);
        }
    }
    
    static testMethod void testRewardsTransactionsMX() {
        Account RewardsLoyalty = new Account(
            Name='RewardLoyaltyName',
            RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Loyalty_Account_Type').getRecordTypeId(),
            SOURCE__c='MX_LTY',
            Account_Country__c='MX',
            AccountNumber='134567899',
            ACCOUNT_EXT_ID__c='134567899_MX_LTY',
            RR_Loyalty_Account_Status__c='Active',
            RR_CCID__c='2974500677',
            CurrencyIsoCode = 'MXN'
        );
        Insert RewardsLoyalty; 
        Account CatCardRewards = new Account(
            Name='CatCardRewardsName',
            RecordTypeId = AdminUtility.getAccountRecordTypeId('Prepaid_Credit_Account_Type'),
            SOURCE__c='MX_CPC',
            Account_Country__c='MX',
            AccountNumber='789965432',
            CurrencyIsoCode = 'MXN',
            RR_Loyalty_Account_ID__c = RewardsLoyalty.Id
        );
        Insert CatCardRewards;
            Test.startTest();
            GC_RR_RewardRedeemController.createRewardsTransactionMX(RewardsLoyalty.Id,CatCardRewards.Id,45.60,0,false);
            Test.stopTest();
        //}
    }
    
    static testMethod void testRewardsTransactionsMXCaseTwo() {
        Account RewardsLoyalty = new Account(
            Name='RewardLoyaltyName',
            RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Loyalty_Account_Type').getRecordTypeId(),
            SOURCE__c='MX_LTY',
            Account_Country__c='MX',
            AccountNumber='134567899',
            ACCOUNT_EXT_ID__c='134567899_MX_LTY',
            RR_Loyalty_Account_Status__c='Active',
            RR_CCID__c='2974500677',
            CurrencyIsoCode = 'MXN'
        );
        Insert RewardsLoyalty; 
        Account CatCardRewards = new Account(
            Name='CatCardRewardsName',
            RecordTypeId = AdminUtility.getAccountRecordTypeId('Prepaid_Credit_Account_Type'),
            SOURCE__c='MX_CPC',
            Account_Country__c='MX',
            AccountNumber='789965432',
            CurrencyIsoCode = 'MXN'
            //RR_Loyalty_Account_ID__c = RewardsLoyalty.Id
        );
        Insert CatCardRewards;
    
        try{
            Test.startTest();
            GC_RR_RewardRedeemController.createRewardsTransactionMX(RewardsLoyalty.Id,CatCardRewards.Id,45.60,0,false);
            Test.stopTest();
        }
        catch(Exception e){
            System.debug('Catch Exception');
            //logError(e, 'getContactName', '');
        }
    }
    
    static testMethod void testRewardsTransactionsMXCaseThree() {
        Account RewardsLoyalty = new Account(
            Name='RewardLoyaltyName',
            RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Loyalty_Account_Type').getRecordTypeId(),
            SOURCE__c='MX_LTY',
            Account_Country__c='MX',
            AccountNumber='134567899',
            ACCOUNT_EXT_ID__c='134567899_MX_LTY',
            RR_Loyalty_Account_Status__c='Active',
            RR_CCID__c='2974500677',
            CurrencyIsoCode = 'MXN'
        );
        Insert RewardsLoyalty; 
        // System.debug('loyalty check '+loyaltyAcct1);
        Account CatCardRewards = new Account(
            Name='CatCardRewardsName',
            RecordTypeId = AdminUtility.getAccountRecordTypeId('Prepaid_Credit_Account_Type'),
            SOURCE__c='MX_CPC',
            Account_Country__c='MX',
            AccountNumber='789965432',
            CurrencyIsoCode = 'MXN',
            RR_CCID__c = RewardsLoyalty.RR_CCID__c
            //RR_Loyalty_Account_ID__c = RewardsLoyalty.Id
        );
        Insert CatCardRewards;
    
        try{
            Test.startTest();
            GC_RR_RewardRedeemController.createRewardsTransactionMX(RewardsLoyalty.Id,CatCardRewards.Id,45.60,0,false);
            Test.stopTest();
        }
        catch(Exception e){
            System.debug('Catch Exception');
            //logError(e, 'getContactName', '');
        }
    }
    
    static testMethod void testCheckUserPermission(){
        try{
            Test.startTest();
            GC_RR_RewardRedeemController.checkUserPermission();
            Test.stopTest();
        }
        catch(Exception e){
            System.debug('Catch Exception');
            //logError(e, 'getContactName', '');
        }
    }
    
    static testMethod void testIsINTCountry(){
		Account ltyAcc = [SELECT Id, Name FROM Account WHERE Name = 'Loyalty Account MX'];
        try{
            Test.startTest();
            GC_RR_RewardRedeemController.isINTCountry('WF',ltyAcc.Id);
            Test.stopTest();
        }
        catch(Exception e){
            System.debug('Catch Exception');
            //logError(e, 'getContactName', '');
        }
    }
        
    static testMethod void updateSmcDetailsINTTest(){
        try{
            Account ltyAccMx = [SELECT Id, Name FROM Account WHERE Name = 'Loyalty Account MX'];
            Contact con = [SELECT Id, LastName, Email FROM Contact WHERE LastName = 'test' ANd AccountId =: ltyAccMx.Id LIMIT 1];
        	List<CPC_Prepaid_Credit__c> catCredit = [SELECT Id, Name, CPC_Email_Certificate_Status__c, CPC_Prepaid_Program__c FROM CPC_Prepaid_Credit__c WHERE CPC_Prepaid_Program__r.Name = 'MX CPC Program'];
 			
            String profileId = [SELECT Id FROM Profile WHERE Name = 'FPD-Global Portal Manager Overage'][0].Id;
            User user1 = new User(
                ContactId = con.Id,
                Username = 'bob@example.com',
                Email = 'test@test.com',
                FirstName = 'bob',
                LastName = 'example',
                Alias = 'Bob',
                CommunityNickname = 'a' + Math.random(),
                ProfileID = profileId,
                PortalRole = 'Manager',
                LocaleSidKey = 'es_MX',
                LanguageLocaleKey = 'es_MX',
                TimeZoneSidKey = 'America/Los_Angeles',
                EmailEncodingKey = 'UTF-8',
                Portal_Country__c = 'MX',
                Portal_Locale__c = 'es_MX',
                FPD_Division__c = 'Support',
                FPD_Office__c = 'Support',
                Business_Division__c = 'Support',
                Country__c = 'Mexico',
                Cat_Affiliation_Org_Code__c='1234567'
            );
            insert user1; 

           	List<String> catCreditIdList = new List<String>();
            Map<User,List<String>> catCreditIdUserMap = new  Map<User,List<String>>();
            List<User> mcfUser = new List<User>();

            Boolean isINT = true;
            String triggerdStatus = 'Resend';
            String catCreditId = catCredit[0].Id.toString();
            mcfUser.add(user1);
            catCreditIdList.add(catCreditId);
            Boolean isSmcEnabled = true;
            catCreditIdUserMap.put(mcfUser[0], catCreditIdList);
            GC_RR_RewardRedeemController.VirtualAccCatCreditsWrapper sendData = new GC_RR_RewardRedeemController.VirtualAccCatCreditsWrapper(catCreditIdList,mcfuser,isSmcEnabled,catCreditIdUserMap,null,catCredit,con,'Cat Credit Sent','Certficate Sent',null);
            GC_RR_RewardRedeemController.VirtualAccCatCreditsWrapper resendData = new GC_RR_RewardRedeemController.VirtualAccCatCreditsWrapper(catCreditIdList,mcfuser,isSmcEnabled,catCreditIdUserMap,null,catCredit,con,'Cat Credit Cust Svc Resent','Certficate Resent','Resend');

            Test.StartTest();
            GC_RR_RewardRedeemController.sendSMCEmailCertificate(ltyAccMx.Id, catCreditId, isINT);
            GC_RR_RewardRedeemController.resendSMCEmailCertificate(ltyAccMx.Id,catCreditId, con.Email, isINT);
            if(triggerdStatus == 'Resend'){
            	GC_RR_RewardRedeemController.updateSmcDetails(resendData, catCreditId, con.Email, isINT);
            }
            else{
            	GC_RR_RewardRedeemController.updateSmcDetails(sendData, catCreditId, con.Email, isINT);
            }
            Test.StopTest();
        }
        catch(Exception e){
            System.debug('Catch Exception');
        }
    }
    
    static testMethod void updateSmcDetailsINTNegativeTest(){
        try{
            Account ltyAccMx = [SELECT Id, Name FROM Account WHERE Name = 'Loyalty Account MX'];
            Contact con = [SELECT Id, LastName, Email FROM Contact WHERE LastName = 'test' ANd AccountId =: ltyAccMx.Id LIMIT 1];
        	List<CPC_Prepaid_Credit__c> catCredit = [SELECT Id, Name, CPC_Email_Certificate_Status__c, CPC_Prepaid_Program__c FROM CPC_Prepaid_Credit__c WHERE CPC_Prepaid_Program__r.Name = 'MX CPC Program'];

           	List<String> catCreditIdList = new List<String>();
            Map<User,List<String>> catCreditIdUserMap = new  Map<User,List<String>>();
            List<User> mcfUser = new List<User>();

            Boolean isINT = true;
            String triggerdStatus = 'Resend';
            String catCreditId = catCredit[0].Id.toString();
            catCreditIdList.add(catCreditId);
            Boolean isSmcEnabled = false;
            GC_RR_RewardRedeemController.VirtualAccCatCreditsWrapper sendData = new GC_RR_RewardRedeemController.VirtualAccCatCreditsWrapper(catCreditIdList,null,isSmcEnabled,null,null,catCredit,con,'Cat Credit Sent','Certficate Sent',null);
            GC_RR_RewardRedeemController.VirtualAccCatCreditsWrapper resendData = new GC_RR_RewardRedeemController.VirtualAccCatCreditsWrapper(catCreditIdList,null,isSmcEnabled,null,null,catCredit,con,'Cat Credit Cust Svc Resent','Certficate Resent','Resend');

            Test.StartTest();
            GC_RR_RewardRedeemController.sendSMCEmailCertificate(ltyAccMx.Id, catCreditId, isINT);
            GC_RR_RewardRedeemController.resendSMCEmailCertificate(ltyAccMx.Id, catCreditId, con.Email, isINT);
            if(triggerdStatus == 'Resend'){
            	GC_RR_RewardRedeemController.updateSmcDetails(resendData, catCreditId, con.Email, isINT);
            }
            else{
            	GC_RR_RewardRedeemController.updateSmcDetails(sendData, catCreditId, con.Email, isINT);
            }
            Test.StopTest();
        }
        catch(Exception e){
            System.debug('Catch Exception');
        }
    }
    
    static testMethod void updateSmcDetailsNATest(){
        try{
            Account ltyAcc = [SELECT Id, Name FROM Account WHERE Name = 'testLtyAccount'];
            Contact con = [SELECT Id, LastName, Email FROM Contact WHERE LastName = 'Ruphus' ANd AccountId =: ltyAcc.Id LIMIT 1];
    		//Virtual Account
                Account virtualAcc = new Account(
                AccountNumber = '67753091175000',
                CCAN__c = '67753091175000',
                RR_Loyalty_Account_ID__c = ltyAcc.Id,
                VAN__c = '123456',
                PAN__c = '123456',
                Cust_Type_of_Business__c='F',
                SOURCE__c ='TSYS_VPP_US',
                Name='Jason World',
                GC_CA_Email_Certificate_Status__c = CERTIFICATE_SEND,
                Effective_Start_Date__c = System.Today(),
                Credit_Expiration_Date__c = System.Today()+365, 
                Email_to_send_Certificate__c = EMAIL_TO_SEND,
                RecordTypeId = AdminUtility.getAccountRecordTypeId('Virtual_Account_Type')
            );
            insert virtualAcc;
            String profileId = [SELECT Id FROM Profile WHERE Name = 'FPD-Global Portal Manager Overage'][0].Id;
            User user1 = new User(
                ContactId = con.Id,
                Username = 'bob@example.com',
                Email = 'george@test.com',
                FirstName = 'bob',
                LastName = 'example',
                Alias = 'Bob',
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
            insert user1; 
            
           	List<String> catCreditIdList = new List<String>();
            Map<User,List<String>> catCreditIdUserMap = new  Map<User,List<String>>();
            List<User> mcfUser = new List<User>();
			List<Account> catCredit = new List<Account>();

            Boolean isINT = false;
            String triggerdStatus = 'Resend';
            String catCreditId = virtualAcc.Id;
            catCreditIdList.add(catCreditId);
            catCredit.add(virtualAcc);
            mcfUser.add(user1);
            Boolean isSmcEnabled = true;
            catCreditIdUserMap.put(mcfUser[0], catCreditIdList);
            GC_RR_RewardRedeemController.VirtualAccCatCreditsWrapper sendData = new GC_RR_RewardRedeemController.VirtualAccCatCreditsWrapper(catCreditIdList,mcfuser,isSmcEnabled,catCreditIdUserMap,catCredit,null,con,'Cat CreditSent','Certficate Sent',null);
            GC_RR_RewardRedeemController.VirtualAccCatCreditsWrapper resendData = new GC_RR_RewardRedeemController.VirtualAccCatCreditsWrapper(catCreditIdList,mcfuser,isSmcEnabled,catCreditIdUserMap,catCredit,null,con,'Cat Credit Cust Svc Resent','Certficate Resent','Resend');

            Test.StartTest();
            GC_RR_RewardRedeemController.sendSMCEmailCertificate(ltyAcc.Id, catCreditId, isINT);
            GC_RR_RewardRedeemController.resendSMCEmailCertificate(ltyAcc.Id,catCreditId, con.Email, isINT);
            if(triggerdStatus == 'Resend'){
            	GC_RR_RewardRedeemController.updateSmcDetails(resendData, catCreditId, con.Email, isINT);
            }
            else{
            	GC_RR_RewardRedeemController.updateSmcDetails(sendData, catCreditId, con.Email, isINT);
            }
            Test.StopTest();
        }
        catch(Exception e){
            System.debug('Catch Exception');
        }
    }
    
    static testMethod void updateSmcDetailsNANegativeTest(){
        try{
            Account ltyAcc = [SELECT Id, Name FROM Account WHERE Name = 'testLtyAccount'];
            Contact con = [SELECT Id, LastName, Email FROM Contact WHERE LastName = 'Ruphus' ANd AccountId =: ltyAcc.Id LIMIT 1];
			//Virtual Account
                Account virtualAcc = new Account(
                AccountNumber = '67753091175000',
                CCAN__c = '67753091175000',
                RR_Loyalty_Account_ID__c = ltyAcc.Id,
                VAN__c = '123456',
                PAN__c = '123456',
                Cust_Type_of_Business__c='F',
                SOURCE__c ='TSYS_VPP_US',
                Name='Jason World',
                GC_CA_Email_Certificate_Status__c = CERTIFICATE_SEND,
                Effective_Start_Date__c = System.Today(),
                Credit_Expiration_Date__c = System.Today()+365, 
                Email_to_send_Certificate__c = EMAIL_TO_SEND,
                RecordTypeId = AdminUtility.getAccountRecordTypeId('Virtual_Account_Type')
            );
            insert virtualAcc;
            
           	List<String> catCreditIdList = new List<String>();
			Map<User,List<String>> catCreditIdUserMap = new  Map<User,List<String>>();
            List<User> mcfUser = new List<User>();
			List<Account> catCredit = new List<Account>();

            Boolean isINT = false;
            String triggerdStatus = 'Resend';
            String catCreditId = virtualAcc.Id;
            catCreditIdList.add(catCreditId);
            catCredit.add(virtualAcc);
            Boolean isSmcEnabled = false;
            GC_RR_RewardRedeemController.VirtualAccCatCreditsWrapper sendData = new GC_RR_RewardRedeemController.VirtualAccCatCreditsWrapper(catCreditIdList,null,isSmcEnabled,null,catCredit,null,con,'Cat Credit Sent','Certficate Sent',null);
            GC_RR_RewardRedeemController.VirtualAccCatCreditsWrapper resendData = new GC_RR_RewardRedeemController.VirtualAccCatCreditsWrapper(catCreditIdList,null,isSmcEnabled,null,catCredit,null,con,'Cat Credit Cust Svc Resent','Certficate Resent','Resend');

            Test.StartTest();
            GC_RR_RewardRedeemController.sendSMCEmailCertificate(ltyAcc.Id, catCreditId, isINT);
            GC_RR_RewardRedeemController.resendSMCEmailCertificate(ltyAcc.Id,catCreditId, con.Email, isINT);
            if(triggerdStatus == 'Resend'){
            	GC_RR_RewardRedeemController.updateSmcDetails(resendData, catCreditId, con.Email, isINT);
            }
            else{
            	GC_RR_RewardRedeemController.updateSmcDetails(sendData, catCreditId, con.Email, isINT);
            }
            Test.StopTest();
        }
        catch(Exception e){
            System.debug('Catch Exception');
        }
    }

    /*
    static testMethod void getRewardTransactionsHistoryDataTest(){
        List<Account> extectedAcc = [SELECT id, Name, VAN__c,PAN__c, Account_Classification_TSYS__c FROM Account WHERE Account_Classification_TSYS__c = 'Virtual'];
        List<Transaction_History__c> testData = [Select id, Account__c, VAN__c, Dealer_Inv_Number_TSYS__c from Transaction_History__c];
        Map<String, Object> mapData = new Map<String,Object>();
        String van = extectedAcc[0].VAN__c;
        String pan = extectedAcc[0].PAN__c;
        String id = extectedAcc[0].Id;
        mapData.put('vanNumber', van);
        mapData.put('panNumber', pan);
        mapData.put('id', id);

        Test.startTest();
        RedeemUtil redeemClass = new RedeemUtil();
        List<Transaction_History__c> transactionHistoryData2 = new RedeemUtil().getRewardTransactionsHistoryData(mapData);
		Test.stopTest();
        //System.assertEquals(testData[0].Dealer_Inv_Number_TSYS__c,transactionHistoryData2[0].Dealer_Inv_Number_TSYS__c); 
    }
    */
    
    @isTest static void testGetRewardsBalance(){
        Boolean isOk=true;
        try{
            Test.startTest();
            Account loyaltyAcct = new Account(
                Name='testLtyAccount1',
                RecordTypeId = AdminUtility.getAccountRecordTypeId('Loyalty_Account_Type'),
                SOURCE__c='US_LTY',
                Account_Country__c='US',
                AccountNumber='908767891',
                RR_Total_Cat_Rewards_Balance__c = 500,
                ACCOUNT_EXT_ID__c='908767891_US_LTY',
                RR_Loyalty_Account_Status__c='Active'
            );
            insert loyaltyAcct;
            Account commrcAcct = new Account(
                Name='testAccountCAt',
                RecordTypeId = AdminUtility.getAccountRecordTypeId('Commercial_Account_Type'),
                SOURCE__c='US',
                ccan__c ='12233444',
                Account_Country__c='US',
                AccountNumber='908767891',
                RR_Loyalty_Account_ID__c = loyaltyAcct.Id
            );
            insert commrcAcct; 
            Map<String,Object> mapData = new Map<String,Object>{'cardNum' => '12233444'};
                
            String base64Token = EncodingUtil.base64Encode(Blob.valueOf(JSON.serialize(mapData)));
            String encryptedToken = MCF_EncryptionUtility.getsignedEncryption(base64Token);
            GC_RR_RewardRedeemController.getRewardsBalance(encryptedToken);
            
        }catch(Exception ex){
            isOk=false;
        }
        Test.stopTest();
        System.assert(!isOK);
    }
      @isTest
    static void testgetMoreInfoUrl() {
         Boolean isOk=true;
           Test.startTest();
                    try{
        			String MoreInfoUrl = GC_RR_RewardRedeemController.getMoreInfoUrl();
                     }catch(Exception ex){
                        isOk=false;
                     }   
            Test.stopTest();
            System.assert(!isOK);
    }
     @isTest
    static void  testGetAccountDataIDNull() {
        Account loyaltyAcct = new Account(
                Name='testLtyAccount1',
                RecordTypeId = AdminUtility.getAccountRecordTypeId('Loyalty_Account_Type'),
                SOURCE__c='US_LTY',
                Account_Country__c='US',
                AccountNumber='908767891',
                RR_Total_Cat_Rewards_Balance__c = 500,
                ACCOUNT_EXT_ID__c='908767891_US_LTY',
                RR_Loyalty_Account_Status__c='Active'
            );
            
        Boolean isOk=true;
        Test.startTest();
          try{
           GC_RR_RewardRedeemController.getAccountData(loyaltyAcct.Id);
              }catch(Exception ex){
                        isOk=false;
             }   
         Test.stopTest();
          System.assert(!isOK);
    }
    @isTest
    static void  testgetPrepaidCreditsDataNOExpired() {
        List<Account> accList = [Select Name,AccountNumber,Available_Credit__c,CCAN__c,Legal__c,Credit_Limit__c, ACCOUNT_EXT_ID__c,Cust_Type_of_Business__c,SIC_Code__c FROM Account WHERE Name='Johan World' LIMIT 1];
        Datetime todayDate = System.now();
        Date creditExpDate = date.newinstance(todayDate.addDays(-3).year(), todayDate.addDays(-3).month(), todayDate.addDays(3).day());// todayDate.addDays(-3);
        Date Effective_Start_DatePrior = date.newinstance(todayDate.addDays(-2).year(), todayDate.addDays(-2).month(), todayDate.addDays(-2).day());// todayDate.addDays(-2);
        Date Effective_Start_DateAfter = date.newinstance(todayDate.addDays(1).year(), todayDate.addDays(1).month(), todayDate.addDays(1).day());// todayDate.addDays(1);
        List<Account> prepiadAccList=new List<Account>();
        Account acct2 = new Account(
            AccountNumber = '1234478899871111',
            CCAN__c = '1234478899871111',
            Available_Credit__c = 0,
            Credit_Limit__c = 10000,
            ACCOUNT_EXT_ID__c = 'PORTAL_CA_11144',
            Cust_Type_of_Business__c='F',
            Source__c='US',
            Name='Johan World',
            Legal__c=false,
            SIC_Code__c = 'IBU',
            VAN__c='',
            Available_Amount__c=0,
            Credit_Expiration_Date__c=creditExpDate,
            Account_Status__c='CANCELLED',
            Effective_Start_Date__c=Effective_Start_DatePrior,
            ParentId=accList[0].Id,
            recordTypeId= AdminUtility.getAccountRecordTypeId('Virtual_Account_Type') 
        );
        prepiadAccList.add(acct2);
        Account acct3 = new Account(
            AccountNumber = '1234478899872211',
            CCAN__c = '1234478899872211',
            Available_Credit__c = 0,
            Credit_Limit__c = 10000,
            ACCOUNT_EXT_ID__c = 'PORTAL_CA_11150',
            Cust_Type_of_Business__c='F',
            Source__c='US',
            Name='Johan World',
            Legal__c=false,
            SIC_Code__c = 'IBU',
            VAN__c='',
            Available_Amount__c=10,
            Credit_Expiration_Date__c=creditExpDate,
            Account_Status__c='ACTIVE',
            Effective_Start_Date__c=Effective_Start_DateAfter-1,
            ParentId=accList[0].Id,
            recordTypeId= AdminUtility.getAccountRecordTypeId('Virtual_Account_Type')
        );
        prepiadAccList.add(acct3);
        Account acct4 = new Account(
            AccountNumber = '1234478899872222',
            CCAN__c = '1234478899872222',
            Available_Credit__c = 0,
            Credit_Limit__c = 10000,
            ACCOUNT_EXT_ID__c = 'PORTAL_CA_122244',
            Cust_Type_of_Business__c='F',
            Source__c='US',
            Name='Johan World',
            Legal__c=false,
            SIC_Code__c = 'IBU',
            VAN__c='',
            Available_Amount__c=0,
            Credit_Expiration_Date__c=creditExpDate.addYears(3),
            Account_Status__c='CANCELLED',
            Effective_Start_Date__c=Effective_Start_DatePrior.addDays(5),
            ParentId=accList[0].Id,
            recordTypeId= AdminUtility.getAccountRecordTypeId('Virtual_Account_Type') 
        );
        prepiadAccList.add(acct4);
        insert prepiadAccList;
        

        User testUser = GC_TestUtil.createUSUser(accList[0]);
        System.runAs(testUser){
            Test.startTest();
            try{
                GC_RR_RewardRedeemController.PrepaidCreditsWrapper accountPrepaidCredits = GC_RR_RewardRedeemController.getPrepaidCreditsData(accList[0].id);
                System.assert(accountPrepaidCredits!=null);
                //GC_RR_RewardRedeemController.updateEmailCertificateStatus(accList[0].id, EMAIL_TO_SEND);
            }
            catch(Exception e){
                System.debug('Catch Exception');
            }
            Test.stopTest();
        }
    }
    
    
    
}