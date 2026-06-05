@isTest
public class GC_OpenItemDetailsControllerTest {

    @testSetup
    static void setupTestData() {
        Account testAccount = GC_TestUtil.createCustomerAccount('test');
        Contract_c__c contract = GC_TestUtil.createContract(testAccount);

        Contact testContact = new Contact(LastName = 'Test', AccountId = testAccount.Id);
        insert testContact;

        Profile p = [Select Id from profile where Name ='FPD-Global Portal Manager Overage' limit 1];

        User testUser = new User(
                Username = System.now().millisecond() + 'test12345@test.com',
                ContactId = testContact.Id,
                ProfileId = p.Id,
                Alias = 'test123',
                Email = 'test12345@test.com',
                EmailEncodingKey = 'UTF-8',
                LastName = 'McTesty',
                CommunityNickname = 'test12345',
                TimeZoneSidKey = 'America/Los_Angeles',
                LocaleSidKey = 'en_US',
                LanguageLocaleKey = 'en_US',
                Portal_Country__c = 'US'
        );
        Database.insert(testUser);

        // Set sharing so user can see the contract
        GC_TestUtil.shareAccountWithUser(testAccount.id, testUser.id);
        GC_TestUtil.shareContractWithUser(contract.id, testUser.id);

        GC_TestUtil.createTestDataCountry();

        // Insert property for webservice request
        GP_Properties__c property = new GP_Properties__c(name = 'GP_OpenItemsEISIIBURL', Long_Value__c = 'DWH/PRE/getebsopenbillables');
        insert property;

        }

    static TestMethod Void testGetContractDetails() {

        Contract_c__c contract = [Select Id, Name, Account__r.Name from Contract_c__c Limit 1];

        Contract_c__c testContract = GC_OpenItemDetailsController.getContractDetails(contract.Id);
        system.assertEquals(testContract.Id, contract.Id);
        system.assertEquals(testContract.Name, contract.Name);
        system.assertEquals(testContract.Account__r.Name, contract.Account__r.Name);
    }

    static TestMethod Void testGetOpenItemsHistory() {
        Contact testContact = [Select Id from Contact Limit 1];
        User testUser = [Select Id from User where ContactId =: testContact.Id];
        System.runas(testUser) {

            System.debug(GP_Properties__c.getInstance('GP_OpenItemsEISIIBURL').Long_Value__c);


            Contract_c__c contract = [Select Id from Contract_c__c Limit 1];

            System.debug('------------- Contract = ' + contract);

            Test.setMock(WebServiceMock.class, new GP_CustomerLibEbsCustomerserviceMock());
            Test.startTest();

            List < GC_OpenItemDetailsController.DecimalOpenItem > doi = GC_OpenItemDetailsController.getOpenItemsHistory(contract.Id);
            System.assert(doi.size() > 0);
            Test.stopTest();
        }
    }

    static TestMethod Void testGetOpenItemsHistoryOffsystem() {

        Contact testContact = [Select Id from Contact Limit 1];
        User testUser = [Select Id from User where ContactId =: testContact.Id];

        System.runas(testUser) {
            Contract_c__c contract = [Select Id from Contract_c__c Limit 1];

            System.debug('------------- Contract = ' + contract);

            Test.setMock(WebServiceMock.class, new GP_OpenBIllables_BrazilMock());
            Test.startTest();

            List < GC_OpenItemDetailsController.DecimalOpenItem > doi = GC_OpenItemDetailsController.getOpenItemsHistoryOffsystem(contract.Id);
            System.assert(doi.size() > 0);
            Test.stopTest();
        }
    }

    static TestMethod Void testGetCountrySettings() {
        Contract_c__c contract = [Select Id, Name, Account__r.Name from Contract_c__c Limit 1];

        GC_OpenItemDetailsController.CountrySettingsWrapper countrySettingsWrapper = GC_OpenItemDetailsController.getCountrySettings(contract.Id);

        System.assertNotEquals(null, countrySettingsWrapper.country);
        System.assertNotEquals(null, countrySettingsWrapper.currencyIsoCode);
    }
    
    static testMethod void testGetPathPrefix() {
        String pathPrefix;
        Test.startTest();
        pathPrefix = GC_OpenItemDetailsController.getPathPrefix();
        System.assertNotEquals(null, pathPrefix);
        Test.stopTest();
    }
    
    static testMethod void testGetUrlToRedirect() {
        insert new GP_Properties__c(name = 'MCF_ErrorPageURL', Long_Value__c = 'test');
        String redirectUrl;
        Test.startTest();
        redirectUrl = GC_OpenItemDetailsController.getUrlToRedirect();
        System.assertNotEquals(null, redirectUrl);
        Test.stopTest();
    }
}