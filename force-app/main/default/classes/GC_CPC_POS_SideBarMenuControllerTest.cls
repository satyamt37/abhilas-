@isTest
private class GC_CPC_POS_SideBarMenuControllerTest {
    @TestSetup 
    static void setup() {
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
    }

    @isTest
    static void testGetSideBarMenu() {
        User usr = [SELECT Id, Name FROM User WHERE Email = 'bob@example.com' LIMIT 1];
        PermissionSet ps = [SELECT Id, Name FROM PermissionSet WHERE Name = 'POS_User_Cat_Card' LIMIT 1];
        PermissionSetAssignment psa = new PermissionSetAssignment();
        psa.AssigneeId = usr.Id;
        psa.PermissionSetId = ps.Id;
        insert psa;
        Test.startTest();
        System.runAs(usr) {
            List<GC_CPC_POS_SideBarMenuController.MenuWrapper> menu = GC_CPC_POS_SideBarMenuController.getSideBarMenu();
            System.assertNotEquals(null, menu);
        }
        Test.stopTest();
    }
}