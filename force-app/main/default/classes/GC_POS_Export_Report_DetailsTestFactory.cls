/*<!--
- @author  Clay Phillips
- @date    26 June 2025
- @group
-
- @description
- This is the test factory for GC_POS_Export_Report_DetailsTest and API_POS_Export_Report_DetailsTest
- @log
- =======================================================================================
- Date            Developer                               Description
- =======================================================================================
- 26 June 2025     Clay Phillips                          Initial Creation
-->*/


@isTest
public with sharing class GC_POS_Export_Report_DetailsTestFactory {
    public static void createTestData(){
        List<Account> accounts = new List<Account>();
        Account testUSAccount = createAccount('Test US Account', '11111', 'US', 'USD', 'TSYS_US', 'Dealer_Account_Type');
        accounts.add(testUSAccount);

        Account testAUAccount = createAccount('Test AU Account', '22222', 'AU', 'AUD', 'AU_FISV', 'Dealer_Account_Type');
        accounts.add(testAUAccount);

        Account testErrorAccount = createAccount('Test Error Account', '33333', 'AU', 'AUD', 'AU_FISV', 'Dealer_Account_Type');
        accounts.add(testErrorAccount);
        insert accounts;

        List<Contact> contacts = new List<Contact>();
        Contact testUSContact = createContact('test', 'US_Dealer', 'testUSdealer@test.com', testUSAccount.Id);
        contacts.add(testUSContact);

        Contact testAUContact = createContact('test', 'AU_Dealer', 'testAUdealer@test.com', testAUAccount.Id);
        contacts.add(testAUContact);

        Contact testErrorContact = createContact('test', 'error', 'errordealer@test.com', testErrorAccount.Id);
        contacts.add(testErrorContact);
        insert contacts;

        /* Query Community User Profile */
        Id profileId = [Select Id From Profile Where Name = 'FPD-Dealer Partner'].Id;

        List<User> users = new List<User>();
        User testUSUser = createUser(profileId, testUSContact.Id, testUSContact.FirstName, testUSContact.LastName, 'US');
        users.add(testUSUser);

        User testAUUser = createUser(profileId, testAUContact.Id, testAUContact.FirstName, testAUContact.LastName, 'AU');
        users.add(testAUUser);

        User testInvalidCountryUser = createUser(profileId, testErrorContact.Id, testErrorContact.FirstName, testErrorContact.LastName, 'invalidCountry');
        users.add(testInvalidCountryUser);
        insert users;
        
        List<Dealer_Location__c> dealers = new List<Dealer_Location__c>();
        Dealer_Location__c testUSDealer = createDealerLocation('T010', 'Test US Dealer', 'Test Dealer Loc US', 'T010', '1111', null, 'US');
        dealers.add(testUSDealer);

        Dealer_Location__c testAUDealer = createDealerLocation('T011', 'Test AU Dealer', 'Test Dealer Loc AU', 'T011', null, '2222', 'AU');
        dealers.add(testAUDealer);
        insert dealers;

        List<POS_Dealer_Locations__c> posAccessList = new List<POS_Dealer_Locations__c>();
        POS_Dealer_Locations__c testUSPOSAccess = createPOSAccess(testUSContact.Id, testUSDealer.Id);
        posAccessList.add(testUSPOSAccess);

        POS_Dealer_Locations__c testAUPOSAccess = createPOSAccess(testAUContact.Id, testAUDealer.Id);
        posAccessList.add(testAUPOSAccess);

        POS_Dealer_Locations__c testErrorUserAccess = createPOSAccess(testErrorContact.Id, testAUDealer.Id);
        posAccessList.add(testErrorUserAccess);
        insert posAccessList;

        List<TA_Country__c> countries = new List<TA_Country__c>();
        TA_Country__c testUSCountry = createCountry('US', 'US', 'en_US', 1.5, 'USD');
        countries.add(testUSCountry);

        TA_Country__c testAUCountry = createCountry('AU', 'AU', 'en_AU', 2.5, 'AUD');
        countries.add(testAUCountry);
        insert countries;

        List<GP_Properties__c> propertySettings = new List<GP_Properties__c>();
        GP_Properties__c propertySettingTSYS = new GP_Properties__c();
        propertySettingTSYS.Name = 'GC_CA_Daily_Funding_Detail';
        propertySettingTSYS.value__c = 'FPDWP';
        propertySettings.add(propertySettingTSYS);

        GP_Properties__c propertySettingFISERV = new GP_Properties__c();
        propertySettingFISERV.Name = 'GC_CA_Daily_Funding_Detail_FISERV';
        propertySettingFISERV.value__c = 'FPDWD';
        propertySettings.add(propertySettingFISERV);
        insert propertySettings;
    }

    private static Account createAccount(String name, String accountNumber, String country, String currencyCode, String source, String recordTypeName){
        Account testAccount = new Account(
            Name = name,
            AccountNumber = accountNumber,
            Account_Country__c = country,
            CurrencyIsoCode = currencyCode,
            Source__c = source,
            RecordTypeID = AdminUtility.getAccountRecordTypeId(recordTypeName)
        );
        return testAccount;
    }

    private static Contact createContact(String firstName, String lastName, String email, String accountId){
        Contact testContact = new Contact(
            FirstName = firstName,
            LastName = lastName,
            Email = email,
            AccountId = accountId, 
            Portal_Country__c = 'US'
        );
        return testContact;
    }

    private static User createUser(Id profileId, Id contactId, String firstName, String lastName, String portalCountry) {  
        String orgId = UserInfo.getOrganizationId();  
        String dateString = String.valueof(Datetime.now()).replace(' ','').replace(':','').replace('-','');  
        Integer randomInt = Integer.valueOf(math.rint(math.random()*1000000));  
        String uniqueName = orgId + dateString + randomInt;  
        User tempUser = new User(  
            FirstName = firstName,  
            LastName = lastName,  
            email = uniqueName + '@sfdc' + orgId + '.org',  
            Username = uniqueName + '@sfdc' + orgId + '.org',  
            EmailEncodingKey = 'ISO-8859-1',  
            Alias = uniqueName.substring(18, 23),  
            TimeZoneSidKey = 'America/Los_Angeles',  
            LocaleSidKey = 'en_US',  
            Country__c = portalCountry,
            Portal_Country__c = portalCountry,
            LanguageLocaleKey = 'en_US',  
            ProfileId = profileId,
            ContactId = contactId,
            FederationIdentifier = uniqueName
        );    
        return tempUser;  
    }

    private static Dealer_Location__c createDealerLocation(String name, String dealerName, String dealerLocationName, String dealerCode, String associationId, String merchantId, String country){
        Dealer_Location__c testDealer = new Dealer_Location__c(
            Name = name,
            Dealer_Name__c = dealerName,
            Dealer_Location_Name__c = dealerLocationName,
            Dealer_Code__c = dealerCode,
            Association_Id__c = associationId,
            Merchant_ID__c = merchantId,
            Country__c = country
        );

        return testDealer;
    }

    private static POS_Dealer_Locations__c createPOSAccess(String contactId, String dealerLocationId){
        POS_Dealer_Locations__c testPOSAccess = new POS_Dealer_Locations__c(
            Contact__c = contactId,
            Dealer_Location__c = dealerLocationId
        );

        return testPOSAccess;
    }

    private static TA_Country__c createCountry(String name, String countryCode, String taLocale, Decimal dealerTransactionFee, String currencyCode){
        TA_Country__c testCountry = new TA_Country__c(
            Name = name,
            Country_Code__c = countryCode,
            TA_Locale__c = taLocale,
            Dealer_Transaction_Fee__c = dealerTransactionFee,
            GP_Currency_Code__c = currencyCode
        );

        return testCountry;
    }
}