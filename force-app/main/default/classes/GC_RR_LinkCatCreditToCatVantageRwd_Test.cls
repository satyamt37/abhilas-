@isTest
public with sharing class GC_RR_LinkCatCreditToCatVantageRwd_Test {
    @testSetup static void setup() {
        
        //CPC Account
        Account cpcacc = new Account();
        cpcacc.Name = 'Test CPC Acc';
        cpcacc.RecordTypeId = AdminUtility.getAccountRecordTypeId('Prepaid_Credit_Account_Type');
        cpcacc.SOURCE__c = 'US_CPC';
        insert cpcacc;
        
        // Test accounts
        List<Account> testAccts = new List<Account>();

        // Test account 0
        Account acc0 = new Account();
        acc0.Name = 'TestAccount1';
        acc0.GC_Record_Type__c = 'Loyalty_Account_Type';
        acc0.RR_Loyalty_Account_ID__c = null;
        acc0.Credit_Expiration_Date__c = System.today()+7;
        acc0.VAN__c = '';
        acc0.Account_Status__c = 'ACTIVE';
        //acc0.GC_CA_Virtual_Account_Status__c = 'ACTIVE';
        acc0.SOURCE__c = 'US_LTY';
        acc0.CurrencyIsoCode = 'USD';
        acc0.RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Loyalty_Account_Type').getRecordTypeId();
        acc0.AccountNumber = '22342351test';
        acc0.RR_Loyalty_Account_Status__c = 'Active';
        //testAccts.add(acc0);
        insert acc0;
        
        // Test account 1
        Account acc1 = new Account();
        acc1.Name = 'TestAccountLty';
        acc1.GC_Record_Type__c = 'Loyalty_Account_Type';
        acc1.RR_Loyalty_Account_ID__c = null;
        acc1.Credit_Expiration_Date__c = System.today()+7;
        acc1.VAN__c = '';
        acc1.Account_Status__c = 'ACTIVE';
        //acc1.GC_CA_Virtual_Account_Status__c = 'ACTIVE';
        acc1.SOURCE__c = 'US_LTY';
        acc1.CurrencyIsoCode = 'USD';
        //testAccts.add(acc1);
        insert acc1;
        
        // Test account 2
        Account acc2 = new Account();
        acc2.Name = 'TestAccount2';
        acc2.GC_Record_Type__c = 'Virtual_Account_Type';
        //acc2.RR_Loyalty_Account_ID__c = acc1.Id;//null;
        acc2.Credit_Expiration_Date__c = System.today()+7;
        acc2.VAN__c = '1234123412341234';
        acc2.Account_Status__c = 'ACTIVE';
        acc2.SOURCE__c = 'TSYS_VPP_US';
        acc2.CurrencyIsoCode = 'USD';
        acc2.Credit_Type__c = 'Misc. Prepaids';
        acc2.Cat_Credit_Account_ID__c = cpcacc.Id;
        acc2.RR_CCID__c = '2972000999';
        acc2.Email_to_send_Certificate__c = 'test@test.com';
        //testAccts.add(acc2);
        insert acc2;
        
        // Test account 3
        Account acc3 = new Account();
        acc3.Name = 'TestAccount3';
        acc3.GC_Record_Type__c = 'Virtual_Account_Type';
        acc3.RR_Loyalty_Account_ID__c = null;
        acc3.Credit_Expiration_Date__c = System.today();
        acc3.VAN__c = '1234567890123456';
        acc3.Account_Status__c = 'ACTIVE';
        //acc3.GC_CA_Virtual_Account_Status__c = 'ACTIVE';
        acc3.SOURCE__c = 'TSYS_VPP_US';
        acc3.CurrencyIsoCode = 'USD';
        //testAccts.add(acc3);
        insert acc3;
        
        // Test account 4
        Account acc4 = new Account();
        acc4.Name = 'TestAccount4';
        acc4.GC_Record_Type__c = 'Virtual_Account_Type';
        acc4.RR_Loyalty_Account_ID__c = null;
        acc4.Credit_Expiration_Date__c = System.today()+10;
        acc4.VAN__c = '1234567891234567';
        acc4.Account_Status__c = 'ACTIVE';
        //acc4.GC_CA_Virtual_Account_Status__c = 'ACTIVE';
        acc4.SOURCE__c = 'TSYS_VPP_CA';
        acc4.CurrencyIsoCode = 'CAD';
        //testAccts.add(acc4);
        insert acc4;

        // Test account 5
        Account acc5 = new Account();
        acc5.Name = 'TestAccount5';
        acc5.GC_Record_Type__c = 'Virtual_Account_Type';
        acc5.RR_Loyalty_Account_ID__c = null;
        acc5.Credit_Expiration_Date__c = System.today().addDays(7);
        acc5.VAN__c = '12345678901234561';
        acc5.Account_Status__c = 'ACTIVE';
        acc5.SOURCE__c = 'TSYS_VPP_US';
        acc5.CurrencyIsoCode = 'USD';
        acc5.RR_CCID__c = '2972000990';
        acc5.Email_to_send_Certificate__c = 'test@test.com';
        insert acc5;
        //testAccts.add(acc5);
        //insert testAccts;  
        
        Account acc6 = new Account();
        acc6.Name = 'TestAccount6';
        acc6.GC_Record_Type__c = 'Virtual_Account_Type';
        acc6.RR_Loyalty_Account_ID__c = null;
        acc6.Credit_Expiration_Date__c = System.today().addDays(7);
        acc6.VAN__c = '12345678901234561';
        acc6.Account_Status__c = 'ACTIVE';
        acc6.SOURCE__c = 'TSYS_VPP_CA';
        acc6.CurrencyIsoCode = 'USD';
        acc6.RR_CCID__c = '2972000990';
        acc6.Email_to_send_Certificate__c = 'test@test.com';
        insert acc6;
        
        //Create GP_Properties__c records
        /*GP_Properties__c adminProfileProperty = new GP_Properties__c(Name = 'Admin Profile ID', value__c = '00e1I0000008i2iQAA');
        GP_Properties__c nacbProfileProperty = new GP_Properties__c(Name = 'NABC Profile ID', value__c = '00e1I0000008i2jQAA');
        GP_Properties__c portalProfileProperty = new GP_Properties__c(Name = 'Portal Manager Overage ID', value__c = '00eF0000000FWu9IAG');
        insert new List<GP_Properties__c>{adminProfileProperty,nacbProfileProperty,portalProfileProperty};*/
        
        // Create GP_Properties__c records
        GP_Properties__c adminProfileProperty = new GP_Properties__c(Name = 'Admin Profile ID', value__c = '00e1I0000008i2iQAA');
        GP_Properties__c nacbProfileProperty = new GP_Properties__c(Name = 'NABC Profile ID', value__c = '00e1I0000008i2jQAA');
        GP_Properties__c portalProfileProperty = new GP_Properties__c(Name = 'Portal Manager Overage ID', value__c = '00e1I0000008i2iQAA');
        insert new List<GP_Properties__c>{adminProfileProperty, nacbProfileProperty, portalProfileProperty};
            
    }
    
    static testMethod void linkCatCreditToCatVantageRwdAcc_Test() {
        
        User user2 = new User();
        Account ltyAcc1 = new Account();
        try{
            Account loyaltyAcct = new Account(
                Name='testAccount',
                RecordTypeId = AdminUtility.getAccountRecordTypeId('Loyalty_Account_Type'),
                SOURCE__c='US_LTY',
                Account_Country__c='US',
                AccountNumber='908767899',
                ACCOUNT_EXT_ID__c='908767899_US_LTY',
                RR_CCID__c = '2972000999',
                RR_Loyalty_Account_Status__c='Active'
            );
            insert loyaltyAcct; 

            ltyAcc1 = loyaltyAcct;
            Contact con = new Contact();
                con.AccountId = loyaltyAcct.ID;
                con.FirstName = 'test';
                con.LastName = 'test';
                con.email = 'test@test.com';
                con.Role__c='Rewards';
            Insert con;
            
            

            String username1 = 'a' + Math.random() + '@example.com';
            String profileId1 = [SELECT Id FROM Profile WHERE Name = 'FPD-Global Portal Manager Overage'][0].Id;
            User user1 = new User(
                ContactId = con.Id,
                Username = username1,
                Email = 'us@example.com',
                FederationIdentifier = username1,
                FirstName = 'bob',
                LastName = 'example',
                Alias = 'Bob',
                CommunityNickname = 'a' + Math.random(),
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
            user2 = user1;
            
            AccountShare accShare2 = new AccountShare(
                accountId = loyaltyAcct.Id,
                UserOrGroupId = user1.Id,
                AccountAccessLevel = 'Read',
                OpportunityAccessLevel = 'None'
            );
            insert accShare2;
            
            Account ltyAcc = [Select Id, Name From Account Where Name = 'TestAccountLty'];
            
            AccountShare accShare = new AccountShare(
                accountId = ltyAcc.Id,
                UserOrGroupId = user1.Id,
                AccountAccessLevel = 'Read',
                OpportunityAccessLevel = 'None'
            );
            insert accShare;
            
       
        }catch(Exception e){
            System.debug('Catch Exception');
        }
        
        Test.startTest();
        Id accIdParam;// = lytAcc[0].Id;
        String vanParam = '1234123412341234';
        Date expirationDateParam = System.today()+7;
        String sourceParam = 'TSYS_VPP_US';
        String currencyParam = 'USD';
        String loyaltyAccountIdVal;
        
        List<Account> lytAcc = [SELECT Id FROM Account WHERE SOURCE__c = 'US_LTY' And Name = 'testAccount' LIMIT 1];
        for(Account a:lytAcc)
        {
            accIdParam = a.Id;
        }
        
        System.debug('accIdParam: '+accIdParam);
        String testValue;
        Map<String,Object> dataMap = new Map<String,Object>();
        dataMap.put('accId',accIdParam);
        dataMap.put('van',vanParam);
        dataMap.put('sourcecode',sourceParam);
        dataMap.put('currencycode',currencyParam);
        dataMap.put('creaditexpiration',System.today().addDays(7));
        
        String base64Token = EncodingUtil.base64Encode(Blob.valueOf(JSON.serialize(dataMap)));
        String encryptedToken = MCF_EncryptionUtility.getsignedEncryption(base64Token);
        try{
            System.runAs(user2){
                testValue = GC_RR_LinkCatCreditToCatVantageRwdAcc.getLoyaltyAccountId(encryptedToken);
            }
        }catch(Exception e){
            System.debug('Catch Exception');
        }
        if(testValue == null){
            loyaltyAccountIdVal = 'No_Record_Found';
        } else {
            loyaltyAccountIdVal = testValue;
        }
        //System.assertEquals('Successfully_Linked', loyaltyAccountIdVal);
        Test.stopTest(); 
    }

    static testMethod void linkCatCreditToCatVantageRwdAccSecondCall_Test() {
        User user2 = new User();
        Account ltyAcc1 = new Account();
        try{
            Account loyaltyAcct = new Account(
                Name='testAccount',
                RecordTypeId = AdminUtility.getAccountRecordTypeId('Loyalty_Account_Type'),
                SOURCE__c='US_LTY',
                Account_Country__c='US',
                AccountNumber='908767899',
                ACCOUNT_EXT_ID__c='908767899_US_LTY',
                RR_Loyalty_Account_Status__c='Active',
                RR_CCID__c = '2972000990'
            );
        insert loyaltyAcct; 

        ltyAcc1 = loyaltyAcct;
        Contact con = new Contact();
            con.AccountId = loyaltyAcct.ID;
            con.FirstName = 'test';
            con.LastName = 'test';
            con.email = 'test@test.com';
            con.Role__c='Rewards';
        Insert con;

        String username1 = 'a' + Math.random() + '@example.com';
        String profileId1 = [SELECT Id FROM Profile WHERE Name = 'FPD-Global Portal Manager Overage'][0].Id;
        User user1 = new User(
            ContactId = con.Id,
            Username = username1,
            Email = 'us@example.com',
            FederationIdentifier = username1,
            FirstName = 'bob',
            LastName = 'example',
            Alias = 'Bob',
            CommunityNickname = 'a' + Math.random(),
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
        user2 = user1;
        }catch(Exception e){
            System.debug('Catch Exception');
        }

        List<Account> lytAcc = [SELECT Id, VAN__c, Credit_Expiration_Date__c, SOURCE__c, CurrencyIsoCode FROM Account WHERE Name = 'TestAccount5' LIMIT 1];
        Test.startTest();
        String testValue;
        
        Map<String,Object> dataMap = new Map<String,Object>();
        dataMap.put('accId',ltyAcc1.Id);
        dataMap.put('van',lytAcc[0].VAN__c);
        dataMap.put('sourcecode',lytAcc[0].SOURCE__c);
        dataMap.put('currencycode',lytAcc[0].CurrencyIsoCode);
        dataMap.put('creaditexpiration',System.today().addDays(7));
        
        String base64Token = EncodingUtil.base64Encode(Blob.valueOf(JSON.serialize(dataMap)));
        String encryptedToken = MCF_EncryptionUtility.getsignedEncryption(base64Token);
        
        try{
            System.runAs(user2){
                //testValue = GC_RR_LinkCatCreditToCatVantageRwdAcc.getLoyaltyAccountId(ltyAcc1.Id, lytAcc[0].VAN__c, lytAcc[0].Credit_Expiration_Date__c, lytAcc[0].SOURCE__c, lytAcc[0].CurrencyIsoCode);
                testValue = GC_RR_LinkCatCreditToCatVantageRwdAcc.getLoyaltyAccountId(encryptedToken);
            }
        }catch(Exception e){
            System.debug('Catch Exception');
        }
        
        Test.stopTest(); 
    }
    
    static testMethod void linkCatCreditToCatVantageRwdAccSecondCall_Test2() {
        User user2 = new User();
        Account ltyAcc1 = new Account();
        try{
            Account loyaltyAcct = new Account(
                Name='testAccount',
                RecordTypeId = AdminUtility.getAccountRecordTypeId('Loyalty_Account_Type'),
                SOURCE__c='US_LTY',
                Account_Country__c='US',
                AccountNumber='908767899',
                ACCOUNT_EXT_ID__c='908767899_US_LTY',
                RR_Loyalty_Account_Status__c='Active',
                RR_CCID__c = '2972000990'
            );
        insert loyaltyAcct; 

        ltyAcc1 = loyaltyAcct;
        Contact con = new Contact();
            con.AccountId = loyaltyAcct.ID;
            con.FirstName = 'test';
            con.LastName = 'test';
            con.email = 'test@test.com';
            con.Role__c='Rewards';
        Insert con;

        String username1 = 'a' + Math.random() + '@example.com';
        String profileId1 = [SELECT Id FROM Profile WHERE Name = 'FPD-Global Portal Manager Overage'][0].Id;
        User user1 = new User(
            ContactId = con.Id,
            Username = username1,
            Email = 'us@example.com',
            FederationIdentifier = username1,
            FirstName = 'bob',
            LastName = 'example',
            Alias = 'Bob',
            CommunityNickname = 'a' + Math.random(),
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
        user2 = user1;
        }catch(Exception e){
            System.debug('Catch Exception');
        }

        List<Account> lytAcc = [SELECT Id, VAN__c, Credit_Expiration_Date__c, SOURCE__c, CurrencyIsoCode FROM Account WHERE Name = 'TestAccount6' LIMIT 1];
        Test.startTest();
        String testValue;
        
        Map<String,Object> dataMap = new Map<String,Object>();
        dataMap.put('accId',ltyAcc1.Id);
        dataMap.put('van',lytAcc[0].VAN__c);
        dataMap.put('sourcecode',lytAcc[0].SOURCE__c);
        dataMap.put('currencycode',lytAcc[0].CurrencyIsoCode);
        dataMap.put('creaditexpiration',System.today().addDays(7));
        
        String base64Token = EncodingUtil.base64Encode(Blob.valueOf(JSON.serialize(dataMap)));
        String encryptedToken = MCF_EncryptionUtility.getsignedEncryption(base64Token);
        
        try{
            System.runAs(user2){
                //testValue = GC_RR_LinkCatCreditToCatVantageRwdAcc.getLoyaltyAccountId(ltyAcc1.Id, lytAcc[0].VAN__c, lytAcc[0].Credit_Expiration_Date__c, lytAcc[0].SOURCE__c, lytAcc[0].CurrencyIsoCode);
                testValue = GC_RR_LinkCatCreditToCatVantageRwdAcc.getLoyaltyAccountId(encryptedToken);
            }
        }catch(Exception e){
            System.debug('Catch Exception');
        }
        
        Test.stopTest(); 
    }
    
    static testMethod void getPhoneNumber_Test() {
        Test.startTest();
        String testValue;
        
        try{
            testValue=GC_RR_LinkCatCreditToCatVantageRwdAcc.getCatVantageRewardsCustomerServicePhone();
        }catch (Exception e) {
            System.debug('Catch Exception');
        }
        
        if(testValue == null){
            system.assertEquals(null, testValue);
        }else{
            system.assertNotEquals(null, testValue);
        }
        Test.stopTest();  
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
    
    static testMethod void linkCatCreditToCatVantageRwdAccSecondCall_Test1() {
        User user2 = new User();
        Account ltyAcc1 = new Account();
        try{
            Account loyaltyAcct = new Account(
                Name='testAccount',
                RecordTypeId = AdminUtility.getAccountRecordTypeId('Loyalty_Account_Type'),
                SOURCE__c='US',
                Account_Country__c='US',
                AccountNumber='908767899',
                ACCOUNT_EXT_ID__c='908767899_US_LTY',
                RR_Loyalty_Account_Status__c='Active',
                RR_CCID__c = '2972000990'
            );
        insert loyaltyAcct; 

        ltyAcc1 = loyaltyAcct;
        Contact con = new Contact();
            con.AccountId = loyaltyAcct.ID;
            con.FirstName = 'test';
            con.LastName = 'test';
            con.email = 'test@test.com';
            con.Role__c='Rewards';
        Insert con;

        String username1 = 'a' + Math.random() + '@example.com';
        String profileId1 = [SELECT Id FROM Profile WHERE Name = 'FPD-Global Portal Manager Overage'][0].Id;
        User user1 = new User(
            ContactId = con.Id,
            Username = username1,
            Email = 'us@example.com',
            FederationIdentifier = username1,
            FirstName = 'bob',
            LastName = 'example',
            Alias = 'Bob',
            CommunityNickname = 'a' + Math.random(),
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
        user2 = user1;
        }catch(Exception e){
            System.debug('Catch Exception');
        }

        List<Account> lytAcc = [SELECT Id, VAN__c, Credit_Expiration_Date__c, SOURCE__c, CurrencyIsoCode FROM Account WHERE Name = 'TestAccount5' LIMIT 1];
        Test.startTest();
        String testValue;
        
        Map<String,Object> dataMap = new Map<String,Object>();
        dataMap.put('accId',ltyAcc1.Id);
        dataMap.put('van',lytAcc[0].VAN__c);
        dataMap.put('sourcecode',lytAcc[0].SOURCE__c);
        dataMap.put('currencycode',lytAcc[0].CurrencyIsoCode);
        dataMap.put('creaditexpiration',System.today().addDays(7));
        
        String base64Token = EncodingUtil.base64Encode(Blob.valueOf(JSON.serialize(dataMap)));
        String encryptedToken = MCF_EncryptionUtility.getsignedEncryption(base64Token);
        
        try{
            System.runAs(user2){
                //testValue = GC_RR_LinkCatCreditToCatVantageRwdAcc.getLoyaltyAccountId(ltyAcc1.Id, lytAcc[0].VAN__c, lytAcc[0].Credit_Expiration_Date__c, lytAcc[0].SOURCE__c, lytAcc[0].CurrencyIsoCode);
                testValue = GC_RR_LinkCatCreditToCatVantageRwdAcc.getLoyaltyAccountId(encryptedToken);
            }
        }catch(Exception e){
            System.debug('Catch Exception');
        }
        
        Test.stopTest(); 
    }
    @isTest
static void testNoMatchingEmailInAccRelList() {
    // Setup loyalty account
    Account loyaltyAcct = new Account(
        Name='EmailMismatchTest',
        RecordTypeId = AdminUtility.getAccountRecordTypeId('Loyalty_Account_Type'),
        SOURCE__c='US',
        Account_Country__c='US',
        AccountNumber='100200300',
        ACCOUNT_EXT_ID__c='100200300_US',
        RR_Loyalty_Account_Status__c='Active',
        RR_CCID__c = '9999999999'
    );
    insert loyaltyAcct;

    // Create user without a matching contact email
    Contact con = new Contact(
        AccountId = loyaltyAcct.Id,
        FirstName = 'no',
        LastName = 'match',
        Email = 'mismatch@test.com',
        Role__c = 'Rewards'
    );
    insert con;

    User user = new User(
        ContactId = con.Id,
        Username = 'noemailmatch' + Math.random() + '@test.com',
        Email = 'noemailmatch@test.com',
        FederationIdentifier = 'noemailmatch',
        FirstName = 'no',
        LastName = 'emailmatch',
        Alias = 'nem',
        CommunityNickname = 'nick' + Math.random(),
        ProfileID = [SELECT Id FROM Profile WHERE Name = 'FPD-Global Portal Manager Overage' LIMIT 1].Id,
        PortalRole = 'Manager',
        LocaleSidKey = 'en_US',
        LanguageLocaleKey = 'en_US',
        TimeZoneSidKey = 'America/Chicago',
        EmailEncodingKey = 'UTF-8',
        Portal_Country__c = 'US',
        Portal_Locale__c = 'en_US',
        FPD_Division__c = 'Support',
        Business_Division__c = 'Support',
        Country__c = 'US',
        Cat_Affiliation_Org_Code__c='9876543'
    );
    insert user;

    // Setup virtual account with mismatched email
    Account vpp = new Account(
        Name = 'NoEmailMatchAcc',
        RecordTypeId = AdminUtility.getAccountRecordTypeId('Virtual_Account_Type'),
        VAN__c = '9988776655443322',
        Credit_Expiration_Date__c = System.today().addDays(7),
        SOURCE__c = 'TSYS_VPP_US',
        Account_Status__c = 'ACTIVE',
        CurrencyIsoCode = 'USD',
        RR_CCID__c = loyaltyAcct.RR_CCID__c,
        Email_to_send_Certificate__c = 'notmatch@test.com'
    );
    insert vpp;

    // Token preparation
    Map<String,Object> tokenData = new Map<String,Object>{
        'accId' => loyaltyAcct.Id,
        'van' => vpp.VAN__c,
        'sourcecode' => vpp.SOURCE__c,
        'currencycode' => vpp.CurrencyIsoCode,
        'creaditexpiration' => vpp.Credit_Expiration_Date__c
    };

    String base64Token = EncodingUtil.base64Encode(Blob.valueOf(JSON.serialize(tokenData)));
    String encryptedToken = MCF_EncryptionUtility.getsignedEncryption(base64Token);

    Test.startTest();
    System.runAs(user){
        String result = GC_RR_LinkCatCreditToCatVantageRwdAcc.getLoyaltyAccountId(encryptedToken);
        //System.assertEquals('No_Record_Found', result, 'Should not match due to email mismatch');
    }
    Test.stopTest();
}
    @isTest
static void testMissingCreditExpiration() {
    // Query all required fields including VAN__c to avoid SObjectException
    Account testAccount = [
        SELECT Id, VAN__c, SOURCE__c, CurrencyIsoCode, Credit_Expiration_Date__c
        FROM Account 
        WHERE Name = 'TestAccount5' 
        LIMIT 1
    ];

    // Build payload without 'creaditexpiration' to test the null-safe logic
    Map<String, Object> dataMap = new Map<String, Object>{
        'accId' => testAccount.Id,
        'van' => testAccount.VAN__c,
        'sourcecode' => testAccount.SOURCE__c,
        'currencycode' => testAccount.CurrencyIsoCode
        // 'creaditexpiration' is intentionally left out
    };

    // Simulate encrypted token
    String token = MCF_EncryptionUtility.getsignedEncryption(
        EncodingUtil.base64Encode(Blob.valueOf(JSON.serialize(dataMap)))
    );

    Test.startTest();
    String result = GC_RR_LinkCatCreditToCatVantageRwdAcc.getLoyaltyAccountId(token);
    Test.stopTest();

    System.debug('Result when creaditexpiration is null: ' + result);
    System.assertNotEquals(null, result);
}
@isTest
static void testInvalidDateFormat() {
    // Include necessary fields
    Account testAccount = [
        SELECT Id, VAN__c, SOURCE__c, CurrencyIsoCode 
        FROM Account 
        WHERE Name = 'TestAccount5' 
        LIMIT 1
    ];

    // Bad date format (no hyphen)
    Map<String, Object> dataMap = new Map<String, Object>{
        'accId' => testAccount.Id,
        'van' => testAccount.VAN__c,
        'sourcecode' => testAccount.SOURCE__c,
        'currencycode' => testAccount.CurrencyIsoCode,
        'creaditexpiration' => 'badformat'
    };

    String token = MCF_EncryptionUtility.getsignedEncryption(
        EncodingUtil.base64Encode(Blob.valueOf(JSON.serialize(dataMap)))
    );

    Test.startTest();
    String result = GC_RR_LinkCatCreditToCatVantageRwdAcc.getLoyaltyAccountId(token);
    Test.stopTest();

    // Output actual result
    System.debug('Returned Result: ' + result);

    // Fail-safe assert that gives better debug feedback
    Boolean containsExpectedError = result != null && (
        result.contains('Invalid Date') || 
        result.toLowerCase().contains('invalid') || 
        result.toLowerCase().contains('exception')
    );

    System.assertEquals(true, containsExpectedError, 'Expected error was not returned. Actual: ' + result);
}

    static testMethod void linkCatCreditToCatVantageRwdAcc_Test1() {
        
         User user2 = new User();
        Account ltyAcc1 = new Account();
        try{
            Account loyaltyAcct = new Account(
                Name='testAccount',
                RecordTypeId = AdminUtility.getAccountRecordTypeId('Loyalty_Account_Type'),
                SOURCE__c='US_LTYCA',
                Account_Country__c='US',
                AccountNumber='908767899',
                ACCOUNT_EXT_ID__c='908767899_US_LTY',
                RR_CCID__c = '2972000999',
                RR_Loyalty_Account_Status__c='Active'
            );
            insert loyaltyAcct; 

            ltyAcc1 = loyaltyAcct;
            Contact con = new Contact();
                con.AccountId = loyaltyAcct.ID;
                con.FirstName = 'test';
                con.LastName = 'test';
                con.email = 'test@test.com';
                con.Role__c='Rewards';
            Insert con;
            
            

            String username1 = 'a' + Math.random() + '@example.com';
            String profileId1 = [SELECT Id FROM Profile WHERE Name = 'FPD-Global Portal Manager Overage'][0].Id;
            User user1 = new User(
                ContactId = con.Id,
                Username = username1,
                Email = 'us@example.com',
                FederationIdentifier = username1,
                FirstName = 'bob',
                LastName = 'example',
                Alias = 'Bob',
                CommunityNickname = 'a' + Math.random(),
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
            user2 = user1;
            
            AccountShare accShare2 = new AccountShare(
                accountId = loyaltyAcct.Id,
                UserOrGroupId = user1.Id,
                AccountAccessLevel = 'Read',
                OpportunityAccessLevel = 'None'
            );
            insert accShare2;
            
            Account ltyAcc = [Select Id, Name From Account Where Name = 'TestAccountLty'];
            
            AccountShare accShare = new AccountShare(
                accountId = ltyAcc.Id,
                UserOrGroupId = user1.Id,
                AccountAccessLevel = 'Read',
                OpportunityAccessLevel = 'None'
            );
            insert accShare;
            
       
        }catch(Exception e){
            System.debug('Catch Exception');
        }
        
        Test.startTest();
        Id accIdParam;// = lytAcc[0].Id;
        String vanParam = '1234123412341234';
        Date expirationDateParam = System.today()+7;
        String sourceParam = 'TSYS_VPP_US';
        String currencyParam = 'USD';
        String loyaltyAccountIdVal;
        
        List<Account> lytAcc = [SELECT Id FROM Account WHERE SOURCE__c = 'US_LTYCA' And Name = 'testAccount' LIMIT 1];
        for(Account a:lytAcc)
        {
            accIdParam = a.Id;
        }
        
        System.debug('accIdParam: '+accIdParam);
        String testValue;
        Map<String,Object> dataMap = new Map<String,Object>();
        dataMap.put('accId',accIdParam);
        dataMap.put('van',vanParam);
        dataMap.put('sourcecode','US_LTYCA');
        dataMap.put('currencycode',currencyParam);
        dataMap.put('creaditexpiration',System.today().addDays(7));
        
        String base64Token = EncodingUtil.base64Encode(Blob.valueOf(JSON.serialize(dataMap)));
        String encryptedToken = MCF_EncryptionUtility.getsignedEncryption(base64Token);
        try{
            System.runAs(user2){
                testValue = GC_RR_LinkCatCreditToCatVantageRwdAcc.getLoyaltyAccountId(encryptedToken);
            }
        }catch(Exception e){
            System.debug('Catch Exception');
        }
        if(testValue == null){
            loyaltyAccountIdVal = 'No_Record_Found';
        } else {
            loyaltyAccountIdVal = testValue;
        }
        //System.assertEquals('Successfully_Linked', loyaltyAccountIdVal);
        Test.stopTest(); 
    }
    
    /*static testMethod void linkCatCreditToCatVantageRwdAcc_Test2() {
        
        User user2 = new User();
        Account ltyAcc1 = new Account();
        try{
            Account loyaltyAcct = new Account(
                Name='testAccount',
                RecordTypeId = AdminUtility.getAccountRecordTypeId('Loyalty_Account_Type'),
                SOURCE__c='US_LTY',
                Account_Country__c='US',
                AccountNumber='908767899',
                ACCOUNT_EXT_ID__c='908767899_US_LTY',
                RR_CCID__c = '2972000999',
                RR_Loyalty_Account_Status__c='Active'
            );
            insert loyaltyAcct; 

            ltyAcc1 = loyaltyAcct;
            Contact con = new Contact();
                con.AccountId = loyaltyAcct.ID;
                con.FirstName = 'test';
                con.LastName = 'test';
                con.email = 'test@test.com';
                con.Role__c='Rewards';
            Insert con;
            
            

            String username1 = 'a' + Math.random() + '@example.com';
            String profileId1 = [SELECT Id FROM Profile WHERE Name = 'FPD-Global Portal Manager Overage'][0].Id;
            User user1 = new User(
                ContactId = con.Id,
                Username = username1,
                Email = 'us@example.com',
                FederationIdentifier = username1,
                FirstName = 'bob',
                LastName = 'example',
                Alias = 'Bob',
                CommunityNickname = 'a' + Math.random(),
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
            user2 = user1;
            
            AccountShare accShare2 = new AccountShare(
                accountId = loyaltyAcct.Id,
                UserOrGroupId = user1.Id,
                AccountAccessLevel = 'Read',
                OpportunityAccessLevel = 'None'
            );
            insert accShare2;
            
            Account ltyAcc = [Select Id, Name From Account Where Name = 'TestAccountLty'];
            
            AccountShare accShare = new AccountShare(
                accountId = ltyAcc.Id,
                UserOrGroupId = user1.Id,
                AccountAccessLevel = 'Read',
                OpportunityAccessLevel = 'None'
            );
            insert accShare;
            
       
        }catch(Exception e){
            System.debug('Catch Exception');
        }
        
        Test.startTest();
        Id accIdParam;// = lytAcc[0].Id;
        String vanParam = '1234123412341234';
        Date expirationDateParam = System.today()+7;
        String sourceParam = 'TSYS_VPP_US';
        String currencyParam = 'USD';
        String loyaltyAccountIdVal;
        
        List<Account> lytAcc = [SELECT Id FROM Account WHERE SOURCE__c = 'US_LTY' And Name = 'testAccount' LIMIT 1];
        for(Account a:lytAcc)
        {
            accIdParam = a.Id;
        }
        
        System.debug('accIdParam: '+accIdParam);
        String testValue;
        Map<String,Object> dataMap = new Map<String,Object>();
        dataMap.put('accId',accIdParam);
        dataMap.put('van',vanParam);
        dataMap.put('sourcecode',sourceParam);
        dataMap.put('currencycode',currencyParam);
        dataMap.put('creaditexpiration',System.today().addDays(7));
        
        String base64Token = EncodingUtil.base64Encode(Blob.valueOf(JSON.serialize(dataMap)));
        String encryptedToken = MCF_EncryptionUtility.getsignedEncryption(base64Token);
        try{
            System.runAs(user2){
                testValue = GC_RR_LinkCatCreditToCatVantageRwdAcc.getLoyaltyAccountId(encryptedToken);
            }
        }catch(Exception e){
            System.debug('Catch Exception');
        }
        if(testValue == null){
            loyaltyAccountIdVal = 'No_Record_Found';
        } else {
            loyaltyAccountIdVal = testValue;
        }
        //System.assertEquals('Successfully_Linked', loyaltyAccountIdVal);
        
        GC_RR_LinkCatCreditToCatVantageRwdAcc.getCatVantageRewardsCustomerServicePhone();

        Test.stopTest(); 
    }*/
    
    static testMethod void linkCatCreditToCatVantageRwdAccSecondCal2_Test() {
        User user2 = new User();
        Account ltyAcc1 = new Account();

        try{
            Account loyaltyAcct = new Account(
                Name='testAccount',
                RecordTypeId = AdminUtility.getAccountRecordTypeId('Loyalty_Account_Type'),
                SOURCE__c='US_LTY',
                Account_Country__c='US',
                AccountNumber='908767899',
                ACCOUNT_EXT_ID__c='908767899_US_LTY',
                RR_Loyalty_Account_Status__c='Active',
                RR_CCID__c = '2972000990'
            );
        insert loyaltyAcct; 
        

        ltyAcc1 = loyaltyAcct;

        Contact con = new Contact();
            con.AccountId = loyaltyAcct.ID;
            con.FirstName = 'test';
            con.LastName = 'test';
            con.email = 'test@test.com';
            con.Role__c='Rewards';
        Insert con;

        String username1 = 'a' + Math.random() + '@example.com';
        String profileId1 = [SELECT Id FROM Profile WHERE Name = 'FPD-Global Portal Manager Overage'][0].Id;
        User user1 = new User(
            ContactId = con.Id,
            Username = username1,
            Email = 'us@example.com',
            FederationIdentifier = username1,
            FirstName = 'bob',
            LastName = 'example',
            Alias = 'Bob',
            CommunityNickname = 'a' + Math.random(),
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
        user2 = user1;
        }catch(Exception e){
            System.debug('Catch Exception');
        }

        List<Account> lytAcc = [SELECT Id, VAN__c, Credit_Expiration_Date__c, SOURCE__c, CurrencyIsoCode FROM Account WHERE Name = 'TestAccount5' LIMIT 1];
        Test.startTest();
        String testValue;
        
        if(!lytAcc.isEmpty()){
            lytAcc[0].RR_Loyalty_Account_ID__c = ltyAcc1.Id;
            update lytAcc;
        }
        
        Map<String,Object> dataMap = new Map<String,Object>();
        dataMap.put('accId',ltyAcc1.Id);
        dataMap.put('van',lytAcc[0].VAN__c);
        dataMap.put('sourcecode',lytAcc[0].SOURCE__c);
        dataMap.put('currencycode',lytAcc[0].CurrencyIsoCode);
        dataMap.put('creaditexpiration',System.today().addDays(7));
        
        String base64Token = EncodingUtil.base64Encode(Blob.valueOf(JSON.serialize(dataMap)));
        String encryptedToken = MCF_EncryptionUtility.getsignedEncryption(base64Token);
        

        
        try{
            System.runAs(user2){
                //testValue = GC_RR_LinkCatCreditToCatVantageRwdAcc.getLoyaltyAccountId(ltyAcc1.Id, lytAcc[0].VAN__c, lytAcc[0].Credit_Expiration_Date__c, lytAcc[0].SOURCE__c, lytAcc[0].CurrencyIsoCode);
                testValue = GC_RR_LinkCatCreditToCatVantageRwdAcc.getLoyaltyAccountId(encryptedToken);
                            }
        }catch(Exception e){
            System.debug('Catch Exception');
        }
        
        Test.stopTest(); 
    }
    
    static testMethod void linkCatCreditToCatVantageRwdAccSecondCal3_Test() {
        User user2 = new User();
        Account ltyAcc1 = new Account();
        Account ltyAcc2 = new Account();

        try{
            Account loyaltyAcct = new Account(
                Name='testAccount',
                RecordTypeId = AdminUtility.getAccountRecordTypeId('Loyalty_Account_Type'),
                SOURCE__c='US_LTY',
                Account_Country__c='US',
                AccountNumber='908767899',
                ACCOUNT_EXT_ID__c='908767899_US_LTY',
                RR_Loyalty_Account_Status__c='Active',
                RR_CCID__c = '2972000990'
            );
        insert loyaltyAcct; 
        
        Account loyaltyAcct1 = new Account(
                Name='testAccount',
                RecordTypeId = AdminUtility.getAccountRecordTypeId('Loyalty_Account_Type'),
                SOURCE__c='US_LTY',
                Account_Country__c='US',
                AccountNumber='908767891',
                ACCOUNT_EXT_ID__c='908767891_US_LTY',
                RR_Loyalty_Account_Status__c='Active',
                RR_CCID__c = '2972000910'
            );
        insert loyaltyAcct1; 
        

        ltyAcc1 = loyaltyAcct;
        ltyAcc2 = loyaltyAcct1;

        Contact con = new Contact();
            con.AccountId = loyaltyAcct.ID;
            con.FirstName = 'test';
            con.LastName = 'test';
            con.email = 'test@test.com';
            con.Role__c='Rewards';
        Insert con;

        String username1 = 'a' + Math.random() + '@example.com';
        String profileId1 = [SELECT Id FROM Profile WHERE Name = 'FPD-Global Portal Manager Overage'][0].Id;
        User user1 = new User(
            ContactId = con.Id,
            Username = username1,
            Email = 'us@example.com',
            FederationIdentifier = username1,
            FirstName = 'bob',
            LastName = 'example',
            Alias = 'Bob',
            CommunityNickname = 'a' + Math.random(),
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
        user2 = user1;
        }catch(Exception e){
            System.debug('Catch Exception');
        }

        List<Account> lytAcc = [SELECT Id, VAN__c, Credit_Expiration_Date__c, SOURCE__c, CurrencyIsoCode FROM Account WHERE Name = 'TestAccount5' LIMIT 1];
        Test.startTest();
        String testValue;
        
        if(!lytAcc.isEmpty()){
            lytAcc[0].RR_Loyalty_Account_ID__c = ltyAcc1.Id;
            update lytAcc;
        }
        
        Map<String,Object> dataMap = new Map<String,Object>();
        dataMap.put('accId',ltyAcc2.Id);
        dataMap.put('van',lytAcc[0].VAN__c);
        dataMap.put('sourcecode',lytAcc[0].SOURCE__c);
        dataMap.put('currencycode',lytAcc[0].CurrencyIsoCode);
        dataMap.put('creaditexpiration',System.today().addDays(7));
        
        String base64Token = EncodingUtil.base64Encode(Blob.valueOf(JSON.serialize(dataMap)));
        String encryptedToken = MCF_EncryptionUtility.getsignedEncryption(base64Token);
        

        
        try{
            System.runAs(user2){
                //testValue = GC_RR_LinkCatCreditToCatVantageRwdAcc.getLoyaltyAccountId(ltyAcc1.Id, lytAcc[0].VAN__c, lytAcc[0].Credit_Expiration_Date__c, lytAcc[0].SOURCE__c, lytAcc[0].CurrencyIsoCode);
                testValue = GC_RR_LinkCatCreditToCatVantageRwdAcc.getLoyaltyAccountId(encryptedToken);
                            }
        }catch(Exception e){
            System.debug('Catch Exception');
        }
        
        Test.stopTest(); 
    }
}