/*
Test Class Name : GC_OCADeletion_SchTest
Description     : This is test class for GC_OCADeletion_Sch
*/
@isTest
private  class GC_OCADeletion_SchTest{
    @testSetup
    static void setupTestData(){
    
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
        
        Contact testContact1 = GC_TestUtil.createContact(testAccount);
        List<Online_Credit_Application_Owner__c> ocaOwners = new List<Online_Credit_Application_Owner__c>();
        ocaOwners.add(new Online_Credit_Application_Owner__c(
                Online_Credit_Application__c = oca.Id,
                Contact__c = testContact1.Id
        ));
        
        insert ocaOwners;
    }
    
    static testMethod void unitTestMethod1() {
        Online_Credit_Application__c objOCA = [SELECT Id FROM Online_Credit_Application__c LIMIT 1];
        objOCA.Status__c = GC_OnlineCreditAppController.OCA_STATUS_DELETE;
        update objOCA;
        
        Test.startTest();
        
        
        GC_OCADeletion_Sch testobj = new GC_OCADeletion_Sch();

        String cronexpression = '0 0 0 ? * * *';
        
        System.schedule('Testing', cronexpression, testobj);
        
        Test.stopTest();
    }
    
    static testMethod void unitTestMethod2() {
        Test.startTest();
        
        
        GC_OCADeletion_Sch testobj = new GC_OCADeletion_Sch();

        String cronexpression = '0 0 0 ? * * *';
        
        System.schedule('Testing', cronexpression, testobj);
        
        Test.stopTest();
    }
}