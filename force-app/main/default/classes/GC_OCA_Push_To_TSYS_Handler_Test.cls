@isTest
public class GC_OCA_Push_To_TSYS_Handler_Test {
    
    @testSetup
    static void setupTestData() {
       // Create Test Account
        Id prospectRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Prospect Account Type').getRecordTypeId();
        
        Account testAccount = new Account(Name = 'test account', Customer_Classification__c = 'Sole Trader', RecordTypeId = prospectRecordTypeId);
        testAccount.source__c = 'US';
        testAccount.Account_Country__c = 'US';
        insert testAccount;
        
        Id dealerRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Unison Dealer Account Type').getRecordTypeId();

        Account dealer = new Account(Name = 'test Dealer', RecordTypeId = dealerRecordTypeId);
        insert dealer;
        
        // Create Test Contact
        Contact testContact = new Contact(LastName = 'Test', AccountId = testAccount.Id);
        insert testContact;
        
        // Create Test Opportunity
        Opportunity opp = new Opportunity(Name = 'test opp', AccountId = testAccount.Id, NextStep = 'next', currencyISOcode = 'USD', closeDate = system.today(), Dealer__c = dealer.Id,
                                            AccountCountry__c = 'test', Term_in_Months__c = 10, Origination_System__c = 'CS', Transaction_Status__c = 'test', StageName = 'test');
        insert opp;
        
        // insert a new OCA and verify Account OCA status is set
        Online_Credit_Application__c oca = new Online_Credit_Application__c(
                Account__c = testAccount.Id,
                Status__c = GC_OnlineCreditAppController.OCA_STATUS_PRIMARY_APPLICATION,
                Business_Contact__c = testContact.Id,
                Opportunity__c = opp.Id
        );
        insert oca;
            }
    
    @isTest
    static void testPushToTSYS_ValidId() {
        // Fetch the test record
        Online_Credit_Application__c  testOca = [SELECT Id FROM Online_Credit_Application__c  LIMIT 1];

        // Call the method with a valid ID
        Test.startTest();
        GC_OCA_Push_To_TSYS_Handler.pushToTSYS(testOca.Id);
        Test.stopTest();

        System.assert(true, 'Method executed successfully without exception.');
    }

    @isTest
    static void testPushToTSYS_NullId() {
        Test.startTest();
        GC_OCA_Push_To_TSYS_Handler.pushToTSYS(null);
        Test.stopTest();

        // Again, asserting that the method runs without throwing an exception.
        System.assert(true, 'Method executed successfully with null ID.');
    }
}