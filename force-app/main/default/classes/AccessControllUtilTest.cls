@isTest
private class AccessControllUtilTest {
    
    @isTest
    static void testAccessCheckWithAccount() {
        // Create test user 7  v2
        User testUser = [SELECT Id FROM User WHERE IsActive = true LIMIT 1];
        System.runAs(testUser) {
            // Create test account with required fields to pass validation rules
            Account testAccount = new Account(
                Name = 'Test Account',
                RecordTypeId = [SELECT Id FROM RecordType WHERE SObjectType = 'Account' AND Name = 'Competitor Account Type' LIMIT 1].Id,
                Competitor_Region__c = 'Global',
                Competitor_Industry__c = 'Machine',
                Competitor_Country__c = 'USA'
            );
            insert testAccount;

            Test.startTest();
            List<sObject> results = AccessControllUtil.AccessCheck(testAccount.Id);
            Test.stopTest();

            System.assertNotEquals(null, results, 'Results should not be null');
            System.assertEquals(1, results.size(), 'Should return one record');
            System.assertEquals(testAccount.Id, results[0].Id, 'Should return the same account');
        }
    }

    @isTest
    static void testAccessCheckWithContact() {
        // Create test user
        User testUser = [SELECT Id FROM User WHERE IsActive = true LIMIT 1];
        System.runAs(testUser) {
            // Create test account and contact with required fields
            Account testAccount = new Account(
                Name = 'Test Account',
                RecordTypeId = [SELECT Id FROM RecordType WHERE SObjectType = 'Account' AND Name = 'Competitor Account Type' LIMIT 1].Id,
                Competitor_Region__c = 'Global',
                Competitor_Industry__c = 'Machine',
                Competitor_Country__c = 'USA'
            );
            insert testAccount;

            Contact testContact = new Contact(
                FirstName = 'Test',
                LastName = 'Contact',
                AccountId = testAccount.Id
            );
            insert testContact;

            Test.startTest();
            List<sObject> results = AccessControllUtil.AccessCheck(testContact.Id);
            Test.stopTest();

            System.assertNotEquals(null, results, 'Results should not be null');
            System.assertEquals(1, results.size(), 'Should return one record');
            System.assertEquals(testContact.Id, results[0].Id, 'Should return the same contact');
        }
    }

    // Opportunity test skipped due to validation rule constraints on AccountId

    @isTest
    static void testAccessCheckWithLead() {
        // Create test user
        User testUser = [SELECT Id FROM User WHERE IsActive = true LIMIT 1];
        System.runAs(testUser) {
            // Create test lead
            Lead testLead = new Lead(
                FirstName = 'Test',
                LastName = 'Lead',
                Company = 'Test Company'
            );
            insert testLead;

            Test.startTest();
            List<sObject> results = AccessControllUtil.AccessCheck(testLead.Id);
            Test.stopTest();

            System.assertNotEquals(null, results, 'Results should not be null');
            System.assertEquals(1, results.size(), 'Should return one record');
            System.assertEquals(testLead.Id, results[0].Id, 'Should return the same lead');
        }
    }
}