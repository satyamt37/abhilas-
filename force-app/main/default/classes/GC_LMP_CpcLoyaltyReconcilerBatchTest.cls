/*
<!--
- @author : CAT FI Perficient
- @File Name : GC_LMP_CpcLoyaltyReconcilerBatchTest.cls
- @date : 31 Dec 2025
-
- @log
- =======================================================================================
- Date            Developer                            Description
- =======================================================================================
- 31 Dec 2025     CAT FI Perficient (Sakshi Sayre)     Initial Creation
-->
*/
@isTest
public with sharing class GC_LMP_CpcLoyaltyReconcilerBatchTest {

    @testSetup
    static void makeData(){
        LoyaltyProgram loyaltyProgram = new LoyaltyProgram(
            Name = 'Cat Vantage Rewards',
            Status = 'Active'
        );
        Insert loyaltyProgram;
        // Loyalty Account
        Account loyaltyAccount = new Account(
            Name = 'TestAccount',
            RecordTypeId = AdminUtility.getAccountRecordTypeId('Loyalty_Account_Type'),
            SOURCE__c = 'MX_LTY',
            AccountNumber = '908767899',
            RR_Loyalty_Account_Status__c = 'Active',
            RR_Total_Cat_Rewards_Balance__c = 150.00,
            RR_CCID__c = 'CCID-NEW-001',
            CurrencyIsoCode = 'MXN',
            Account_Country__c = 'MX'
        );
        Insert loyaltyAccount;
        
        Account loyaltyAccount1 = new Account(
            Name = 'TestAccount1',
            RecordTypeId = AdminUtility.getAccountRecordTypeId('Loyalty_Account_Type'),
            SOURCE__c = 'MX_LTY',
            AccountNumber = '908767890',
            RR_Loyalty_Account_Status__c = 'Active',
            RR_Total_Cat_Rewards_Balance__c = 150.00,
            RR_CCID__c = 'CCID-NEW-002',
            CurrencyIsoCode = 'MXN',
            Account_Country__c = 'MX'
        );
        Insert loyaltyAccount1;
        
        Account commAccount = new Account(
            AccountNumber = '86753091175309',
            Account_Classification_TSYS__c = 'Corporate',
            CCAN__c = '1234478899874566',
			RR_Loyalty_Account_ID__c = loyaltyAccount.Id,
            Available_Credit__c = 0,
            Credit_Limit__c = 10000,
            ACCOUNT_EXT_ID__c = 'PORTAL_CA_13249',
            Cust_Type_of_Business__c = 'F',
            Source__c = 'TSYS_MX',
            Name = 'Johan World',
            Legal__c = false,
            SIC_Code__c = 'IBU',
            RecordTypeId = AdminUtility.getAccountRecordTypeId('Commercial_Account_Type'),
            CurrencyIsoCode = loyaltyAccount.CurrencyIsoCode
        );
        Insert commAccount;
        
        Account commAccount1 = new Account(
            AccountNumber = '86753091175310',
            Account_Classification_TSYS__c = 'Corporate',
            CCAN__c = '1234478899874577',
			RR_Loyalty_Account_ID__c = loyaltyAccount1.Id,
            Available_Credit__c = 0,
            Credit_Limit__c = 10000,
            ACCOUNT_EXT_ID__c = 'PORTAL_CA_13240',
            Cust_Type_of_Business__c = 'F',
            Source__c = 'TSYS_MX',
            Name = 'Johan World - MX',
            Legal__c = false,
            SIC_Code__c = 'IBU',
            RecordTypeId = AdminUtility.getAccountRecordTypeId('Commercial_Account_Type'),
            CurrencyIsoCode = loyaltyAccount1.CurrencyIsoCode
        );
        Insert commAccount1;
        
        Contact commCon = new Contact(
        	AccountId = commAccount.Id,
        	FirstName = 'Commercial',
        	LastName = 'testcomm',
        	Email = 'test@test.com',
        	Role__c ='Rewards',
        	Contact_Type__c = 'Other',
        	Inactive__c = false
        );
        Insert commCon;
        
        Contact commCon1 = new Contact(
        	AccountId = commAccount1.Id,
        	FirstName = 'Commercial',
        	LastName = 'testcomm',
        	Email = 'test@test.com',
        	Role__c ='Rewards',
        	Contact_Type__c = 'Other',
        	Inactive__c = false
        );
        Insert commCon1;
        
        Contact ltyContact = new Contact(
        	AccountId = loyaltyAccount.Id,
        	FirstName = 'Loyalty',
        	LastName = 'testlty',
        	Email = 'test@test.com',
        	Role__c ='Rewards',
        	Contact_Type__c = 'Other',
        	Inactive__c = false
        );
        Insert ltyContact;
        
        Contact ltyContact1 = new Contact(
        	AccountId = loyaltyAccount1.Id,
        	FirstName = 'Loyalty',
        	LastName = 'testlty1',
        	Email = 'test@test.com',
        	Role__c ='Rewards',
        	Contact_Type__c = 'Other',
        	Inactive__c = false
        );
        Insert ltyContact1;
    }
    
    @isTest
    static void testCpcAccountCreation() { 
        Account ltyAcc = [SELECT Id, Name, SOURCE__c, CreatedDate FROM Account WHERE Name = 'TestAccount'];
        
        // CreatedDate is a DateTime
        DateTime createdDateBandStartdt = ltyAcc.CreatedDate.addDays(-1);
		DateTime createdDateBandEnddt = createdDateBandStartdt.addDays(3);
       
        // Format both into yyyy-MM-dd strings
        String createdDateBandStart = createdDateBandStartdt.format('yyyy-MM-dd');
        String createdDateBandEnd = createdDateBandEnddt.format('yyyy-MM-dd');
        
        Test.startTest();
            GC_LMP_CpcLoyaltyReconcilerBatch batch = new GC_LMP_CpcLoyaltyReconcilerBatch(createdDateBandStart, createdDateBandEnd);
            Database.executeBatch(batch, 200);
        Test.stopTest();
        
        // Assert that the CPC Account created
        Account createdCpcAccount = [SELECT Id, Name, RR_Loyalty_Account_ID__c, RR_CCID__c FROM Account WHERE RecordType.DeveloperName = 'Prepaid_Credit_Account_Type' AND RR_Loyalty_Account_ID__c = :ltyAcc.Id LIMIT 1];
        System.assertNotEquals(null, createdCpcAccount, 'A new CPC Account should have been created.');
    }
    
    @isTest
    Static void testExistingCpcAccount(){
        Account ltyAcc = [SELECT Id, Name, SOURCE__c, CreatedDate, CurrencyIsoCode, RR_CCID__c FROM Account WHERE Name = 'TestAccount1'];
        
        Account prepaidAccount = new Account(
            //RR_Loyalty_Account_ID__C = ltyAcc.Id,
            Name = 'Test Prepaid Account',
            RecordTypeId = AdminUtility.getAccountRecordTypeId('Prepaid_Credit_Account_Type'),
            SOURCE__c = 'MX_CPC',
            Account_Country__c = 'MX',
            AccountNumber = '789965432',
            CurrencyIsoCode = ltyAcc.CurrencyIsoCode,
            RR_CCID__c = ltyAcc.RR_CCID__c
      	);
        Insert prepaidAccount;
    
    	Contact cpcContact = new Contact(
        	AccountId = prepaidAccount.Id,
        	FirstName = 'CPC',
        	LastName = 'testcpc',
        	Email = 'test@test.com',
        	Role__c = 'Rewards',
        	Contact_Type__c = 'Other',
        	Inactive__c = false
        );
        Insert cpcContact;
        
        // CreatedDate is a DateTime
        DateTime createdDateBandStartdt = ltyAcc.CreatedDate.addDays(-1);
		DateTime createdDateBandEnddt = createdDateBandStartdt.addDays(3);
       
        // Format both into yyyy-MM-dd strings
        String createdDateBandStart = createdDateBandStartdt.format('yyyy-MM-dd HH:mm:ss');
        String createdDateBandEnd = createdDateBandEnddt.format('yyyy-MM-dd HH:mm:ss');
        
        Test.startTest();
            GC_LMP_CpcLoyaltyReconcilerBatch batch = new GC_LMP_CpcLoyaltyReconcilerBatch(createdDateBandStart, createdDateBandEnd);
            Database.executeBatch(batch, 200);
        Test.stopTest();
        
        Account updatedCpcAccount = [SELECT Id, Name, RR_Loyalty_Account_ID__c, RR_CCID__c FROM Account WHERE Id = :prepaidAccount.Id LIMIT 1];
        System.assertEquals(ltyAcc.Id, updatedCpcAccount.RR_Loyalty_Account_ID__c, 'A CPC Account should have loyalty account linked.');
    }
}