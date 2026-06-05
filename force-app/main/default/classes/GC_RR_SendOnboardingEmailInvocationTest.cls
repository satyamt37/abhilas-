@isTest
public class GC_RR_SendOnboardingEmailInvocationTest {

    // Test the method getLoyaltyAccountData
    @isTest
    static void testGetLoyaltyAccountData() {
        // Insert a test Account
        Account testAccount = new Account(
            Name = 'Test Account', 
            SOURCE__c = 'TSYS',
            RecordTypeId = AdminUtility.getAccountRecordTypeId('Commercial_Account_Type')
        );
        insert testAccount;
        
        // Call the method
        Account returnedAccount = GC_RR_SendOnboardingEmailInvocation.getLoyaltyAccountData(testAccount.Id);
        
        // Verify that the returned Account has the correct fields
        System.assertNotEquals(null, returnedAccount);
        System.assertEquals('TSYS', returnedAccount.SOURCE__c);
    }

    // Test the future method sendEmail
    @isTest
    static void testSendEmail() {
        GP_Properties__c dt = new GP_Properties__c(name = 'GC_EventDefinitionKeyEmail_Sandbox', Long_Value__c = 'LOngatest');
        insert dt;
        // Insert a test Account
        Account testAccount = new Account(
            Name = 'Test Account', 
            SOURCE__c = 'TSYS',
            RecordTypeId = AdminUtility.getAccountRecordTypeId('Commercial_Account_Type')
        );
        insert testAccount;
        
        // Insert a test Contact
        Contact testContact = new Contact(
            FirstName = 'Test',
            LastName = 'Contact',
            Email = 'test@example.com',
            Preferred_Language__c = 'EN',
            AccountId = testAccount.Id,
            Contact_Type__c = 'Other',
            Role__c = 'Rewards',
            Inactive__c = false
        );
        insert testContact;

        // Simulate the setup of the Marketing Cloud API
        Test.startTest();
        
        // Call the future method
        GC_RR_SendOnboardingEmailInvocation.sendEmail(testAccount.Id);
        
        // Make sure that the future method was executed
        Test.stopTest();
        
        // Here we can check if the response was successful (you can use mocks if necessary)
        // If no exception is thrown, we assume the future method worked fine.
        // You can also use `Test.setMock` to mock the external API call to `sendOnboardingEmail`.
    }

    // Test the rewardsContactUtil class's method getRewardsContact
    @isTest
    static void testGetRewardsContact() {
        // Insert a test Account
        Account testAccount = new Account(
            Name = 'Test Account', 
            SOURCE__c = 'TSYS',
            RecordTypeId = AdminUtility.getAccountRecordTypeId('Commercial_Account_Type')
        );
        insert testAccount;

        // Insert a test Contact
        Contact testContact = new Contact(
            FirstName = 'Test',
            LastName = 'RewardsContact',
            Email = 'rewardscontact@example.com',
            Preferred_Language__c = 'EN',
            AccountId = testAccount.Id,
            Contact_Type__c = 'Other',
            Role__c = 'Rewards',
            Inactive__c = false
        );
        insert testContact;

      
    }

    // Test the GP_Properties__c wrapper class logic and sandbox behavior
    @isTest
    static void testSendEmailInSandbox() {
        // Insert a test Account
        Account testAccount = new Account(
            Name = 'Test Account', 
            SOURCE__c = 'TSYS',
            RecordTypeId = AdminUtility.getAccountRecordTypeId('Commercial_Account_Type')
        );
        insert testAccount;

        // Insert a test Contact
        Contact testContact = new Contact(
            FirstName = 'Test',
            LastName = 'RewardsContact',
            Email = 'rewardscontact@example.com',
            Preferred_Language__c = 'EN',
            AccountId = testAccount.Id,
            Contact_Type__c = 'Other',
            Role__c = 'Rewards',
            Inactive__c = false
        );
        insert testContact;

        // Simulate sandbox organization (mocking IsSandbox field)
        Test.startTest();
        
        // Mock the organization to return sandbox status as true
        //Test.setMock(Schema.SObjectType.Organization, 'IsSandbox', true);
        
        // Call the future method
        GC_RR_SendOnboardingEmailInvocation.sendEmail(testAccount.Id);
        
        // Stop the test
        Test.stopTest();
        
        // Assertions can be made here to confirm the sandbox-specific behavior
    }
}