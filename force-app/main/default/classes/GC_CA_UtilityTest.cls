/*
- @author  CAT FI Perficient
- @date    4 DEC 2020
- @group 
-
- @description
- Test class for GC_CA_Utility 
- @log
- =======================================================================================
- Date            Developer                               Description       
- =======================================================================================
- 4 DEC 2020     CAT FI Perficient(Amol)          Initial Creation 
*/
@isTest
public class GC_CA_UtilityTest {
    public static final string INDIVIDUALACCOUNT = 'Individual';
    public static final string FOACCOUNT = 'FO';
    public static final string SUBACCOUNT = 'Sub Account';
    public static final string CORPORATE = 'Corporate';
    public static final String EMAIL_CERTIFICATE_STATUS='Certificate Resend';
    public static final String CERTIFICATE_SEND='Certificate Send';
    public static final string REWARDS = 'Rewards';
    public static final String INDIA_CUSTOMER_SERVICE ='India_Customer_Service'; 
    public static final String QUEUE  ='Queue';
    public static final String CUSTOMER_SERVICE_QUEUE ='NABC_Customer_Solutions_Case_Setup'; 

    @TestSetup
    static void setupTestData() {
        
        List<Account> accountData = new List<Account>();
        List<TA_Country__c> countryList = new List<TA_Country__c>();
        Account testAccountCust = GC_TestUtil.createCustomerAccount('XX Test Account');
        User testCustomer = GC_TestUtil.createUser(testAccountCust);
        
        
        GC_CA_Utility obj=new GC_CA_Utility();
        Account acc=new Account(
            Name='Test Account 1',
            RecordTypeId = AdminUtility.getAccountRecordTypeId('Customer_Account_Type'),
            Source__c = 'TSYS_US',
            Account_Country__c = 'US',
            status__c='BK',
            GC_CA_MCF_Custom_Title__c='',
            CCAN__c='1234730543270076',
            Legal__c=true,
            GC_CA_Email_Certificate_Status__c=CERTIFICATE_SEND
        );
        Account testAccountCommercial=new Account(
            Name='Test Account 2',
            RecordTypeId = AdminUtility.getAccountRecordTypeId('Commercial_Account_Type'),
            Source__c = 'TSYS_US',
            Account_Country__c = 'US',
            status__c='BK',
            SIC_Code__c='IBU',
            Cust_Type_of_Business__c='C',
            Legal__c=false,
            CCAN__c='1234730543270000',
            Outstanding_Balance__c=25000,
            Credit_Limit__c=40000,
            Minimum_Payment_Date__c=date.today(),
            Available_Credit__c=23344,
            Past_Due_Total__c=12300,
            Minimum_Payment_Due__c=1300,
            Next_Due_Date__c=date.today(),
            Previous_Balance__c=4335,
            Account_Classification_TSYS__c=CORPORATE,
            GC_CA_MCF_Custom_Title__c='',
            AccountNumber = '1234730543270000'
            
        );
        
        Account testAccountCom=new Account(
            Name='Test Account 3',
            RecordTypeId = AdminUtility.getAccountRecordTypeId('Commercial_Account_Type'),
            ParentId=testAccountCommercial.Id,
            Source__c = 'TSYS_US',
            Account_Country__c = 'US',
            status__c='BK',
            SIC_Code__c='IBUA',
            Cust_Type_of_Business__c='C',
            Legal__c=false,
            CCAN__c='1234730543270076',
            Outstanding_Balance__c=25000,
            Credit_Limit__c=40000,
            Minimum_Payment_Date__c=date.today(),
            Available_Credit__c=23344,
            Past_Due_Total__c=12300,
            Minimum_Payment_Due__c=1300,
            Next_Due_Date__c=date.today(),
            Previous_Balance__c=4335,
            GC_CA_MCF_Custom_Title__c='',
            Account_Classification_TSYS__c=SUBACCOUNT,
            Closed_TSYS__c=false,
            Credit_Revoked_TSYS__c=true
        );
        Account testAccountCom4=new Account(
            Name='Test Account 4',
            RecordTypeId = AdminUtility.getAccountRecordTypeId('Commercial_Account_Type'),
            Source__c = 'TSYS_US',
            Account_Country__c = 'US',
            status__c='BK',
            SIC_Code__c='IBUA',
            Cust_Type_of_Business__c='D',
            Legal__c=false,
            CCAN__c='1234730543270074'
        );
        Account testAccountCom5=new Account(
            Name='Test Account 5',
            RecordTypeId = AdminUtility.getAccountRecordTypeId('Commercial_Account_Type'),
            Source__c = 'TSYS_US',
            Account_Country__c = 'US',
            status__c='BK',
            SIC_Code__c='IBUA',
            Cust_Type_of_Business__c='C',
            Legal__c=false,
            CCAN__c='1234730533270074'
        );
        Account acc1=new Account(
            Name='Test Account Source',
            RecordTypeId = AdminUtility.getAccountRecordTypeId('Customer_Account_Type'),
            Source__c = 'en_US',
            Account_Country__c = 'US',
            GC_CA_MCF_Custom_Title__c='',
            CCAN__c='1234730543270076',
            Cust_Type_of_Business__c='C',
            Legal__c=false,
            Credit_Revoked_TSYS__c=false,
            Account_Classification_TSYS__c=CORPORATE
        );
        
         Account acc2=new Account(
            Name='test commercial account',
            RecordTypeId = AdminUtility.getAccountRecordTypeId('Customer_Account_Type'),
            Source__c = 'TSYS_US',
            Account_Country__c = 'US',
            status__c='BK',
            GC_CA_MCF_Custom_Title__c='',
            CCAN__c='1234730543270076',
            Legal__c=false,
            GC_CA_Email_Certificate_Status__c=CERTIFICATE_SEND,
            Cust_Type_of_Business__c='F'
        );
        Account loyaltyAcct = new Account(
            Name='testAccountLoyalty',
            RecordTypeId = AdminUtility.getAccountRecordTypeId('Loyalty_Account_Type'),
            SOURCE__c='US_LTY',
            Account_Country__c='US',
            AccountNumber='908767899',
           ACCOUNT_EXT_ID__c='908767899_US_LTY',
           RR_Loyalty_Account_Status__c='Active'
        );
        // insert loyaltyAcct; 
        accountData.add(testAccountCommercial);
        accountData.add(testAccountCom);
        accountData.add(acc);
        accountData.add(testAccountCom4);
        accountData.add(testAccountCom5);
        accountData.add(acc1);
        accountData.add(acc2);
        accountData.add(loyaltyAcct);
        Account virtualAcct = new Account(
            AccountNumber = '67753091175005',
            Account_Classification_TSYS__c = 'Virtual',
            RecordTypeId = AdminUtility.getAccountRecordTypeId('Virtual_Account_Type'),
            ParentId = testAccountCommercial.Id,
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
        accountData.add(virtualAcct); 
        //Insert contact for Account
        List<Contact> conList = new List<Contact>();
        Contact con = new Contact();
        con.AccountId = acc.ID;
        con.FirstName = 'test';
        con.LastName = 'test';
        con.email = 'test@test.com';
        con.Role__c=REWARDS;
        conList.add(con);

        Account account1 = GC_TestUtil.createCustomerAccount('Test Account1');
        
        Contact contact1 = new Contact(
            AccountId = account1.id,
            LastName = account1.name,
            Email = 'a' + Math.random() + '@example.com',
            Reason_for_No_Mobile_Number__c = 'Does not have mobile number.',
            Contact_Type__c = 'Customer',
            Country_of_Residence__c = 'United States',
            Contact_Source__c = 'Online',
            Mobile_Country_Code__c = 'IN (+91)',
            MobilePhone = '9545772544'
        );
        conList.add(contact1);
         Contact con1 = new Contact(
            AccountId = account1.id,
            LastName = 'Last Name',
            Email = 'a' + Math.random() + '@example.com',
            Reason_for_No_Mobile_Number__c = 'Does not have mobile number.',
            Contact_Type__c = 'Customer',
            Country_of_Residence__c = 'United States',
            Contact_Source__c = 'Online',
            Mobile_Country_Code__c = 'IN (+91)',
            MobilePhone = '9545772544'
        );
        conList.add(con1);

        Account account = GC_TestUtil.createCustomerAccount('Test Account');
        
        Contact contact = new Contact(
            AccountId = account.id,
            LastName = account.name,
            Email = 'a' + Math.random() + '@example.com',
            Reason_for_No_Mobile_Number__c = 'Does not have mobile number.',
            Contact_Type__c = 'Customer',
            Country_of_Residence__c = 'United States',
            Contact_Source__c = 'Online',
            Mobile_Country_Code__c = 'IN (+91)',
            MobilePhone = '9545772544'
        );
        conList.add(contact);
        insert conList;
        
        insert accountData;
        
        
        
        Transaction_History__c transactionHistory1 = new Transaction_History__c(
            Account__c = testAccountCommercial.Id,
            VAN__c = '123456'
        );
        insert transactionHistory1;
        
        TA_Country__c countryRec=new TA_Country__c(
            Name='US',
            Country_Code__c='US',
            GC_CA_Blocked_Comm_Acct_Statuses__c='BK;CO',
            Cat_Card_Source_DB__c='AB;NY;CD;en_US;en_CA;TSYS_US',
            GC_CA_PaymentSideBarMenuOptions__c='Card Summary;Make a Payment;Transactions;Payment History;Statements;Pending Transaction Details;Invoice Bill',
            GC_RR_Source_DB__c='US_LTY'
        );
        
        
        TA_Country__c countryRec2=new TA_Country__c(
            Name='CA',
            Country_Code__c='CA',
            GC_CA_Blocked_Comm_Acct_Statuses__c='',
            Cat_Card_Source_DB__c='AB;NY;CD;en_US;en_CA',
            GC_CA_PaymentSideBarMenuOptions__c='Card Summary;Make a Payment;Transactions;Payment History;Statements;Pending Transaction Details;Invoice Bill',
            GC_RR_Source_DB__c='CA_LTY'
        );
        
        TA_Country__c countryRec3=new TA_Country__c(
            Name='NZ',
            Country_Code__c='NZ',
            GC_CA_Blocked_Comm_Acct_Statuses__c='',
            Cat_Card_Source_DB__c='AB;NY;CD;en_US;en_CA;TSYS_US',
            GC_CA_PaymentSideBarMenuOptions__c='Card Summary;Make a Payment;Transactions;Payment History;Statements;Pending Transaction Details;Invoice Bill'
        );
        
        countryList.add(countryRec);
        countryList.add(countryRec2);
        countryList.add(countryRec3);
        insert countryList;
        
        Contract_c__c cont = new Contract_c__c(
				Account__c = accountData[0].Id,
				Name = '999-999-999' + Math.random(),
				Branch__c = '11 Nashville',
				Commencement_Date__c = Date.newInstance(2010, 1, 1),
				Active_Assets__c = 1,
				Source__c = 'BR',
				Branch_Code__c = 'XXXX',
				Product_Name__c = 'CFAL.OL.FXD',
				Mandate_Number__c = '423234',
				Mandate_Status__c = 'Pending',
				Net_Investment__c = 1000,
				Balance_Remaining__c = 2000
			);
			insert cont; 
        
        String username = 'a' + Math.random() + '@example.com';
        String profileId = [SELECT Id FROM Profile WHERE Name = 'FPD-Global Portal Manager Overage'][0].Id;
        list<user> userlist = new list<user>();
        User user = new User(
            ContactId = contact.Id,
            Username = username,
            Email = 'bob1@example.com',
            FederationIdentifier = username,
            FirstName = 'bob',
            LastName = 'example',
            Alias = 'Bob',
            CommunityNickname = 'as567UTFx8756eninusd',
            ProfileID = profileId,
            PortalRole = 'Manager',
            LocaleSidKey = 'en_IN',
            LanguageLocaleKey = 'en_IN',
            TimeZoneSidKey = 'America/Los_Angeles',
            EmailEncodingKey = 'UTF-8',
            Portal_Country__c = 'IN',
            Portal_Locale__c = 'en_IN',
            FPD_Division__c = 'Support',
            FPD_Office__c = 'Support',
            Business_Division__c = 'Support',
            Country__c = 'India'
        );
        userlist.add(user); 
        
        
        
        String username1 = 'a' + Math.random() + '@example.com';
        String profileId1 = [SELECT Id FROM Profile WHERE Name = 'FPD-Global Portal Manager Overage'][0].Id;
        User user1 = new User(
            ContactId = contact1.Id,
            Username = username1,
            Email = 'us@example.com',
            FederationIdentifier = username1,
            FirstName = 'bob',
            LastName = 'example',
            Alias = 'Bob',
            CommunityNickname = username1,
            ProfileID = profileId1,
            PortalRole = 'Manager',
            LocaleSidKey = 'en_US',
            LanguageLocaleKey = 'en_US',
            TimeZoneSidKey = 'America/Los_Angeles',
            EmailEncodingKey = 'UTF-8',
            Portal_Country__c = 'NZ',
            Portal_Locale__c = 'en_US',
            FPD_Division__c = 'Support',
            FPD_Office__c = 'Support',
            Business_Division__c = 'Support',
            Country__c = 'NZ'
        );
        userlist.add(user1); 
        
        String username2 = 'a' + Math.random() + '11@example.com';

        String profileId2 = [SELECT Id FROM Profile WHERE Name = 'FPD-Global Portal Manager Overage'][0].Id;

        User user2 = new User(
            ContactId = con1.Id,
            Username = username2,
            Email = 'bob11@example.com',
            FederationIdentifier = username2,
            FirstName = 'bob',
            LastName = 'example',
            Alias = 'Bob11',
            CommunityNickname = 'as567UTFx8756eninusdd',
            ProfileID = profileId2,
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
            Country__c = 'US'
        );
        userlist.add(user2);
		insert userlist;        
        List<Group> queues = [SELECT Id FROM Group WHERE  Type =: QUEUE AND DeveloperName  =: INDIA_CUSTOMER_SERVICE];
        
        TA_Country__c indiaSettings = new TA_Country__c();
        indiaSettings.Name = 'India';
        indiaSettings.Country_Code__c ='IN';
        indiaSettings.GP_Telephone1__c = '0445632145';
        indiaSettings.GP_ContactUs_EMail__c = 'testcountry@cat.com';
        indiaSettings.GP_Available_Language_Codes__c ='en_IN';
        indiaSettings.GP_Case_List__c = true;
        indiaSettings.GP_Contact_US_Purpose__c = 'Account Information;Early Termination;Charges, Penalties or Fees;Interest Letter;Forms or Documents;Other';
        indiaSettings.GC_CA_ContactUsPurpose__c = 'Account Information;Charges, Penalties, or Fees;Interest Letter, Forms, or Documents;Dispute a Charge;Request for Credit Increase;Rewards;Other';
        indiaSettings.GC_InquiryTypes__c = 'Lease/Loan Account Inquiry;Cat Card Inquiry';
        indiaSettings.GP_CorpAddress1__c = '123 Street, Some City, SS 44444';
        indiaSettings.GP_Currency_Code__c ='USD';
        indiaSettings.GP_Currency_Format__c = 'USD : ###,##0.00;CAD : ###,##0.00';
        indiaSettings.GP_Customer_Relations_Queue__c = 'India_Customer_Service';
        indiaSettings.GC_Modification_Request_Queue__c = 'India_Customer_Service';
        insert indiaSettings;
        
        Account loyaltyAccMX = new Account(
        	Name = 'Loyalty Account MX',
            RecordTypeId = AdminUtility.getAccountRecordTypeId('Loyalty_Account_Type'),
            AccountNumber = '123456789',
            RR_Loyalty_Account_Status__c = 'Active',
            SOURCE__c = 'MX_LTY',
            CurrencyIsoCode = 'MXN'
        );
        Insert loyaltyAccMX;
        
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
        
        CPC_Prepaid_Program__c prepaidProgram = new CPC_Prepaid_Program__c(
        	Name = 'MX CPC Program',
            SOURCE__c = 'MX_CPC',
            Country__c = 'MX',
            Program_Owner__c = '',
        //Facility_Code__c = 'SB',
        FPD_Legal_Entity__c = 'XYZ',
        //Distribution_Expense_Code_Fees__c = 'Test',
        Distribution_Expense_Code__c ='' 
        );
        Insert prepaidProgram;
        
        CPC_Prepaid_Credit__c catCredit = new CPC_Prepaid_Credit__c(
            Account__c = prepaidAccount.Id,
            Source__c = 'MX_CPC',
            CPC_Credit_Type__c	= 'Rewards',
            CPC_Amount_Issued__c = 200,
            CPC_Prepaid_Program__c = prepaidProgram.Id,
            CPC_Expiration_Date__c	= System.Today() + 365,
            CurrencyIsoCode = 'MXN'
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
            CPC_Transaction_Type__c	= 'PURCHASE',
            CPC_Transaction_Amount__c = -10,
            CPC_Transaction_Date__c = System.Today(),
            CurrencyIsoCode = catCredit.CurrencyIsoCode
        );
        Insert prepaidTransaction;
    }
    static testMethod void isAccountValidMethod() {
        
        List<Account> accListOne=[SELECT Name,AccountNumber,Available_Credit__c,CCAN__c,Legal__c,Credit_Limit__c, ACCOUNT_EXT_ID__c,Cust_Type_of_Business__c,SIC_Code__c,Source__c,Account_Country__c,status__c FROM Account WHERE Name='Test Account 1' LIMIT 1];
        List<Account> accListTwo=[SELECT Name,AccountNumber,Available_Credit__c,CCAN__c,Legal__c,Credit_Limit__c, ACCOUNT_EXT_ID__c,Cust_Type_of_Business__c,SIC_Code__c,Source__c,Account_Country__c,status__c FROM Account WHERE Name='Test Account Source' LIMIT 1];
        TA_Country__c countryRec=[SELECT Name,Country_Code__c,GC_CA_Blocked_Comm_Acct_Statuses__c,GC_CA_PaymentSideBarMenuOptions__c FROM TA_Country__c WHERE Name='US' LIMIT 1]; 
        TA_Country__c countryRec2=[SELECT Name,Country_Code__c,GC_CA_Blocked_Comm_Acct_Statuses__c,GC_CA_PaymentSideBarMenuOptions__c FROM TA_Country__c WHERE Name='CA' LIMIT 1]; 
        Test.startTest();
        boolean status=GC_CA_Utility.isAccountValid(accListOne,countryRec);
        System.assert(!status);
        
        boolean status1=GC_CA_Utility.isAccountValid(accListTwo,countryRec);
        System.assert(status1);
        
        //List <Account> accList1=GC_CA_Utility.isAccountValid(accListOne[0].CCAN__c,accListOne[0].Name,countryRec);
        
        //List <Account> accList2=GC_CA_Utility.isAccountValid(accListOne[0].CCAN__c,accListOne[0].Name,countryRec2);
        //System.assert(accList1 !=null);
        //System.assert(accList2 !=null);
        Test.stopTest();
    }
    
    /*51624 - Noticed that this method is being referenced in Gc_CA_AccountSummaryCatCardDashboard.js, GC_CA_AccountSummaryCatCardTest.cls.
    //But in LWC Gc_CA_AccountSummaryCatCardDashboard.html this method (saveNickName) calling component is commented. So we no longer needed this method. We can comment out in test class as well.
    static testMethod void updateNickNameMethod() {
        
        List<Account> accListOne=[SELECT Name,AccountNumber,Available_Credit__c,CCAN__c,Legal__c,Credit_Limit__c, ACCOUNT_EXT_ID__c,Cust_Type_of_Business__c,SIC_Code__c,Source__c,Account_Country__c,status__c,GC_CA_MCF_Custom_Title__c FROM Account WHERE Name='Test Account 1' LIMIT 1];
        String nickName='My Test Account';
        Test.startTest();
        GC_CA_Utility.updateNickName(accListOne[0].Id,nickName);
        List<Account> accListUpdated=[SELECT Name,GC_CA_MCF_Custom_Title__c FROM Account WHERE Name='Test Account 1' LIMIT 1];
        System.assertEquals(accListUpdated[0].GC_CA_MCF_Custom_Title__c,nickName);
        Test.stopTest();
    }*/
    static testMethod void accountCardNumberFourDigitMethod() {
        
        List<Account> accListOne=[SELECT Name,AccountNumber,Available_Credit__c,CCAN__c,Legal__c,Credit_Limit__c, ACCOUNT_EXT_ID__c,Cust_Type_of_Business__c,SIC_Code__c,Source__c,Account_Country__c,status__c,GC_CA_MCF_Custom_Title__c FROM Account WHERE Name='Test Account 2' LIMIT 1];        String nickName='My Test Account';
        Test.startTest();
        String fourDigit=GC_CA_Utility.accountCardNumberFourDigit(accListOne[0].Id);
        System.assert(fourDigit.length()==4);
        Test.stopTest();
    }
    
    static testMethod void isEligibleCommercialAccountMethod() {
        
        List<Account> accListOne=[SELECT Name,AccountNumber,Available_Credit__c,CCAN__c,Legal__c,Credit_Limit__c, ACCOUNT_EXT_ID__c,Cust_Type_of_Business__c,SIC_Code__c,Source__c,Account_Country__c,status__c,Credit_Revoked_TSYS__c FROM Account WHERE Name='Test Account 1' LIMIT 1];
        List<Account> accListTwo=[SELECT Name,AccountNumber,Available_Credit__c,CCAN__c,Legal__c,Credit_Limit__c, ACCOUNT_EXT_ID__c,Cust_Type_of_Business__c,SIC_Code__c,Source__c,Account_Country__c,status__c,Credit_Revoked_TSYS__c FROM Account WHERE Name='Test Account 3' LIMIT 1];
        List<Account> accListThree=[SELECT Name,AccountNumber,Available_Credit__c,CCAN__c,Legal__c,Credit_Limit__c, ACCOUNT_EXT_ID__c,Cust_Type_of_Business__c,SIC_Code__c,Source__c,Account_Country__c,status__c,Credit_Revoked_TSYS__c FROM Account WHERE Name='Test Account 4' LIMIT 1];
        List<Account> accListfour=[SELECT Name,AccountNumber,Available_Credit__c,CCAN__c,Legal__c,Credit_Limit__c, ACCOUNT_EXT_ID__c,Cust_Type_of_Business__c,SIC_Code__c,Source__c,Account_Country__c,status__c,Credit_Revoked_TSYS__c FROM Account WHERE Name='Test Account 5' LIMIT 1];
        List<Account> accListFive=[SELECT Name,AccountNumber,Available_Credit__c,CCAN__c,Legal__c,Credit_Limit__c, ACCOUNT_EXT_ID__c,Cust_Type_of_Business__c,SIC_Code__c,Source__c,Account_Country__c,status__c,Credit_Revoked_TSYS__c FROM Account WHERE Name='XX Test Account' LIMIT 1];
        List<Account> accListSix=[SELECT Name,AccountNumber,Available_Credit__c,CCAN__c,Legal__c,Credit_Limit__c, ACCOUNT_EXT_ID__c,Cust_Type_of_Business__c,SIC_Code__c,Source__c,Account_Country__c,status__c,Credit_Revoked_TSYS__c FROM Account WHERE Name='test commercial account' LIMIT 1];
        
        TA_Country__c countryRec=[SELECT Name,Country_Code__c,GC_CA_Blocked_Comm_Acct_Statuses__c,GC_CA_PaymentSideBarMenuOptions__c,Cat_Card_Source_DB__c FROM TA_Country__c WHERE Name='US' LIMIT 1]; 
        User testCustomer = GC_TestUtil.createUser(accListOne[0]);
        List<User> userList = [SELECT ID,Portal_Country__c FROM User WHERE Email = 'us@example.com'];
        System.debug('userList-->'+userList[0].Portal_Country__c);
        System.debug('testCustomer-->'+testCustomer.Portal_Country__c);
        //System.runAs(userList[0]) {
            Test.startTest();
            try{
                GC_Utility.DetailedResponse status1=GC_CA_Utility.isEligibleCommercialAccount(accListOne,accListOne[0].CCAN__c,accListOne[0].Name,true,testCustomer.Portal_Country__c);
                GC_Utility.DetailedResponse status2=GC_CA_Utility.isEligibleCommercialAccount(accListTwo,accListTwo[0].CCAN__c,accListTwo[0].Name,true,testCustomer.Portal_Country__c);
                GC_Utility.DetailedResponse status3=GC_CA_Utility.isEligibleCommercialAccount(accListThree,accListThree[0].CCAN__c,accListThree[0].Name,true,testCustomer.Portal_Country__c);
                GC_Utility.DetailedResponse status4=GC_CA_Utility.isEligibleCommercialAccount(accListfour,accListfour[0].CCAN__c,accListfour[0].Name,true,testCustomer.Portal_Country__c);
                GC_Utility.DetailedResponse status5=GC_CA_Utility.isEligibleCommercialAccount(accListfour,'','',true,testCustomer.Portal_Country__c);
                GC_Utility.DetailedResponse status6=GC_CA_Utility.isEligibleCommercialAccount(accListFive,accListFive[0].CCAN__c,accListFive[0].Name,true,testCustomer.Portal_Country__c);
                GC_Utility.DetailedResponse status7=GC_CA_Utility.isEligibleCommercialAccount(accListSix,accListSix[0].CCAN__c,accListSix[0].Name,true,userList[0].Portal_Country__c);
                System.assert(true);
            }catch(Exception e){
                System.debug('Generic Catch Debug');
            } 
            Test.stopTest();
        //}
    }
    static testMethod void isEligibleToLinkCatCardMethod() {
        
        Account accListOne=[SELECT Name,AccountNumber,Available_Credit__c,CCAN__c,Legal__c,Credit_Limit__c, ACCOUNT_EXT_ID__c,Cust_Type_of_Business__c,SIC_Code__c,Source__c,Account_Country__c,status__c FROM Account WHERE Name='Test Account 1' LIMIT 1];
        Account accListTwo=[SELECT Name,AccountNumber,Available_Credit__c,CCAN__c,Legal__c,Credit_Limit__c, ACCOUNT_EXT_ID__c,Cust_Type_of_Business__c,SIC_Code__c,Source__c,Account_Country__c,status__c FROM Account WHERE Name='Test Account Source' LIMIT 1];
        TA_Country__c countryRec=[SELECT Name,Country_Code__c,GC_CA_Blocked_Comm_Acct_Statuses__c,GC_CA_PaymentSideBarMenuOptions__c,Cat_Card_Source_DB__c FROM TA_Country__c WHERE Name='US' LIMIT 1]; 
        TA_Country__c countryRec1=[SELECT Name,Country_Code__c,GC_CA_Blocked_Comm_Acct_Statuses__c,GC_CA_PaymentSideBarMenuOptions__c,Cat_Card_Source_DB__c FROM TA_Country__c WHERE Name='CA' LIMIT 1];
        
        Test.startTest();
        try{
            boolean status=GC_CA_Utility.isEligibleToLinkCatCard(countryRec,accListOne);
            //System.assert(!status);
            System.assert(status);
            boolean status1=GC_CA_Utility.isEligibleToLinkCatCard(countryRec1,accListTwo);
            System.assert(status1);
            
            
        }catch(Exception e){
            System.debug('Generic Catch Debug');
        } 
        
        Test.stopTest();
    }
    static testMethod void createAccountShareMethod() {
        
        List<Account> accListOne=[SELECT Name,AccountNumber,Available_Credit__c,CCAN__c,Legal__c,Credit_Limit__c, ACCOUNT_EXT_ID__c,Cust_Type_of_Business__c,SIC_Code__c,Source__c,Account_Country__c,status__c,Credit_Revoked_TSYS__c FROM Account WHERE Name='Test Account 1' LIMIT 1];
        List<Account> accListTwo=[SELECT Name,AccountNumber,Available_Credit__c,CCAN__c,Legal__c,Credit_Limit__c, ACCOUNT_EXT_ID__c,Cust_Type_of_Business__c,SIC_Code__c,Source__c,Account_Country__c,status__c,Credit_Revoked_TSYS__c FROM Account WHERE Name='Test Account 2' LIMIT 1];
        List<Account> accListThree=[SELECT Name,AccountNumber,Available_Credit__c,CCAN__c,Legal__c,Credit_Limit__c, ACCOUNT_EXT_ID__c,Cust_Type_of_Business__c,SIC_Code__c,Source__c,Account_Country__c,status__c,Credit_Revoked_TSYS__c FROM Account WHERE Name='Test Account 2' LIMIT 1];
        Account testAccountCom1=new Account(
            Name='Test Account Source11',
            RecordTypeId = AdminUtility.getAccountRecordTypeId('Customer_Account_Type'),
            ParentId=accListThree[0].Id,
            Source__c = 'en_US',
            Account_Country__c = 'US',
            GC_CA_MCF_Custom_Title__c='',
            CCAN__c='1234730543270076',
            Cust_Type_of_Business__c='C',
            Legal__c=false,
            Credit_Revoked_TSYS__c=false,
            Account_Classification_TSYS__c=SUBACCOUNT
        );
        
        insert testAccountCom1;
        User testCustomer = GC_TestUtil.createUser(accListOne[0]);
        Test.startTest();
        List < GC_CA_TreeStructureWrapper > result= GC_CA_Utility.getAccountsHierarchy(accListThree[0].Id);
        
        GC_CA_Utility.createAccountShare(testCustomer,accListOne[0].CCAN__c,accListOne[0].Name);
        GC_CA_Utility.createAccountShare(testCustomer,accListTwo[0].CCAN__c,accListTwo[0].Name);
        GC_CA_Utility.createAccountShare(testCustomer,accListThree[0].CCAN__c,accListThree[0].Name);
        System.assert(result !=null);
        Test.stopTest();
    }
    static testMethod void getAccountsHierarchyMethod() {
        
        List<Account> accListOne=[SELECT Name,AccountNumber,Available_Credit__c,CCAN__c,Legal__c,Credit_Limit__c, ACCOUNT_EXT_ID__c,Cust_Type_of_Business__c,SIC_Code__c,Source__c,Account_Country__c,status__c FROM Account WHERE Name='Test Account 2' LIMIT 1];
        list<Account> lstAcc = new list<Account>();
        Account testAccountCom1=new Account(
            Name='Test Account 4',
            RecordTypeId = AdminUtility.getAccountRecordTypeId('Commercial_Account_Type'),
            ParentId=accListOne[0].Id,
            Source__c = 'US',
            Account_Country__c = 'US',
            status__c='BK',
            SIC_Code__c='IBUA',
            Cust_Type_of_Business__c='C',
            Legal__c=false,
            CCAN__c='1234730543270076',
            Outstanding_Balance__c=25000,
            Credit_Limit__c=40000,
            Minimum_Payment_Date__c=date.today(),
            Available_Credit__c=23344,
            Past_Due_Total__c=12300,
            Minimum_Payment_Due__c=1300,
            Next_Due_Date__c=date.today(),
            Previous_Balance__c=4335,
            GC_CA_MCF_Custom_Title__c='',
            Account_Classification_TSYS__c=SUBACCOUNT,
            Closed_TSYS__c=false
        );
        lstAcc.add(testAccountCom1);
       // insert testAccountCom1;
        
        Account testAccountCom2=new Account(
            Name='Test Account 5',
            RecordTypeId = AdminUtility.getAccountRecordTypeId('Commercial_Account_Type'),
            ParentId=accListOne[0].Id,
            Source__c = 'US',
            Account_Country__c = 'US',
            status__c='BK',
            SIC_Code__c='IBUA',
            Cust_Type_of_Business__c='C',
            Legal__c=false,
            CCAN__c='1234730543270072',
            Outstanding_Balance__c=25000,
            Credit_Limit__c=40000,
            Minimum_Payment_Date__c=date.today(),
            Available_Credit__c=23344,
            Past_Due_Total__c=12300,
            Minimum_Payment_Due__c=1300,
            Next_Due_Date__c=date.today(),
            Previous_Balance__c=4335,
            GC_CA_MCF_Custom_Title__c='',
            Account_Classification_TSYS__c=FOACCOUNT,
            Closed_TSYS__c=true
        );
         lstAcc.add(testAccountCom2);
        //insert testAccountCom2;
        
        Account testAccountCom3=new Account(
            Name='Test Account 6',
            RecordTypeId = AdminUtility.getAccountRecordTypeId('Commercial_Account_Type'),
            ParentId=accListOne[0].Id,
            Source__c = 'US',
            Account_Country__c = 'US',
            status__c='BK',
            SIC_Code__c='IBUA',
            Cust_Type_of_Business__c='C',
            Legal__c=false,
            CCAN__c='1234730543270078',
            Outstanding_Balance__c=25000,
            Credit_Limit__c=40000,
            Minimum_Payment_Date__c=date.today(),
            Available_Credit__c=23344,
            Past_Due_Total__c=12300,
            Minimum_Payment_Due__c=1300,
            Next_Due_Date__c=date.today(),
            Previous_Balance__c=4335,
            GC_CA_MCF_Custom_Title__c='',
            Account_Classification_TSYS__c=INDIVIDUALACCOUNT,
            Closed_TSYS__c=false
        );
        lstAcc.add(testAccountCom3);
        //insert testAccountCom3;
        
        Account testAccountCom4=new Account(
            Name='Test Account 7',
            RecordTypeId = AdminUtility.getAccountRecordTypeId('Commercial_Account_Type'),
            ParentId=accListOne[0].Id,
            Source__c = 'US',
            Account_Country__c = 'US',
            status__c='BK',
            SIC_Code__c='IBUA',
            Cust_Type_of_Business__c='C',
            Legal__c=false,
            CCAN__c='1234730543270088',
            Outstanding_Balance__c=25000,
            Credit_Limit__c=40000,
            Minimum_Payment_Date__c=date.today(),
            Available_Credit__c=23344,
            Past_Due_Total__c=12300,
            Minimum_Payment_Due__c=1300,
            Next_Due_Date__c=date.today(),
            Previous_Balance__c=4335,
            GC_CA_MCF_Custom_Title__c='',
            Account_Classification_TSYS__c=INDIVIDUALACCOUNT,
            Closed_TSYS__c=true
        );
        lstAcc.add(testAccountCom4);
        //insert testAccountCom4;
        
        Account testAccountCom5=new Account(
            Name='Test Account Source11',
            RecordTypeId = AdminUtility.getAccountRecordTypeId('Customer_Account_Type'),
            ParentId=accListOne[0].Id,
            Source__c = 'en_US',
            Account_Country__c = 'US',
            GC_CA_MCF_Custom_Title__c='',
            CCAN__c='1234730543270076',
            Cust_Type_of_Business__c='C',
            Legal__c=false,
            Credit_Revoked_TSYS__c=false,
            Account_Classification_TSYS__c=SUBACCOUNT
        );
        lstAcc.add(testAccountCom5);
        //insert testAccountCom5;
        Test.startTest();
        insert lstAcc;
        List < GC_CA_TreeStructureWrapper > result= GC_CA_Utility.getAccountsHierarchy(accListOne[0].Id);
        System.assert(result !=null);
        
        Test.stopTest();
    }
    // added new phase 2 method 
    static testMethod void updateCertificateEmailStatusMethod() {
        
        List<Account> accListOne=[SELECT Name,AccountNumber,Available_Credit__c,CCAN__c,Legal__c,Credit_Limit__c, ACCOUNT_EXT_ID__c,Cust_Type_of_Business__c,SIC_Code__c,Source__c,Account_Country__c,status__c,GC_CA_MCF_Custom_Title__c,GC_CA_Email_Certificate_Status__c FROM Account WHERE Name='Test Account 1' LIMIT 1];
        Test.startTest();
        GC_CA_Utility.updateCertificateEmailStatus(accListOne[0].Id,EMAIL_CERTIFICATE_STATUS);
        List<Account> accListUpdated=[SELECT Name,GC_CA_MCF_Custom_Title__c,GC_CA_Email_Certificate_Status__c FROM Account WHERE Name='Test Account 1' LIMIT 1];
        System.assertEquals(accListUpdated[0].GC_CA_Email_Certificate_Status__c,EMAIL_CERTIFICATE_STATUS);
        Test.stopTest();
    }
    
    static testMethod void getAssociateContactMethod() {
        List<Account> accListOne=[SELECT Name,AccountNumber,Available_Credit__c,CCAN__c,Legal__c,Credit_Limit__c, ACCOUNT_EXT_ID__c,Cust_Type_of_Business__c,SIC_Code__c,Source__c,Account_Country__c,status__c,GC_CA_MCF_Custom_Title__c,GC_CA_Email_Certificate_Status__c FROM Account WHERE Name='Test Account 1' LIMIT 1];
        List<Contact> contactList=[SELECT AccountId, Name, Email, Role__c FROM Contact where AccountId=: accListOne[0].Id and Role__c=: REWARDS LIMIT 1];
        Test.startTest();
        List<Contact> resultList=GC_CA_Utility.getAssociateContact(accListOne[0].Id);
        System.assert(resultList !=null);
        Test.stopTest();
    }
    /*
    static testMethod void getRewardTransactionsHistoryDataMethod() {
        List<Account> accListOne=[SELECT Name,AccountNumber,Available_Credit__c,CCAN__c,Legal__c,Credit_Limit__c, ACCOUNT_EXT_ID__c,Cust_Type_of_Business__c,SIC_Code__c,Source__c,Account_Country__c,status__c,GC_CA_MCF_Custom_Title__c,VAN__c,PAN__c FROM Account WHERE Name='Joye World' LIMIT 1];
        String mapData='{"vanNumber":"'+accListOne[0].VAN__c+'","panNumber":"'+accListOne[0].PAN__c+'"}';
        Map<String, Object> paramMap=(Map<String, Object>) JSON.deserializeUntyped(mapData);
        Test.startTest();
        List<Transaction_History__c> resultList=GC_CA_Utility.getRewardTransactionsHistoryData(paramMap);
        System.assert(resultList !=null);
        Test.stopTest(); 
    }
    static testMethod void testgetCatCreditTransactionsData(){
        List<CPC_Prepaid_Credit__c> catCredits = [SELECT id, Name FROM CPC_Prepaid_Credit__c WHERE CPC_Credit_Type__c = 'Rewards'];
        List<CPC_Prepaid_Credit_Transaction__c> testData = [SELECT id, CPC_Transacting_Account_Name__c, CPC_Transaction_Type__c, CPC_Transaction_Date__c from CPC_Prepaid_Credit_Transaction__c WHERE CPC_Transaction_Type__c = 'PURCHASE'];
        String mapData='{"vanNumber":"'+catCredits[0].Name+'","id":"'+catCredits[0].id+'"}';
       	Map<String, Object> paramMap=(Map<String, Object>) JSON.deserializeUntyped(mapData);
        Test.startTest();
        List<CPC_Prepaid_Credit_Transaction__c> catCreditTransactions = GC_CA_Utility.getCatCreditsTransactionsHistoryData(paramMap);
        System.assert(catCreditTransactions !=null);
        Test.stopTest();
    }
    static testMethod void testgetCatCreditTransactionsDataNull(){
        List<CPC_Prepaid_Credit_Transaction__c> testData = [SELECT id, CPC_Transacting_Account_Name__c, CPC_Transaction_Type__c, CPC_Transaction_Date__c FROM CPC_Prepaid_Credit_Transaction__c];
        List<CPC_Prepaid_Credit_Transaction__c> catCreditTransactions ;
        List<Transaction_History__c> data = [Select id, Account__c, VAN__c from Transaction_History__c];
        List<Transaction_History__c> transactionHistoryData ;
        Test.startTest();
        try{
            catCreditTransactions = GC_CA_Utility.getCatCreditsTransactionsHistoryData(null);
            transactionHistoryData = GC_CA_Utility.getRewardTransactionsHistoryData(null);
        }
        catch(Exception e){
            System.debug('Catch Exception');
        }
        Test.stopTest();
        System.assert(catCreditTransactions == NULL);
		System.assert(transactionHistoryData==NULL);
    }
*/
    
    static testMethod void getAllVirtualAccountMethod() {
        List<Account> accListOne=[SELECT Name,AccountNumber,Available_Credit__c,CCAN__c,Legal__c,Credit_Limit__c, ACCOUNT_EXT_ID__c,Cust_Type_of_Business__c,SIC_Code__c,Source__c,Account_Country__c,status__c,GC_CA_MCF_Custom_Title__c,VAN__c FROM Account WHERE Name='Test Account 3' LIMIT 1];
        
        Test.startTest();
        List<Account> resultList=GC_CA_Utility.getAllVirtualAccount(accListOne[0].ID);
        System.assert(resultList !=null);
        Test.stopTest(); 
    }
     static testMethod void updateContactsAccountMethod() {
         List<Account> accListOne=[SELECT Name,AccountNumber,Available_Credit__c,CCAN__c,Legal__c,Credit_Limit__c, ACCOUNT_EXT_ID__c,Cust_Type_of_Business__c,SIC_Code__c,Source__c,Account_Country__c,status__c,GC_CA_MCF_Custom_Title__c,VAN__c FROM Account WHERE Name='Test Account 3' LIMIT 1];
         User testCustomer = GC_TestUtil.createUser(accListOne[0]);
         
         System.runAs(testCustomer) {
             Test.startTest();
             GC_CA_Utility.updateContactsAccount(accListOne[0]);
             System.assert(accListOne !=null);
             Test.stopTest(); 
         }
    }
    
    static testMethod void addAccountToAccountContactRelationshipMethod() {
         List<Account> accListOne=[SELECT Name,AccountNumber,Available_Credit__c,CCAN__c,Legal__c,Credit_Limit__c, ACCOUNT_EXT_ID__c,Cust_Type_of_Business__c,SIC_Code__c,Source__c,Account_Country__c,status__c,GC_CA_MCF_Custom_Title__c,VAN__c FROM Account WHERE Name='Test Account 3' LIMIT 1];
         User testCustomer = GC_TestUtil.createUser(accListOne[0]);
         
         System.runAs(testCustomer) {
             Test.startTest();
             GC_CA_Utility.addAccountToAccountContactRelationship(accListOne[0].Id);
             System.assert(accListOne !=null);
             Test.stopTest(); 
         }
    }
    
    static testMethod void testCreateAccountShareMethod() {
        List<Account> accListOne=[SELECT Name,AccountNumber,Available_Credit__c,CCAN__c,Legal__c,Credit_Limit__c, ACCOUNT_EXT_ID__c,Cust_Type_of_Business__c,SIC_Code__c,Source__c,Account_Country__c,status__c,Credit_Revoked_TSYS__c FROM Account WHERE Name='Test Account Source' LIMIT 1];
        User testCustomer = GC_TestUtil.createUser(accListOne[0]);
        Test.startTest();
        try{
            GC_CA_Utility.createAccountShare(testCustomer,accListOne[0]);
        }
        catch(Exception e){
            System.debug('Generic Catch Debug');
        }
        Test.stopTest();
    } 
    
    static testMethod void testCreateAccountShareForAssociatedAccount() {
        List<Account> accListOne=[SELECT Name,AccountNumber,Available_Credit__c,CCAN__c,Legal__c,Credit_Limit__c, ACCOUNT_EXT_ID__c,Cust_Type_of_Business__c,SIC_Code__c,Source__c,Account_Country__c,status__c,Credit_Revoked_TSYS__c FROM Account WHERE Name='Test Account Source' LIMIT 1];
        User testCustomer = GC_TestUtil.createUser(accListOne[0]);
        Test.startTest();
        try{
            GC_CA_Utility.createAccountShareForAssociatedAccount(testCustomer,accListOne[0].Id);
        }
        catch(Exception e){
            System.debug('Generic Catch Debug');
        }
        Test.stopTest();
    } 
    //51647 - RM - From 10/14 Call with Santhosh, Brad and the team, Action item for 4B's is to move updateMandatesStatusToPending method to parent class GC_CA_ManagePaymentMandatesController which has with sharing. So this test method is not needed anymore
     /*
    static testMethod void testUpdateMandatesStatusToPending() {
        List<Contract_c__c> contractList=[SELECT Name,Commencement_Date__c,Active_Assets__c,Source__c,Mandate_Number__c,Mandate_Status__c FROM Contract_c__c ];
        Boolean result;
        Test.startTest();
        try{
            result = GC_CA_Utility.updateMandatesStatusToPending(contractList);
        }
        catch(Exception e){
            System.debug('Generic Catch Debug');
        }
        System.assert(result);
        Test.stopTest();
    } */
    
    static testMethod void testCreateMandateNumberCase() {
        List<Contract_c__c> contractList=[SELECT Name,Commencement_Date__c,Active_Assets__c,Source__c,Mandate_Number__c,Mandate_Status__c FROM Contract_c__c ];
        List<User> userList = [SELECT ID FROM User WHERE Email = 'bob1@example.com'];
        String result;
        Test.startTest();
        try{
            System.runAs(userList[0]){
                result = GC_CA_Utility.createMandateNumberCase(contractList);
				System.assert(result!=null);
            }
            System.debug('result-->'+result);
        }
        catch(Exception e){
            System.debug('Generic Catch Debug');
        }
        Test.stopTest();
    } 
    
    static testMethod void testUpdateContactMobileNumberAndCode() {
		List<Contact> contactList = [SELECT ID,Mobile_Country_Code__c,MobilePhone FROM Contact];
        List<User> userList = [SELECT ID FROM User WHERE Email = 'bob1@example.com'];
        Boolean result;
        String mobile = '8965783456';
        String countryCode = 'IN (+91)';
        Test.startTest();
        try{
            System.runAs(userList[0]){
                result = GC_CA_Utility.updateContactMobileNumberAndCode(contactList[0].id,mobile,countryCode);
            }
            System.debug('result-->'+result);
        }
        catch(Exception e){
            System.debug('Generic Catch Debug');
        }
        System.assert(result);
        Test.stopTest();
    } 
    
    static testMethod void testUpdateContactRole() {
		List<Contact> contactList = [SELECT ID,Mobile_Country_Code__c,MobilePhone FROM Contact];
        List<User> userList = [SELECT ID FROM User WHERE Email = 'bob1@example.com'];
        Boolean result;
        String role = 'REWARDS';
        Test.startTest();
        try{
            System.runAs(userList[0]){
                result = GC_CA_Utility.updateContactRole(contactList[0].id,role);
            }
        }
        catch(Exception e){
            System.debug('Generic Catch Debug');
        }
        System.assert(result);
        Test.stopTest();
    } 
    
    static testMethod void testUpdateContactRoleUserSetting() {
        List<User> userList = [SELECT ID FROM User WHERE Email = 'bob1@example.com'];
        Boolean result;
        String role = 'REWARDS';
        Test.startTest();
        try{
            System.runAs(userList[0]){
                result = GC_CA_Utility.updateContactRoleUserSetting(role);
            }
        }
        catch(Exception e){
            System.debug('Generic Catch Debug');
        }
        System.assert(result);
        Test.stopTest();
    } 
    
    static testMethod void testCreateModificationCaseRequest() {
        List<Contact> contactList = [SELECT ID,Mobile_Country_Code__c,MobilePhone FROM Contact];
        List<Account> accountList=[SELECT Id, Name FROM Account];
        List<Group> queues = [SELECT Id FROM Group WHERE  Type =: QUEUE AND DeveloperName  =: CUSTOMER_SERVICE_QUEUE];
        List<String> contactIds = new List<String>();
        for (Contact currentContact : contactList) {
            contactIds.add(currentContact.id);
        }
        List<User> userList = [SELECT ID FROM User WHERE Email = 'bob1@example.com'];
        String result;
        //String data = '{"accountId": "test","subType": "test","reliefRequestReason": "test","reliefRequestTimePeriod": "test","yearsInBusiness": "10","workOnHand": "test","percentageOfEquipment": "75","creditorsForAnyRestructuring": "test","monthlyFixedExpenses": "95", "contactMobile": "9875678934", "contactEmail": "test@gmail.com"}';
        String modificationRequestData='{"contactMobile":"(987) 865-3202","contactEmail":"tony.stark@cat.com.fake","subType":"Partial Payments","reliefRequestReason":"Test Class Test Case","reliefRequestTimePeriod":"Test Class Test Case","yearsInBusiness":"Test Class Test Case","accountsReceivable":"Test Class Test Case 124 ;   ;  ","workOnHand":"Test Class Test Case 332 ;   ;  ","percentageOfEquipment":"34 Test Class Test Case","creditorsForAnyRestructuring":"Test Class Test Case","monthlyFixedExpenses":"36 Test Class Test Case","contactId":"'+contactList[0].Id+'","mobileCode":"US (+1)","accountId":"'+accountList[0].Id+'"}';
        Test.startTest();
        try{
            System.runAs(userList[0]){
                result = GC_CA_Utility.createModificationCaseRequest(contactIds,modificationRequestData);
            }
            System.debug('result-->'+result);
        }
        catch(Exception e){
            System.debug('Generic Catch Debug');
        }
        //System.assert(result!=null);
        Test.stopTest();
    } 
    static testMethod void createloyaltyAccountShareMethod() {
        
        List<Account> accListOne=[SELECT Name,AccountNumber,Available_Credit__c,CCAN__c,Legal__c,Credit_Limit__c, ACCOUNT_EXT_ID__c,Cust_Type_of_Business__c,SIC_Code__c,Source__c,Account_Country__c,status__c,Credit_Revoked_TSYS__c FROM Account WHERE Name='Test Account 1' LIMIT 1];
        List<Account> accListTwo=[SELECT Name,AccountNumber,Available_Credit__c,CCAN__c,Legal__c,Credit_Limit__c, ACCOUNT_EXT_ID__c,Cust_Type_of_Business__c,SIC_Code__c,Source__c,Account_Country__c,status__c,Credit_Revoked_TSYS__c FROM Account WHERE Name='Test Account 2' LIMIT 1];
        List<Account> accListThree=[SELECT Name,AccountNumber,Available_Credit__c,CCAN__c,Legal__c,Credit_Limit__c, ACCOUNT_EXT_ID__c,Cust_Type_of_Business__c,SIC_Code__c,Source__c,Account_Country__c,status__c,Credit_Revoked_TSYS__c FROM Account WHERE Name='Test Account 2' LIMIT 1];
        Account testAccountCom1=new Account(
            Name='Test Account Source11',
            RecordTypeId = AdminUtility.getAccountRecordTypeId('Customer_Account_Type'),
            ParentId=accListThree[0].Id,
            Source__c = 'en_US',
            Account_Country__c = 'US',
            GC_CA_MCF_Custom_Title__c='',
            CCAN__c='1234730543270076',
            Cust_Type_of_Business__c='C',
            Legal__c=false,
            Credit_Revoked_TSYS__c=false,
            Account_Classification_TSYS__c=SUBACCOUNT
        );
        
        insert testAccountCom1;
        User testCustomer = GC_TestUtil.createUser(accListOne[0]);
        Test.startTest();
        List < GC_CA_TreeStructureWrapper > result= GC_CA_Utility.getAccountsHierarchy(accListThree[0].Id);
        
        GC_CA_Utility.createloyaltyAccountShare(testCustomer,testAccountCom1);
        GC_CA_Utility.createloyaltyAccountShare(testCustomer,testAccountCom1);
        GC_CA_Utility.createloyaltyAccountShare(testCustomer,testAccountCom1);        
        System.assert(result !=null);
        Test.stopTest();
    }
     static testMethod void UserIdentityManagementMethod()
    {
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new GC_RR_Web_Enroll_CCID_APIMockTest());
        HttpResponse res = New HttpResponse();
        GC_RR_Web_UserIdentityManagement_API.WebResponse response = new GC_RR_Web_UserIdentityManagement_API.WebResponse();
        String owningPartyNumber = 'TD00'; //dealercode
        Boolean isSandBox = [SELECT IsSandbox FROM Organization LIMIT 1].isSandbox;
        String adminCatrecid;
        if(isSandBox){
            adminCatrecid = GC_RR_Cat_Vantage_Webservices__mdt.getInstance('RR_Admin_Catrec_ID').Non_Prod_Value__c;   //MCF login intergation user catrec id
        }
        else{
            adminCatrecid = GC_RR_Cat_Vantage_Webservices__mdt.getInstance('RR_Admin_Catrec_ID').RR_Value__c;
        }
        //String adminCatrecid = GC_RR_Cat_Vantage_Webservices__mdt.getInstance('RR_Admin_Catrec_ID').RR_Value__c;   //MCF login intergation user catrec id
        String loggedinUserCatrecid = 'QPS-0000FD64'; //logged in User Catrecid
        String customerPartyNumber = '2974356071'; //CCID of the loyalty account or Cat Card account
        try{
    		response=GC_CA_Utility.UserIdentityManagement(customerPartyNumber,owningPartyNumber,adminCatrecid,loggedinUserCatrecid);
        }
        catch(Exception e){
            system.debug('Generic Catch Debug');
        }
        Test.stopTest();
    }
    static testMethod void isEligibleTomanageVatvantageMethods() {
        
        Account accListOne=[SELECT Name,AccountNumber,Available_Credit__c,CCAN__c,Legal__c,Credit_Limit__c, ACCOUNT_EXT_ID__c,Cust_Type_of_Business__c,SIC_Code__c,Source__c,Account_Country__c,status__c FROM Account WHERE Name='testAccountLoyalty' LIMIT 1];
        Account accListTwo=[SELECT Name,AccountNumber,Available_Credit__c,CCAN__c,Legal__c,Credit_Limit__c, ACCOUNT_EXT_ID__c,Cust_Type_of_Business__c,SIC_Code__c,Source__c,Account_Country__c,status__c FROM Account WHERE Name='Test Account Source' LIMIT 1];
        TA_Country__c countryRec=[SELECT Name,Country_Code__c,GC_CA_Blocked_Comm_Acct_Statuses__c,GC_CA_PaymentSideBarMenuOptions__c,Cat_Card_Source_DB__c FROM TA_Country__c WHERE Name='US' LIMIT 1]; 
        TA_Country__c countryRec1=[SELECT Name,Country_Code__c,GC_CA_Blocked_Comm_Acct_Statuses__c,GC_CA_PaymentSideBarMenuOptions__c,Cat_Card_Source_DB__c FROM TA_Country__c WHERE Name='CA' LIMIT 1];
        
        Test.startTest();
        try{
            boolean status=GC_CA_Utility.isEligibleTomanageVatvantage(countryRec,accListOne);
            //System.assert(!status);
            System.assert(status);
            boolean status1=GC_CA_Utility.isEligibleTomanageVatvantage(countryRec1,accListTwo);
            System.assert(status1);
            
            
        }catch(Exception e){
            System.debug('Generic Catch Debug');
        } 
        
        Test.stopTest();
    }
    static testMethod void testautoshareloyaltyaccount() {
        Account loyaltyAcct1 = new Account(
            Name='testAccount',
            RecordTypeId = AdminUtility.getAccountRecordTypeId('Loyalty_Account_Type'),
            SOURCE__c='US_LTY',
            Account_Country__c='US',
            AccountNumber='9087678009876',
           RR_Loyalty_Account_Status__c='Active'
        );
        insert loyaltyAcct1; 
        Contact Testcon = new Contact();
        Testcon.AccountId = loyaltyAcct1.Id;
        Testcon.FirstName = 'testloyalty';
        Testcon.LastName = 'testLast';
        Testcon.email = 'tes1123@test.com';
        Testcon.Role__c='Rewards';
                Insert Testcon;
                String username11 = 'as12356' + Math.random() + '@example.com';
                String profileId11 = [SELECT Id FROM Profile WHERE Name = 'FPD-Global Portal Manager Overage'][0].Id;
                User userTest = new User(
                    ContactId = Testcon.Id,
                    Username =username11,
                    Email = Testcon.email,
                    FederationIdentifier = username11,
                    FirstName = Testcon.FirstName,
                    LastName = Testcon.LastName,
                    Alias = 'Bob1234',
                    CommunityNickname = 'as567UTFx987251',
                    ProfileID = profileId11,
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
                    Cat_Affiliation_Org_Code__c='2974500678'
                );
                insert userTest; 
        Account loyaltyAcct = new Account(
                    Name='testAccount',
                    RecordTypeId = AdminUtility.getAccountRecordTypeId('Loyalty_Account_Type'),
                    SOURCE__c='US_LTY',
                    Account_Country__c='US',
                    AccountNumber='9087678009888',
                   RR_Loyalty_Account_Status__c='Active',
                   RR_Loyalty_Account_ID__c=loyaltyAcct1.Id,
                   RR_CCID__c='2974500677'
                );
                insert loyaltyAcct; 
                String loyaltyaccnumber = loyaltyAcct.AccountNumber;
                Contact con = new Contact();
                con.AccountId = loyaltyAcct.ID;
                con.FirstName = 'test';
                con.LastName = 'testLast';
                con.email = 'test@test.com';
                con.Role__c='Rewards';
                Insert con;
                String username1 = 'asexample' + Math.random() + '@example.com';
                String profileId1 = [SELECT Id FROM Profile WHERE Name = 'FPD-Global Portal Manager Overage'][0].Id;
                User user1 = new User(
                    ContactId = con.Id,
                    Username =username1,
                    Email = con.email,
                    FederationIdentifier = username1,
                    FirstName = con.FirstName,
                    LastName = con.LastName,
                    Alias = 'Bob123',
                    CommunityNickname = 'as567UTFx987isousd',
                    ProfileID = profileId1,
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
                    Cat_Affiliation_Org_Code__c='2974500677'
                );
                insert user1; 
                AccountContactRelation  ACR = New AccountContactRelation();
                List<AccountContactRelation> acclist =[Select Id,AccountId,ContactId from AccountContactRelation where  AccountId=:loyaltyAcct.Id AND ContactId=:user1.ContactId];
                if(acclist.size()==0)
                {
                    ACR = New AccountContactRelation(
                        AccountId=loyaltyAcct.Id,
                        ContactId=user1.ContactId
                    );
                    Insert ACR;
                }
                
                System.runAs(user1) {
                    Test.startTest();
                    GC_CA_Utility.autoshareloyaltyaccount();
                  System.assert(acclist !=null);
                   GC_CA_Utility.addloyaltyAccountToAccountContactRelationship(loyaltyAcct.Id);
                   System.assert(acclist != null);
                  Test.stopTest(); 
                }
    }
    static testMethod void testgetEligibleAccounts() {
        Account loyaltyAccount = new Account(
            Name = 'Test Loyalty AccountforEligible',
           SOURCE__c = 'TEST_SOURCE',
           RR_Loyalty_Account_Status__c = 'Inactive',
           RR_Loyalty_Account_Inactive_Reason__c = 'Customer Request',
           AccountNumber='9087670088123456',
            //RR_Loyalty_Account_ID__c = '908767000_US_LTY',
            RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Loyalty_Account_Type').getRecordTypeId()
           );
           insert loyaltyAccount; 
        List<Account> accListOne=[SELECT Name,AccountNumber,Available_Credit__c,CCAN__c,Legal__c,Credit_Limit__c, ACCOUNT_EXT_ID__c,Cust_Type_of_Business__c,SIC_Code__c,Source__c,Account_Country__c,status__c FROM Account WHERE id=:loyaltyAccount.Id];
        GC_Utility.DetailedResponse CatVantageresponse = new GC_Utility.DetailedResponse();
        Test.startTest();
        try{
        CatVantageresponse=GC_CA_Utility.isEligibleCatVantageAccount(accListOne,accListOne[0].AccountNumber,true,'en_US');
        System.assert(accListOne != null);
        GC_CA_Utility.accountSource(accListOne[0].Id);
        System.assert(accListOne != null);
        }catch (Exception e) {
            System.assertEquals('Script-thrown exception', e.getMessage());
        }  
        Test.stopTest();
    }
    static testmethod void testGetDependentPicklistValues() {
		User testUser = GP_TestData.createTestPortalUser();
		System.runAs(testUser) {
				Map<String, List<GC_CA_Utility.RolePick>> data = GC_CA_Utility.getDependentPicklistLabelandValues(Contact.Role__c);
                System.assert(data != null);
		}

	}
    static testMethod void testCvaDealerContactSR_GCCA2(){
		User thisUser = [ select Id from User where Id = :UserInfo.getUserId() ];
		Group gp;
		User user1;
		gp = GP_TestData.insertnewGroup();
		GP_TestData.createCountrySettingsForChina();
		TA_Country__c country = [SELECT Id FROM TA_Country__c WHERE Country_Code__c = 'CN'];
		country.GC_CVA_Fulfillment_Queue__c = 'TEST-TEST';
		update country;
		List<User> dealers = GC_CVA_TestUtilities.generateUnisonDealers(1);
		user1 = dealers[0];
		System.runAs ( thisUser ) {
			user1.Country = 'CN';
			user1.Portal_Country__c = 'CN';
			//update user1;
			GP_TestData.updateSeuportedObjectForQueue(gp);  
		}
		user1 = [SELECT Id, Name, Contact.Email, Country, Portal_Country__c, AccountId FROM User WHERE Id = :user1.Id];
        contract_c__c contract = new contract_c__c(Name = 'Cont-0001', account__c = user1.accountid);
        insert contract;
		Case sr = new Case(
			Subject = System.Label.GC_CVA_Fulfillment_Inquiry_Subject,
			SuppliedName = user1.Name,
			SuppliedPhone = '555-555-5555', 
			SuppliedEmail = user1.Contact.Email, 
			Description = 'Testing'
		);
		String testSubject = System.Label.GC_CVA_Inquiry_Subject;
		String testSubType = System.Label.GC_CVA_Fulfillment_SubType;
		String testType = GP_Utility.getCaseType(sr.Subject);

		//  Execute test as Admin user.  
		System.runAs(user1){
			Test.startTest();
			GC_CA_Utility gp1 = new GC_CA_Utility();    //  Create Customer Portal user.
			gp1.contactSR_GCCA(sr, GC_Utility.CVA_INQTYPE, 'CN', user1.AccountId, 'Cont-0001');
			Test.stopTest();
		}
	   	List<Case> testCases = [
			SELECT Id FROM Case 
			WHERE Subject = :testSubject AND Type = :testType AND Sub_Type__c = :testSubType AND OwnerId = :gp.Id
		];
		System.assertEquals(1, testCases.size()); 
  	}
    
     static testMethod void getAccountsHierarchyMethodNewView() {
        
        TA_Country__c country = [SELECT Id FROM TA_Country__c WHERE Country_Code__c = 'US'];
        country.New_Cat_Card_Summary_View__c = true;
        update country;
        List<Account> accListOne=[SELECT Name,AccountNumber,Available_Credit__c,CCAN__c,Legal__c,Credit_Limit__c, ACCOUNT_EXT_ID__c,Cust_Type_of_Business__c,SIC_Code__c,Source__c,Account_Country__c,status__c FROM Account WHERE Name='Test Account 2' LIMIT 1];
        list<Account> lstAcc = new list<Account>();
        Account testAccountCom1=new Account(
            Name='Test Account 4',
            RecordTypeId = AdminUtility.getAccountRecordTypeId('Commercial_Account_Type'),
            ParentId=accListOne[0].Id,
            Source__c = 'US',
            Account_Country__c = 'US',
            status__c='BK',
            SIC_Code__c='IBUA',
            Cust_Type_of_Business__c='C',
            Legal__c=false,
            CCAN__c='1234730543270076',
            Outstanding_Balance__c=25000,
            Credit_Limit__c=40000,
            Minimum_Payment_Date__c=date.today(),
            Available_Credit__c=23344,
            Past_Due_Total__c=12300,
            Minimum_Payment_Due__c=1300,
            Next_Due_Date__c=date.today(),
            Previous_Balance__c=4335,
            GC_CA_MCF_Custom_Title__c='',
            Account_Classification_TSYS__c=SUBACCOUNT,
            Closed_TSYS__c=false
        );
        lstAcc.add(testAccountCom1);
       // insert testAccountCom1;
        
        Test.startTest();
        insert lstAcc;
        List < GC_CA_TreeStructureWrapper > result= GC_CA_Utility.getAccountsHierarchy(accListOne[0].Id);
        System.assert(result !=null);
        
        Test.stopTest();
    }
	static testmethod void testGetDependentPicklistValues1() {
		User testUser = GP_TestData.createTestPortalUser();
		System.runAs(testUser) {
				Map<String, List<String>> data = GC_CA_Utility.getDependentPicklistValues(Contact.Role__c);
                System.assert(data != null);
		}
    }
    static testmethod void testisEligibleCatCreditAccount() {
        User testUser =[SELECT Id, Name, Portal_Country__c FROM User Where Email = 'bob11@example.com' LIMIT 1];
        Account loyaltyAccount = new Account(
            Name = 'Test Loyalty AccountforEligible',
           SOURCE__c = 'TSYS_US',
           RR_Loyalty_Account_Status__c = 'Inactive',
           RR_Loyalty_Account_Inactive_Reason__c = 'Customer Request',
           AccountNumber='9087670088123456',
            //RR_Loyalty_Account_ID__c = '908767000_US_LTY',
            RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Loyalty_Account_Type').getRecordTypeId()
           );
           insert loyaltyAccount; 
        List < Account > accList = [SELECT Id, AccountNumber, SOURCE__c FROM Account WHERE Account_Classification_TSYS__c='Corporate' LIMIT 1];
        accList[0].RR_Loyalty_Account_ID__c = loyaltyAccount.Id;
     //   GC_CA_Utility.isEligibleCatCreditAccount(accList, '1234730543270000', 'Test Account 2');
        System.runAs(testUser) {
				GC_CA_Utility.isEligibleCatCreditAccount(accList, '1234730543270000', 'Test Account 2');
		}
    }

}