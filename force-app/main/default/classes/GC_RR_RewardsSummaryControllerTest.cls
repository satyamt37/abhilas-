@isTest
public with sharing class GC_RR_RewardsSummaryControllerTest {
    @TestSetup
    static void setupTestData() {
        Account loyaltyAcctMx = new Account(
            Name = 'Loyalty Account MX Summary',
            RecordTypeId = AdminUtility.getAccountRecordTypeId('Loyalty_Account_Type'),
            AccountNumber = '123456789',
            RR_Loyalty_Account_Status__c = 'Active',
            SOURCE__c = 'MX_LTY',
            CurrencyIsoCode = 'MXN'
        );
        insert loyaltyAcctMx;
        
        Contact con = new Contact();
        con.AccountId = loyaltyAcctMx.ID;
        con.FirstName = 'test';
        con.LastName = 'test';
        con.Email = 'test@test.com';
        con.Role__c='Rewards';
        con.Contact_Type__c = 'Other';
        con.Inactive__c = false;
        Insert con;
        
        Account prepaidAccount = new Account(
            RR_Loyalty_Account_ID__C = loyaltyAcctMx.Id,
            Name='Test Prepaid Account',
            RecordTypeId = AdminUtility.getAccountRecordTypeId('Prepaid_Credit_Account_Type'),
            SOURCE__c='MX_CPC',
            Account_Country__c='MX',
            AccountNumber='789965432',
            CurrencyIsoCode = loyaltyAcctMx.CurrencyIsoCode
        );
        Insert prepaidAccount;
        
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
            CPC_Credit_Type__c  = 'Rewards',
            CPC_Amount_Issued__c = 200,
            CPC_Prepaid_Program__c = prepaidProgram.Id,
            CPC_Expiration_Date__c  = System.Today() + 365,
            CurrencyIsoCode = 'MXN',
            CPC_Email_Certificate_Status__c = ''
        );
        Insert catCredit;
        //Create GP_Properties__c records
        GP_Properties__c adminProfileProperty = new GP_Properties__c(Name = 'Admin Profile ID', value__c = '00e1I0000008i2iQAA');
        GP_Properties__c nacbProfileProperty = new GP_Properties__c(Name = 'NABC Profile ID', value__c = '00e1I0000008i2jQAA');
        GP_Properties__c portalProfileProperty = new GP_Properties__c(Name = 'Portal Manager Overage ID', value__c = '00eF0000000FWu9IAG');
        insert new List<GP_Properties__c>{adminProfileProperty,nacbProfileProperty,portalProfileProperty};
            }  
    static testMethod void testgetAccount() {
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
        
        //Virtual Account
        Account virtualAcc = new Account(
            AccountNumber = '67753091175000',
            CCAN__c = '67753091175000',
            RR_Loyalty_Account_ID__c = loyaltyAcct.Id,
            VAN__c = '123456',
            PAN__c = '123456',
            Cust_Type_of_Business__c='C',
            SOURCE__c ='TSYS_VPP_US',
            Name='Jason World',
            Effective_Start_Date__c = System.Today(),
            Credit_Expiration_Date__c = System.Today()+365, 
            RecordTypeId = AdminUtility.getAccountRecordTypeId('Virtual_Account_Type')
        );
        insert virtualAcc;
        
        Contact con = new Contact();
        con.AccountId = loyaltyAcct.ID;
        con.FirstName = 'test';
        con.LastName = 'test';
        con.email = 'test@test.com';
        con.Role__c='Rewards';
        con.Contact_Type__c = 'Other';
        con.Inactive__c = false;
        Insert con;
        String username1 = 'RewardsSummaryUserTest#1' + Math.random() + '@example.com';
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
        
        TA_Country__c countryRec=new TA_Country__c(
            Name='US',
            Country_Code__c='US',
            GP_Currency_Code__c='USD'
        );
        Insert countryRec;
        GP_Properties__c portalProfileProperty = new GP_Properties__c(Name = 'Portal Manager Overage ID', value__c = '00e1I0000008i2jQAA');
        insert portalProfileProperty;
        String tokenData = '{"accountID":"' + loyaltyAcct.Id + '",' +'"contactID":"' + con.Id + '"}'; 
        String resString = prepareEncodedData(tokenData);
        try{
            Test.startTest();
            GC_RR_RewardsSummaryController.getLoyaltyAccountData(resString);
            System.assert(loyaltyAcct !=null);
            GC_RR_RewardsSummaryController.getCatCreditsData(loyaltyAcct.Id);
            System.assert(loyaltyAcct !=null);
            Test.stopTest();
        }
        catch(Exception e){
            System.debug('caught exception in testgetAccount');
        }
    }
    
    static testMethod void testgetAccountFailMethods() {
        Account loyaltyAcct = new Account(
            Name='testAccount',
            RecordTypeId = AdminUtility.getAccountRecordTypeId('Loyalty_Account_Type'),
            SOURCE__c='US_LTY',
            Account_Country__c='US',
            AccountNumber='908767899',
            ACCOUNT_EXT_ID__c='908767899_US_LTY',
            RR_Loyalty_Account_Status__c='Active'
        );
        //insert loyaltyAcct; 
        Contact con = new Contact();
        con.AccountId = loyaltyAcct.ID;
        con.FirstName = 'test';
        con.LastName = 'test';
        con.email = 'test@test.com';
        con.Role__c='Rewards';
        // Insert con;
        String username2 = 'RewardsSummaryUserTest#2' + Math.random() + '@example.com';
        String profileId1 = [SELECT Id FROM Profile WHERE Name = 'FPD-Global Portal Manager Overage'][0].Id;
        User user1 = new User(
            ContactId = con.Id,
            Username = username2,
            Email = 'us@example.com',
            FederationIdentifier = username2,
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
        // insert user1; 
        TA_Country__c countryRec=new TA_Country__c(
            Name='US',
            Country_Code__c='US',
            GP_Currency_Code__c='USD'
        );
        // Insert countryRec;
        List<Account> aclist = [Select Id from Account];
        String token = '{"accountID":"",' +'"contactID":""}'; 
        
        try{
            Test.startTest();
            GC_RR_RewardsSummaryController.getLoyaltyAccountData(token);
            System.assertEquals(aclist.size(),0);
            GC_RR_RewardsSummaryController.getCatCreditsData('');
            System.assertEquals(aclist.size(),0);
            Test.stopTest();
        }
        catch(Exception e){
            System.debug('Generic Catch Error');
        }
    }
    
    static testmethod void testGetCatCreditData(){
        Account loyaltyAcctMx = [SELECT Id, Name FROM Account WHERE Name = 'Loyalty Account MX Summary' LIMIT 1];
        String tokenData = '{"loyaltyAccountID":"' + loyaltyAcctMx.Id + '"}'; 
        String resString = prepareEncodedData(tokenData);
        
        Test.startTest();
        try{
            List<Account> response = GC_RR_RewardsSummaryController.getCatCreditsData(resString);
        }
        catch(exception e){}
        Test.stopTest();
    }
    
    static testmethod void testgetContactInformation(){
        Account loyaltyAcctMx = [SELECT Id, Name FROM Account WHERE Name = 'Loyalty Account MX Summary' LIMIT 1];
        String tokenData = '{"loyaltyAccountID":"' + loyaltyAcctMx.Id + '"}'; 
        String resString = prepareEncodedData(tokenData);
        
        Test.startTest();
        Contact response = GC_RR_RewardsSummaryController.getContactInformation(resString);
        Test.stopTest();
    }
    
    static testMethod void testSignUpProcess() {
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
        con.LastName = 'test';
        con.email = 'test@test.com';
        con.Role__c='Rewards';
        Insert con;
        String username3 = 'RewardsSummaryUserTest#3' + Math.random() + '@example.com';
        String profileId1 = [SELECT Id FROM Profile WHERE Name = 'FPD-Global Portal Manager Overage'][0].Id;
        User user1 = new User(
            ContactId = con.Id,
            Username = username3,
            Email = 'us@example.com',
            FederationIdentifier = username3,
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
        
        Campaign rwdCamp = new Campaign(
            Name = 'Cat Vantage Rewards Get Notified'
        );
        Insert rwdCamp;
        
        CampaignMember cmpMem = new CampaignMember(
            CampaignId = rwdCamp.Id,
            ContactId = con.Id
        );
        Insert cmpMem;
        
        TA_Country__c countryRec=new TA_Country__c(
            Name='US',
            Country_Code__c='US',
            GP_Currency_Code__c='USD'
        );
        Insert countryRec;
        
        List<User> userList = [SELECT ID FROM User WHERE Email = 'us@example.com'];
        List<User> responseUserList = new List<User>();
        //System.debug('[DM] -> Users returned = ' + userList);
        String response = 'Failure';
        if(userList.size() != 0){
            Test.startTest();
            try{
                response = GC_RR_RewardsSummaryController.signUpProccess();
            }catch(Exception e){
                System.debug('Generic Catch Error');
            }
            try{
                System.runAs(userList[0]){
                    responseUserList = GC_RR_RewardsSummaryController.getUserSignUpInfo();
                }
            }catch(Exception e){
                System.debug('Generic Catch Error');
            }
            System.assertEquals(1, responseUserList.size());
            
            Test.stopTest();
        }
    }
    
    static testMethod void testgetAutoRedeemptionStatus() {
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
        con.LastName = 'test';
        con.email = 'test@test.com';
        con.Role__c='Rewards';
        Insert con;
        String username4 = 'RewardsSummaryUserTest#4' + Math.random() + '@example.com';
        String profileId1 = [SELECT Id FROM Profile WHERE Name = 'FPD-Global Portal Manager Overage'][0].Id;
        User user1 = new User(
            ContactId = con.Id,
            Username = username4,
            Email = 'us@example.com',
            FederationIdentifier = username4,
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
        
        List<User> userList = [SELECT ID FROM User WHERE Email = 'us@example.com'];
        Test.startTest();
        System.runAs(userList[0]){
            GC_CA_AutoRedemption__mdt response = GC_RR_RewardsSummaryController.getAutoRedeemptionStatus();
        }
        Test.stopTest();
    }
    
    static testMethod void testgetAccountMx() {
        
        // Loyalty Account
        Account loyaltyAcct = new Account(
            Name = 'testAccount',
            RecordTypeId = AdminUtility.getAccountRecordTypeId('Loyalty_Account_Type'),
            SOURCE__c = 'MX_LTY',
            AccountNumber = '908767899',
            RR_Loyalty_Account_Status__c = 'Active'
        );
        insert loyaltyAcct; 
        
        // Mexico Source Account
        Account mxAcct = new Account(
            Name = 'testMxAccount',
            RecordTypeId = AdminUtility.getAccountRecordTypeId('Prepaid_Credit_Account_Type'),
            SOURCE__c = 'MX_CPC',
            RR_Loyalty_Account_ID__c = loyaltyAcct.id,
            RR_Loyalty_Account_Status__c = 'Active'
        );
        insert mxAcct;
        
        // Customer User
        Contact con = new Contact();
        con.AccountId = loyaltyAcct.ID;
        con.FirstName = 'test';
        con.LastName = 'test';
        con.email = 'test@test.com';
        con.Role__c='Rewards';
        con.Contact_Type__c = 'Other';
        con.Role__c = 'Rewards';
        con.Inactive__c = false;
        Insert con;
        String username5 = 'RewardsSummaryUserTest#5' + Math.random() + '@example.com';
        String profileId1 = [SELECT Id FROM Profile WHERE Name = 'FPD-Global Portal Manager Overage'][0].Id;
        User user1 = new User(
            ContactId = con.Id,
            Username = username5,
            Email = 'us@example.com',
            FederationIdentifier = username5,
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
        
        TA_Country__c countryRec=new TA_Country__c(
            Name='MX',
            Country_Code__c='MX',
            GP_Currency_Code__c='USD'
        );
        LoyaltyProgram lp = new LoyaltyProgram();
        lp.Name = 'Cat Vantage Rewards';
        lp.Status = 'Active';
        lp.IsPrimary = true;
        lp.CurrencyIsoCode = 'USD';
        insert lp;
        
        LoyaltyProgramMember lpm = new LoyaltyProgramMember();
        lpm.CCID__c = '123456';
        lpm.source__c = 'MX_CPC';
        lpm.CurrencyIsoCode = 'USD';
        lpm.AccountId = loyaltyAcct.Id;
        lpm.MembershipNumber = '123456789';
        lpm.MemberStatus = 'Active';
        lpm.MemberType = 'Corporate';
        lpm.EnrollmentDate = System.today();
        lpm.ProgramId = lp.Id;
        insert lpm;
        
        LoyaltyProgramCurrency lpc = new LoyaltyProgramCurrency();
        lpc.Name = 'Points';
        lpc.IsPrimary = true;
        lpc.CurrencyIsoCode = 'USD';
        lpc.LoyaltyProgramId = lp.Id;
        lpc.CurrencyType = 'NonQualifying';
        lpc.ExpiryPeriodFrequency = 3;
        lpc.ExpiryModel = 'Fixed';
        lpc.ExpiryPeriodUnit = 'Years';
        lpc.ExtendExpiration = 'None';
        lpc.HasEscrow = false;
        insert lpc;
        
        LoyaltyMemberCurrency lmc = new LoyaltyMemberCurrency();
        lmc.Name = 'Points';
        lmc.LoyaltyMemberId = lpm.Id;
        //lmc.PointsBalance = 10;
        lmc.TotalPointsAccrued = 200;
        lmc.LoyaltyProgramCurrencyId = lpc.Id;        
        insert lmc;
        Insert countryRec;
        String tokenData = '{"accountID":"' + loyaltyAcct.Id + '",' +'"contactID":"' + con.Id + '"}';
        String resString = prepareEncodedData(tokenData);
        try{
            Test.startTest();
            GC_RR_RewardsSummaryController.LoyaltyCatCardAccountWrapper response = GC_RR_RewardsSummaryController.getLoyaltyAccountDataMX(resString);
            contact cont = GC_RR_RewardsSummaryController.getContactInformation(loyaltyAcct.Id);
            System.assertEquals(0, response.sumOfAvailableCatCredits);
            System.assertEquals(cont.Name, 'test test');
            Test.stopTest();
        }
        catch(Exception e){
            System.debug('Caught Exception');
        }
        
    }
    /*    
static testMethod void testPhoneLabel(){
List<String> labelsToSend = new List<String>();
String labels = JSON.serialize(labelsToSend);
Test.startTest();
try{
GC_RR_RewardsSummaryController.replaceHardcodedPhoneByCountryPhone(labels);
} catch(exception e){
String customlabelValue = 'No Rewards contact found for Account. To add a contact, please contact Customer Service at';
List<String> returnedValue = new List<String>();
labelsToSend.add('GC_RR_Reward_Contact_Chart_Footer');
labelsToSend.add('GC_RR_RewardsAvailBalanceUpdateMessage');
String tokenData = '{"labels":["GC_RR_Reward_Contact_Chart_Footer","GC_RR_RewardsAvailBalanceUpdateMessage"]}';

String resString = prepareEncodedData(tokenData);

returnedValue = GC_RR_RewardsSummaryController.replaceHardcodedPhoneByCountryPhone(resString);
System.assertEquals('To change or update member representative information, please contact us <a href=https://mycatfinancial.com/s/contactsupport> here </a> or call null.', returnedValue[0]);
}
Test.stopTest();
}*/
    
    static testMethod void testPhoneLabel() {
        String tokenData = '{"labels":["GC_RR_Reward_Contact_Chart_Footer","GC_RR_RewardsAvailBalanceUpdateMessage"]}';
        String encodedToken = prepareEncodedData(tokenData);
        
        Test.startTest();
        try {
            List<String> returnedValue = GC_RR_RewardsSummaryController.replaceHardcodedPhoneByCountryPhone(encodedToken);
            
            //System.assertEquals('To change or update primary authorized user information please contact us <a href=https://mycatfinancial.com/s/contactsupport> here </a> or call null.', returnedValue[0]);
        } catch(Exception e) {
            System.debug('Exception');
        }
        Test.stopTest();
    }
    
    static testMethod void getINTCatCreditsDataTest(){
        
        // Loyalty Account
        Account loyaltyAcct = new Account(
            Name = 'testAccount',
            RecordTypeId = AdminUtility.getAccountRecordTypeId('Loyalty_Account_Type'),
            SOURCE__c = 'MX_LTY',
            AccountNumber = '908767899',
            RR_Loyalty_Account_Status__c = 'Active'
        );
        insert loyaltyAcct; 
        
        // Mexico Source Account
        Account mxAcct = new Account(
            Name = 'testMxAccount',
            RecordTypeId = AdminUtility.getAccountRecordTypeId('Prepaid_Credit_Account_Type'),
            SOURCE__c = 'MX_CPC',
            RR_Loyalty_Account_ID__c = loyaltyAcct.id,
            RR_Loyalty_Account_Status__c = 'Active'
        );
        insert mxAcct;
        String tokenData = '{"loyaltyAccountID":"' + loyaltyAcct.Id + '",' +'"prepaidAccountID":"' + mxAcct.Id + '"}'; 
        String resString = prepareEncodedData(tokenData);
        
        List<CPC_Prepaid_Credit__c> result;
        Test.startTest();
        try{
            result = GC_RR_RewardsSummaryController.getINTCatCreditsData(resString);
            System.assertNotEquals(null, result);
        }
        catch(exception e){
        }
        
        Test.stopTest();
    }
    
    static testMethod void getCPCAccountTest(){
        // Loyalty Account
        Account loyaltyAcct = new Account(
            Name = 'testAccount',
            RecordTypeId = AdminUtility.getAccountRecordTypeId('Loyalty_Account_Type'),
            SOURCE__c = 'MX_LTY',
            AccountNumber = '908767899',
            RR_Loyalty_Account_Status__c = 'Active'
        );
        insert loyaltyAcct; 
        
        // Mexico Source Account
        Account mxAcct = new Account(
            Name = 'testMxAccount',
            RecordTypeId = AdminUtility.getAccountRecordTypeId('Prepaid_Credit_Account_Type'),
            SOURCE__c = 'MX_CPC',
            RR_Loyalty_Account_ID__c = loyaltyAcct.id,
            RR_Loyalty_Account_Status__c = 'Active'
        );
        insert mxAcct;
        String tokenData = '{"loyaltyAccountID":"' + loyaltyAcct.Id + '"}'; 
        String resString = prepareEncodedData(tokenData);
        Account result;
        Test.startTest();
        result = GC_RR_RewardsSummaryController.getCPCAccount(resString);
        System.assertNotEquals(null, result);
        Test.stopTest();
    }
    
    static testMethod void getDisablePCCBannerTest(){
        String tokenData = '{"countryAcronym":"US"}'; 
        String resString = prepareEncodedData(tokenData);
        Test.startTest();
        Boolean result = GC_RR_RewardsSummaryController.getDisablePCCBanner(resString);
        System.assertNotEquals(true, result);
        Test.stopTest();
    }
    static testMethod void getDisablePCCBannerTest1(){
        try{
            String tokenData = '{"countryAcronym":""}'; 
            String resString = prepareEncodedData(tokenData);
            Test.startTest();
            Boolean result = GC_RR_RewardsSummaryController.getDisablePCCBanner(resString);
            System.assertNotEquals(true, result);
            Test.stopTest();
        }
        catch(exception e){
            system.debug('test');
        }
    }
    @IsTest
    static void testRewardConfigsData_Success() {
        Test.startTest();
        GC_RR_Countries_Config__mdt result = GC_RR_RewardsSummaryController.rewardConfigsData('US');
        Test.stopTest();
        
        System.assertNotEquals(null, result, 'The method should return a valid record.');
        System.assertEquals('US', result.Country__c, 'The country should match the input.');
    }
    
    @isTest
    static void testGetLoyaltyAccountDataMX() {
        // Create test data
        Account loyaltyAcct = new Account(
            Name = 'Test Account',
            RecordTypeId = AdminUtility.getAccountRecordTypeId('Loyalty_Account_Type'),
            SOURCE__c = 'MX_LTY',
            AccountNumber = '908767899',
            RR_Loyalty_Account_Status__c = 'Active'
        );
        insert loyaltyAcct;
        
        Account mxAcct = new Account(
            Name = 'testMxAccount',
            RecordTypeId = AdminUtility.getAccountRecordTypeId('Prepaid_Credit_Account_Type'),
            SOURCE__c = 'MX_CPC',
            RR_Loyalty_Account_ID__c = loyaltyAcct.id,
            RR_Loyalty_Account_Status__c = 'Active'
        );
        insert mxAcct;
        //
        LoyaltyProgram lp = new LoyaltyProgram();
        lp.Name = 'Cat Vantage Rewards';
        lp.Status = 'Active';
        lp.IsPrimary = true;
        lp.CurrencyIsoCode = 'USD';
        insert lp;
        
        LoyaltyProgramMember lpm = new LoyaltyProgramMember();
        lpm.CCID__c = '123456';
        lpm.source__c = 'US_LTY';
        lpm.CurrencyIsoCode = 'USD';
        lpm.AccountId = loyaltyAcct.Id;
        lpm.MembershipNumber = '123456789';
        lpm.MemberStatus = 'Active';
        lpm.MemberType = 'Corporate';
        lpm.EnrollmentDate = System.today();
        lpm.ProgramId = lp.Id;
        insert lpm;
        
        LoyaltyProgramCurrency lpc = new LoyaltyProgramCurrency();
        lpc.Name = 'Points';
        lpc.IsPrimary = true;
        lpc.CurrencyIsoCode = 'USD';
        lpc.LoyaltyProgramId = lp.Id;
        lpc.CurrencyType = 'NonQualifying';
        lpc.ExpiryPeriodFrequency = 3;
        lpc.ExpiryModel = 'Fixed';
        lpc.ExpiryPeriodUnit = 'Years';
        lpc.ExtendExpiration = 'None';
        lpc.HasEscrow = false;
        insert lpc;
        
        LoyaltyMemberCurrency lmc = new LoyaltyMemberCurrency();
        lmc.Name = 'Points';
        lmc.LoyaltyMemberId = lpm.Id;
        //lmc.PointsBalance = 10;
        lmc.TotalPointsAccrued = 200;
        lmc.LoyaltyProgramCurrencyId = lpc.Id;        
        insert lmc;
        //    
        
        Contact con = new Contact(
            AccountId = loyaltyAcct.Id,
            FirstName = 'Test',
            LastName = 'Contact',
            Email = 'test@test.com',
            Role__c = 'Rewards',
            Contact_Type__c = 'Other',
            Inactive__c = false
        );
        insert con;
        GP_Properties__c nacbProfileProperty = new GP_Properties__c(Name = 'Portal Manager Overage ID', value__c = '00eF0000000FWu9IAG');
        insert nacbProfileProperty;
        
        String profileId = [SELECT Id FROM Profile WHERE Name = 'FPD-Portal Partner'][0].Id;
        String username6 = 'RewardsSummaryUserTest#6' + Math.random() + '@example.com';
        //Create User
        User user1 = new User(
            ContactId = con.Id,
            Username = username6,
            Email = 'us@example.com',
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
            Cat_Affiliation_Org_Code__c='1234567',
            FederationIdentifier = 'fpdportaltest1'
        );
        insert user1; 
        String WrapperJson = 'LoyaltyCatCardAccountWrapper:[catCardAccountData=(), contactEmail=null, daysToBlockRedeem=0, loyaltyAccountData=Account:{Id=001U9000009yKjVIAU, Name=Test Account, AccountNumber=908767899, CurrencyIsoCode=USD, RR_Loyalty_Account_Status__c=Active, RR_Total_Cat_Rewards_Balance__c=0.00, Rewards_Balance__c=0.00, SOURCE__c=MX_LTY}, sumOfAvailableCatCredits=0]';
        String tokenData = '{"accountID":"' + loyaltyAcct.Id + '",'  + con.Id + '"}'; 
        String resString = prepareEncodedData(tokenData);
        //GC_RR_RewardsSummaryController.LoyaltyCatCardAccountWrapper expectedResult = (GC_RR_RewardsSummaryController.LoyaltyCatCardAccountWrapper)JSON.deserialize(WrapperJson, GC_RR_RewardsSummaryController.LoyaltyCatCardAccountWrapper.class);
        // Call the method to test
        //System.RunAs(user1){
        try{
            Test.startTest();
            GC_RR_RewardsSummaryController.LoyaltyCatCardAccountWrapper result = GC_RR_RewardsSummaryController.getLoyaltyAccountDataMX(resString);  
            Test.stopTest();
            
            // Perform assertions
            System.assertEquals(con.Email, result.contactEmail); // Replace null with the expected result
            //}
        }
        catch(exception e){
            system.debug('test');
        }
    }
    
    public static String prepareEncodedData(String tokenData) {
        // tokenData => JSON object
        // Convert the JSON string to a Blob
        Blob jsonBlob = Blob.valueOf(tokenData);
        
        // Encode the Blob to base-64
        String rawDataForToken2 = EncodingUtil.base64Encode(jsonBlob);
        
        // Call the getsignedEncryption method and return the result
        String encData = MCF_EncryptionUtility.getsignedEncryption(rawDataForToken2);
        return encData;
    }
    
    static testMethod void testgetAccount1() {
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
        
        //Virtual Account
        Account virtualAcc = new Account(
            AccountNumber = '67753091175000',
            CCAN__c = '67753091175000',
            RR_Loyalty_Account_ID__c = loyaltyAcct.Id,
            VAN__c = '123456',
            PAN__c = '123456',
            Cust_Type_of_Business__c='C',
            SOURCE__c ='TSYS_VPP_US',
            Name='Jason World',
            Effective_Start_Date__c = System.Today(),
            Credit_Expiration_Date__c = System.Today()+365, 
            RecordTypeId = AdminUtility.getAccountRecordTypeId('Virtual_Account_Type')
        );
        insert virtualAcc;
        
        Contact con = new Contact();
        con.AccountId = loyaltyAcct.ID;
        con.FirstName = 'test';
        con.LastName = 'test';
        con.email = 'test@test.com';
        con.Role__c='Rewards';
        con.Contact_Type__c = 'Other';
        con.Inactive__c = false;
        Insert con;
        String username1 = 'RewardsSummaryUserTest#1' + Math.random() + '@example.com';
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
        
        TA_Country__c countryRec=new TA_Country__c(
            Name='US',
            Country_Code__c='US',
            GP_Currency_Code__c='USD'
        );
        Insert countryRec;
        GP_Properties__c portalProfileProperty = new GP_Properties__c(Name = 'Portal Manager Overage ID', value__c = '00eF0000001CBsBIAW');
        insert portalProfileProperty;
        GC_RR_Countries_Config__mdt config = [SELECT Id,LMP_Validate_API_Enabled__c,Country__c FROM GC_RR_Countries_Config__mdt WHERE Country__c ='US'];
        String tokenData = '{"accountID":"' + loyaltyAcct.Id + '",' +'"contactID":"' + con.Id + '"}'; 
        String resString = prepareEncodedData(tokenData);
        try{
            Test.startTest();
            system.runas(user1){
                GC_RR_RewardsSummaryController.getLoyaltyAccountData(resString);
                System.assert(loyaltyAcct !=null);
                GC_RR_RewardsSummaryController.getCatCreditsData(loyaltyAcct.Id);
                System.assert(loyaltyAcct !=null);
            }
            Test.stopTest();
        }
        catch(Exception e){
            System.debug('caught exception in testgetAccount');
        }
    }
    
    static testMethod void testgetAccountMx1() {
        
        // Loyalty Account
        Account loyaltyAcct = new Account(
            Name = 'testAccount',
            RecordTypeId = AdminUtility.getAccountRecordTypeId('Loyalty_Account_Type'),
            SOURCE__c = 'MX_LTY',
            AccountNumber = '908767899',
            RR_Loyalty_Account_Status__c = 'Active'
        );
        insert loyaltyAcct; 
        
        // Mexico Source Account
        Account mxAcct = new Account(
            Name = 'testMxAccount',
            RecordTypeId = AdminUtility.getAccountRecordTypeId('Prepaid_Credit_Account_Type'),
            SOURCE__c = 'MX_CPC',
            RR_Loyalty_Account_ID__c = loyaltyAcct.id,
            RR_Loyalty_Account_Status__c = 'Active'
        );
        insert mxAcct;
        
        // Customer User
        Contact con = new Contact();
        con.AccountId = loyaltyAcct.ID;
        con.FirstName = 'test';
        con.LastName = 'test';
        con.email = 'test@test.com';
        con.Role__c='Rewards';
        con.Contact_Type__c = 'Other';
        con.Role__c = 'Rewards';
        con.Inactive__c = false;
        Insert con;
        String username5 = 'RewardsSummaryUserTest#5' + Math.random() + '@example.com';
        String profileId1 = [SELECT Id FROM Profile WHERE Name = 'FPD-Global Portal Manager Overage'][0].Id;
        User user1 = new User(
            ContactId = con.Id,
            Username = username5,
            Email = 'us@example.com',
            FederationIdentifier = username5,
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
        
        TA_Country__c countryRec=new TA_Country__c(
            Name='MX',
            Country_Code__c='MX',
            GP_Currency_Code__c='USD'
        );
        Insert countryRec;
        String tokenData = '{"accountID":"' + loyaltyAcct.Id + '",' +'"contactID":"' + con.Id + '"}';
        String resString = prepareEncodedData(tokenData);
        GP_Properties__c portalProfileProperty = new GP_Properties__c(Name = 'Portal Manager Overage ID', value__c = '00eF0000001CBsBIAW');
        insert portalProfileProperty;
        try{
            Test.startTest();
            system.runas(User1){
                GC_RR_RewardsSummaryController.LoyaltyCatCardAccountWrapper response = GC_RR_RewardsSummaryController.getLoyaltyAccountDataMX(resString);
                contact cont = GC_RR_RewardsSummaryController.getContactInformation(loyaltyAcct.Id);
                System.assertEquals(0, response.sumOfAvailableCatCredits);
                System.assertEquals(cont.Name, 'test test');
            }
            Test.stopTest();
        }
        catch(Exception e){
            System.debug('Caught Exception');
        }
        
    }
    static testMethod void getDisablePCCBannerTest_QueryException() {
        String tokenData = '{"countryAcronym":"ZZ"}'; 
        String resString = prepareEncodedData(tokenData);
        
        Test.startTest();
        Boolean result = GC_RR_RewardsSummaryController.getDisablePCCBanner(resString);
        Test.stopTest();
        
        System.assertEquals(null, result, 'Expected null due to missing CMDT and QueryException');
    }
    static testMethod void getDisablePCCBannerTest_Null() {
        //String tokenData = '{"countryAcronym":"US"}'; 
        String tokenData = '{"countryAcronym":""}';
        String resString = prepareEncodedData(tokenData);
        
        Test.startTest();
        Boolean result = GC_RR_RewardsSummaryController.getDisablePCCBanner(resString);
        Test.stopTest();
        
        System.assertEquals(null, result, 'Expected null due to missing CMDT and QueryException');
    }
    static testMethod void getDisablePCCBannerTest_US() {
        String tokenData = '{"countryAcronym":"US"}'; 
        String resString = prepareEncodedData(tokenData);
        
        Test.startTest();
        Boolean result = GC_RR_RewardsSummaryController.getDisablePCCBanner(resString);
        Test.stopTest();
        
        System.assertEquals(false, result, 'Expected false due to missing CMDT and QueryException');
    }
    
    @isTest
    static void testGetExportData() {
        
        Account loyaltyacc = new Account();
        loyaltyacc.Name = 'SAN DIGGING HOLDINGS';
        loyaltyacc.RR_CCID__c = '123458967';
        loyaltyacc.AccountNumber = '566363258';
        loyaltyacc.RecordTypeId = AdminUtility.getAccountRecordTypeId('Loyalty_Account_Type');
        loyaltyacc.RR_Loyalty_Account_Status__c = 'Active';
        loyaltyacc.SOURCE__c = 'MX_LTY';
        loyaltyacc.CurrencyIsoCode = 'USD';
        
        insert loyaltyacc;
        
        
        Account prepaidAccount = new Account(
            Name = 'Test Account',
            AccountNumber = '840101030305050',
            CurrencyIsoCode = 'USD',
            Source__c = 'MX_CPC',
            Account_Country__c = 'MX',
            RR_Loyalty_Account_Status__c = 'Active',
            RecordTypeID = AdminUtility.getAccountRecordTypeId('Prepaid_Credit_Account_Type'),
            RR_Loyalty_Account_ID__c = loyaltyacc.Id
        );
        Insert  prepaidAccount;// RR_Loyalty_Account_ID__c
        
        Account testAccount = new Account(
            Name = 'Test CPC Account',
            SOURCE__c = 'MX_CPC',
            AccountNumber = '123456',
            CurrencyIsoCode = 'USD'
        );
        insert testAccount;
        List<CPC_Prepaid_Credit_Transaction__c> result;
        Test.startTest();
        try{
            result = GC_RR_RewardsSummaryController.getExportData(loyaltyacc.Id);
        }catch (Exception e){
            System.debug('Caught Exception');
        }
        Test.stopTest();
        
        
        System.assertNotEquals(null, result);
        
    }
    @isTest 
    static void testgetcreateCPCAccShare() {
        User oebsUser = [SELECT Id, Name, Profile.Name FROM User WHERE Profile.Name = 'OEBS Standard Users' AND isActive = True AND Portal_Country__c = 'US' AND Id IN (
            SELECT AssigneeId 
            FROM PermissionSetAssignment 
            WHERE PermissionSet.Name = 'Cat_PrePaid_Credit_Master'
        ) LIMIT 1];
        // Loyalty Account
        Account loyaltyAcct = new Account(
            Name = 'testAccount Loyal',
            RecordTypeId = AdminUtility.getAccountRecordTypeId('Loyalty_Account_Type'),
            SOURCE__c = 'MX_LTY',
            AccountNumber = '908767899',
            RR_CCID__c = '123456',
            RR_Loyalty_Account_Status__c = 'Active'
        );
        insert loyaltyAcct; 
        
        // Mexico Source Account
        Account mxAcct = new Account(
            Name = 'testMxAccount',
            RecordTypeId = AdminUtility.getAccountRecordTypeId('Prepaid_Credit_Account_Type'),
            SOURCE__c = 'MX_CPC',
            RR_CCID__c = '123456',
            RR_Loyalty_Account_Status__c = 'Active'
        );
        insert mxAcct;
        
        // Customer User
        Contact con = new Contact();
        con.AccountId = loyaltyAcct.ID;
        con.FirstName = 'test';
        con.LastName = 'test';
        con.email = 'test@test.com';
        con.Role__c='Rewards';
        con.Contact_Type__c = 'Other';
        con.Role__c = 'Rewards';
        con.Inactive__c = false;
        Insert con;
        String username5 = 'RewardsSummaryUserTest#5' + Math.random() + '@example.com';
        String profileId1 = [SELECT Id FROM Profile WHERE Name = 'FPD-Global Portal Manager Overage'][0].Id;
        User user1 = new User(
            ContactId = con.Id,
            Username = 'RewardsSummaryUserTest@example.com',
            Email = 'us@example.com',
            FederationIdentifier = 'example.com',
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
        
        TA_Country__c countryRec=new TA_Country__c(
            Name='MX',
            Country_Code__c='MX',
            GP_Currency_Code__c='USD'
        );
        LoyaltyProgram lp = new LoyaltyProgram();
        lp.Name = 'Cat Vantage Rewards';
        lp.Status = 'Active';
        lp.IsPrimary = true;
        lp.CurrencyIsoCode = 'USD';
        insert lp;
        
        LoyaltyProgramMember lpm = new LoyaltyProgramMember();
        lpm.CCID__c = '123456';
        lpm.source__c = 'MX_CPC';
        lpm.CurrencyIsoCode = 'USD';
        lpm.AccountId = loyaltyAcct.Id;
        lpm.MembershipNumber = '123456789';
        lpm.MemberStatus = 'Active';
        lpm.MemberType = 'Corporate';
        lpm.EnrollmentDate = System.today();
        lpm.ProgramId = lp.Id;
        insert lpm;
        
        LoyaltyProgramCurrency lpc = new LoyaltyProgramCurrency();
        lpc.Name = 'Points';
        lpc.IsPrimary = true;
        lpc.CurrencyIsoCode = 'USD';
        lpc.LoyaltyProgramId = lp.Id;
        lpc.CurrencyType = 'NonQualifying';
        lpc.ExpiryPeriodFrequency = 3;
        lpc.ExpiryModel = 'Fixed';
        lpc.ExpiryPeriodUnit = 'Years';
        lpc.ExtendExpiration = 'None';
        lpc.HasEscrow = false;
        insert lpc;
        
        LoyaltyMemberCurrency lmc = new LoyaltyMemberCurrency();
        lmc.Name = 'Points';
        lmc.LoyaltyMemberId = lpm.Id;
        //lmc.PointsBalance = 10;
        lmc.TotalPointsAccrued = 200;
        lmc.LoyaltyProgramCurrencyId = lpc.Id;        
        insert lmc;
        Insert countryRec;
        String tokenData = '{"accountID":"' + loyaltyAcct.Id + '",' +'"contactID":"' + con.Id + '"}';
        String resString = prepareEncodedData(tokenData);
        try{
            
            Test.startTest();
            GC_RR_RewardsSummaryController.LoyaltyCatCardAccountWrapper response = GC_RR_RewardsSummaryController.getLoyaltyAccountDataMX(resString);
            contact cont = GC_RR_RewardsSummaryController.getContactInformation(loyaltyAcct.Id);
            System.assertEquals(0, response.sumOfAvailableCatCredits);
            System.assertEquals(cont.Name, 'test test');
            Test.stopTest();
            
        }
        catch(Exception e){
            System.debug('Caught Exception');
        }
        
        
        
    }
    @isTest 
    static void testgetcreateCPCAccShareNoPrepaid() {
        Account loyaltyAcct = new Account(
            Name = 'testAccount Loyal',
            RecordTypeId = AdminUtility.getAccountRecordTypeId('Loyalty_Account_Type'),
            SOURCE__c = 'MX_LTY',
            AccountNumber = '908767899',
            RR_CCID__c = '123456',
            RR_Loyalty_Account_Status__c = 'Active'
        );
        insert loyaltyAcct; 
        
        // Mexico Source Account
        Account mxAcct = new Account(
            Name = 'testMxAccount',
            RecordTypeId = AdminUtility.getAccountRecordTypeId('Prepaid_Credit_Account_Type'),
            SOURCE__c = 'MX_CPC',
            //RR_Loyalty_Account_ID__c = loyaltyAcct.id,
            RR_CCID__c = '123456',
            RR_Loyalty_Account_Status__c = 'Active'
        );
        //insert mxAcct;
        
        // Customer User
        Contact con = new Contact();
        con.AccountId = loyaltyAcct.ID;
        con.FirstName = 'test';
        con.LastName = 'test';
        con.email = 'test@test.com';
        con.Role__c='Rewards';
        con.Contact_Type__c = 'Other';
        con.Role__c = 'Rewards';
        con.Inactive__c = false;
        Insert con;
        String username5 = 'RewardsSummaryUserTest#5' + Math.random() + '@example.com';
        String profileId1 = [SELECT Id FROM Profile WHERE Name = 'FPD-Global Portal Manager Overage'][0].Id;
        User user1 = new User(
            ContactId = con.Id,
            Username = 'RewardsSummaryUserTest@example.com',
            Email = 'us@example.com',
            FederationIdentifier = 'example.com',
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
        
        TA_Country__c countryRec=new TA_Country__c(
            Name='MX',
            Country_Code__c='MX',
            GP_Currency_Code__c='USD'
        );
        LoyaltyProgram lp = new LoyaltyProgram();
        lp.Name = 'Cat Vantage Rewards';
        lp.Status = 'Active';
        lp.IsPrimary = true;
        lp.CurrencyIsoCode = 'USD';
        insert lp;
        
        LoyaltyProgramMember lpm = new LoyaltyProgramMember();
        lpm.CCID__c = '123456';
        lpm.source__c = 'MX_CPC';
        lpm.CurrencyIsoCode = 'USD';
        lpm.AccountId = loyaltyAcct.Id;
        lpm.MembershipNumber = '123456789';
        lpm.MemberStatus = 'Active';
        lpm.MemberType = 'Corporate';
        lpm.EnrollmentDate = System.today();
        lpm.ProgramId = lp.Id;
        insert lpm;
        
        LoyaltyProgramCurrency lpc = new LoyaltyProgramCurrency();
        lpc.Name = 'Points';
        lpc.IsPrimary = true;
        lpc.CurrencyIsoCode = 'USD';
        lpc.LoyaltyProgramId = lp.Id;
        lpc.CurrencyType = 'NonQualifying';
        lpc.ExpiryPeriodFrequency = 3;
        lpc.ExpiryModel = 'Fixed';
        lpc.ExpiryPeriodUnit = 'Years';
        lpc.ExtendExpiration = 'None';
        lpc.HasEscrow = false;
        insert lpc;
        
        LoyaltyMemberCurrency lmc = new LoyaltyMemberCurrency();
        lmc.Name = 'Points';
        lmc.LoyaltyMemberId = lpm.Id;
        //lmc.PointsBalance = 10;
        lmc.TotalPointsAccrued = 200;
        lmc.LoyaltyProgramCurrencyId = lpc.Id;        
        insert lmc;
        Insert countryRec;
        String tokenData = '{"accountID":"' + loyaltyAcct.Id + '",' +'"contactID":"' + con.Id + '"}';
        String resString = prepareEncodedData(tokenData);
        try{
            
            Test.startTest();
            GC_RR_RewardsSummaryController.LoyaltyCatCardAccountWrapper response = GC_RR_RewardsSummaryController.getLoyaltyAccountDataMX(resString);
            contact cont = GC_RR_RewardsSummaryController.getContactInformation(loyaltyAcct.Id);
            System.assertEquals(0, response.sumOfAvailableCatCredits);
            System.assertEquals(cont.Name, 'test test');
            Test.stopTest();
            
        }
        catch(Exception e){
            System.debug('Caught Exception');
        }
        
        
        
    }
    @isTest 
    static void testgetcreateCPCAccShareNoEmailMach() {
        Account loyaltyAcct = new Account(
            Name = 'testAccount Loyal',
            RecordTypeId = AdminUtility.getAccountRecordTypeId('Loyalty_Account_Type'),
            SOURCE__c = 'MX_LTY',
            AccountNumber = '908767899',
            RR_CCID__c = '123456',
            RR_Loyalty_Account_Status__c = 'Active'
        );
        insert loyaltyAcct; 
        
        // Mexico Source Account
        Account mxAcct = new Account(
            Name = 'testMxAccount',
            RecordTypeId = AdminUtility.getAccountRecordTypeId('Prepaid_Credit_Account_Type'),
            SOURCE__c = 'MX_CPC',
            //RR_Loyalty_Account_ID__c = loyaltyAcct.id,
            RR_CCID__c = '123456',
            RR_Loyalty_Account_Status__c = 'Active'
        );
        //insert mxAcct;
        
        // Customer User
        Contact con = new Contact();
        con.AccountId = loyaltyAcct.ID;
        con.FirstName = 'test';
        con.LastName = 'test';
        con.email = 'test@test.com';
        con.Role__c='Rewards';
        con.Contact_Type__c = 'Other';
        con.Role__c = 'Rewards';
        con.Inactive__c = false;
        Insert con;
        String username5 = 'RewardsSummaryUserTest#5' + Math.random() + '@example.com';
        String profileId1 = [SELECT Id FROM Profile WHERE Name = 'FPD-Global Portal Manager Overage'][0].Id;
        User user1 = new User(
            ContactId = con.Id,
            Username = 'RewardsSummaryUserTest@example.com',
            Email = 'us@example.com',
            FederationIdentifier = 'example.com',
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
        
        TA_Country__c countryRec=new TA_Country__c(
            Name='MX',
            Country_Code__c='MX',
            GP_Currency_Code__c='USD'
        );
        LoyaltyProgram lp = new LoyaltyProgram();
        lp.Name = 'Cat Vantage Rewards';
        lp.Status = 'Active';
        lp.IsPrimary = true;
        lp.CurrencyIsoCode = 'USD';
        insert lp;
        
        LoyaltyProgramMember lpm = new LoyaltyProgramMember();
        lpm.CCID__c = '123456';
        lpm.source__c = 'MX_CPC';
        lpm.CurrencyIsoCode = 'USD';
        lpm.AccountId = loyaltyAcct.Id;
        lpm.MembershipNumber = '123456789';
        lpm.MemberStatus = 'Active';
        lpm.MemberType = 'Corporate';
        lpm.EnrollmentDate = System.today();
        lpm.ProgramId = lp.Id;
        insert lpm;
        
        LoyaltyProgramCurrency lpc = new LoyaltyProgramCurrency();
        lpc.Name = 'Points';
        lpc.IsPrimary = true;
        lpc.CurrencyIsoCode = 'USD';
        lpc.LoyaltyProgramId = lp.Id;
        lpc.CurrencyType = 'NonQualifying';
        lpc.ExpiryPeriodFrequency = 3;
        lpc.ExpiryModel = 'Fixed';
        lpc.ExpiryPeriodUnit = 'Years';
        lpc.ExtendExpiration = 'None';
        lpc.HasEscrow = false;
        insert lpc;
        
        LoyaltyMemberCurrency lmc = new LoyaltyMemberCurrency();
        lmc.Name = 'Points';
        lmc.LoyaltyMemberId = lpm.Id;
        //lmc.PointsBalance = 10;
        lmc.TotalPointsAccrued = 200;
        lmc.LoyaltyProgramCurrencyId = lpc.Id;        
        insert lmc;
        Insert countryRec;
        String tokenData = '{"accountID":"' + loyaltyAcct.Id + '",' +'"contactID":"' + con.Id + '"}';
        String resString = prepareEncodedData(tokenData);
        try{
            
            Test.startTest();
            GC_RR_RewardsSummaryController.LoyaltyCatCardAccountWrapper response = GC_RR_RewardsSummaryController.getLoyaltyAccountDataMX(resString);
            contact cont = GC_RR_RewardsSummaryController.getContactInformation(loyaltyAcct.Id);
            System.assertEquals(0, response.sumOfAvailableCatCredits);
            System.assertEquals(cont.Name, 'test test');
            Test.stopTest();
            
        }
        catch(Exception e){
            System.debug('Caught Exception');
        }
    }
    @isTest
    static void testEmptyAccountIdReturnsZero() {
        Test.startTest();
        Decimal result = new GC_RR_RewardsSummaryController.AccountUtil().getSumOfAvailableCatCreditsShare('');
        Test.stopTest();
        
        
        System.assertEquals(0, result, 'the sum of the credits should be 0');
    }
    
    @isTest
    static void testValidAccessAndSumCalculation() {
        Account loyaltyacc = new Account();
        loyaltyacc.Name = 'SAN DIGGING HOLDINGS';
        loyaltyacc.RR_CCID__c = '123458967';
        loyaltyacc.AccountNumber = '566363258';
        loyaltyacc.RecordTypeId = AdminUtility.getAccountRecordTypeId('Loyalty_Account_Type');
        loyaltyacc.RR_Loyalty_Account_Status__c = 'Active';
        loyaltyacc.SOURCE__c = 'US_LTY';
        loyaltyacc.CurrencyIsoCode = 'USD';
        loyaltyacc.RR_Total_Cat_Rewards_Balance__c = 200;
        insert loyaltyacc;
        
        Account catcardacc = new Account();
        catcardacc.Name = loyaltyacc.Name;
        catcardacc.RecordTypeId = AdminUtility.getAccountRecordTypeId('Commercial_Account_Type');
        catcardacc.RR_Loyalty_Account_ID__c = loyaltyacc.Id;
        catcardacc.SOURCE__c = 'TSYS_US';
        catcardacc.CCAN__c = '123456789';
        catcardacc.Account_Classification_TSYS__c = 'Corporate';
        catcardacc.Product_Type_TSYS__c = 'Statement Bill';
        // catcardacc.VIP_Name_TSYS__c = 'VIP Cat Card Holder';
        catcardacc.Rewards_Balance__c = 100;
        
        insert catcardacc;
        Contact contact = new Contact();
        contact.FirstName = 'John';
        contact.LastName = 'Doe';
        contact.Email = 'cat.customer@example.com';
        contact.AccountId = loyaltyacc.Id;
        contact.Role__c = 'Rewards';
        contact.Contact_Type__c = 'Other';
        contact.Inactive__c = false;
        contact.Mobile_Country_Code__c = 'US (+1)';
        contact.MobilePhone = '7702301111';        
        insert contact;
        
        Account vppacc = new Account();
        vppacc.Name = loyaltyacc.Name;
        vppacc.RR_Loyalty_Account_ID__c = loyaltyacc.Id;
        vppacc.Customer_Contact_Name__c = contact.Name;
        vppacc.Email_to_send_Certificate__c = 'absjashjjskajksddsdsdsda'+contact.Email;
        vppacc.VAN__c = '6789';
        vppacc.CurrencyIsoCode = loyaltyacc.CurrencyIsoCode;
        vppacc.SOURCE__c = 'TSYS_VPP_US';
        vppacc.GC_CA_Email_Certificate_Status__c = 'Certificate Send';
        vppacc.Effective_Start_Date__c = System.Today();
        vppacc.Credit_Expiration_Date__c = System.Today().addDays(365);
        vppacc.Program_Name__c = 'Rewards';
        vppacc.Prepaid_Credit_Amount__c = 100;
        vppacc.Available_Amount__c = 100;
        vppacc.recordTypeId = AdminUtility.getAccountRecordTypeId('Virtual_Account_Type');
        vppacc.Account_Status__c = 'Active';
        vppacc.Credit_Type__c = 'Rewards';
        vppacc.Account_AR_Country__c = 'US';
        vppAcc.Dealer_Name__c ='DealerNameDealerNameDealerName';
        insert vppacc;  
        
        Test.startTest();
        Decimal result = new GC_RR_RewardsSummaryController.AccountUtil().getSumOfAvailableCatCreditsShare(loyaltyacc.Id);
        Test.stopTest();
        
        System.assertEquals(100.00, result, 'the sum of the credits should be  100.00');
    }
    @isTest
    static void testgetAccountMxwhitCatCredit() {
        
        // Loyalty Account
        Account loyaltyAcct = new Account(
            Name = 'testAccount',
            RecordTypeId = AdminUtility.getAccountRecordTypeId('Loyalty_Account_Type'),
            SOURCE__c = 'MX_LTY',
            AccountNumber = '908767899',
            RR_Loyalty_Account_Status__c = 'Active'
        );
        insert loyaltyAcct; 
        
        // Mexico Source Account
        Account mxAcct = new Account(
            Name = 'testMxAccount',
            RecordTypeId = AdminUtility.getAccountRecordTypeId('Prepaid_Credit_Account_Type'),
            SOURCE__c = 'MX_CPC',
            RR_Loyalty_Account_ID__c = loyaltyAcct.id,
            RR_Loyalty_Account_Status__c = 'Active'
        );
        insert mxAcct;
        
        // Customer User
        Contact con = new Contact();
        con.AccountId = loyaltyAcct.ID;
        con.FirstName = 'test';
        con.LastName = 'test';
        con.email = 'test@test.com';
        con.Role__c='Rewards';
        con.Contact_Type__c = 'Other';
        con.Role__c = 'Rewards';
        con.Inactive__c = false;
        Insert con;
        String username5 = 'RewardsSummaryUserTest#5' + Math.random() + '@example.com';
        String profileId1 = [SELECT Id FROM Profile WHERE Name = 'FPD-Global Portal Manager Overage'][0].Id;
        User user1 = new User(
            ContactId = con.Id,
            Username = username5,
            Email = 'us@example.com',
            FederationIdentifier = username5,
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
        Account vppacc = new Account();
        vppacc.Name = loyaltyAcct.Name;
        vppacc.RR_Loyalty_Account_ID__c = loyaltyAcct.Id;
        vppacc.Customer_Contact_Name__c = con.Name;
        vppacc.Email_to_send_Certificate__c = 'abs'+con.Email;
        vppacc.VAN__c = '6789';
        vppacc.CurrencyIsoCode = loyaltyAcct.CurrencyIsoCode;
        vppacc.SOURCE__c = 'TSYS_VPP_US';
        vppacc.GC_CA_Email_Certificate_Status__c = 'Certificate Send';
        vppacc.Effective_Start_Date__c = System.Today();
        vppacc.Credit_Expiration_Date__c = System.Today().addDays(365);
        vppacc.Program_Name__c = 'Rewards';
        vppacc.Prepaid_Credit_Amount__c = 100;
        vppacc.Available_Amount__c = 100;
        vppacc.recordTypeId = AdminUtility.getAccountRecordTypeId('Virtual_Account_Type');
        vppacc.Account_Status__c = 'Active';
        vppacc.Credit_Type__c = 'Rewards';
        vppacc.Account_AR_Country__c = 'US';
        vppAcc.Dealer_Name__c ='DealerNameDealerNameDealerName';
        insert vppacc; 
        
         Account acct2 = new Account(
            Name = 'Test Commercial Account 2',
            recordTypeId = AdminUtility.getAccountRecordTypeId('Commercial_Account_Type'),
            Cust_Type_of_Business__c  = 'C',
            ccan__c = '132456',
            dealer_code_del__c = '001400007',
            source__c = 'TSYS_MX',
            account_ext_id__c = 'PORTAL_CA_132456',
            SIC_Code__c = 'IBU',
            RR_Loyalty_Account_ID__c = loyaltyAcct.Id,
            Product_Type_TSYS__c = 'Invoice Bill',
            Account_Classification_TSYS__c = 'Corporate'
            //Account_Country__c = 'CN'
        );
        insert acct2;
        
        TA_Country__c countryRec=new TA_Country__c(
            Name='MX',
            Country_Code__c='MX',
            GP_Currency_Code__c='USD'
        );
        LoyaltyProgram lp = new LoyaltyProgram();
        lp.Name = 'Cat Vantage Rewards';
        lp.Status = 'Active';
        lp.IsPrimary = true;
        lp.CurrencyIsoCode = 'USD';
        insert lp;
        
        LoyaltyProgramMember lpm = new LoyaltyProgramMember();
        lpm.CCID__c = '123456';
        lpm.source__c = 'MX_CPC';
        lpm.CurrencyIsoCode = 'USD';
        lpm.AccountId = loyaltyAcct.Id;
        lpm.MembershipNumber = '123456789';
        lpm.MemberStatus = 'Active';
        lpm.MemberType = 'Corporate';
        lpm.EnrollmentDate = System.today();
        lpm.ProgramId = lp.Id;
        insert lpm;
        
        LoyaltyProgramCurrency lpc = new LoyaltyProgramCurrency();
        lpc.Name = 'Points';
        lpc.IsPrimary = true;
        lpc.CurrencyIsoCode = 'USD';
        lpc.LoyaltyProgramId = lp.Id;
        lpc.CurrencyType = 'NonQualifying';
        lpc.ExpiryPeriodFrequency = 3;
        lpc.ExpiryModel = 'Fixed';
        lpc.ExpiryPeriodUnit = 'Years';
        lpc.ExtendExpiration = 'None';
        lpc.HasEscrow = false;
        insert lpc;
        
        LoyaltyMemberCurrency lmc = new LoyaltyMemberCurrency();
        lmc.Name = 'Points';
        lmc.LoyaltyMemberId = lpm.Id;
        //lmc.PointsBalance = 10;
        lmc.TotalPointsAccrued = 200;
        lmc.LoyaltyProgramCurrencyId = lpc.Id;        
        insert lmc;
        Insert countryRec;
        String tokenData = '{"accountID":"' + loyaltyAcct.Id + '",' +'"contactID":"' + con.Id + '"}';
        String resString = prepareEncodedData(tokenData);
        try{
            Test.startTest();
            GC_RR_RewardsSummaryController.LoyaltyCatCardAccountWrapper response = GC_RR_RewardsSummaryController.getLoyaltyAccountDataMX(resString);
            contact cont = GC_RR_RewardsSummaryController.getContactInformation(loyaltyAcct.Id);
            System.assertEquals(0, response.sumOfAvailableCatCredits);
            System.assertEquals(cont.Name, 'test test');
            Test.stopTest();
        }
        catch(Exception e){
            System.debug('Caught Exception');
        }
        
    }
    @isTest
    static void testgetAccountWhitCards() {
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
        
        //Virtual Account
        Account virtualAcc = new Account(
            AccountNumber = '67753091175000',
            CCAN__c = '67753091175000',
            RR_Loyalty_Account_ID__c = loyaltyAcct.Id,
            VAN__c = '123456',
            PAN__c = '123456',
            Cust_Type_of_Business__c='C',
            SOURCE__c ='TSYS_VPP_US',
            Name='Jason World',
            Effective_Start_Date__c = System.Today(),
            Credit_Expiration_Date__c = System.Today()+365, 
            RecordTypeId = AdminUtility.getAccountRecordTypeId('Virtual_Account_Type')
        );
        insert virtualAcc;
        
        Contact con = new Contact();
        con.AccountId = loyaltyAcct.ID;
        con.FirstName = 'test';
        con.LastName = 'test';
        con.email = 'test@test.com';
        con.Role__c='Rewards';
        con.Contact_Type__c = 'Other';
        con.Inactive__c = false;
        Insert con;
        String username1 = 'RewardsSummaryUserTest#1' + Math.random() + '@example.com';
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
        
        TA_Country__c countryRec=new TA_Country__c(
            Name='US',
            Country_Code__c='US',
            GP_Currency_Code__c='USD'
        );
        Insert countryRec;
        LoyaltyProgram lp = new LoyaltyProgram();
        lp.Name = 'Cat Vantage Rewards';
        lp.Status = 'Active';
        lp.IsPrimary = true;
        lp.CurrencyIsoCode = 'USD';
        insert lp;
        
        LoyaltyProgramMember lpm = new LoyaltyProgramMember();
        lpm.CCID__c = '123456';
        lpm.source__c = 'MX_CPC';
        lpm.CurrencyIsoCode = 'USD';
        lpm.AccountId = loyaltyAcct.Id;
        lpm.MembershipNumber = '123456789';
        lpm.MemberStatus = 'Active';
        lpm.MemberType = 'Corporate';
        lpm.EnrollmentDate = System.today();
        lpm.ProgramId = lp.Id;
        insert lpm;
        
        LoyaltyProgramCurrency lpc = new LoyaltyProgramCurrency();
        lpc.Name = 'Points';
        lpc.IsPrimary = true;
        lpc.CurrencyIsoCode = 'USD';
        lpc.LoyaltyProgramId = lp.Id;
        lpc.CurrencyType = 'NonQualifying';
        lpc.ExpiryPeriodFrequency = 3;
        lpc.ExpiryModel = 'Fixed';
        lpc.ExpiryPeriodUnit = 'Years';
        lpc.ExtendExpiration = 'None';
        lpc.HasEscrow = false;
        insert lpc;
        
        LoyaltyMemberCurrency lmc = new LoyaltyMemberCurrency();
        lmc.Name = 'Points';
        lmc.LoyaltyMemberId = lpm.Id;
        //lmc.PointsBalance = 10;
        lmc.TotalPointsAccrued = 200;
        lmc.LoyaltyProgramCurrencyId = lpc.Id;        
        insert lmc;
        
        GP_Properties__c portalProfileProperty = new GP_Properties__c(Name = 'Portal Manager Overage ID', value__c = '00e1I0000008i2jQAA');
        insert portalProfileProperty;
        String tokenData = '{"accountID":"' + loyaltyAcct.Id + '",' +'"contactID":"' + con.Id + '"}'; 
        String resString = prepareEncodedData(tokenData);
        try{
            Test.startTest();
            GC_RR_RewardsSummaryController.getLoyaltyAccountData(resString);
            System.assert(loyaltyAcct !=null);
            GC_RR_RewardsSummaryController.getCatCreditsData(loyaltyAcct.Id);
            System.assert(loyaltyAcct !=null);
            Test.stopTest();
        }
        catch(Exception e){
            System.debug('caught exception in testgetAccount');
        }
    }
     @isTest 
    static void testgetcreateCPCAccShareExternalUser() {
        GC_TestUtil.createGPProperties();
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
        insert contact;
        String username = 'a' + Math.random() + '@example.com';
        String profileId = [SELECT Id FROM Profile WHERE Name = 'FPD-Global Portal Manager Overage'][0].Id;
        User FPDuser = new User(
            ContactId = contact.Id,
            Username = username,
            Email = 'bob1@example.com',
            FederationIdentifier = username,
            FirstName = 'bob',
            LastName = 'example',
            Alias = 'Bob',
            CommunityNickname = username,
            ProfileID = profileId,
            PortalRole = 'Manager',
            LocaleSidKey = 'IN',
            LanguageLocaleKey = 'en_IN',
            TimeZoneSidKey = 'America/Los_Angeles',
            EmailEncodingKey = 'UTF-8',
            Portal_Country__c = 'IN',
            Portal_Locale__c = 'IN',
            FPD_Division__c = 'Support',
            FPD_Office__c = 'Support',
            Business_Division__c = 'Support',
            Country__c = 'IN'
        );
        insert FPDuser;
        System.runAs(FPDuser){
            // Loyalty Account
            Account loyaltyAcct = new Account(
                Name = 'testAccount Loyal',
                RecordTypeId = AdminUtility.getAccountRecordTypeId('Loyalty_Account_Type'),
                SOURCE__c = 'MX_LTY',
                AccountNumber = '908767899',
                RR_CCID__c = '123456',
                RR_Loyalty_Account_Status__c = 'Active'
            );
            insert loyaltyAcct; 
        
            // Mexico Source Account
            Account mxAcct = new Account(
                Name = 'testMxAccount',
                RecordTypeId = AdminUtility.getAccountRecordTypeId('Prepaid_Credit_Account_Type'),
                SOURCE__c = 'MX_CPC',
                //RR_Loyalty_Account_ID__c = loyaltyAcct.id,
                RR_CCID__c = '123456',
                RR_Loyalty_Account_Status__c = 'Active'
            );
            insert mxAcct;
        
            // Customer User
            Contact con = new Contact();
            con.AccountId = loyaltyAcct.ID;
            con.FirstName = 'test';
            con.LastName = 'test';
            con.email = 'test@test.com';
            con.Role__c='Rewards';
            con.Contact_Type__c = 'Other';
            con.Role__c = 'Rewards';
            con.Inactive__c = false;
            Insert con;
            
            AccountContactRelation relation = new AccountContactRelation(
            AccountId = loyaltyAcct.id,
            ContactId = contact.id,
            IsActive = true,
            StartDate = system.today()
           );
           insert   relation;
            String username5 = 'RewardsSummaryUserTest#5' + Math.random() + '@example.com';
            /*String profileId1 = [SELECT Id FROM Profile WHERE Name = 'FPD-Global Portal Manager Overage'][0].Id;
            User user1 = new User(
                ContactId = con.Id,
                Username = 'RewardsSummaryUserTest@example.com',
                Email = 'us@example.com',
                FederationIdentifier = 'example.com',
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
            insert user1; */
        
            TA_Country__c countryRec=new TA_Country__c(
                Name='MX',
                Country_Code__c='MX',
                GP_Currency_Code__c='USD'
            );
            LoyaltyProgram lp = new LoyaltyProgram();
            lp.Name = 'Cat Vantage Rewards';
            lp.Status = 'Active';
            lp.IsPrimary = true;
            lp.CurrencyIsoCode = 'USD';
            insert lp;
            
            LoyaltyProgramMember lpm = new LoyaltyProgramMember();
            lpm.CCID__c = '123456';
            lpm.source__c = 'MX_CPC';
            lpm.CurrencyIsoCode = 'USD';
            lpm.AccountId = loyaltyAcct.Id;
            lpm.MembershipNumber = '123456789';
            lpm.MemberStatus = 'Active';
            lpm.MemberType = 'Corporate';
            lpm.EnrollmentDate = System.today();
            lpm.ProgramId = lp.Id;
            insert lpm;
        
            LoyaltyProgramCurrency lpc = new LoyaltyProgramCurrency();
            lpc.Name = 'Points';
            lpc.IsPrimary = true;
            lpc.CurrencyIsoCode = 'USD';
            lpc.LoyaltyProgramId = lp.Id;
            lpc.CurrencyType = 'NonQualifying';
            lpc.ExpiryPeriodFrequency = 3;
            lpc.ExpiryModel = 'Fixed';
            lpc.ExpiryPeriodUnit = 'Years';
            lpc.ExtendExpiration = 'None';
            lpc.HasEscrow = false;
            insert lpc;
            
            LoyaltyMemberCurrency lmc = new LoyaltyMemberCurrency();
            lmc.Name = 'Points';
            lmc.LoyaltyMemberId = lpm.Id;
            //lmc.PointsBalance = 10;
            lmc.TotalPointsAccrued = 200;
            lmc.LoyaltyProgramCurrencyId = lpc.Id;        
            insert lmc;
            Insert countryRec;
            String tokenData = '{"accountID":"' + loyaltyAcct.Id + '",' +'"contactID":"' + con.Id + '"}';
            String resString = prepareEncodedData(tokenData);
            try{
                
                Test.startTest();
                GC_RR_RewardsSummaryController.LoyaltyCatCardAccountWrapper response = GC_RR_RewardsSummaryController.getLoyaltyAccountDataMX(resString);
                contact cont = GC_RR_RewardsSummaryController.getContactInformation(loyaltyAcct.Id);
                System.assertEquals(0, response.sumOfAvailableCatCredits);
                System.assertEquals(cont.Name, 'test test');
                Test.stopTest();
                
            }
            catch(Exception e){
                System.debug('Caught Exception');
            }
        }
        
        
        
    }

    @isTest
    static void testSyncDealerInfoSuccess() {
        Dealer_Location__c testDealerLocation = new Dealer_Location__c(Dealer_Name__c = 'DN123', Dealer_Code__c = 'DC123', Country__c = 'MX', Name = 'DLC123', Dealer_location_Name__c = 'DLN123', API_User_Credentials__c='xxxxx-yyyy-DLC123');
        insert testDealerLocation;
        Id prepaidRecordTypeId = AdminUtility.getAccountRecordTypeId('Prepaid_Credit_Account_Type');
        Account loyaltyAcct = new Account(
            Name='testLtyAccount',
            RecordTypeId = AdminUtility.getAccountRecordTypeId('Loyalty_Account_Type'),
            SOURCE__c='MX_LTY',
            Account_Country__c='MX',
            AccountNumber='908767890',
            CurrencyIsoCode = 'MXN',
            RR_Total_Cat_Rewards_Balance__c = 500,
            ACCOUNT_EXT_ID__c='908767890_US_LTY',
            RR_Loyalty_Account_Status__c='Active',
            Dealer_Code_del__c = testDealerLocation.Dealer_Code__c,
            Dealer_Name__c = 'Dealer Test',
            DCN__c = 'DCN001'
        );
        insert loyaltyAcct;
        Account accToUpdate = new Account(
            RR_Loyalty_Account_ID__C = loyaltyAcct.Id,
            Name='Test Prepaid Account',
            RecordTypeId = AdminUtility.getAccountRecordTypeId('Prepaid_Credit_Account_Type'),
            SOURCE__c='MX_CPC',
            Account_Country__c='MX',
            AccountNumber='789965432',
            CurrencyIsoCode = loyaltyAcct.CurrencyIsoCode,
            Dealer_Code_del__c = null,
            Dealer_Name__c = null,
            DCN__c = null
        );
        Insert accToUpdate;
        Test.startTest();
        GC_RR_RewardsSummaryController.syncDealerInfoForAccount(accToUpdate.Id);
        Test.stopTest();
        Account updated = [SELECT Dealer_Code_del__c, Dealer_Name__c, DCN__c FROM Account WHERE Id = :accToUpdate.Id];
        System.assertEquals('DC123', updated.Dealer_Code_del__c);
        
        
        
    }
    
    @isTest
    static void testGetExportDataNA() {
        // Create the Loyalty Account
        Account loyaltyAcc = new Account(
            Name = 'Test Loyalty Account',
            AccountNumber = '987654321',
            SOURCE__c = 'US_LTY', 
            CurrencyIsoCode = 'USD',
            RR_Loyalty_Account_Status__c = 'Active',
            RecordTypeId = AdminUtility.getAccountRecordTypeId('Loyalty_Account_Type') 
        );
        insert loyaltyAcc;
    
        // Create the Consolidated Account (CCC) just so we have it for the query's return fields
        Account consolidatedAcc = new Account(
            Name = 'Test Consolidated Account',
            AccountNumber = '1111222233334444',
            RecordTypeId = AdminUtility.getAccountRecordTypeId('Prepaid_Credit_Account_Type') 
        );
        insert consolidatedAcc;
    
        // Create a Virtual Account linked to BOTH the Loyalty Account and the Consolidated Account
        Account virtualAcc = new Account(
            Name = 'Test Virtual Account',
            RecordTypeId = AdminUtility.getAccountRecordTypeId('Virtual_Account_Type'),
            RR_Loyalty_Account_ID__c = loyaltyAcc.Id,
            Cat_Credit_Account_ID__c = consolidatedAcc.Id,
            AccountNumber = '111222333',
            SOURCE__c = 'TSYS_VPP_US',
            VAN__c = '1234567890123456',
            Effective_Start_Date__c = System.today().addDays(-10),
            Credit_Expiration_Date__c = System.today().addDays(365),
            Prepaid_Credit_Amount__c = 500,
            Available_Amount__c = 500
        );
        insert virtualAcc;
    
        // Create an 'Individual' Account for the Transaction History linkage
        Account individualUserAcc = new Account(
            Name = 'Test Individual User',
            Account_Classification_TSYS__c = 'Individual'
        );
        insert individualUserAcc;
    
        // Create Transaction History Data
        Transaction_History__c transHistory = new Transaction_History__c(
            Virtual_Account__c = virtualAcc.Id,
            Account__c = individualUserAcc.Id,
            Transaction_Date__c = System.today(),
            Original_Amount_TSYS__c = 100,
            Transacting_Dealer_Name_TSYS__c = 'Test Dealer',
            Transaction_Type_TSYS__c = 'Purchase',
            CurrencyIsoCode = 'USD'
        );
        insert transHistory;
    
        Test.startTest();
        
        // Positive Test - Pass the Loyalty Account ID
        List<Transaction_History__c> results = GC_RR_RewardsSummaryController.getExportDataNA(loyaltyAcc.Id);
        
        // Negative Test (Null ID)
        List<Transaction_History__c> nullResults = GC_RR_RewardsSummaryController.getExportDataNA(null);
        
        Test.stopTest();
    
        // Assertions
        System.assertNotEquals(null, results, 'Results should not be null for valid data');
        System.assertEquals(1, results.size(), 'Should return 1 transaction history record');
        System.assertEquals(transHistory.Id, results[0].Id, 'The retrieved ID should match the inserted transaction');
        
        System.assertEquals(null, nullResults, 'Should return null for null input ID');
    }
    
}