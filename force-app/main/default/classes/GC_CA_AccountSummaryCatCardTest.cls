/*<!--
- @author  CAT FI Perficient
- @date    1 March 2021
- @group 
-
- @description
- It is test class for  GC_CA_AccountSummaryCatCardController
- @log
- =======================================================================================
- Date            Developer                               Description       
- =======================================================================================
- 1 March 2021     CAT FI Perficient(Amol)          Initial Creation 
-->*/
@isTest
public class GC_CA_AccountSummaryCatCardTest {
    public static final string INDIVIDUALACCOUNT = 'Individual';
    public static final string FOACCOUNT = 'FO';
    public static final string SUBACCOUNT = 'Sub Account';
    public static final string CORPORATE = 'Corporate';
    @TestSetup
    static void setupTestData() {
        
        List<Account> accountData = new List<Account>();
        Account testAccountCommercial=new Account(
            Name='Test Account',
            RecordTypeId = AdminUtility.getAccountRecordTypeId('Commercial_Account_Type'),
            Source__c = 'US',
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
        
        Account testAccountCom=new Account(
            Name='Test Account 1',
            RecordTypeId = AdminUtility.getAccountRecordTypeId('Commercial_Account_Type'),
            ParentId=testAccountCommercial.Id,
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
        accountData.add(testAccountCommercial);
        accountData.add(testAccountCom);
        insert accountData;
        
        TA_Country__c testCountry = new TA_Country__c(CurrencyIsoCode = 'MXN',ShowCatCardToolTip__c=true, CPC_POS_Currency_Code__c = 'USD', GP_Currency_Code__c = 'MXN', Country_Code__c = 'MX', New_Cat_Card_Summary_View__c = true, Auto_Pay_Indicator_View__c = true);
        insert testCountry;
        Contact contact = new Contact(
            AccountId = testAccountCommercial.id,
            LastName = 'sampleName',
            Email = 'a' + Math.random() + '@example.com',
            Reason_for_No_Mobile_Number__c = 'Does not have mobile number.',
            Contact_Type__c = 'Customer',
            Country_of_Residence__c = 'United States',
            Contact_Source__c = 'Online',
            Phone='121 212121212',
            CommunityUserValidation__c = true,
            MobilePhone='12112 121212'
        );
        insert contact;
        String username = 'a' + Math.random() + '@example.com';
        String profileId = [SELECT Id FROM Profile WHERE Name = 'FPD-Global Portal Manager Overage'][0].Id;
        User usercheck = new User(
            ContactId = contact.Id,
            Username = username,
            Email = 'bob@example.com',
            FederationIdentifier = username,
            FirstName = 'bob',
            LastName = 'example',
            Alias = 'Bob',
            CommunityNickname = username,
            ProfileID = profileId,
            PortalRole = 'Manager',
            LocaleSidKey = 'en_US',
            LanguageLocaleKey = 'en_US',
            TimeZoneSidKey = 'America/Los_Angeles',
            EmailEncodingKey = 'UTF-8',
            Portal_Country__c = 'US',
            Portal_Locale__c = 'en_US',
            FPD_Division__c='Support',
            FPD_Office__c='Support'
        );
        insert usercheck;
        User standardUser = new User(Id = UserInfo.getUserId());
        standardUser.Country__c = 'US';
        standardUser.Portal_Country__c = 'US';
        standardUser.LocaleSidKey = 'en_US';
        standardUser.Portal_Locale__c ='en_US';
        
        update standardUser;
    }
    static testMethod void testCatCardAccountsCaseOne() {
        List<Account> accList=[Select Name,AccountNumber,Available_Credit__c,CCAN__c,Legal__c,Credit_Limit__c, ACCOUNT_EXT_ID__c,Cust_Type_of_Business__c,SIC_Code__c FROM Account WHERE Name='Test Account' LIMIT 1];
        Test.startTest();
        try{
            GC_CA_AccountSummaryCatCardController.AccountSummaryCatCarWrapper accountSummaryCatCarWrapperObj = GC_CA_AccountSummaryCatCardController.getCatCardAccounts();
            /*51624 - Noticed that this method is being referenced in Gc_CA_AccountSummaryCatCardDashboard.js, GC_CA_AccountSummaryCatCardTest.cls.
//But in LWC Gc_CA_AccountSummaryCatCardDashboard.html this method (saveNickName) calling component is commented. So we no longer needed this method. We can comment out in test class as well.
String nickName='TestName';
GC_CA_AccountSummaryCatCardController.updateNickName(' ',nickName);*/
            String fourDigit=GC_CA_AccountSummaryCatCardController.getAccountCardNumberLastFourDigit(' ');
            List<GC_CA_TreeStructureWrapper> result=GC_CA_AccountSummaryCatCardController.getAccountHierarchy(' ');
            System.assert(accountSummaryCatCarWrapperObj!=null);
            System.assert(fourDigit.length()==0);
            System.assert(result!=null);
            
        }catch(Exception e){
            System.debug(e);
        }
        Test.stopTest();   
    } 
    
    static testMethod void testCatCardAccountsCaseTwo() {
        List<Account> accList=[Select Name,AccountNumber,Available_Credit__c,CCAN__c,Legal__c,Credit_Limit__c, ACCOUNT_EXT_ID__c,Cust_Type_of_Business__c,SIC_Code__c,GC_CA_MCF_Custom_Title__c FROM Account WHERE Name='Test Account' LIMIT 1];
        Set<Id> accId=new Set<Id>();
        for(Account acc:accList){
            accId.add(acc.Id);
        }
        Test.startTest();
        try{
            Map < Id, Account > childMap = new Map < Id, Account > ([SELECT Id, Name, CCAN__c, Outstanding_Balance__c, CurrencyIsoCode, Account_Classification_TSYS__c, Closed_TSYS__c, ParentId FROM Account WHERE ParentId =: accId ORDER BY Account_Classification_TSYS__c desc, Name]);
            GC_CA_AccountSummaryCatCardController.AccountSummaryCatCarWrapper accountSummaryCatCarWrapperObj = GC_CA_AccountSummaryCatCardController.getCatCardAccounts();
            /*51624 - Noticed that this method is being referenced in Gc_CA_AccountSummaryCatCardDashboard.js, GC_CA_AccountSummaryCatCardTest.cls.
//But in LWC Gc_CA_AccountSummaryCatCardDashboard.html this method (saveNickName) calling component is commented. So we no longer needed this method. We can comment out in test class as well.
String nickName='TestName';
GC_CA_AccountSummaryCatCardController.updateNickName(accList[0].ID,nickName);*/
            String fourDigit=GC_CA_AccountSummaryCatCardController.getAccountCardNumberLastFourDigit(accList[0].ID);
            List<GC_CA_TreeStructureWrapper> result=GC_CA_AccountSummaryCatCardController.getAccountHierarchy(accList[0].ID);
            System.assert(accountSummaryCatCarWrapperObj!=null);
            System.assert(fourDigit.length()==4);
            System.assert(result!=null);
            
        }catch(Exception e){
            String message = e.getMessage();
        }
        
        
        Test.stopTest();   
    }
    
    static testMethod void testCatCardAccountsFailCaseOne() {        
        Test.startTest();
        try{
            GC_CA_AccountSummaryCatCardController.AccountSummaryCatCarWrapper accountSummaryCatCarWrapperObj = GC_CA_AccountSummaryCatCardController.getCatCardAccounts();
            /*51624 - Noticed that this method is being referenced in Gc_CA_AccountSummaryCatCardDashboard.js, GC_CA_AccountSummaryCatCardTest.cls.
//But in LWC Gc_CA_AccountSummaryCatCardDashboard.html this method (saveNickName) calling component is commented. So we no longer needed this method. We can comment out in test class as well.
String nickName='TestName';
GC_CA_AccountSummaryCatCardController.updateNickName(null, null);*/
            String fourDigit=GC_CA_AccountSummaryCatCardController.getAccountCardNumberLastFourDigit(null);
            List<GC_CA_TreeStructureWrapper> result=GC_CA_AccountSummaryCatCardController.getAccountHierarchy(null);
        }catch(Exception e){
            String message = e.getMessage();
            //System.assert(e.getMessage().contains('ERROR'));
        }
        Test.stopTest(); 
    }
    
    static testMethod void testCatCardAccountsFailCaseTwo() {        
        Test.startTest();
        try{
            GC_CA_AccountSummaryCatCardController.AccountSummaryCatCarWrapper accountSummaryCatCarWrapperObj = GC_CA_AccountSummaryCatCardController.getCatCardAccounts();
            String nickName='TestName';
            String fourDigit=GC_CA_AccountSummaryCatCardController.getAccountCardNumberLastFourDigit('not a real account');
        }catch(Exception e){
            String message = e.getMessage();
            System.debug('testCatCardAccountsFailCaseTwo: ' + message);
            System.assert(e.getMessage().contains('exception'));
        }
        Test.stopTest(); 
    }
    
    static testMethod void testCatCardAccountsFailCaseThree() {        
        Test.startTest();
        try{
            GC_CA_AccountSummaryCatCardController.AccountSummaryCatCarWrapper accountSummaryCatCarWrapperObj = GC_CA_AccountSummaryCatCardController.getCatCardAccounts();
            String nickName='TestName';
            List<GC_CA_TreeStructureWrapper> result=GC_CA_AccountSummaryCatCardController.getAccountHierarchy('not a real account');
        }catch(Exception e){
            String message = e.getMessage();
            system.debug('**message***'+message);
            //System.assert(e.getMessage().contains('ERROR'));
        }
        Test.stopTest(); 
    }
    static testMethod void testGetAccountCardNumberLastFourDigitCaseOne(){
        List<Account> accList=[Select Id, Name,AccountNumber,Available_Credit__c,CCAN__c,Legal__c,Credit_Limit__c, ACCOUNT_EXT_ID__c,Cust_Type_of_Business__c,SIC_Code__c FROM Account WHERE Name='Test Account' LIMIT 1];
        String accId = accList[0].Id;
        Test.startTest();
        try{
            String accountIDs = GC_CA_AccountSummaryCatCardController.getAccountCardNumberLastFourDigit(accId);
            System.assert(accountIDs.length()==4);
        }catch(Exception e){
            System.debug(e);
        }
        Test.stopTest();
    }
    static testMethod void testGetAccountCardNumberLastFourDigitCaseTwo(){
        
        Test.startTest();
        //	String accountIDs = GC_CA_AccountSummaryCatCardController.getAccountCardNumberLastFourDigit('{"TenderAmount": "1,000.00", "CreditInvoiceNumber":"CIN1234"}'); 
        try{
            String accountIDs = GC_CA_AccountSummaryCatCardController.getAccountCardNumberLastFourDigit('InValid Account ID'); 
            System.assert(accountIDs != null);
        }catch(Exception e){
            String message = e.getMessage();
            system.debug('testGetAccountCardNumberLastFourDigit2'+message);
            System.assert(e.getMessage().contains('exception'));
        }
        Test.stopTest();
    }
    static testMethod void testgetAccountHierarchy(){
        List<Account> accList=[Select Id, Name,AccountNumber,Available_Credit__c,CCAN__c,Legal__c,Credit_Limit__c, ACCOUNT_EXT_ID__c,Cust_Type_of_Business__c,SIC_Code__c FROM Account WHERE Name='Test Account' LIMIT 1];
        String accId = accList[0].Id;
        Test.startTest();
        try{
            List<GC_CA_TreeStructureWrapper> getAccountHierarchyTest = GC_CA_AccountSummaryCatCardController.getAccountHierarchy(accId);
            System.assert(getAccountHierarchyTest != null);
        }catch(Exception e){
            String message = e.getMessage();
            system.debug('testgetAccountHierarchy'+message); 
        }
        Test.stopTest();
    }
    static testMethod void testTooltipForUS() {
        User standardUser = [SELECT Id FROM User WHERE Portal_Country__c = 'US' LIMIT 1];
        standardUser.Country__c = 'US';
        standardUser.Portal_Country__c = 'US';
        standardUser.LocaleSidKey = 'en_US';
        standardUser.Portal_Locale__c ='en_US';
        
        update standardUser;
        System.runAs(standardUser) {
           Boolean TooltipResult= GC_CA_AccountSummaryCatCardController.showToolTip();
            System.assertEquals(false, TooltipResult);
        }
    }
     static testMethod void testTooltipForCA() {
        User standardUser = [SELECT Id FROM User WHERE Portal_Country__c = 'US' LIMIT 1];
        standardUser.Country__c = 'CA';
        standardUser.Portal_Country__c = 'CA';      
        update standardUser;
        System.runAs(standardUser) {
            Boolean TooltipResult= GC_CA_AccountSummaryCatCardController.showToolTip();
            System.assertEquals(false, TooltipResult);
        }
    }
    static testMethod void testTooltipForMX() {
        User standardUser = [SELECT Id FROM User WHERE Portal_Country__c = 'US' LIMIT 1];
        standardUser.Country__c = 'MX';
        standardUser.Portal_Country__c = 'MX';      
        update standardUser;
        System.runAs(standardUser) {
            Boolean TooltipResult= GC_CA_AccountSummaryCatCardController.showToolTip();
            System.assertEquals(true, TooltipResult);
        }
    }
    static testMethod void testshowMakePaymentToolTipForUS() {
        User standardUser = [SELECT Id FROM User WHERE Portal_Country__c = 'US' LIMIT 1];
        standardUser.Country__c = 'US';
        standardUser.Portal_Country__c = 'US';
        standardUser.LocaleSidKey = 'en_US';
        standardUser.Portal_Locale__c ='en_US';
        
        update standardUser;
        System.runAs(standardUser) {
           Boolean TooltipResult= GC_CA_AccountSummaryCatCardController.showMakePaymentToolTip();
            System.assertEquals(false, TooltipResult);
        }
    }
     static testMethod void testshowMakePaymentToolTipForCA() {
        User standardUser = [SELECT Id FROM User WHERE Portal_Country__c = 'US' LIMIT 1];
        standardUser.Country__c = 'CA';
        standardUser.Portal_Country__c = 'CA';      
        update standardUser;
        System.runAs(standardUser) {
            Boolean TooltipResult= GC_CA_AccountSummaryCatCardController.showMakePaymentToolTip();
            System.assertEquals(false, TooltipResult);
        }
    }
    static testMethod void testshowMakePaymentToolTipForMX() {
        User standardUser = [SELECT Id FROM User WHERE Portal_Country__c = 'US' LIMIT 1];
        standardUser.Country__c = 'MX';
        standardUser.Portal_Country__c = 'MX';      
        update standardUser;
        System.runAs(standardUser) {
            Boolean TooltipResult= GC_CA_AccountSummaryCatCardController.showMakePaymentToolTip();
            System.assertEquals(false, TooltipResult);
        }
    }
    static testMethod void testEnableNewAccViewHierarchy() {        
        User mcfTestCustUser = [SELECT Id, Portal_Country__c FROM User WHERE Profile.Name = 'FPD-Global Portal Manager Overage' LIMIT 1];
        TA_Country__c testCountry = [SELECT Id, Country_Code__c, New_Cat_Card_Account_Hierarchy__c FROM TA_Country__c LIMIT 1];
        testCountry.Country_Code__c = mcfTestCustUser.Portal_Country__c;
        testCountry.New_Cat_Card_Account_Hierarchy__c = true;
        update testCountry;
        System.runAs(mcfTestCustUser) {
            Boolean resp= GC_CA_AccountSummaryCatCardController.enableNewAccViewHierarchy();
            System.assertEquals(true, resp);
        }
    }
    static testMethod void testGetCatCardAccounts() {
        User mcfTestCustUser = [SELECT Id, Portal_Country__c FROM User WHERE Profile.Name = 'FPD-Global Portal Manager Overage' LIMIT 1];
        TA_Country__c testCountry = [SELECT Id, Country_Code__c, New_Cat_Card_Account_Hierarchy__c FROM TA_Country__c LIMIT 1];
        testCountry.Country_Code__c = mcfTestCustUser.Portal_Country__c;
        testCountry.CatCard_Enable_MakeAPayment__c = true;
        testCountry.CatCard_Enable_PaymentOptions__c = true;
        testCountry.CatCardPromoPageNewView__c = true;
        update testCountry;
        System.runAs(mcfTestCustUser) {
            GC_CA_AccountSummaryCatCardController.AccountSummaryCatCarWrapper resp= GC_CA_AccountSummaryCatCardController.GetCatCardAccounts();
            System.assert(resp!=null);
            System.assertEquals(true, resp.catCardPromoPageNewView);
        }
    }
    static testMethod void testEnableCopyButton() {        
        User mcfTestCustUser = [SELECT Id, Portal_Country__c FROM User WHERE Profile.Name = 'FPD-Global Portal Manager Overage' LIMIT 1];
        TA_Country__c testCountry = [SELECT Id, Country_Code__c, Enable_Copy_Button__c FROM TA_Country__c LIMIT 1];
        testCountry.Country_Code__c = mcfTestCustUser.Portal_Country__c;
        testCountry.Enable_Copy_Button__c = true;
        update testCountry;
        System.runAs(mcfTestCustUser) {
            Boolean resp= GC_CA_AccountSummaryCatCardController.enableCopyButtonFunctionality();
            System.assertEquals(true, resp);
        }
    }
}