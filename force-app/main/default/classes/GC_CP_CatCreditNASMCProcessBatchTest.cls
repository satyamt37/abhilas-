@isTest
public with sharing class GC_CP_CatCreditNASMCProcessBatchTest {

    @isTest
    public static void testCatCreditNASMCProcessBatchSchedulle() {  
        Id ltyRecdId = [select Id from recordtype where name = 'Loyalty Account Type'].Id;  
        Id vppRecdId = [select Id from recordtype where name = 'Virtual Account Type'].Id;
        Id commRecdId = [select Id from recordtype where name = 'Commercial Account Type'].Id;
        
        Account ltyAcc = new Account(
            AccountNumber = '86753091170001',
            recordtypeId = ltyRecdId,
            CCAN__c = '1234478899871112',
            Available_Credit__c = 0,
            ACCOUNT_EXT_ID__c = 'PORTAL_CA_13223',
            Source__c='US_LTY',
            Name='Johan World Ly',
            RR_CCID__c = '2974606146',
            RR_Loyalty_Account_Status__c = 'Active'
        );
        insert ltyAcc;
        
        Account vppAcc = new Account(
            AccountNumber = '86753091170000',
            recordtypeId = vppRecdId,
            CCAN__c = '1234478899871111',
            Available_Credit__c = 0,
            ACCOUNT_EXT_ID__c = 'PORTAL_CA_13222',
            Source__c='TSYS_VPP_US',
            Name='Johan World vpp',
            Account_Status__c = 'Active',
            RR_CCID__c = '2974606145',
            RR_Loyalty_Account_ID__c = ltyAcc.Id,
            GC_CA_Email_Certificate_Status__c = '',
            VAN__c = '6781'
        );
        insert vppAcc;
        
        Account vppAcc2 = new Account(
            AccountNumber = '86753091170003',
            recordtypeId = vppRecdId,
            CCAN__c = '1234478899871113',
            Available_Credit__c = 0,
            ACCOUNT_EXT_ID__c = 'PORTAL_CA_13221',
            Source__c='TSYS_VPP_US',
            Name='Johan World vpp2',
            RR_CCID__c = '2974606199',
            RR_Loyalty_Account_ID__c = ltyAcc.Id,
            GC_CA_Email_Certificate_Status__c = null,
            Account_Status__c = 'Active',
            VAN__c = '6789'
        );
        insert vppAcc2;
        
        contact con = new contact();
        con.AccountId = ltyAcc.Id;
        con.lastName = 'TestCon';
        con.Email = 'testotheruser3@gmail.com';
        con.Contact_Type__c = 'Other';
        con.Role__c = 'Rewards';
        Insert con;
        
        Account vppAccnoLoyalty = new Account(
            AccountNumber = '867539999002',
            recordtypeId = vppRecdId,
            CCAN__c = '12344999999813',
            Available_Credit__c = 0,
            ACCOUNT_EXT_ID__c = 'PORTAL_CA_13224',
            Source__c='TSYS_VPP_US',
            Name='Johan World noLoyalty',
            RR_CCID__c = '2974606146',
            Account_Status__c = 'Active',
            VAN__c = '6711',
            GC_CA_Email_Certificate_Status__c = null
        );
        insert vppAccNoLoyalty;
        
        Contact vppCon = new Contact();
        vppCon.LastName = 'TestVppCon';
        vppCon.Email = 'testvpp@gmail.com';
        vppCon.Contact_Type__c = 'Other';
        vppCon.Role__c = 'Rewards';
        vppCon.AccountId = vppAccnoLoyalty.Id;
        insert vppCon;      
        
        String profileId = [SELECT Id FROM Profile WHERE Name = 'FPD-Global Portal Manager Overage'][0].Id;
        User user = new user(          
            username = 'testotheruser@gmail.com',
            CommunityNickname = 'john',
            alias = 'john',
            firstName = 'John',
            lastName = 'Doe',
            localesidkey = 'en_US',
            languagelocalekey = 'en_US',
            DefaultCurrencyIsoCode = 'USD',
            CurrencyIsoCode = 'USD',
            timeZoneSidKey = 'GMT',
            FederationIdentifier = 'PSP-7896',
            ContactId = con.Id,
            Email = 'testotheruser@gmail.com',
            emailEncodingKey = 'UTF-8', //ISO-8859-1
            IsActive = true,
            Portal_Country__c = 'US',
            Portal_Language__c = 'en_US',
            Portal_Locale__c = 'en_US',
            profileId = profileId
        );
        insert user;
        
        Account vppAcc3 = new Account(
            AccountNumber = '86753091170003',
            recordtypeId = vppRecdId,
            CCAN__c = '1234478899871114',
            Available_Credit__c = 0,
            ACCOUNT_EXT_ID__c = 'PORTAL_CA_13225',
            Source__c='TSYS_VPP_US',
            Name='Johan World2',
            RR_CCID__c = '2974606148',
            GC_CA_Email_Certificate_Status__c = ''
        );
        insert vppAcc3;
        
        Contact vppCon2 = new Contact();
        vppCon2.LastName = 'NoMCFTestVppCon';
        vppCon2.Email = 'nomcfcontuser@gmail.com';
        vppCon2.Contact_Type__c = 'Other';
        vppCon2.Role__c = 'Rewards';
        vppCon2.AccountId = vppAcc3.Id;
        insert vppCon2;
        
        Account commAcc = new Account(
            AccountNumber = '86753091170009',
            recordtypeId = commRecdId,
            CCAN__c = '1234478899871110',
            Available_Credit__c = 0,
            ACCOUNT_EXT_ID__c = 'PORTAL_CA_13220',
            Source__c='TSYS_US',
            Name='Johan World2',
            RR_CCID__c = '2974606144'
        );
        insert commAcc;
        
        Contact mcfCon = new Contact();
        mcfCon.LastName = 'MCFTestVppCon';
        mcfCon.Email = 'nomcfcontuser@gmail.com';
        mcfCon.Contact_Type__c = 'Other';
        mcfCon.Role__c = 'Rewards';
        mcfCon.AccountId = commAcc.Id;
        insert mcfCon;
        
        
        Account commAcc2 = new Account(
            AccountNumber = '86753091170012',
            recordtypeId = commRecdId,
            CCAN__c = '1234478899871112',
            Available_Credit__c = 0,
            ACCOUNT_EXT_ID__c = 'PORTAL_CA_13212',
            Source__c='TSYS_US',
            Name='Johan World comercial',
            RR_CCID__c = '2974606112'
        );
        insert commAcc2;
        
        Contact mcfCon2 = new Contact();
        mcfCon2.LastName = 'MCFTestVppCon';
        mcfCon2.Email = 'nomcfcontuser@gmail.com';
        mcfCon2.Contact_Type__c = 'Other';
        mcfCon2.Role__c = 'Rewards';
        mcfCon2.AccountId = commAcc2.Id;
        insert mcfCon2;
        
        User mcfuser = new user(          
            username = 'testotheruser3@gmail.com',
            CommunityNickname = 'mcfjohn',
            alias = 'mcfjohn',
            firstName = 'John',
            lastName = 'Doe',
            localesidkey = 'en_US',
            languagelocalekey = 'en_US',
            DefaultCurrencyIsoCode = 'USD',
            CurrencyIsoCode = 'USD',
            timeZoneSidKey = 'GMT',
            FederationIdentifier = 'PSP-7897',
            ContactId = mcfCon.Id,
            Email = 'testotheruser3@gmail.com',
            emailEncodingKey = 'UTF-8', //ISO-8859-1
            IsActive = true,
            Portal_Country__c = 'US',
            Portal_Language__c = 'en_US',
            Portal_Locale__c = 'en_US',
            profileId = profileId
        );
        insert mcfuser;
        
        Contact mcfConLoyal = new Contact();
        mcfConLoyal.LastName = 'MCFTestVppCon';
        mcfConLoyal.Email = 'testotheruser3@gmail.com';
        mcfConLoyal.Contact_Type__c = 'Other';
        mcfConLoyal.Role__c = 'Rewards';
        mcfConLoyal.AccountId = vppAcc2.Id;
        insert mcfConLoyal;
        
        Test.startTest();
        try{   
            Database.executeBatch(new GC_CP_CatCreditNASMCProcessBatch('Cat Credit SMC_NA Batch'));
        }catch(Exception e){
            System.debug('Test Class - Error Executing Batch');
        }
        Test.stopTest();
    }
    @isTest
    public static void  testCatCreditNASMCProcessBatchSchedu() {   
        Id ltyRecdId = [select Id from recordtype where name = 'Loyalty Account Type'].Id;  
        Id vppRecdId = [select Id from recordtype where name = 'Virtual Account Type'].Id;
        Id commRecdId = [select Id from recordtype where name = 'Commercial Account Type'].Id;
        
        Account ltyAcc = new Account(
            AccountNumber = '86753091170001',
            recordtypeId = ltyRecdId,
            CCAN__c = '1234478899871112',
            Available_Credit__c = 0,
            ACCOUNT_EXT_ID__c = 'PORTAL_CA_13223',
            Source__c='US_LTY',
            Name='Johan World Ly',
            RR_CCID__c = '2974606146',
            RR_Loyalty_Account_Status__c = 'Active'
        );
        insert ltyAcc;
        Account vppAcc2 = new Account(
            AccountNumber = '86753091170003',
            recordtypeId = vppRecdId,
            CCAN__c = '1234478899871113',
            Available_Credit__c = 0,
            ACCOUNT_EXT_ID__c = 'PORTAL_CA_13221',
            Source__c='TSYS_VPP_US',
            Name='Johan World vpp2',
            RR_CCID__c = '2974606199',
            GC_CA_Email_Certificate_Status__c = null,
            Account_Status__c = 'Active',
            VAN__c = '6789'
        );
        insert vppAcc2;
        
        Test.startTest();
        try{   
            System.schedule('Cat Credit SMC_NA Batch', '0 30 0 1 JAN ? *', new GC_CP_CatCreditNASMCProcessBatchSchedule('Cat Credit SMC_NA Batch', 100));
        }catch(Exception e){
            System.debug('Test Class - Error Executing Batch');
        }
        Test.stopTest();
    }
    
    static testMethod void testCatCreditSMCProcessBatchSchedulle() {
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
        
        Account vppAccMX = new Account(
            AccountNumber = '867530900003',
            recordtypeId = AdminUtility.getAccountRecordTypeId('Virtual_Account_Type'),
            CCAN__c = '1231231110',
            Available_Credit__c = 0,
            ACCOUNT_EXT_ID__c = 'PORTAL_CA_1992',
            Source__c='MX_CPC',
            Name='Johan World Mx',
            RR_CCID__c = '29746061405',
            RR_Loyalty_Account_ID__c = loyaltyAccMX.Id,
            GC_CA_Email_Certificate_Status__c = '',
            Account_Status__c = 'Active',
            VAN__c = '97810'
        );
        insert vppAccMX;
        
        Account vppAccMX2 = new Account(
            AccountNumber = '867530900006',
            recordtypeId = AdminUtility.getAccountRecordTypeId('Virtual_Account_Type'),
            CCAN__c = '1231231110',
            Available_Credit__c = 0,
            ACCOUNT_EXT_ID__c = 'PORTAL_CA_196',
            Source__c='MX_CPC',
            Name='Johan World Mx2',
            RR_CCID__c = '29746061406',
            GC_CA_Email_Certificate_Status__c = '',
            Account_Status__c = 'Active',
            VAN__c = '97816'
        );
        insert vppAccMX2;
        
        Contact vppMxCon = new Contact();
        vppMxCon.LastName = 'Johan World Mx2 Contact';
        vppMxCon.Email = 'vppmx@test.com';
        vppMxCon.Contact_Type__c = 'Other';
        vppMxCon.Role__c = 'Rewards';
        vppMxCon.AccountId = vppAccMX2.Id;
        insert vppMxCon;
        
        Contact NovppMxCon = new Contact();
        NovppMxCon.LastName = 'Johan World Mx2 Contact';
        NovppMxCon.Email = 'vppmx@test.com';
        NovppMxCon.Contact_Type__c = 'Other';
        NovppMxCon.Role__c = 'Rewards';
        insert NovppMxCon;
        String profileId = [SELECT Id FROM Profile WHERE Name = 'FPD-Global Portal Manager Overage'][0].Id;
        User mcfuser = new user(          
            username = 'vppmx@gmailtest.com',
            CommunityNickname = 'mcfjohnMx',
            alias = 'mcfjohn',
            firstName = 'John',
            lastName = 'Doe',
            localesidkey = 'en_US',
            languagelocalekey = 'en_US',
            DefaultCurrencyIsoCode = 'USD',
            CurrencyIsoCode = 'USD',
            timeZoneSidKey = 'GMT',
            FederationIdentifier = 'PSP-7889',
            ContactId = vppMxCon.Id,
            Email = 'vppmx@test.com',
            emailEncodingKey = 'UTF-8', //ISO-8859-1
            IsActive = true,
            Portal_Country__c = 'US',
            Portal_Language__c = 'en_US',
            Portal_Locale__c = 'en_US',
            profileId = profileId
        );
        insert mcfuser;
        
        Test.startTest();
        try{   
            //Database.executeBatch(new GC_CP_CatCreditNASMCProcessBatch('Cat Credit SMC_NA Batch'));
            System.schedule('Cat Credit SMC Batch', '0 30 0 1 JAN ? *', new GC_CP_CatCreditNASMCProcessBatchSchedule('Cat Credit SMC Batch', 100));
        }catch(Exception e){
            System.debug('Test Class - Error Executing Batch');
        } 
        Test.stopTest();
    }
    @isTest
    public static void testCatCreditSMCProcessBatchSchedulleTwo() {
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
        
        Account vppAccMX = new Account(
            AccountNumber = '867530900003',
            recordtypeId = AdminUtility.getAccountRecordTypeId('Virtual_Account_Type'),
            CCAN__c = '1231231110',
            Available_Credit__c = 0,
            ACCOUNT_EXT_ID__c = 'PORTAL_CA_1992',
            Source__c='MX_CPC',
            Name='Johan World Mx',
            RR_CCID__c = '29746061405',
            RR_Loyalty_Account_ID__c = loyaltyAccMX.Id,
            GC_CA_Email_Certificate_Status__c = '',
            Account_Status__c = 'Active',
            VAN__c = '97810'
        );
        insert vppAccMX;
        
        Account vppAccMX2 = new Account(
            AccountNumber = '867530900006',
            recordtypeId = AdminUtility.getAccountRecordTypeId('Virtual_Account_Type'),
            CCAN__c = '1231231110',
            Available_Credit__c = 0,
            ACCOUNT_EXT_ID__c = 'PORTAL_CA_196',
            Source__c='MX_CPC',
            Name='Johan World Mx2',
            RR_CCID__c = '29746061406',
            GC_CA_Email_Certificate_Status__c = '',
            Account_Status__c = 'Active',
            VAN__c = '97816'
        );
        insert vppAccMX2;
        
        Contact vppMxCon = new Contact();
        vppMxCon.LastName = 'Johan World Mx2 Contact';
        vppMxCon.Email = 'vppmx@test.com';
        vppMxCon.Contact_Type__c = 'Other';
        vppMxCon.Role__c = 'Rewards';
        vppMxCon.AccountId = vppAccMX2.Id;
        insert vppMxCon;
        
        Test.startTest();
        try{   
            //Database.executeBatch(new GC_CP_CatCreditNASMCProcessBatch('Cat Credit SMC_NA Batch'));
            System.schedule('Cat Credit SMC Batch', '0 30 0 1 JAN ? *', new GC_CP_CatCreditNASMCProcessBatchSchedule('Cat Credit SMC Batch', 100));
        }catch(Exception e){
            System.debug('Test Class - Error Executing Batch');
        } 
        Test.stopTest();
    }
    @isTest
    public static void  testCoverageForNonLoyaltyVppUserMapping() {
        // Create a VPP account without a loyalty account
        Account vppAcc = new Account(
            Name = 'VPP Account No Loyalty',
            RecordTypeId = [SELECT Id FROM RecordType WHERE Name = 'Virtual Account Type' LIMIT 1].Id,
            Account_Status__c = 'Active',
            Source__c = 'TSYS_VPP_US',
            VAN__c = '123456',
            GC_CA_Email_Certificate_Status__c = null
        );
        insert vppAcc;
        
        // Create a contact with email and link to VPP account
        Contact associatedCont = new Contact(
            LastName = 'Test Contact',
            Email = 'testuser@example.com',
            Contact_Type__c = 'Other',
            Role__c = 'Rewards',
            AccountId = vppAcc.Id
        );
        insert associatedCont;
        
        // Create a user linked to that contact email (non-MCF)
        Profile profile = [SELECT Id FROM Profile WHERE Name = 'FPD-Global Portal Manager Overage' LIMIT 1];
        User user = new User(
            Username = 'testuser@example.com.test',
            Email = 'testuser@example.com',
            Alias = 'tuser',
            LastName = 'User',
            TimeZoneSidKey = 'America/Bogota',
            LocaleSidKey = 'en_US',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_US',
            IsActive = true,
             FederationIdentifier = 'PSP-7126',
            ContactId = associatedCont.Id,
            ProfileId = profile.Id
            
        );
        insert user;
        
        Test.startTest();
        Database.executeBatch(new GC_CP_CatCreditNASMCProcessBatch('Cat Credit SMC_NA Batch'));
        Test.stopTest();
        
        Account updatedAcc = [SELECT GC_CA_Email_Certificate_Status__c FROM Account WHERE Id = :vppAcc.Id];
        System.assertEquals(GC_Constants.CERTIFICATE_SENT, updatedAcc.GC_CA_Email_Certificate_Status__c, 'Certificate status should be updated');
    }
}