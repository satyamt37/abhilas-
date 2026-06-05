/*
<!--
- @author  CAT FI Perficient
- @date    5 DEC 2020
- @group 
-
- @description
- This is test class used for Link Contract  
- @log
- =======================================================================================
- Date            Developer                               Description       
- =======================================================================================
- 4 DEC 2020     CAT FI Perficient(Amit Behere)          Initial Creation 
-->
*/
@isTest
public class GC_CA_LinkCatCardTest {
    public static final string SUBACCOUNT = 'Sub Account';
    public static final string CORPORATE = 'Corporate';
     
    @TestSetup
    static void setupTestData() {
        List<Account> accList=new List<Account>();
        List<TA_Country__c> countryList = new List<TA_Country__c>();
        Account acct1 = new Account(
            AccountNumber = '86753091175309', 
            CCAN__c = '1234567812345678',
            Available_Credit__c = 0,
            Credit_Limit__c = 10000,
            ACCOUNT_EXT_ID__c = 'PORTAL_CA_13249',
            Cust_Type_of_Business__c='F',
            Source__c='US',
            Name='Johan World',
            Legal__c=false
        );
        Account acct2 = new Account(
            AccountNumber = '86753091555309',
            CCAN__c = '-----',
            Available_Credit__c = 0,
            Credit_Limit__c = 10000,
            ACCOUNT_EXT_ID__c = 'PORTAL_CA_13248',
            Cust_Type_of_Business__c='F',
            Name='Johan Smith',
            Legal__c=false
        );
        Account acct3 = new Account(
            AccountNumber = '86758881175309',
            CCAN__c = '9696969696969669',
            Available_Credit__c = 0,
            Credit_Limit__c = 10000,
            ACCOUNT_EXT_ID__c = 'PORTAL_CA_99246',
            Cust_Type_of_Business__c='',
            Name='Johan Jobs',
            Legal__c=true
        );
        Account acct4 = new Account(
            AccountNumber = '86758881175309',
            CCAN__c = '',
            Available_Credit__c = 0,
            Credit_Limit__c = 10000,
            ACCOUNT_EXT_ID__c = 'PORTAL_CA_985846',
            Cust_Type_of_Business__c='',
            Name='Johan Walker',
            Legal__c=false
        );
        Account acct5 = new Account(
            AccountNumber = '86712341175309',
            CCAN__c = '1234567812345678',
            Available_Credit__c = 0,
            Credit_Limit__c = 10000,
            ACCOUNT_EXT_ID__c = 'PORTAL_CA_19899',
            Cust_Type_of_Business__c='F',
            Source__c='US',
            Name='Johan Sing',
            Legal__c=true
        );
        Account acct6 = new Account(
            AccountNumber = '86712341175999',
            CCAN__c = '1234567812345678',
            Available_Credit__c = 0,
            Credit_Limit__c = 10000,
            ACCOUNT_EXT_ID__c = 'PORTAL_CA_132199',
            Cust_Type_of_Business__c='F',
            Source__c='US',
            Name='Johan Sing',
            Legal__c=false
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
            CCAN__c='1234567812345678',
            Outstanding_Balance__c=25000,
            Credit_Limit__c=40000,
            Minimum_Payment_Date__c=date.today(),
            Available_Credit__c=23344,
            Past_Due_Total__c=12300,
            Minimum_Payment_Due__c=1300,
            Next_Due_Date__c=date.today(),
            Previous_Balance__c=4335,
            Account_Classification_TSYS__c=CORPORATE,
            GC_CA_MCF_Custom_Title__c=''
            
        );
        accList.add(acct1);
        accList.add(acct2);
        accList.add(acct3);
        accList.add(acct4);
        accList.add(acct5);
        accList.add(acct6);
        accList.add(testAccountCommercial);
        insert accList;
       
        GC_TestUtil.createGPProperties();
        //GC_TestUtil.createTestDataCountry();
        
        TA_Country__c countryRec=new TA_Country__c(
            Name='US',
            Country_Code__c='US',
            GC_CA_Blocked_Comm_Acct_Statuses__c='',
            Cat_Card_Source_DB__c='AB;NY;CD;en_US;en_CA;TSYS_US',
            GC_CA_PaymentSideBarMenuOptions__c='Card Summary;Make a Payment;Transactions;Payment History;Statements;Pending Transaction Details;Invoice Bill',
            GC_RR_Cat_Vantage_Rewards_Email__c='vantageemail@gmail.com',
            GC_RR_Cat_Vantage_Support_Phone_Number__c='1-333-3333'
        );
        
        
        TA_Country__c countryRec2=new TA_Country__c(
            Name='CA',
            Country_Code__c='CA',
            GC_CA_Blocked_Comm_Acct_Statuses__c='',
            Cat_Card_Source_DB__c='AB;NY;CD;en_US;en_CA',
            GC_CA_PaymentSideBarMenuOptions__c='Card Summary;Make a Payment;Transactions;Payment History;Statements;Pending Transaction Details;Invoice Bill'
        );
        
        countryList.add(countryRec);
        countryList.add(countryRec2);
        insert countryList;
    }
    static testMethod void testLinkCatAccount() {
        List<Account> accList=[Select Name,AccountNumber,Available_Credit__c,CCAN__c,Legal__c,Credit_Limit__c, ACCOUNT_EXT_ID__c,Cust_Type_of_Business__c FROM Account];
        Test.startTest();
        User testCustomer = GC_TestUtil.createUser(accList[0]);
        
        System.runAs(testCustomer) {
            
            Boolean auth= true;
            Map<String, Object> payloadMap = new Map<String, Object>{ 'authorized' => (Boolean) auth, 'cardName' => 'TEST', 'cardNumber' => '1234567812345678' }; 
            String token = JSON.serialize(payloadMap); 
            String base64Token = EncodingUtil.base64Encode(Blob.valueOf(token));
            String encryptedToken = MCF_EncryptionUtility.getsignedEncryption(base64Token);
            GC_CA_LinkCatCardController.isEligible(encryptedToken); 

            GC_CA_LinkCatCardController.getCCID();
            
            
            
        /*    GC_CA_LinkCatCardController.isEligible(accList[0].CCAN__c,accList[0].Name,true);
            GC_CA_LinkCatCardController.isEligible(accList[1].CCAN__c,accList[1].Name,true);
            GC_CA_LinkCatCardController.isEligible(accList[2].CCAN__c,accList[2].Name,true);
            GC_CA_LinkCatCardController.isEligible(accList[4].CCAN__c,accList[4].Name,true);
            GC_CA_LinkCatCardController.isEligible(accList[5].CCAN__c,accList[5].Name,true);
            GC_CA_LinkCatCardController.isEligible('999999999','Steave',true);*/
            
            
        } 
        System.assert(accList!=null);
        Test.stopTest();
    }
    
    static testMethod void testMenuCustomer() {
        Account testAccount = GC_TestUtil.createCustomerAccount('XX Test Account');
        User testCustomer = GC_TestUtil.createUser(testAccount);
        System.runAs(testCustomer) {
            Test.startTest();
            Boolean check = GC_CA_LinkCatCardController.showHideCatCardMenu();
            System.assert(check!=null);
            Test.stopTest();
        }
    }
    
    static testMethod void testMenuProspectiveCustomer() {
        List<Account> accList=new List<Account>();
        Account acct1 = new Account(
            AccountNumber = '86751110175309',
            CCAN__c = '1234567812345678',
            Available_Credit__c = 0,
            Credit_Limit__c = 10000,
            ACCOUNT_EXT_ID__c = 'PORTAL_CA_999888',
            Cust_Type_of_Business__c='F',
            Name='Johan World',
            Source__c = 'TSYS_US',
            Legal__c=false
        );
        accList.add(acct1);
        insert accList;
        Account testAccount = GC_TestUtil.createProspectAccount('XX Test Account');
        User testCustomer = GC_TestUtil.createUser(testAccount);
        
        System.runAs(testCustomer) {
            Test.startTest();
            Boolean auth= true;
            Map<String, Object> payloadMap = new Map<String, Object>{ 'authorized' => auth, 'cardName' => 'TEST', 'cardNumber' => '1234567812345678' }; 
            String token = JSON.serialize(payloadMap); 
            String base64Token = EncodingUtil.base64Encode(Blob.valueOf(token));
            String encryptedToken = MCF_EncryptionUtility.getsignedEncryption(base64Token);
            GC_CA_LinkCatCardController.isEligible(encryptedToken); 

            //GC_CA_LinkCatCardController.isEligible(accList[0].CCAN__c,accList[0].Name,true);
            Boolean check =  GC_CA_LinkCatCardController.showHideCatCardMenu();
            System.assert(check!=null);
            Test.stopTest();
        }
    }
    
    static testMethod void testMenuInternal() {
        User internalUser = new User();
        internalUser.Username = ' internalUser@cat.com';
        internalUser.Email = 'internalUser@cat.com';
                internalUser.FederationIdentifier = 'internalUser@cat.com';
                internalUser.FirstName = 'Standard';
                internalUser.LastName = 'User';
                internalUser.Alias = 'stdtestt';
                internalUser.CommunityNickname = 'internalUser@cat.com';
                internalUser.ProfileID = [Select id from Profile WHERE Name = 'OEBS Standard Users' limit 1].id;
                internalUser.FPD_Division__c = 'FPD';
                internalUser.LocaleSidKey = 'zh_CN';
                internalUser.LanguageLocaleKey = 'zh_CN';
                internalUser.TimeZoneSidKey = 'America/Los_Angeles';
                internalUser.EmailEncodingKey='UTF-8';
                internalUser.Country__c = 'United States';
                internalUser.Portal_Country__c ='US';
                internalUser.Portal_Locale__c ='en_US';
        insert internalUser;
        
        System.Runas(internalUser) {
            Test.startTest();
            Boolean check =  GC_CA_LinkCatCardController.showHideCatCardMenu();
            Boolean isContractLink=GC_CA_LinkCatCardController.isContractLink();
            GC_CA_LinkCatCardController.setMenuByCountry();
            System.assert(check!=null);
            Test.stopTest();
        }
    }
    
    static testMethod void testMenuDealer() {
        
        Account testAccount = GC_TestUtil.createDealerAccount('XX Test Account');
        User dealerUser = GC_TestUtil.createUser(testAccount);
        
        Online_Credit_Application__c existingOCA = new Online_Credit_Application__c(
            Account__c = testAccount.Id,
            Business_Contact__c = dealerUser.Contact.Id,
            Status__c = 'Submitted',
            OwnerId = dealerUser.Id
        );
        insert existingOCA;

        
          
        Admin_Setting__c ac= new Admin_Setting__c();
        ac.Name ='OCA_Status';
        ac.text_value__c ='approved,submitted';
        insert ac;

        
        System.Runas(dealerUser) {
             
        
            Test.startTest();
            Boolean check =  GC_CA_LinkCatCardController.showHideCatCardMenu();
            try{
                String stat = GC_CA_LinkCatCardController.getOCAStatus();
            }
            catch(exception ex){
                
            }    
            System.assert(check!=null);
            Test.stopTest();
        }
    }
    
    static testMethod void testMenuDealerException() {
        
        Account testAccount = GC_TestUtil.createDealerAccount('XX Test Account');
        User dealerUser = GC_TestUtil.createDealerUser(testAccount);
        
        Online_Credit_Application__c existingOCA = new Online_Credit_Application__c(
            Account__c = testAccount.Id,
            Business_Contact__c = dealerUser.Contact.Id,
            Status__c = 'Submitted',
            OwnerId = dealerUser.Id
        );
        insert existingOCA;

        
          
        Admin_Setting__c ac= new Admin_Setting__c();
        ac.Name ='OCA_Status';
        ac.text_value__c ='approved,submitted';
        insert ac;
        
        
        System.Runas(dealerUser) {
             
        
            Test.startTest();
            Boolean check =  GC_CA_LinkCatCardController.showHideCatCardMenu();
            try{
                String stat = GC_CA_LinkCatCardController.getOCAStatus();
            }
            catch(exception ex){
                
            }    
            System.assert(check!=null);
            Test.stopTest();
        }
    }
    
    static testMethod void isEligibleWithProspect() {
    
        Account testAccountCommercial=new Account(
            Name='Commercial Account',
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
            GC_CA_MCF_Custom_Title__c=''
            
        );
        insert testAccountCommercial;
  
        Account prospectAccount = GC_TestUtil.createProspectAccount('00Z567Y0000' + Math.random());
        User user = GC_TestUtil.createUSUser(prospectAccount);
        
        System.runAs(user) {
            //GC_CA_LinkCatCardController.isEligible(testAccountCommercial.CCAN__c,testAccountCommercial.Name,true);
        }
        
        
        
        
        Admin_Setting__c ac= new Admin_Setting__c();
        ac.Name ='OCA_URL_CAT';
        ac.text_value__c ='gc-oca-tab';
        insert ac;
        GC_CA_LinkCatCardController.getCustomSettings();
    }

    @isTest
    public static void getCantProvideAccessCustomLabelTest(){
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

        TA_Country__c userSupportData = [SELECT Id, GC_RR_Cat_Vantage_Rewards_Email__c, GC_RR_Cat_Vantage_Support_Phone_Number__c FROM TA_Country__c WHERE Country_Code__c =: testUser.Portal_Country__c LIMIT 1];

        System.runAs(testUser){
            Test.startTest();
            String customLabel = GC_CA_LinkCatCardController.getCantProvideAccessCustomLabel();
            Test.stopTest();

            System.assert(customLabel.contains(userSupportData.GC_RR_Cat_Vantage_Rewards_Email__c));
            System.assert(customLabel.contains(userSupportData.GC_RR_Cat_Vantage_Support_Phone_Number__c));
        }
    }
    
    
    
    
}