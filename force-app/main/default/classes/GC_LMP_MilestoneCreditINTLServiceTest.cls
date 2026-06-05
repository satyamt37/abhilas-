/**
 * @File Name : GC_LMP_MilestoneCreditINTLServiceTest.cls
 * @Description : This class covers GC_LMP_MilestoneCreditINTLService class test coverage.
 * @Author : 
 * @Last Modified By : 
 * @Last Modified On : Dec 06, 2025
 * @Modification Log : Added the specific source country into CPC Test Accounts.
 */

@isTest
public with sharing class GC_LMP_MilestoneCreditINTLServiceTest {

    // Helper method to generate Flow Input
    private static GC_LMP_MilestoneCreditINTLService.FlowInput createInput(Id accId, Decimal amount) {
        GC_LMP_MilestoneCreditINTLService.FlowInput input = new GC_LMP_MilestoneCreditINTLService.FlowInput();
        input.cvrAccountId = accId;
        input.finalAmount = amount;
        input.benefitName = 'Test Benefit';
        input.effectiveDate = Date.today();
        input.expirationDate = Date.today().addDays(365);
        return input;
    }

    @testSetup
    static void setupData() {
        // 1. Create Dealer Location
        Dealer_Location__c dl = new Dealer_Location__c(
            Name = 'D123',
            Active__c = true,
            Country__c = 'MX',
            Store_Type__c = 'PRIMARY'
        );
        insert dl;

        // 2. Get Record Type IDs
        Id cpcRecordTypeId = (Id) AdminUtility.getAccountRecordTypeId('Prepaid_Credit_Account_Type');
        Id loyaltyRecordTypeId = (Id) AdminUtility.getAccountRecordTypeId('Loyalty_Account_Type');

        // 3. Create CVR Accounts (The "Source" Accounts)
        List<Account> cvrAccounts = new List<Account>();
        
        // Account 0: No Match (Should create new CPC)
        cvrAccounts.add(new Account(
            Name = 'CVR No Match',
            RecordTypeId = loyaltyRecordTypeId,
            AccountNumber = 'ACC-001',
            RR_Loyalty_Account_Status__c = 'Active',
            RR_CCID__c = 'CCID001',
            CurrencyIsoCode = 'USD',
            Account_Country__c = 'MX', 
            SOURCE__c = 'MX_LTY',
            Dealer_Code_del__c = 'D123',
            Dealer_Name__c = 'Test Dealer',
            DCN__c = 'DCN001'
        ));

        // Account 1: For Direct ID Match
        cvrAccounts.add(new Account(
            Name = 'CVR Direct Match',
            RecordTypeId = loyaltyRecordTypeId,
            AccountNumber = 'ACC-002',
            RR_Loyalty_Account_Status__c = 'Active',
            RR_CCID__c = 'CCID002',
            Account_Country__c = 'MX',
            SOURCE__c = 'MX_LTY'
        ));

        // Account 2: For CCID Match
        cvrAccounts.add(new Account(
            Name = 'CVR CCID Match',
            RecordTypeId = loyaltyRecordTypeId,
            AccountNumber = 'ACC-003',
            RR_Loyalty_Account_Status__c = 'Active',
            RR_CCID__c = 'CCID003',
            Account_Country__c = 'MX',
            SOURCE__c = 'MX_LTY'
        ));

        // Account 3: For Email Match
        cvrAccounts.add(new Account(
            Name = 'CVR Email Match',
            RecordTypeId = loyaltyRecordTypeId,
            AccountNumber = 'ACC-004',
            RR_Loyalty_Account_Status__c = 'Active',
            RR_CCID__c = 'CCID004',
            Account_Country__c = 'MX',
            SOURCE__c = 'MX_LTY'
        ));

        insert cvrAccounts;

        // 4. Create Existing CPC Accounts (The "Target" Accounts)
        List<Account> cpcAccounts = new List<Account>();

        // CPC for Direct Match (Points to CVR Account 1)
        cpcAccounts.add(new Account(
            Name = 'CPC Existing Direct',
            RecordTypeId = cpcRecordTypeId,
            RR_Loyalty_Account_ID__c = cvrAccounts[1].Id,
            Account_Country__c = 'MX',
            SOURCE__c = 'MX_CPC' 
        ));

        // CPC for CCID Match 
        cpcAccounts.add(new Account(
            Name = 'CPC Existing CCID',
            RecordTypeId = cpcRecordTypeId,
            RR_CCID__c = 'CCID003',
            Account_Country__c = 'MX',
            SOURCE__c = 'MX_CPC' 
        ));

        // CPC for Email Match
        cpcAccounts.add(new Account(
            Name = 'CPC Existing Email',
            RecordTypeId = cpcRecordTypeId,
            SOURCE__c = 'MX_CPC',
            Account_Country__c = 'MX'
        ));

        insert cpcAccounts;

        // 5. Setup Contacts for Email Matching Logic
        Contact contCVR = new Contact(LastName = 'CVR Contact', AccountId = cvrAccounts[3].Id, Email = 'match@test.com');
        Contact contCPC = new Contact(LastName = 'CPC Contact', AccountId = cpcAccounts[2].Id, Email = 'match@test.com');
        insert new List<Contact>{contCVR, contCPC};
    }

    @isTest
    static void testCreateNewCPCAccount() {
        // Test Case: CVR Account has no existing CPC match. System should create one.
        Account cvrAcc = [SELECT Id FROM Account WHERE Name = 'CVR No Match' LIMIT 1];
        
        List<GC_LMP_MilestoneCreditINTLService.FlowInput> inputs = new List<GC_LMP_MilestoneCreditINTLService.FlowInput>();
        inputs.add(createInput(cvrAcc.Id, 100));

        Test.startTest();
        GC_LMP_MilestoneCreditINTLService.createInternationalRecords(inputs);
        Test.stopTest();

        // Assertions
        Id cpcRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Prepaid_Credit_Account_Type').getRecordTypeId();
        
        // 1. Check if a new Account was created
        List<Account> newCpc = [SELECT Id, Name, RR_Loyalty_Account_ID__c, Dealer_Code_del__c FROM Account WHERE RecordTypeId = :cpcRecordTypeId AND RR_Loyalty_Account_ID__c = :cvrAcc.Id];
        System.assertEquals(1, newCpc.size(), 'A new CPC account should have been created');
        System.assertEquals('D123', newCpc[0].Dealer_Code_del__c, 'Dealer Code should be copied');

        // 2. Check Child Records
        List<CPC_Prepaid_Credit__c> credits = [SELECT Id, Dealer_Location_Code__r.Name FROM CPC_Prepaid_Credit__c WHERE Account__c = :newCpc[0].Id];
        System.assertEquals(1, credits.size(), 'Credit record should be created');
        // Check if Dealer Location lookup was populated
        System.assertEquals('D123', credits[0].Dealer_Location_Code__r.Name, 'Dealer Location lookup should be populated');

        List<CPC_Prepaid_Credit_Transaction__c> trans = [SELECT Id, CPC_Transaction_Amount__c FROM CPC_Prepaid_Credit_Transaction__c WHERE CPC_Prepaid_Credit__c = :credits[0].Id];
        System.assertEquals(1, trans.size(), 'Transaction should be created');
        System.assertEquals(100, trans[0].CPC_Transaction_Amount__c, 'Transaction amount matches');
    }

    @isTest
    static void testDirectIdMatch() {
        // Test Case: CPC Account already exists with RR_Loyalty_Account_ID__c matching the input.
        Account cvrAcc = [SELECT Id FROM Account WHERE Name = 'CVR Direct Match' LIMIT 1];
        
        List<GC_LMP_MilestoneCreditINTLService.FlowInput> inputs = new List<GC_LMP_MilestoneCreditINTLService.FlowInput>();
        inputs.add(createInput(cvrAcc.Id, 200));

        Test.startTest();
        GC_LMP_MilestoneCreditINTLService.createInternationalRecords(inputs);
        Test.stopTest();

        // Find the EXISTING CPC account
        Account cpcAcc = [SELECT Id FROM Account WHERE Name = 'CPC Existing Direct' LIMIT 1];

        // Assert that the credit was attached to the EXISTING account, not a new one
        List<CPC_Prepaid_Credit__c> credits = [SELECT Id FROM CPC_Prepaid_Credit__c WHERE Account__c = :cpcAcc.Id];
        System.assertEquals(1, credits.size(), 'Credit should be attached to existing CPC account');
    }

    @isTest
    static void testCCIDMatch() {
        // Test Case: CPC Account matches based on RR_CCID__c.
        Account cvrAcc = [SELECT Id FROM Account WHERE Name = 'CVR CCID Match' LIMIT 1];
        
        List<GC_LMP_MilestoneCreditINTLService.FlowInput> inputs = new List<GC_LMP_MilestoneCreditINTLService.FlowInput>();
        inputs.add(createInput(cvrAcc.Id, 300));

        Test.startTest();
        GC_LMP_MilestoneCreditINTLService.createInternationalRecords(inputs);
        Test.stopTest();

        Account cpcAcc = [SELECT Id, RR_Loyalty_Account_ID__c FROM Account WHERE Name = 'CPC Existing CCID' LIMIT 1];
        
        // Assert logic updated the Loyalty ID link
        System.assertEquals(cvrAcc.Id, cpcAcc.RR_Loyalty_Account_ID__c, 'The existing CPC account should now link to the CVR ID');
        
        List<CPC_Prepaid_Credit__c> credits = [SELECT Id FROM CPC_Prepaid_Credit__c WHERE Account__c = :cpcAcc.Id];
        System.assertEquals(1, credits.size(), 'Credit created on matched account');
    }

    @isTest
    static void testEmailMatch() {
        // Test Case: Matching via Contact Email
        Account cvrAcc = [SELECT Id FROM Account WHERE Name = 'CVR Email Match' LIMIT 1];
        
        List<GC_LMP_MilestoneCreditINTLService.FlowInput> inputs = new List<GC_LMP_MilestoneCreditINTLService.FlowInput>();
        inputs.add(createInput(cvrAcc.Id, 400));

        Test.startTest();
        GC_LMP_MilestoneCreditINTLService.createInternationalRecords(inputs);
        Test.stopTest();

        Account cpcAcc = [SELECT Id, RR_Loyalty_Account_ID__c FROM Account WHERE Name = 'CPC Existing Email' LIMIT 1];

        // Assert logic updated the Loyalty ID link after finding it via email
        System.assertEquals(cvrAcc.Id, cpcAcc.RR_Loyalty_Account_ID__c, 'Email match should link CVR ID to existing CPC account');
    }
    
    @isTest
    static void testBulkExecution() {
        Account cvrAcc = [SELECT Id FROM Account WHERE Name = 'CVR Direct Match' LIMIT 1];
        
        List<GC_LMP_MilestoneCreditINTLService.FlowInput> inputs = new List<GC_LMP_MilestoneCreditINTLService.FlowInput>();
        inputs.add(createInput(cvrAcc.Id, 10));
        inputs.add(createInput(cvrAcc.Id, 20));

        Test.startTest();
        GC_LMP_MilestoneCreditINTLService.createInternationalRecords(inputs);
        Test.stopTest();

        Account cpcAcc = [SELECT Id FROM Account WHERE Name = 'CPC Existing Direct' LIMIT 1];
        
        // Count credits on this single account
        List<CPC_Prepaid_Credit__c> credits = [SELECT Id FROM CPC_Prepaid_Credit__c WHERE Account__c = :cpcAcc.Id];
        
        // We expect 2 because we sent 2 inputs for the same account
        System.assertEquals(2, credits.size(), 'Should create 2 credits for the same account in bulk');
    }
}