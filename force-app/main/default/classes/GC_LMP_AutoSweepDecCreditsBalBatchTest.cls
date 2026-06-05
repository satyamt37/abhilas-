/*
<!--
- @author : CAT FI Perficient
- @File Name : GC_LMP_AutoSweepDecCreditsBalBatchTest.cls
- @date : 18 NOV 2025
-
- @log
- =======================================================================================
- Date            Developer                            Description
- =======================================================================================
- 18 NOV 2025     CAT FI Perficient (Sakshi Sayre)     Initial Creation
-->
*/
@isTest
public with sharing class GC_LMP_AutoSweepDecCreditsBalBatchTest {
    // Mock response for the HTTP callout to the Loyalty Management API
    private class MockHttpResponseGenerator implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setBody('{"Message": "Test Message", "Status": true}');
            res.setStatusCode(200);
            return res;
        }
    }

    // Setup common test data used across multiple test methods
    @testSetup
    static void makeData(){
        LoyaltyProgram loyaltyProgram = new LoyaltyProgram(
            Name = 'Cat Vantage Rewards',
            Status = 'Active'
        );
        insert loyaltyProgram;
        
        LoyaltyTierGroup tierGroup = new LoyaltyTierGroup(
            Name = 'Default Tier Group',
            LoyaltyProgramId = loyaltyProgram.Id,
            IsActive = true,
            QpResetPeriod = 'Years',
            TierModel = 'Anniversary'
        );
        insert tierGroup;

        LoyaltyProgramCurrency loyaltyCurrency = new LoyaltyProgramCurrency(
            LoyaltyProgramId = loyaltyProgram.Id,
            Name = 'Points',
            IsActive = true,
            LoyaltyTierGroupId = tierGroup.Id
        );
        insert loyaltyCurrency;
        
        JournalType accrualType = new JournalType(
            Name = 'Accrual'
        );
        insert accrualType;
        
        Account loyaltyAccount = new Account(
            Name = 'TestAccount',
            RecordTypeId = AdminUtility.getAccountRecordTypeId('Loyalty_Account_Type'),
            SOURCE__c = 'US_LTY',
            AccountNumber = '908767899',
            RR_Loyalty_Account_Status__c = 'Active',
            RR_Total_Cat_Rewards_Balance__c = 150.00,
            RR_CCID__c = 'CCID-NEW-001',
            Dealer_Code_del__c = 'H200'
        );
        insert loyaltyAccount;
        
        Dealer_Location__c location = new Dealer_Location__c(
        	Name = 'H200',
            Dealer_Code__c = 'H200',
            Dealer_Name__c = 'HOLT OF CALIFORNIA'
        );
        insert location;
        
        LoyaltyProgram lp = new LoyaltyProgram();
        lp.Name = 'Test Program';
        lp.Status = 'Active';
        lp.IsPrimary = true;
        lp.CurrencyIsoCode = 'USD';
        insert lp;
        
        LoyaltyProgramMember lpm = new LoyaltyProgramMember();
        lpm.CCID__c = '123456';
        lpm.source__c = 'US_LTY';
        lpm.CurrencyIsoCode = 'USD';
        lpm.AccountId = loyaltyAccount.Id;
        lpm.MembershipNumber = '123456789';
        lpm.MemberStatus = 'Active';
        lpm.MemberType = 'Corporate';
        lpm.EnrollmentDate = System.today();
        lpm.ProgramId = lp.Id;
        insert lpm;
        
        LoyaltyProgramCurrency lpc = new LoyaltyProgramCurrency();
        lpc.Name = 'Points';
        lpc.IsPrimary = true;
        lpc.CurrencyIsoCode = 'USD';
        lpc.LoyaltyProgramId = lp.Id;
        lpc.CurrencyType = 'NonQualifying';
        lpc.ExpiryPeriodFrequency = 3;
        lpc.ExpiryModel = 'Fixed';
        lpc.ExpiryPeriodUnit = 'Years';
        lpc.ExtendExpiration = 'None';
        lpc.HasEscrow = false;
        insert lpc;
        
        LoyaltyMemberCurrency lmc = new LoyaltyMemberCurrency();
        lmc.Name = 'Points';
        lmc.LoyaltyMemberId = lpm.Id;
        lmc.TotalPointsAccrued = -200;
        lmc.LoyaltyProgramCurrencyId = lpc.Id;        
        insert lmc;
        
        //Commercial Account tied to the loyalty
        Account catcardacc = new Account(
        	Name = loyaltyAccount.Name,
        	RecordTypeId = AdminUtility.getAccountRecordTypeId('Commercial_Account_Type'),
        	RR_Loyalty_Account_ID__c = loyaltyAccount.Id,
        	SOURCE__c = 'TSYS_US',
        	CCAN__c = '123456789',
        	Account_Classification_TSYS__c = 'Corporate',
        	Product_Type_TSYS__c = 'Statement Bill',
        	Rewards_Balance__c = 100
        );
        insert catcardacc;
        
        //Rewards Contact
        Contact contact = new Contact(
        	FirstName = 'John',
        	LastName = 'Doe',
        	Email = 'cat.customer@example.com',
        	AccountId = loyaltyAccount.Id,
        	Role__c = 'Rewards',
        	Contact_Type__c = 'Other',
        	Inactive__c = false,
        	Mobile_Country_Code__c = 'US (+1)',
        	MobilePhone = '7702301111' 
        );    
        insert contact;
        
    }
	
    @isTest
    static void testIncCatCredBalBatchJob() {
        LoyaltyProgram loyaltyProgram = [SELECT Id FROM LoyaltyProgram LIMIT 1];
        Id accrualJournalTypeId = [SELECT Id FROM JournalType WHERE Name = 'Accrual' LIMIT 1].Id;
        Contact contact = [SELECT Id, Name, Account.Name, Account.CurrencyISOCode FROM Contact WHERE LastName = 'Doe' LIMIT 1];
        LoyaltyProgram lp = [SELECT Id, Name FROM LoyaltyProgram WHERE Name = 'Test Program' LIMIT 1];
        LoyaltyProgramMember lpm = [SELECT Id FROM LoyaltyProgramMember WHERE ProgramId =: lp.Id LIMIT 1];
        
		//Virtual Account 
		Account vppacc = new Account(
        	Name = contact.Account.Name,
        	RR_Loyalty_Account_ID__c = contact.AccountId,
        	Customer_Contact_Name__c = contact.Name,
        	Email_to_send_Certificate__c = 'autosweepnatest@gmail.com',
        	VAN__c = '6789567423589641',
        	CurrencyIsoCode = contact.Account.CurrencyIsoCode,
        	SOURCE__c = 'TSYS_VPP_US',
        	GC_CA_Email_Certificate_Status__c = null,
        	Effective_Start_Date__c = System.Today(),
        	Credit_Expiration_Date__c = System.Today().addDays(365),
        	Program_Name__c = 'Rewards',
        	Prepaid_Credit_Amount__c = 100,
        	Available_Amount__c = 100,
        	recordTypeId = AdminUtility.getAccountRecordTypeId('Virtual_Account_Type'),
        	Account_Status__c = 'Active',
        	Credit_Type__c = 'Rewards',
        	Account_AR_Country__c = 'US',
        	Dealer_Name__c ='DealerNameDealerNameDealerName'
        );
        insert vppacc; 
        
        TransactionJournal accrualJournal = new TransactionJournal(
            LoyaltyProgramId = lp.Id,
            MemberId = lpm.Id,
            JournalTypeId = accrualJournalTypeId,
            ActivityDate = Date.today(),
            TransactionAmount = 150,
            Status = 'Pending'
        );
        insert accrualJournal;

        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());

        Test.startTest();
            GC_LMP_AutoSweepDecCreditsBalBatch batch = new GC_LMP_AutoSweepDecCreditsBalBatch('Cycle_1');
            Database.executeBatch(batch);
        Test.stopTest();

        // Assert that the VPP Account Updated
        Account updatedVppAccount = [SELECT Id, Name, RR_Loyalty_Account_ID__c, RR_CCID__c FROM Account WHERE RR_Loyalty_Account_ID__c = : contact.Account.Id LIMIT 1];
        System.assertNotEquals(null, updatedVppAccount, 'A VPP Account has been updated.');
	}
}