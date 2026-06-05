@isTest
private class GC_PaymentOptionsControllerTest {
    @testSetup
    static void setupTestData() {
        GC_TestUtil.createTestDataCountry();
        Account account = GC_TestUtil.createCustomerAccount('Test Account');
        
        Contact contact = new Contact(
            AccountId = account.id,
            LastName = account.name,
            Email = 'a' + Math.random() + '@example.com',
            Reason_for_No_Mobile_Number__c = 'Does not have mobile number.',
            Contact_Type__c = 'Customer',
            Country_of_Residence__c = 'United States',
            Contact_Source__c = 'Online',
            MobilePhone = '9545772544'
        );
        insert contact;
        String username = 'a' + Math.random() + '@example.com';
        String profileId = [SELECT Id FROM Profile WHERE Name = 'FPD-Global Portal Manager Overage'][0].Id;
        User user = new User(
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
            LocaleSidKey = 'en_US',
            LanguageLocaleKey = 'en_US',
            TimeZoneSidKey = 'America/Los_Angeles',
            EmailEncodingKey = 'UTF-8',
            Portal_Country__c = 'US',
            Portal_Locale__c = 'en_US',
            FPD_Division__c = 'Support',
            FPD_Office__c = 'Support',
            Business_Division__c = 'Support',
            Country__c = 'US'
        );
        insert user; }
@IsTest
    static void testGetContract() {
        Account acct = GC_TestUtil.createTestAccount('Commercial_Account_Type');
        Contract_c__c contract = GC_TestUtil.createContract(acct);
        Test.startTest();
        System.assertEquals(contract.Id, GC_PaymentOptionsController.getContract(contract.Id).Id);
        Test.stopTest();
    }
    static testMethod void testGetCountrySettings() {
        List<User> userList = [SELECT ID,Portal_Country__c FROM User WHERE Email = 'bob1@example.com'];
        System.runAs(userList[0]) {
            Test.startTest();
        	TA_Country__c result = GC_PaymentOptionsController.getCountrySettings();
        	System.assert(result != null);
        	Test.stopTest();
        }
    }
}