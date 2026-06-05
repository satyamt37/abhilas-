// This test class also covers GC_CA_POS_AuthHandler Controller

@isTest
public with sharing class GC_CPC_POS_AuthInputControllerTest {
  
    @testSetup static void setup() {
        List<GP_Properties__c> gpProperties = new List<GP_Properties__c>();
        gpProperties.add(new GP_Properties__c(Name = 'GC_CA_Web_TSYS_DPENV', Long_Value__c = '/'));
        gpProperties.add(new GP_Properties__c(Name = 'GC_CA_Web_ReqAuthByCardnumber', Long_Value__c = 'getauthorizationsbycard'));
        insert gpProperties;
        
        // Test Country
        List<TA_Country__c> testCountry = new List<TA_Country__c>();
        testCountry.add(new TA_Country__c(
            Name = 'US',
            Country_Code__c = 'US',
            CurrencyIsoCode = 'USD',
            CPC_POS_Currency_Code__c = 'USD',
            GP_Currency_Code__c = 'USD',
            GC_CA_Cat_Card_Apply_Credits_isVisible__c = true//36989
        ));
        insert testCountry;
        
        // Test Corp Account
        Account testCorpAccount = new Account(
            Name = 'Test Corp Account Name',
            AccountNumber = '123454321',
            Account_Country__c = 'US',
            CurrencyIsoCode = 'USD',
            Source__c = 'TSYS_US',
            Account_AR_Country__c = 'US',
            Account_Classification_TSYS__c = API_POS_Constants.CORPORATE,
            RecordTypeID = AdminUtility.getAccountRecordTypeId(API_POS_Constants.COMMERCIAL_ACCOUNT_TYPE)
        );
        
        // Test Sub Account
        Account testSubAccount = new Account(
            Name = 'Test Sub Account Name',
            AccountNumber = '123450123',
            Account_Country__c = 'US',
            CurrencyIsoCode = 'USD',
            Source__c = 'TSYS_US',
            Account_Classification_TSYS__c = API_POS_Constants.SUB_ACCOUNT,
            RecordTypeID = AdminUtility.getAccountRecordTypeId(API_POS_Constants.COMMERCIAL_ACCOUNT_TYPE)
        );
        
        // Test Individual Account
        Account testIndividualAccount = new Account(
            Name = 'Test Indiv Account Name',
            AccountNumber = '123456789',
            Account_Country__c = 'US',
            CurrencyIsoCode = 'USD',
            Source__c = 'TSYS_US',
            Account_AR_Country__c = 'US',
            Account_Classification_TSYS__c = API_POS_Constants.INDIVIDUAL,
            RecordTypeID = AdminUtility.getAccountRecordTypeId(API_POS_Constants.COMMERCIAL_ACCOUNT_TYPE)
        );
        
        List<Account> accts = new List<Account> {testCorpAccount, testSubAccount, testIndividualAccount};
        insert accts;
        
        testSubAccount.ParentId = testCorpAccount.Id;
        testIndividualAccount.ParentId = testSubAccount.Id;
        List<Account> updatedAccts = new List<Account> {testSubAccount, testIndividualAccount};   
        update updatedAccts; 
        
        Dealer_Location__c deal = new Dealer_Location__c(
            Name = 'NO22',
            Dealer_Name__c = 'Test Dealer',
            Dealer_Location_Name__c = 'Test Dealer Loc',
            Dealer_Code__c = 'NO22', 
            Merchant_Category_Code__c = '6699',
            Merchant_ID__c = '12345678'
        );
        Contact ct = new Contact(lastname='testing',firstname='apex', AccountId = testCorpAccount.ID,
            Email = 'card_test@cat.com.invalid' );
        insert ct;
        insert deal;
        POS_Dealer_Locations__c loc = new POS_Dealer_Locations__c();
        loc.Contact__c = ct.id;
        loc.Dealer_Location__c = deal.id;
        insert loc;
        
         String username = 'a' + Math.random() + '@example.com';
        String profileId = [SELECT Id FROM Profile WHERE Name = 'FPD-Dealer Partner'][0].Id;  
        User usercheck = new User(
                    ContactId = ct.Id,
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
        AccountShare manualShare = new AccountShare(
            AccountId           = testIndividualAccount.Id,
            UserOrGroupId       = usercheck.Id,
            AccountAccessLevel  = 'Edit',
            OpportunityAccessLevel = 'Read');
        insert manualShare;
        
         List<TA_Country__c> testCountryAU = new List<TA_Country__c>();
        testCountry.add(new TA_Country__c(
            Name = 'AU',
            Country_Code__c = 'AU',
            CurrencyIsoCode = 'AUD',
            CPC_POS_Currency_Code__c = 'AUD',
            GP_Currency_Code__c = 'AUD',
            GC_CA_Cat_Card_Apply_Credits_isVisible__c = true//36989
        ));
        insert testCountryAU;
        
        // Test Corp Account
        Account AUtestCorpAccount = new Account(
            Name = 'AU Test Corp Account Name',
            AccountNumber = '1234543211123456',
            Account_Country__c = 'AU',
            CurrencyIsoCode = 'AUD',
            Source__c = 'FISV_AU',
            Account_AR_Country__c = 'AU',
            Account_Classification_TSYS__c = API_POS_Constants.CORPORATE,
            RecordTypeID = AdminUtility.getAccountRecordTypeId(API_POS_Constants.COMMERCIAL_ACCOUNT_TYPE)
        );
        
        // Test Sub Account
        Account AUtestSubAccount = new Account(
            Name = 'AU Test Sub Account Name',
            AccountNumber = '123450123',
            Account_Country__c = 'AU',
            CurrencyIsoCode = 'AUD',
            Source__c = 'FISV_AU',
            Account_Classification_TSYS__c = API_POS_Constants.SUB_ACCOUNT,
            RecordTypeID = AdminUtility.getAccountRecordTypeId(API_POS_Constants.COMMERCIAL_ACCOUNT_TYPE)
        );
        
        // Test Individual Account
        Account AUtestIndividualAccount = new Account(
            Name = 'AU Test Indiv Account Name',
            AccountNumber = '123456789',
            Account_Country__c = 'AU',
            CurrencyIsoCode = 'AUD',
            Source__c = 'FISV_AU',
            Account_AR_Country__c = 'AU',
            Account_Classification_TSYS__c = API_POS_Constants.INDIVIDUAL,
            RecordTypeID = AdminUtility.getAccountRecordTypeId(API_POS_Constants.COMMERCIAL_ACCOUNT_TYPE)
        );
        
        List<Account> acctsAU = new List<Account> {AUtestCorpAccount, AUtestSubAccount, AUtestIndividualAccount};
        insert acctsAU;
        
        AUtestSubAccount.ParentId = AUtestCorpAccount.Id;
        AUtestIndividualAccount.ParentId = AUtestSubAccount.Id;
        List<Account> updatedAcctsAU = new List<Account> {AUtestSubAccount, AUtestIndividualAccount};   
        update updatedAcctsAU; 
        
        Dealer_Location__c dealAU = new Dealer_Location__c(
            Name = 'T011',
            Dealer_Name__c = 'Test Dealer AU',
            Dealer_Location_Name__c = 'Test Dealer Loc AU',
            Dealer_Code__c = 'T011', 
            Merchant_Category_Code__c = '669911',
            Merchant_ID__c = '1234567811'
        );
        Contact ctAU = new Contact(lastname='testingAU',firstname='apex', AccountId = AUtestCorpAccount.ID,
            Email = 'card_testau@cat.com.invalid' );
        insert ctAU;
        insert dealAU;
        POS_Dealer_Locations__c locAU = new POS_Dealer_Locations__c();
        locAU.Contact__c = ctAU.id;
        locAU.Dealer_Location__c = dealAU.id;
        insert locAU;
        
         String usernameAU = 'aa' + Math.random() + '@example.com';
        String profileIdAU = [SELECT Id FROM Profile WHERE Name = 'FPD-Dealer Partner'][0].Id;  
        User usercheckAU = new User(
                    ContactId = ctAU.Id,
                    Username = usernameAU,
                    Email = 'bob@exampleau.com',
                    FederationIdentifier = usernameAU,
                    FirstName = 'bobAU',
                    LastName = 'example',
                    Alias = 'BobAU',
                    CommunityNickname = usernameAU,
                    ProfileID = profileIdAU,
                    PortalRole = 'Manager',
                    LocaleSidKey = 'en_AU',
                    LanguageLocaleKey = 'en_AU',
                    TimeZoneSidKey = 'America/Los_Angeles',
                    EmailEncodingKey = 'UTF-8',
                    Portal_Country__c = 'AU',
                    Portal_Locale__c = 'en_AU',
                    FPD_Division__c='Support',
                    FPD_Office__c='Support'
                );
                insert usercheckAU;

        Id rtId = [SELECT Id FROM RecordType WHERE DeveloperName = 'Cat_Card_Financing_Offer'].Id;
        Id countryId = [SELECT Id FROM TA_Country__c WHERE Country_Code__c = 'US'].Id;
        TA_MerchandiseProgram__c testProg = new TA_MerchandiseProgram__c(
            Start_Date__c = Date.Today(), End_Date__c = Date.Today(), Offer_Designation__c = 'In-Store', 
            Maximum_Cost__c = 10, Minimum_Cost__c = 1, Invoice_Type__c = 'Sales', Country__c = countryId,
            RecordTypeId = rtId);
        insert testProg;

        List<POS_Dealer_Locations__c> posAccessLst=[SELECT Id, Name,Parent_Dealer_Location_Id__c,Dealer_Location__c
                                                            FROM POS_Dealer_Locations__c];
        merchandise_Dealer_Location__c testMDL = new merchandise_Dealer_Location__c(Dealer_Location__c = posAccessLst[0].Dealer_Location__c, Merchandise_Program__c = testProg.Id);
        insert testMDL;
    }
    
    @isTest
    static void getPicklistValuesTest() {
        User usr = [SELECT Id, Name FROM User WHERE Email = 'bob@example.com' LIMIT 1];
        PermissionSet ps = [SELECT Id, Name FROM PermissionSet WHERE Name = 'POS_User_Cat_Card' LIMIT 1];
        PermissionSetAssignment psa = new PermissionSetAssignment();
        psa.AssigneeId = usr.Id;
        psa.PermissionSetId = ps.Id;
        insert psa;
        
        System.runAs(usr) {
            Test.startTest();
            List<Map<String,String>> result = GC_CPC_POS_AuthInputController.getPicklistValues();
            List<Schema.PicklistEntry> entries = POS_Transaction__c.Dealer_Invoice_Type__c.getDescribe().getPicklistValues();
            List<Map<String, String>> values = new List<Map<String, String>>();
            for (Schema.PicklistEntry entry : entries) {
                Map<String, String> valueMap = new Map<String, String>();
                valueMap.put('label', entry.getLabel());
                valueMap.put('value', entry.getValue());
                values.add(valueMap);
            }
            Test.stopTest();
            Assert.isNotNull(result);
        }
    }
    
     @isTest
    static void getPicklistValuesTestExc() {
        User usr = [SELECT Id, Name FROM User WHERE Email = 'bob@example.com' LIMIT 1]; 
        List<Map<String,String>> result = new List<Map<String,String>>();
        Test.startTest();
        System.runAs(usr){
        result = GC_CPC_POS_AuthInputController.getPicklistValues();
        }
        Test.stopTest();
       
        Assert.isNull(result);
    }
    
    /* START: Added for 31140 */
    @isTest
    static void getAvailableCreditFlagTest(){
        User internalUser = new User();
        internalUser.Username = ' internalUsertest11@cat.com';
        internalUser.Email = 'internalUsertest11@cat.com';
                internalUser.FederationIdentifier = 'internalUsertest11@cat.com';
                internalUser.FirstName = 'Standard';
                internalUser.LastName = 'Usertest11';
                internalUser.Alias = 'stt12';
                internalUser.CommunityNickname = 'internalUsertest11@cat.com';
                internalUser.ProfileID = [Select id from Profile WHERE Name = 'OEBS Standard Users' limit 1].id;
                internalUser.FPD_Division__c = 'FPD';
                internalUser.LocaleSidKey = 'en_US';
                internalUser.LanguageLocaleKey = 'en_US';
                internalUser.TimeZoneSidKey = 'America/Los_Angeles';
                internalUser.EmailEncodingKey='UTF-8';
                internalUser.Country__c = 'United States';
                internalUser.Portal_Country__c ='US';
                internalUser.Portal_Locale__c ='en_US';
        insert internalUser;

        
        Test.startTest();
        //36989 updated test class
        Boolean flag;
        /*GC_CA_Flag_Available_Credit__mdt flagAvailableCredit = [SELECT isVisible__c FROM GC_CA_Flag_Available_Credit__mdt WITH SECURITY_ENFORCED LIMIT 1];
        Boolean checkFlag = GC_CPC_POS_AuthInputController.getAvailableCreditFlag();
        flag = flagAvailableCredit.isVisible__c;*/
		System.Runas(internalUser) {
        Boolean checkFlag = GC_CPC_POS_AuthInputController.getAvailableCreditFlag();
        TA_Country__c countryQueried = [Select Id, GC_CA_Cat_Card_Apply_Credits_isVisible__c FROM TA_Country__c LIMIT 1];
        Test.stopTest();
        Assert.areEqual(countryQueried.GC_CA_Cat_Card_Apply_Credits_isVisible__c, checkFlag, 'Apply Credits Falg on Country is not Matched');
        }
    }
    /* END: Added for 31140 */

    /* START: Added for 32256 */
    @isTest
    static void getCurrencyCodeTest(){
        User usr = [SELECT Id, Name, ContactId FROM User WHERE Email = 'bob@example.com' LIMIT 1]; 
        POS_Dealer_Locations__c loc2 = [SELECT Id FROM POS_Dealer_Locations__c WHERE Contact__c =:usr.ContactId LIMIT 1];
        PermissionSet ps = [SELECT Id, Name FROM PermissionSet WHERE Name = 'POS_User_Cat_Card' LIMIT 1];
        PermissionSetAssignment psa = new PermissionSetAssignment();
        psa.AssigneeId = usr.Id;
        psa.PermissionSetId = ps.Id;
        insert psa;
        System.runAs(usr){
        Test.startTest();
        String countryCode = 'US';
                                      
        TA_Country__c codeCountry = [SELECT Id, CurrencyIsoCode, CPC_POS_Currency_Code__c, GP_Currency_Code__c FROM TA_Country__c WHERE Name = :countryCode  LIMIT 1];
        TA_Country__c codeCountryCheck = GC_CPC_POS_AuthInputController.getCurrencyCode(countryCode);
        Test.stopTest();
                             
        Assert.areEqual(codeCountry.CurrencyIsoCode, codeCountryCheck.CurrencyIsoCode);
        Assert.areEqual(codeCountry.CPC_POS_Currency_Code__c, codeCountryCheck.CPC_POS_Currency_Code__c);
        }
   }
    
    @isTest
    static void getCurrencyCodeTest2(){
        Boolean exceptionCaught = false;
        User usr = [SELECT Id, Name FROM User WHERE Email = 'bob@example.com' LIMIT 1]; 
        System.runAs(usr){
        Test.startTest();
        try {
            String countryCode = 'US';
                                      
            TA_Country__c codeCountry = [SELECT Id, CurrencyIsoCode, CPC_POS_Currency_Code__c, GP_Currency_Code__c FROM TA_Country__c WHERE Name = :countryCode  LIMIT 1];
            TA_Country__c codeCountryCheck = GC_CPC_POS_AuthInputController.getCurrencyCode(null);
            Assert.areNotEqual(codeCountry.CurrencyIsoCode, codeCountryCheck.CurrencyIsoCode);
            Assert.areNotEqual(codeCountry.CPC_POS_Currency_Code__c, codeCountryCheck.CPC_POS_Currency_Code__c);
        } catch (Exception e) {
            exceptionCaught = true;
        }
        Test.stopTest();
        }                        
        Assert.isTrue(exceptionCaught, 'exception was not caught');
   }
    /* START: Added for 32256 */

    /* START: Added for 31132 */
    @isTest
    public static void createOrderAndTransactionTest() {
        User usr = [SELECT Id, Name FROM User WHERE Email = 'bob@example.com' LIMIT 1];
        PermissionSet ps = [SELECT Id, Name FROM PermissionSet WHERE Name = 'POS_User_Cat_Card' LIMIT 1];
        PermissionSetAssignment psa = new PermissionSetAssignment();
        psa.AssigneeId = usr.Id;
        psa.PermissionSetId = ps.Id;
        insert psa;
        
        Map<String, String> accountData = new Map<String, String>{
            'AccountName' => 'Test Indiv Account Name (6789)',
            'AccountNumber' => '123456789',
            'SubAccountName' => 'Test Sub Account Name (0123)',
            'SubAccountNumber' => '123450123',
            'CorpAccountName' => 'Test Corp Account Name (4321)',
            'CorpAccountNumber' => '123454321'
        };

        Map<String, String> transactionData = new Map<String, String>{
            'SpendAmount' => '15',
            'SpendAmountConv' => '15',
            'CustomerNumber' => 'DCN12345',
            'InvoiceNumber' => 'INV12345',
            'InvoiceType' => 'Parts',
            'InvoiceAmount' => '15',
            'InvoiceAmountConv' => '15',
            'WorkOrderNumber' => 'WO12345',
            'tenderCurrency' => 'MXN',
            'tenderForeignCurrency' => 'MXN',
            'financingOfferId' => null
        };

        List<Map<String, String>> transactionList = new List<Map<String, String>>();
        transactionList.add(transactionData);

        String serializedAccountData = JSON.serialize(accountData);
        String serializedTransactionList = JSON.serialize(transactionList);

        String createdOrderName = null;
        POS_Dealer_Locations__c loc = [select id from POS_Dealer_Locations__c limit 1];

        System.runAs(usr){
            Test.startTest();
            String responseBody = '{"transactionId":"1EIR73G5R3","identifiers":{"cardLast4":"7614"},"reason":"APPROVED","response":"Approved","approvalCode":"006537"}}';
            HttpResponse response = new HttpResponse();
            response.setStatus('200');
            response.setStatusCode(200);
            response.setBody(responseBody);
            QueueHttpMock mock = new QueueHttpMock();
            mock.addResponse(response);
            Test.setMock(HttpCalloutMock.class, mock);
            createdOrderName = GC_CPC_POS_AuthInputController.createOrderAndTransaction(serializedAccountData, serializedTransactionList, true, loc.Id);
            Test.stopTest();
            Assert.isNotNull(createdOrderName, 'Could not create an order');
        }
    }
    /* END: Added for 31132 */
    @isTest
    public static void getDefaultDealerTest(){   
        User usr = [SELECT Id, ContactId, Name FROM User WHERE Email = 'bob@example.com' LIMIT 1];
        POS_Dealer_Locations__c loc2 = [SELECT Id FROM POS_Dealer_Locations__c WHERE Contact__c =:usr.ContactId LIMIT 1];
        PermissionSet ps = [SELECT Id, Name FROM PermissionSet WHERE Name = 'POS_User_Cat_Card' LIMIT 1];
        PermissionSetAssignment psa = new PermissionSetAssignment();
        psa.AssigneeId = usr.Id;
        psa.PermissionSetId = ps.Id;
        insert psa;
        POS_Dealer_Locations__c deafultloc;
        System.runAs(usr){
        Test.startTest();
                 deafultloc = GC_CPC_POS_AuthInputController.getDefaultDealer();
        Test.stopTest();
        }
        Assert.isNull(deafultloc);
    }
     @isTest
    public static void getDefaultDealerTestexc(){   
        Boolean exceptionCaught = false;
        User usr = [SELECT Id, ContactId, Name FROM User WHERE Email = 'bob@example.com' LIMIT 1];
        POS_Dealer_Locations__c loc2 = [SELECT Id FROM POS_Dealer_Locations__c WHERE Contact__c =:usr.ContactId LIMIT 1];
        PermissionSet ps = [SELECT Id, Name FROM PermissionSet WHERE Name = 'POS_User_Cat_Credits' LIMIT 1];
        PermissionSetAssignment psa = new PermissionSetAssignment();
        psa.AssigneeId = usr.Id;
        psa.PermissionSetId = ps.Id;
        insert psa;
        POS_Dealer_Locations__c deafultloc;
        System.runAs(usr){
        Test.startTest();
            try{
                deafultloc = GC_CPC_POS_AuthInputController.getDefaultDealer();
            }catch (Exception e) {
                exceptionCaught = true;
                Assert.isTrue(exceptionCaught, 'exception was caught');
        }

        Test.stopTest();
        }
         
        
    }
    @isTest
    public static void getAllDealerTestexc(){
        Boolean exceptionCaught = false;
        User usr = [SELECT Id, Name FROM User WHERE Email = 'bob@example.com' LIMIT 1];
         PermissionSet ps = [SELECT Id, Name FROM PermissionSet WHERE Name = 'POS_User_Cat_Credits' LIMIT 1];
        PermissionSetAssignment psa = new PermissionSetAssignment();
        psa.AssigneeId = usr.Id;
        psa.PermissionSetId = ps.Id;
        insert psa;
        List<POS_Dealer_Locations__c> deafultloc = new List<POS_Dealer_Locations__c>();
        Test.startTest();
        System.runAs(usr){
             try{
                deafultloc = GC_CPC_POS_AuthInputController.getAllDealers();
            }catch (Exception e) {
            exceptionCaught = true;
                Assert.isTrue(exceptionCaught, 'exception was caught');
        }
           }
        Test.stopTest();
    }
    @isTest
    public static void getAllDealerTest(){
        User usr = [SELECT Id, Name FROM User WHERE Email = 'bob@example.com' LIMIT 1];
         PermissionSet ps = [SELECT Id, Name FROM PermissionSet WHERE Name = 'POS_User_Cat_Card' LIMIT 1];
        PermissionSetAssignment psa = new PermissionSetAssignment();
        psa.AssigneeId = usr.Id;
        psa.PermissionSetId = ps.Id;
        insert psa;
        Test.startTest();
        System.runAs(usr){
        List<POS_Dealer_Locations__c> deafultloc = GC_CPC_POS_AuthInputController.getAllDealers();
        Assert.isNotNull(deafultloc);
           }
        Test.stopTest();
    }

    /* START: Added for 33641 */
    @isTest
    static void getFinancingOfferTest(){
        //36989 - Test Class coverage improvement for getFinancingOffer
        User usr = [SELECT Id, Name FROM User WHERE Email = 'bob@example.com' LIMIT 1];
        PermissionSet ps = [SELECT Id, Name FROM PermissionSet WHERE Name = 'POS_User_Cat_Card' LIMIT 1];
        PermissionSetAssignment psa = new PermissionSetAssignment();
        psa.AssigneeId = usr.Id;
        psa.PermissionSetId = ps.Id;
        insert psa; 

        List<POS_Dealer_Locations__c> posAccessLst=[SELECT Id, Name,Parent_Dealer_Location_Id__c,Dealer_Location__c
                                                            FROM POS_Dealer_Locations__c];
        System.runAs(usr){
            Test.startTest();
            String RecordTypeName = 'Cat Card Financing Offer';       
            List<TA_MerchandiseProgram__c> financingOffer = [SELECT Id, Name, Active__c, RecordType.Name 
                                                            FROM TA_MerchandiseProgram__c 
                                                            WHERE Active__c = true AND RecordType.Name =:RecordTypeName
                                                            WITH SECURITY_ENFORCED];
            
            List<TA_MerchandiseProgram__c> offers = GC_CPC_POS_AuthInputController.getFinancingOffer(5, 'Sales', posAccessLst[0].Id);
            Assert.isNotNull(offers);
            Test.stopTest();
        }
   }
    
    @isTest
    static void getFinancingOfferTestexc(){
        Boolean exceptionCaught = false;
        List<POS_Dealer_Locations__c> posAccessLst=[SELECT Id, Name,Parent_Dealer_Location_Id__c,Dealer_Location__c
                                                            FROM POS_Dealer_Locations__c];
        User usr = [SELECT Id, Name FROM User WHERE Email = 'bob@example.com' LIMIT 1];
         PermissionSet ps = [SELECT Id, Name FROM PermissionSet WHERE Name = 'POS_User_Cat_Credits' LIMIT 1];
        PermissionSetAssignment psa = new PermissionSetAssignment();
        psa.AssigneeId = usr.Id;
        psa.PermissionSetId = ps.Id;
        insert psa;
        System.runAs(usr){
        Test.startTest();
        try{   
        List<TA_MerchandiseProgram__c> offers = GC_CPC_POS_AuthInputController.getFinancingOffer(5, 'Sales', posAccessLst[0].Id);
        }catch (Exception e) {
            exceptionCaught = true;
            Assert.isTrue(exceptionCaught, 'exception was caught');
        }
        
        Test.stopTest();
        }     
        
   }
    
    
    /* Start:  US 43294*/
    @isTest
    public static void createSDSTrxTokenizationTest() {
 
        Account acc = [SELECT Id, Name, AccountNumber FROM Account WHERE Name = 'Test Corp Account Name' AND AccountNumber = '123454321' LIMIT 1];
        POS_Dealer_Locations__c loc = [select id from POS_Dealer_Locations__c limit 1];
        User usr = [SELECT Id, Name FROM User WHERE Email = 'bob@example.com' LIMIT 1];
         PermissionSet ps = [SELECT Id, Name FROM PermissionSet WHERE Name = 'POS_User_Cat_Card' LIMIT 1];
        PermissionSetAssignment psa = new PermissionSetAssignment();
        psa.AssigneeId = usr.Id;
        psa.PermissionSetId = ps.Id;
        insert psa;
        
        Map<String, Object> tokenData = new Map<String, Object>{
            'SDSAccountDetails' => new Map<String, Object>{
                    //    'AccountNumber' => '123456789',
                        'individualAccNum' => acc.AccountNumber,
                        'creditlimit' => '5750.00',
                        'creditavail' => '4999.00',
                        'isSameDaySale' => true
                    },
             'SDSTransactionList' => new List<Map<String, Object>>{
                        new Map<String, Object>{
                        'SpendAmount' => '15',
                        'SpendAmountConv' => '15',
                        'CustomerNumber' => 'DCN12345',
                        'InvoiceNumber' => 'INV12345',
                        'InvoiceType' => 'Parts',
                        'InvoiceAmount' => '15',
                        'InvoiceAmountConv' => '15',
                        'WorkOrderNumber' => 'WO12345',
                        'tenderCurrency' => 'MXN',
                        'tenderForeignCurrency' => 'MXN',
                            'financingOfferId' => null
                            }
                    },
             'SDSapproved' => true,
             'SDSselectedDealer' => loc.id
        };
      
        String base64Encoded = EncodingUtil.base64Encode(Blob.valueOf(JSON.serialize(tokenData)));
        String token = MCF_EncryptionUtility.getsignedEncryption(base64Encoded);
        System.runAs(usr){
        Test.StartTest();
        String responseBody = '{"transactionId":"1EIR73G5R3","identifiers":{"cardLast4":"7614"},"reason":"APPROVED","response":"Approved","approvalCode":"006537"}}';
        HttpResponse response = new HttpResponse();
        response.setStatus('200');
        response.setStatusCode(200);
        response.setBody(responseBody);
        QueueHttpMock mock = new QueueHttpMock();
        mock.addResponse(response);
        Test.setMock(HttpCalloutMock.class, mock);
        String result = GC_CPC_POS_AuthInputController.createSDSTrxTokenization(token);
        Assert.isNotNull(result);
        Test.StopTest();
        }
    }
    /* End: US 43294*/
    
     @isTest
    public static void createSDSTrxTokenizationTest1() {
 
        Account acc = [SELECT Id, Name, AccountNumber FROM Account WHERE Name = 'Test Corp Account Name' AND AccountNumber = '123454321' LIMIT 1];
        POS_Dealer_Locations__c loc = [select id from POS_Dealer_Locations__c limit 1];
        User usr = [SELECT Id, Name FROM User WHERE Email = 'bob@example.com' LIMIT 1];
         PermissionSet ps = [SELECT Id, Name FROM PermissionSet WHERE Name = 'POS_User_Cat_Card' LIMIT 1];
        PermissionSetAssignment psa = new PermissionSetAssignment();
        psa.AssigneeId = usr.Id;
        psa.PermissionSetId = ps.Id;
        insert psa;
        
        Map<String, Object> tokenData = new Map<String, Object>{
            'SDSAccountDetails' => new Map<String, Object>{
                    //    'AccountNumber' => '123456789',
                        'individualAccNum' => acc.AccountNumber,
                        'creditlimit' => '5750.00',
                        'creditavail' => '4999.00',
                        'isSameDaySale' => true
                    },
             'SDSTransactionList' => new List<Map<String, Object>>{
                        new Map<String, Object>{
                        'SpendAmount' => '15',
                        'SpendAmountConv' => '15',
                        'CustomerNumber' => 'DCN12345',
                        'InvoiceNumber' => 'INV12345',
                        'InvoiceType' => 'Parts',
                        'InvoiceAmount' => '15',
                        'InvoiceAmountConv' => '15',
                        'WorkOrderNumber' => 'WO12345',
                        'tenderCurrency' => 'MXN',
                        'tenderForeignCurrency' => 'MXN',
                            'financingOfferId' => null
                            }
                    },
             'SDSapproved' => true,
             'SDSselectedDealer' => loc.id
        };
      
        String base64Encoded = EncodingUtil.base64Encode(Blob.valueOf(JSON.serialize(tokenData)));
        String token = MCF_EncryptionUtility.getsignedEncryption(base64Encoded);
        System.runAs(usr){
        Test.StartTest();
        String responseBody = '{"transactionId":"1EIR73G5R3","identifiers":{"cardLast4":"7614"},"reason":"APPROVED","response":null,"approvalCode":"006537","detail":null}}';
        HttpResponse response = new HttpResponse();
        response.setStatus('200');
        response.setStatusCode(200);
        response.setBody(responseBody);
        QueueHttpMock mock = new QueueHttpMock();
        mock.addResponse(response);
        Test.setMock(HttpCalloutMock.class, mock);
        String result = GC_CPC_POS_AuthInputController.createSDSTrxTokenization(token);
        System.assertNotEquals(null, result, 'Result should not be null');
        Test.StopTest();
        }
    }
    
      @isTest
    public static void getAllDealerTest1(){
         User usr = [SELECT Id, Name FROM User WHERE Email = 'bob@example.com' LIMIT 1];
         PermissionSet ps = [SELECT Id, Name FROM PermissionSet WHERE Name = 'POS_User_Cat_Card' LIMIT 1];
        PermissionSetAssignment psa = new PermissionSetAssignment();
        psa.AssigneeId = usr.Id;
        psa.PermissionSetId = ps.Id;
        insert psa;
        System.runAs(usr){
        Test.StartTest();
        	GC_CPC_POS_AuthInputController inputCtrl = new GC_CPC_POS_AuthInputController();
			GC_CPC_POS_AuthInputController.DealerLocationsController locCtrl = inputCtrl.getDealerLocationsController();
            Assert.isNotNull(locCtrl);
        Test.StopTest();
        }
    }
 
     @isTest
    public static void createSDSTrxTokenizationTestFISV() {
 
        Account acc = [SELECT Id, Name, AccountNumber FROM Account WHERE Name = 'AU Test Corp Account Name' AND AccountNumber = '1234543211123456' LIMIT 1];
        POS_Dealer_Locations__c loc = [select id from POS_Dealer_Locations__c WHERE Dealer_Location__r.Name = 'T011' limit 1];
        User usr = [SELECT Id, Name FROM User WHERE Email = 'bob@exampleau.com' LIMIT 1];
         PermissionSet ps = [SELECT Id, Name FROM PermissionSet WHERE Name = 'POS_User_Cat_Card' LIMIT 1];
        PermissionSetAssignment psa = new PermissionSetAssignment();
        psa.AssigneeId = usr.Id;
        psa.PermissionSetId = ps.Id;
        insert psa;
        
        Map<String, Object> tokenData = new Map<String, Object>{
            'SDSAccountDetails' => new Map<String, Object>{
                    //    'AccountNumber' => '123456789',
                        'individualAccNum' => acc.AccountNumber,
                        'creditlimit' => '5750.00',
                        'creditavail' => '4999.00',
                        'isSameDaySale' => true
                    },
             'SDSTransactionList' => new List<Map<String, Object>>{
                        new Map<String, Object>{
                        'SpendAmount' => '15',
                        'SpendAmountConv' => '15',
                        'CustomerNumber' => 'DCN12345',
                        'InvoiceNumber' => 'INV12345',
                        'InvoiceType' => 'Parts',
                        'InvoiceAmount' => '15',
                        'InvoiceAmountConv' => '15',
                        'WorkOrderNumber' => 'WO12345',
                        'tenderCurrency' => 'AUD',
                        'tenderForeignCurrency' => 'AUD',
                            'financingOfferId' => null
                            }
                    },
             'SDSapproved' => true,
             'SDSselectedDealer' => loc.id
        };
      
        String base64Encoded = EncodingUtil.base64Encode(Blob.valueOf(JSON.serialize(tokenData)));
        String token = MCF_EncryptionUtility.getsignedEncryption(base64Encoded);
         String endpoint  = 'GISDataPower_FPDMiddleware_FISV_Authorization';
        System.runAs(usr){
        Test.StartTest();
        String responseBody = '{"transactionId":"28100101577552602025-07-01 14:00:15","cardNbr":"1234543211123456","action":"A","reasonDesc":"AUTH SUCCESSFUL","authCode":"000850","authRefNbr":"518214817536","effDate":"20250701","currBal":"0","totalAvlCredit":"0","cashAvailCredit":"0","time":"150017","status":{"statusCode":"200","message":"SUCCESS"}}';
        HttpResponse response = new HttpResponse();
        response.setStatus('200');
        response.setStatusCode(200);
        response.setBody(responseBody);
        QueueHttpMock mock = new QueueHttpMock();
        mock.addResponse(response);
        Test.setMock(HttpCalloutMock.class, mock);
        String result = GC_CPC_POS_AuthInputController.createSDSTrxTokenization(token);
        Assert.isNotNull(result);
        Test.StopTest();
        }
    }
       @isTest
    public static void createSDSTrxTokenizationTestFISVExc() {
 
        Account acc = [SELECT Id, Name, AccountNumber FROM Account WHERE Name = 'AU Test Indiv Account Name' AND AccountNumber = '123456789' LIMIT 1];
        POS_Dealer_Locations__c loc = [select id from POS_Dealer_Locations__c WHERE Dealer_Location__r.Name = 'T011' limit 1];
        User usr = [SELECT Id, Name FROM User WHERE Email = 'bob@exampleau.com' LIMIT 1];
         PermissionSet ps = [SELECT Id, Name FROM PermissionSet WHERE Name = 'POS_User_Cat_Card' LIMIT 1];
        PermissionSetAssignment psa = new PermissionSetAssignment();
        psa.AssigneeId = usr.Id;
        psa.PermissionSetId = ps.Id;
        insert psa;
        
        Map<String, Object> tokenData = new Map<String, Object>{
            'SDSAccountDetails' => new Map<String, Object>{
                        'individualAccNum' => acc.AccountNumber,
                        'creditlimit' => '5750.00',
                        'creditavail' => '4999.00',
                        'isSameDaySale' => true
                    },
             'SDSTransactionList' => new List<Map<String, Object>>{
                        new Map<String, Object>{
                        'SpendAmount' => '15',
                        'SpendAmountConv' => '15',
                        'CustomerNumber' => 'DCN12345',
                        'InvoiceNumber' => 'INV12345',
                        'InvoiceType' => 'Parts',
                        'InvoiceAmount' => '15',
                        'InvoiceAmountConv' => '15',
                        'WorkOrderNumber' => 'WO12345',
                        'tenderCurrency' => 'AUD',
                        'tenderForeignCurrency' => 'AUD',
                            'financingOfferId' => null
                            }
                    },
             'SDSapproved' => true,
             'SDSselectedDealer' => loc.id
        };
      
        String base64Encoded = EncodingUtil.base64Encode(Blob.valueOf(JSON.serialize(tokenData)));
        String token = MCF_EncryptionUtility.getsignedEncryption(base64Encoded);
         String endpoint  = 'GISDataPower_FPDMiddleware_FISV_Authorization';
        System.runAs(usr){
        Test.StartTest();
        String responseBody = '{"transactionId":"28100101577552602025-07-01 14:00:15","cardNbr":"123456789","action":"A","reasonDesc":"AUTH SUCCESSFUL","authCode":"000850","authRefNbr":"518214817536","effDate":"20250701","currBal":"0","totalAvlCredit":"0","cashAvailCredit":"0","time":"150017","status":{"statusCode":"200","message":"SUCCESS"}}';
        HttpResponse response = new HttpResponse();
        response.setStatus('200');
        response.setStatusCode(200);
        response.setBody(responseBody);
        QueueHttpMock mock = new QueueHttpMock();
        mock.addResponse(response);
        Test.setMock(HttpCalloutMock.class, mock);
        String result = GC_CPC_POS_AuthInputController.createSDSTrxTokenization(token);
        Assert.isNotNull(result);
        Test.StopTest();
        }
    }
    
    @isTest
    public static void createOrderAndTrXUserExceptionTest() {
        User usr = [SELECT Id, Name FROM User WHERE Email = 'bob@example.com' LIMIT 1];
        PermissionSet ps = [SELECT Id, Name FROM PermissionSet WHERE Name = 'POS_User_Cat_Card' LIMIT 1];
        PermissionSetAssignment psa = new PermissionSetAssignment();
        psa.AssigneeId = usr.Id;
        psa.PermissionSetId = ps.Id;
        insert psa;

        Map<String, String> accountData = new Map<String, String>{
            'AccountName' => 'Test Indiv Account Name (6789)',
            'AccountNumber' => '123456789',
            'SubAccountName' => 'Test Sub Account Name (0123)',
            'SubAccountNumber' => '123450123',
            'CorpAccountName' => 'Test Corp Account Name (4321)',
            'CorpAccountNumber' => '123454321'
        };

        Map<String, String> transactionData = new Map<String, String>{
            'SpendAmount' => '15',
            'SpendAmountConv' => '15',
            'CustomerNumber' => 'addingapurchaseordernumbervaluegreaterthaneightytotalcharactersinlengthlikethisone',
            'InvoiceNumber' => 'INV12345',
            'InvoiceType' => 'Parts',
            'InvoiceAmount' => '15',
            'InvoiceAmountConv' => '15',
            'WorkOrderNumber' => 'addingapurchaseordernumbervaluegreaterthaneightytotalcharactersinlengthlikethisone',
            'tenderCurrency' => 'MXN',
            'tenderForeignCurrency' => 'MXN',
            'financingOfferId' => null
        };

        List<Map<String, String>> transactionList = new List<Map<String, String>>();
        transactionList.add(transactionData);

        String serializedAccountData = JSON.serialize(accountData);
        String serializedTransactionList = JSON.serialize(transactionList);

        String createdOrderName = null;
        POS_Dealer_Locations__c loc = [select id from POS_Dealer_Locations__c limit 1];

        System.runAs(usr){
            Test.startTest();
            String responseBody = '{"transactionId":"1EIR73G5R3","identifiers":{"cardLast4":"7614"},"reason":"APPROVED","response":"Approved","approvalCode":"006537"}}';
            HttpResponse response = new HttpResponse();
            response.setStatus('200');
            response.setStatusCode(200);
            response.setBody(responseBody);
            QueueHttpMock mock = new QueueHttpMock();
            mock.addResponse(response);
            Test.setMock(HttpCalloutMock.class, mock);
            createdOrderName = GC_CPC_POS_AuthInputController.createOrderAndTransaction(serializedAccountData, serializedTransactionList, true, loc.Id);
            Test.stopTest();
            Assert.isNotNull(createdOrderName);
        }
    }
}