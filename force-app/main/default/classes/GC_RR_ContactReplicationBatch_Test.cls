/*
<!--
- @author : CAT FI Perficient
- @File Name : GC_RR_ContactReplicationBatch_Test.cls
- @date : 24 Feb 2026
- @Last Modified By :  
- @Last Modified On :
- @Modification Log :
-
- @description
- This is test class used for GC_RR_ContactReplicationBatch.cls
- @log
- =======================================================================================
- Date            Developer                            Description
- =======================================================================================
- 24 FEB 2026     CAT FI Perficient (Sakshi Sayre)     Initial Creation
-->
*/
@isTest
public with sharing class GC_RR_ContactReplicationBatch_Test {
    @TestSetup
    static void testDataSetup(){
        // Retrieve Record Type IDs
        Id loyaltyAccountRTId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Loyalty Account Type').getRecordTypeId();
        Id catPrepaidRTId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Cat Credit Account Type').getRecordTypeId();
        Id commercialRTId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Commercial Account Type').getRecordTypeId();

        // Loyalty Account - will may need the data for AU as well
        Account loyaltyAccount = new Account(
            Name = 'Loyalty Account',
            RecordTypeId = loyaltyAccountRTId,
            AccountNumber = '8401010303050507',
            RR_CCID__c = '123456',
            RR_Loyalty_Account_Status__c = 'Active',
            Source__c = 'MX_LTY'
        );
        insert loyaltyAccount;
        
        // Commercial Account tied to loyalty
        Account comercialAccount = new Account(
        	Name = 'Commercial Account',
        	RR_CCID__c = '2972000001',
        	AccountNumber = '5663632581',
        	RecordTypeId = commercialRTId,
        	RR_Loyalty_Account_ID__c = loyaltyAccount.Id,
            SOURCE__c = 'TSYS_MX'
        );
        insert comercialAccount;
        
        // CPC account tied to the loyalty
        Account catCreditAccount = new Account(
            Name = 'Cat Credit Account',
            RecordTypeId = catPrepaidRTId,
            RR_CCID__c = '123457',
            Source__c = 'MX_CPC',
            Account_Status__c = 'ACTIVE',
            Email__c = 'test@example.com',
            Email_to_send_Certificate__c  = 'test@example.com',
            Available_Amount__c = 100.0,
            RR_Cat_Rewards_Consent_Date__c = System.Today(),
            Account_Country__c = 'MX',
            RR_Loyalty_Account_ID__c = loyaltyAccount.Id
        );
        insert catCreditAccount;
        
        // Rewards contact list one tied to loyalty and one to the commercial account
        Contact commRewards = new Contact(
            FirstName = 'RewardsContactComm',
            LastName = 'Test',
            Email = 'commrewardscontact@test.com',
            Role__c = 'Rewards',
            Contact_Type__c = 'Other',
            Inactive__c = false,
            Preferred_Language__c = 'English',
        	AccountId = comercialAccount.Id
        );
        insert commRewards;
        
        Contact ltyRewards = new Contact(
            FirstName = 'RewardsContactLty',
            LastName = 'Test',
            Email = 'ltyrewardscontact@test.com',
            Role__c = 'Rewards',
            Contact_Type__c = 'Other',
            Inactive__c = false,
            Preferred_Language__c = 'English',
        	AccountId = loyaltyAccount.Id
        );
        insert ltyRewards;
    }
    
    @isTest
    static void testschedule() {
   		Test.StartTest();
       		GC_RR_ContactReplicationBatch testsche = new GC_RR_ContactReplicationBatch();
           	String sch = '0 0 23 * * ?';
       		System.schedule('Test status Check', sch, testsche );
        Test.stopTest();
    }
    
    @isTest
    static void testBatchExecution() {
        Test.StartTest();
            GC_RR_ContactReplicationBatch batchJob = new GC_RR_ContactReplicationBatch();
        	Database.executeBatch(batchJob, 200);
        Test.Stoptest();
        // System.Assert
    }
}