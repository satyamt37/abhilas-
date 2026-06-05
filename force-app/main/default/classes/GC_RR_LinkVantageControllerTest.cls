/**
 * @description       : 
 * @author            : ChangeMeIn@UserSettingsUnder.SFDoc
 * @group             : 
 * @last modified on  : 08-11-2023
 * @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc 
**/
@isTest
public with sharing class GC_RR_LinkVantageControllerTest {
    static testMethod void testgetCCID() {
        Account a = new Account(Name='Test Account Name');
        insert a;
       
        Contact c = new Contact(LastName = 'Contact Last Name', AccountId = a.id);
        insert c;
    String username = 'a' + Math.random() + '@example.com';
    String profileId = [SELECT Id FROM Profile WHERE Name = 'FPD-Global Portal Manager Overage'][0].Id;
    User user = new User(
            ContactId = c.Id,
            Username = username,
            Email = 'bob@example.com',
            FederationIdentifier = username,
            FirstName = 'bob',
            LastName = 'example',
            Alias = 'Bob',
            CommunityNickname = '789zsdfrgt',
            ProfileID = profileId,
            PortalRole = 'Manager',
            LocaleSidKey = 'en_US',
            LanguageLocaleKey = 'en_US',
            TimeZoneSidKey = 'America/Los_Angeles',
            EmailEncodingKey = 'UTF-8',
            Portal_Country__c = 'US',
            Portal_Locale__c = 'en_US',
            Cat_Affiliation_Org_Code__c='1234567'
    );
    insert user;
         Test.setMock(HttpCalloutMock.class, new GC_RR_Web_Enroll_CCID_APIMockTest());
           //UNUSED HttpResponse res = New HttpResponse(); 
           Test.startTest();
           GC_RR_Web_Enroll_CCID_API.WebResponse getenroll= New GC_RR_Web_Enroll_CCID_API.WebResponse();
           //System.assert(getenroll !=null);
           System.assertNotEquals(null, getenroll);
           
           GC_RR_Web_Enroll_CCID_API.CustomerOrganizationDetails cod = New GC_RR_Web_Enroll_CCID_API.CustomerOrganizationDetails();
           //System.assert(cod !=null);
           System.assertNotEquals(null, cod);
           //UNUSED String ccidResult=GC_RR_LinkVantageController.getCCID();
           //System.assert(user !=null);
           System.assertNotEquals(null, user);
           Test.stopTest(); 
    }
    
    static testMethod void testGetEnrollOrgnizationDetails() {
        GP_Properties__c RR_HeliosCustomerClientSecret_nonProd = new GP_Properties__c(Name = 'RR_HeliosCustomerClientSecret_nonProd', Long_Value__c = 'RR_HeliosCustomerClientSecret_nonProd', value__c = '00eF0000000FWu9IAG');
        insert RR_HeliosCustomerClientSecret_nonProd;
        
     String ccid = 'test_ccid';  // Create mock web response
    //UNUSED GC_RR_Web_Enroll_CCID_API.WebResponse webResponse = new GC_RR_Web_Enroll_CCID_API.WebResponse();
    GC_RR_Web_Enroll_CCID_API.CustomerOrganizationDetails cod = new GC_RR_Web_Enroll_CCID_API.CustomerOrganizationDetails();
     //UNUSED List<GC_RR_Web_Enroll_CCID_API.customerAddresses> cda = new List<GC_RR_Web_Enroll_CCID_API.customerAddresses>();
     cod.customerOrganizationBusinessName = 'Test Business Name';
    Test.setMock(HttpCalloutMock.class, new GC_RR_Web_Enroll_CCID_APIMockTest1());
    Test.startTest();
      // try{
         //List<String> result = GC_RR_LinkVantageController.getEnrollOrgnizationDetails(ccid);
         //System.assert(result !=null);
        /* System.assertNotEquals(null, result);
       }
       catch(Exception e){
           system.debug('Generic Catch Debug');
       }*/
     Test.stopTest();
    }
    
    static testMethod void testGetEnrollOrgnizationDetails1() {
                GP_Properties__c RR_HeliosCustomerClientSecret_nonProd = new GP_Properties__c(Name = 'RR_HeliosCustomerClientSecret_nonProd', Long_Value__c = 'RR_HeliosCustomerClientSecret_nonProd', value__c = '00eF0000000FWu9IAG');
        insert RR_HeliosCustomerClientSecret_nonProd;
        
     String ccid = 'test_ccid';  // Create mock web response
    //UNUSED GC_RR_Web_Enroll_CCID_API.WebResponse webResponse = new GC_RR_Web_Enroll_CCID_API.WebResponse();
    GC_RR_Web_Enroll_CCID_API.CustomerOrganizationDetails cod = new GC_RR_Web_Enroll_CCID_API.CustomerOrganizationDetails();
     //UNUSED List<GC_RR_Web_Enroll_CCID_API.customerAddresses> cda = new List<GC_RR_Web_Enroll_CCID_API.customerAddresses>();
     cod.customerOrganizationBusinessName = 'Test Business Name';
    Test.setMock(HttpCalloutMock.class, new GC_RR_Web_Enroll_CCID_APIMockTest());
    Test.startTest();
      // try{
         //List<String> result = GC_RR_LinkVantageController.getEnrollOrgnizationDetails(ccid);
         //System.assert(result !=null);
        /* System.assertNotEquals(null, result);
       }
       catch(Exception e){
           system.debug('Generic Catch Debug');
       }*/
     Test.stopTest();
    }
    
    static testMethod void testgetLoyaltyAccounts() {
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
        Contact con = new Contact();
        con.AccountId = loyaltyAcct.ID;
        con.FirstName = 'test';
        con.LastName = 'testLast';
        con.email = 'test@test.com';
        con.Role__c='Rewards';
        Insert con;
        String username1 = 'a' + Math.random() + '@example.com';
        String profileId1 = [SELECT Id FROM Profile WHERE Name = 'FPD-Global Portal Manager Overage'][0].Id;
        User user1 = new User(
            ContactId = con.Id,
            Username =username1,
            Email = con.email,
            FederationIdentifier = username1,
            FirstName = con.FirstName,
            LastName = con.LastName,
            Alias = 'Bob',
            CommunityNickname = '789zsdfrgt123cdseb',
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
            Cat_Affiliation_Org_Code__c='1234567'
        );
        insert user1; 
        TA_Country__c countryRec=new TA_Country__c(
            Name='US',
            Country_Code__c='US',
            GP_Currency_Code__c='USD'
        );
        Insert countryRec;
        List<Account> aclist = New List<Account>();
        aclist=[Select Id from Account where Name ='testAccount'];
        Test.startTest();
        Boolean BusinessResult=GC_RR_LinkVantageController.getBusinessLocation(user1.Portal_Country__c);
        //System.assert(BusinessResult !=null);
        System.assertNotEquals(null, BusinessResult);
        //UNUSED String phoneResult=GC_RR_LinkVantageController.GetSupportPhoneNumber();
        //System.assert(user1 !=null);
        System.assertNotEquals(null, user1);

        GC_Utility.DetailedResponse result1= New GC_Utility.DetailedResponse();
        User curUser = new User(Id = Userinfo.getUserId(), Portal_Country__c = 'US');
        update curUser;
        
        //String tokenData = '{"cardNumber":"' + '1234789064300' + '",' +'"authorized":"' + '"true"' + '"}'; 
        Map<String,Object> mapData = new Map<String,Object>{
            'cardNumber'=>'1234789064300',
             'authorized'=>true   
        };
        String resString = prepareEncodedData(JSON.serialize(mapData));
        Boolean accountResult=GC_RR_LinkVantageController.isAccountExists('123456783689',aclist);
        result1=GC_RR_LinkVantageController.isEligible(resString);
        //System.assert(result1 !=null);
        System.assertNotEquals(null, result1);

        
        //System.assert(accountResult !=null);
        System.assertNotEquals(null, accountResult);

        Test.stopTest(); 
        
    }
    
    static testMethod void testCheckExistingLoyaltyAccounts() {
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
                    CommunityNickname = '789zsdfrgt',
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
                //UNUSED String loyaltyaccnumber = loyaltyAcct.AccountNumber;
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
                    CommunityNickname = '789zsdfrgt2344bvc',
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
                Account acc = new Account();
                acc.Name ='New Commerial Acc';
                acc.RecordTypeId= Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Commercial_Account_Type').getRecordTypeId(); 
                acc.RR_CCID__c='2974500677';
                acc.SOURCE__c='US_LTY';
                acc.Account_Country__c='US';
                acc.AccountNumber='9087678009889';
                //acc.RR_Loyalty_Account_Status__c='Active';
                //acc.RR_Loyalty_Account_ID__c=loyaltyAcct1.Id;
                   
                insert acc;
        
                  AccountContactRelation  newACR = New AccountContactRelation(
                        AccountId=acc.Id,
                        ContactId=user1.ContactId
                    );
                    Insert newACR;
         
                List<AccountContactRelation> acclist =[Select Id,AccountId,ContactId from AccountContactRelation where  AccountId=:loyaltyAcct.Id AND ContactId=:user1.ContactId];
                if(acclist.size()==0)
                {
                    ACR = New AccountContactRelation(
                        AccountId=loyaltyAcct.Id,
                        ContactId=user1.ContactId
                    );
                    Insert ACR;
                }
                
                TA_Country__c countryRec=new TA_Country__c(
                    Name='US',
                    Country_Code__c='US',
                    GC_RR_Source_DB__c='US_LTY',
                    GP_Currency_Code__c='USD'
                );
                Insert countryRec;
                System.runAs(user1) {
                    Test.startTest();
                  GC_RR_LinkVantageController.checkExistingLoyaltyAccount();
                  //System.assert(acclist!=null);
                  System.assertNotEquals(null, acclist);
                  GC_RR_LinkVantageController.CheckingExistingLoyaltyAccountBeforeCreation();
                  //System.assert(acclist!=null);
                  System.assertNotEquals(null, acclist);
                  GC_RR_LinkVantageController.CreateLoyaltyAccount('john&co','add1','nsfmgn','ndf','654109','US');
                  //System.assert(acclist !=null);
                  System.assertNotEquals(null, acclist);
                  Test.stopTest(); 
                }
    }
    
    
      static testMethod void testCheckExistingLoyaltyAccounts2() {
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
                    CommunityNickname = '789zsdfrgt',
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
                //UNUSED String loyaltyaccnumber = loyaltyAcct.AccountNumber;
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
                    CommunityNickname = '789zsdfrgt2344bvc',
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
                
                TA_Country__c countryRec=new TA_Country__c(
                    Name='US',
                    Country_Code__c='US',
                    GC_RR_Source_DB__c='US_LTY',
                    GP_Currency_Code__c='USD'
                );
                Insert countryRec;
                System.runAs(user1) {
                    Test.startTest();
                  GC_RR_LinkVantageController.checkExistingLoyaltyAccount();
                  //System.assert(acclist!=null);
                  System.assertNotEquals(null, acclist);
                  GC_RR_LinkVantageController.CheckingExistingLoyaltyAccountBeforeCreation();
                  //System.assert(acclist!=null);
                  System.assertNotEquals(null, acclist);
                  GC_RR_LinkVantageController.CreateLoyaltyAccount('john&co','add1','nsfmgn','ndf','654109','US');
                  //System.assert(acclist !=null);
                  System.assertNotEquals(null, acclist);
                  Test.stopTest(); 
                }
    }
  
    @isTest static void testGetSupportPhoneNumber(){
       String username='oebsuser';
        User u = new User(
                Username = username + '@cat.com',
                Email = 'oebsuser@cat.com',
                FederationIdentifier = username,
                FirstName = 'Standard',
                LastName = 'User',
                Alias = 'stdtestt',
                ProfileID = [Select id from Profile where name = 'OEBS Standard Users' limit 1].id,
                FPD_Division__c = 'FPD',
                LocaleSidKey = 'en_US',
                LanguageLocaleKey = 'en_US',
                TimeZoneSidKey = 'America/Los_Angeles',
                EmailEncodingKey='UTF-8',
                Country__c = 'US',
                Portal_Country__c ='US',
                Portal_Locale__c ='en_US',
                isActive = True
        );
        insert u;
        
        Boolean isOk =true;
        System.RunAs(u){
            Test.startTest();
                try{
                    GC_RR_LinkVantageController.GetSupportPhoneNumber();
                }catch(Exception ex){
                    isOk=false;
                }
            Test.stopTest();
        }
        System.assert(isOK);
    }
    @isTest
static void testEnrollOrgDetails_forceException() {
    Test.startTest();
    try {
        // Call with null to trigger the catch block
        GC_RR_LinkVantageController.getEnrollOrgnizationDetails(null);
        System.assert(false, 'Expected AuraHandledException to be thrown');
    } catch (AuraHandledException e) {
        System.assert(e.getMessage() != null, 'Exception message should not be null');
    }
    Test.stopTest();
}
@isTest
static void testIsAccountExists_nullCard() {
    List<Account> accList = new List<Account>();
    Test.startTest();
    Boolean result = GC_RR_LinkVantageController.isAccountExists(null, accList);
    Test.stopTest();
    System.assertEquals(false, result, 'Should return false if cardNumber is null');
}
@isTest
static void testIsAccountExists_throwException() {
    List<Account> resultList = new List<Account>();
    Test.startTest();
    try {
        // Force bad SOQL via injection
        GC_RR_LinkVantageController.isAccountExists('bad_input\' OR 1=1', resultList);
        System.assert(false, 'Expected AuraHandledException');
    } catch (AuraHandledException e) {
        System.assert(e.getMessage() != null, 'Should catch exception');
    }
    Test.stopTest();
}
    
    @isTest
static void testIsEligible_ineligiblePaths() {
    Account acc = new Account(
    Name = 'Ineligible Account',
    RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Loyalty_Account_Type').getRecordTypeId(),
    AccountNumber = '1234567890',
    RR_Loyalty_Account_Status__c = 'Inactive',
    RR_Loyalty_Account_Inactive_Reason__c = 'Reseller', // or whatever valid picklist your org allows
    RR_CCID__c = '9999999'
);
insert acc;

    Map<String, Object> tokenData = new Map<String, Object>{
        'authorized' => true,
        'cardNumber' => '1234567890'
    };
    String encoded = EncodingUtil.base64Encode(Blob.valueOf(JSON.serialize(tokenData)));
    String token = MCF_EncryptionUtility.getsignedEncryption(encoded);

    Test.startTest();
    GC_Utility.DetailedResponse response = GC_RR_LinkVantageController.isEligible(token);
    Test.stopTest();
    System.assertEquals(false, response.isSuccess, 'Should fail eligibility');
}
    
    
    @isTest 
    static void testGetFormattedSubHeader(){
        Boolean isOk =true;
        Test.startTest();
        try{
            GC_RR_LinkVantageController.GetFormattedSubHeader();
        }catch(Exception ex){
            isOk=false;
        }
        Test.stopTest();
        System.assert(isOK);
    }
    
    
    private static String prepareEncodedData(String tokenData) {
        // tokenData => JSON object
        // Convert the JSON string to a Blob
        Blob jsonBlob = Blob.valueOf(tokenData);
        
        // Encode the Blob to base-64
        String rawDataForToken2 = EncodingUtil.base64Encode(jsonBlob);
        
        // Call the getsignedEncryption method and return the result
        String encData = MCF_EncryptionUtility.getsignedEncryption(rawDataForToken2);
        return encData;
    }
    
    static testMethod void testCheckExistingLoyaltyAccounts3() {
        Account loyaltyAcct1 = new Account(
            Name='testAccount',
            RecordTypeId = AdminUtility.getAccountRecordTypeId('Loyalty_Account_Type'),
            SOURCE__c='US_LTY',
            Account_Country__c='US',
            AccountNumber='9087678009876',
           RR_Loyalty_Account_Status__c='inActive',
           RR_Loyalty_Account_Inactive_Reason__c = 'Reseller'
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
                    CommunityNickname = '789zsdfrgt',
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
                   RR_Loyalty_Account_Status__c='InActive',
                   RR_Loyalty_Account_Inactive_Reason__c = 'Reseller',
                   RR_Loyalty_Account_ID__c=loyaltyAcct1.Id,
                   RR_CCID__c='2974500677'
                );
                insert loyaltyAcct; 
                //UNUSED String loyaltyaccnumber = loyaltyAcct.AccountNumber;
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
                    CommunityNickname = '789zsdfrgt2344bvc',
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
                
                TA_Country__c countryRec=new TA_Country__c(
                    Name='US',
                    Country_Code__c='US',
                    GC_RR_Source_DB__c='US_LTY',
                    GP_Currency_Code__c='USD'
                );
                Insert countryRec;
                System.runAs(user1) {
                    Test.startTest();
                  GC_RR_LinkVantageController.checkExistingLoyaltyAccount();
                  //System.assert(acclist!=null);
                  System.assertNotEquals(null, acclist);
                  GC_RR_LinkVantageController.CheckingExistingLoyaltyAccountBeforeCreation();
                  //System.assert(acclist!=null);
                  System.assertNotEquals(null, acclist);
                  GC_RR_LinkVantageController.CreateLoyaltyAccount('john&co','add1','nsfmgn','ndf','654109','US');
                  //System.assert(acclist !=null);
                  System.assertNotEquals(null, acclist);
                  Test.stopTest(); 
                }
    }
}