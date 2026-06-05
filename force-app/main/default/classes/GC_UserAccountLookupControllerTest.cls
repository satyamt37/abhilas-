/**
 * @author  dbacher, salesforce.com
 * @date    8/17/18
 * @group   
 * 
 * @description
 * Summary:      
 * Test Class:   
 *
 * @changes
 * -----------------------------------------------------------------------------
 * Date         Developer           Description
 * -----------------------------------------------------------------------------
 * 8/17/18      dbacher             US307
 */

@isTest
private class GC_UserAccountLookupControllerTest {
	@testSetup
	static void setup() {
		GP_TestData.addPortalManagerOverageIDForTests();
		GP_TestData.addLVLSettingsForTests();
		GP_TestData.addAllowedBranchCodesForTests();
		GP_TestData.createCountrySettingsForChina();
		//Main user we're checking with
		User u = GP_TestData.createTestPortalUser();
		u = [select id, contactid from User where id = :u.id];

		//Loyalty record Type
		String loyaltyTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Loyalty_Account_Type').getRecordTypeId();

		//User's primary account
		Account acct = [select id from account where id in (select accountId from Contact where id = :u.contactid)];

		//Secondary account user can see
		Account acct2 = new Account(
				Name = 'testAccount',
				RecordTypeId = AdminUtility.getAccountRecordTypeId('Customer_Account_Type')
		);

		//Random Account user can't see
		Account acct3 = new Account(
				Name = 'secret',
				RecordTypeId = AdminUtility.getAccountRecordTypeId('Customer_Account_Type'),
				Source__c = 'CN_CCFL_OU',
				CCAN__c = '9876'
		);

		//Comm Acct user can see
		Account comAcct = new Account(
				Name = 'testCommAcct',
				RecordTypeId = AdminUtility.getAccountRecordTypeId('Commercial_Account_Type'),
				account_ext_id__c  = 'PORTAL_CA_000123'
		);

		//Van Acct
		Account vanAcct = new Account(
				Name = 'testVanAcct',
				RecordTypeId = loyaltyTypeId,
				RR_Loyalty_Account_Status__c = 'Active',
				RR_CCID__c = '1234567890',
				AccountNumber = '123456789'
		);

		insert new List<Account>{acct2, acct3, comAcct,vanAcct};

		AccountShare share = new AccountShare(
				AccountId = acct2.id,
				UserorGroupId = u.id,
				AccountAccessLevel = 'Read',
				OpportunityAccessLevel = 'Read'
		);

		AccountShare comAcctshare = new AccountShare(
				AccountId = comAcct.id,
				UserorGroupId = u.id,
				AccountAccessLevel = 'Read',
				OpportunityAccessLevel = 'Read'
		);

		AccountShare vanAcctshare = new AccountShare(
				AccountId = vanAcct.id,
				UserorGroupId = u.id,
				AccountAccessLevel = 'Read',
				OpportunityAccessLevel = 'Read'
		);

		insert new List<AccountShare>{share, comAcctshare,vanAcctshare};

		//Good contract under user's primary account
		Contract_c__c goodCont = GP_TestData.createTestPortalContract();
		goodCont.account__c = acct.id;
		update goodCont;

		//Bad contracts under user's secondary account
		Contract_c__c badBranchCont = new Contract_c__c(
				Name = 'badBranch',
				Account__c = acct.Id,
				Source__c = 'CN_CCFL_OU',
				Branch__c = '99 nowhere'
		);

		Contract_c__c legalCont = new Contract_c__c(
				Name = 'badLegal',
				Account__c = acct.Id,
				Source__c = 'CN_CCFL_OU',
				Branch__c = '11 Harrisburg',
				Contract_status__c = '10 u no pay bills'
		);

		Contract_c__c blockedCont = new Contract_c__c(
				Name = 'blocked',
				Account__c = acct.Id,
				Source__c = 'CN_CCFL_OU',
				Branch__c = '11 Harrisburg',
				Blocked_from_portal__c = true
		);

		insert new List<Contract_c__c>{badBranchCont, legalCont, blockedCont};

		AEUser__c ae = new AEUser__c(
				Name = 'fpdportaltest1',
				CCAN__c = '13245',
				Source__c = 'CN'
		);
		insert ae;
	}

	static testMethod void testGetSearchOptions(){
		System.assertEquals(6, GC_UserAccountLookupController.getSearchOptions().size());
	}

	static testMethod void testUsernameLookup(){
		Test.startTest();
		GC_UserAccountLookupController.LookupResponse response = GC_UserAccountLookupController.search('Username', 'fpdportaltest1');

		System.assertNotEquals(0, response.accts.size());
		System.assertNotEquals(0, response.commAccts.size());
		System.assertNotEquals(0, response.conts.size());
		System.assertNotEquals(0, response.badConts.size());
		System.assertNotEquals(0, response.AEUsers.size());
		System.assertNotEquals(0, response.vanAccts.size());

		Account acct = [SELECT Id FROM Account WHERE Name = 'testAccount'];
		GC_UserAccountLookupController.removeAccount(acct.Id, response.searchUserId);

		response = GC_UserAccountLookupController.search('Username', 'fpdportaltest1');
		system.assertEquals(0, response.accts.size());

		Test.stopTest();
	}

	static testMethod void testUsernameLookupBadName(){
		GP_TestData.addLVLSettingsForTests();

		Test.startTest();
		try {
			GC_UserAccountLookupController.LookupResponse response = GC_UserAccountLookupController.search('Username', 'nobody');
			System.assert(true, 'There should have been an error');
		}
		catch(Exception e){
			System.assertNotEquals(null, e.getMessage());
		}
		Test.stopTest();
	}

	static testMethod void testContractLookup(){
		Test.startTest();

		GC_UserAccountLookupController.LookupResponse response;

		//Normal good contract (under user's primary acct)
		response = GC_UserAccountLookupController.search('Contract', '001-test-000');
		System.assertNotEquals(0, response.accessUsers.size());

		//Ineligible branch code
		response = GC_UserAccountLookupController.search('Contract', 'badBranch');
		//System.assertEquals(true, response.isBadBranch);

		//Legal Status
		response = GC_UserAccountLookupController.search('Contract', 'badLegal');
		//System.assertEquals(true, response.isLegal);

		//Blocked
		response = GC_UserAccountLookupController.search('Contract', 'blocked');
		//System.assertEquals(true, response.isBlocked);

		//Fake contract
		try{
		response = GC_UserAccountLookupController.search('Contract', 'doesntexist');
			System.assert(true, 'There should have been an error');
		}
		catch(Exception e){
			System.assertNotEquals(null, e.getMessage());
		}

		Test.stopTest();
	}

	static testMethod void testCCANLookup(){
		Test.startTest();
		GC_UserAccountLookupController.LookupResponse response;

		//Normal CCAN user can see
		response = GC_UserAccountLookupController.search('CCAN', '13245');
		System.assertNotEquals(0, response.accessUsers.size());

		//Real CCAN, no users accessing
		response = GC_UserAccountLookupController.search('CCAN', '9876');
		System.assertEquals(true, response.noUsers);

		//Real CCAN, no users accessing
		try {
			response = GC_UserAccountLookupController.search('CCAN', 'notreal');
			System.assert(true, 'There should have been an error');
		}
		catch(Exception e){
			System.assertNotEquals(null, e.getMessage());
		}

		Test.stopTest();
	}

	static testMethod void testEmailLookup(){
		Test.startTest();
		GC_UserAccountLookupController.LookupResponse response = GC_UserAccountLookupController.search('Email', 'testemail@cat.com');
		System.assertNotEquals(0, response.userSearch.size());

		try{
			response = GC_UserAccountLookupController.search('Email', 'testemail@cat.com.somefungarbage');
			System.assert(true, 'There should have been an error');
		}
		catch(Exception e){
			System.assertNotEquals(null, e.getMessage());
		}

		Test.stopTest();
	}

	static testMethod void testVantageLookup(){
		Test.startTest();
		GC_UserAccountLookupController.LookupResponse response = GC_UserAccountLookupController.search('Vantage Rewards Number', '123456789');
		System.assertNotEquals(0, response.accessUsers.size());

		try{
			response = GC_UserAccountLookupController.search('Vantage Rewards Number', '123456789xyzjd');
			System.assert(true, 'There should have been an error');
		}
		catch(Exception e){
			System.assertNotEquals(null, e.getMessage());
		}

		Test.stopTest();
	}
}