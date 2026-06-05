/**
 * @author  dbacher, salesforce.com
 * @date    9/5/18
 * @group   
 *
 * @description
 * Summary:      Tests LEX_PublicNoteController
 * Test Class:   
 *
 * @changes
 * -----------------------------------------------------------------------------
 * Date         Developer           Description
 * -----------------------------------------------------------------------------
 * 9/5/18      dbacher              US542
 */

@isTest
private class LEX_PublicNoteControllerTest {

	static testMethod void testBehavior() {
		Account newAccount = new Account(Name = 'Test', CurrencyIsoCode = 'USD') ;
		insert newAccount ;

		Case newCase = new Case(status = 'New', Type = 'Audit Letter', Origin = 'Web', AccountId = newAccount.Id);
		insert newCase;

		Contract_c__c newContract = new Contract_c__c(Name = 'Test', CurrencyIsoCode = 'USD', Account__c = newAccount.Id);
		insert newContract;

		CaseContract__c cc = new CaseContract__c(
				Contract__c = newContract.Id,
				Case__c = newCase.Id,
				Account__c = newAccount.Id,
				Payment_Date__c = System.today(),
				Payment_Amount__c = 500,
				SP_Payment_Type__c = 'test',
				Check_Conf__c = 'test',
				Reason_for_Non_Payment__c = 'test',
				Payment_Type__c = 'test',
				Promise_to_Pay_Date__c = System.today(),
				PTP_Payment_Type__c = 'test');
		insert cc;

		Asset__c asset = new Asset__c(name = 'Test', Account__c = newAccount.Id);
		insert asset;

		Opportunity opp = new Opportunity(
				Name = 'Test Opp',
				AccountId = newAccount.Id,
				CloseDate = System.today(),
				StageName = 'Dealer Quote',
				ForecastCategoryName = 'Pipeline'
		);
		insert opp;

		VOC__c cust = new VOC__c(Account__c = newAccount.Id);
		insert cust;

		Test.startTest();
		LEX_PublicNoteController.LookupIdWrapper lookupData;

		// no values
		try {
			lookupData = LEX_PublicNoteController.getLookupValues('Junk', 'Garbage');
			System.assert(true, 'Should have an error');
		}
		catch(Exception e){
			System.assertEquals('System.AuraHandledException', e.getTypeName());
		}

		// invalid id
		try {
			lookupData = LEX_PublicNoteController.getLookupValues('Case', 'InvalidId');
			System.assert(true, 'Should have an error');
		}
		catch(Exception e){
			System.assertEquals('System.AuraHandledException', e.getTypeName());
		}

		// CaseContract__c
		lookupData = LEX_PublicNoteController.getLookupValues('CaseContract__c', cc.Id);
		System.assertEquals(cc.Id, lookupData.caseContractId);
		System.assertEquals(newAccount.Id, lookupData.accountId);
		System.assertEquals(newCase.Id, lookupData.caseId);
		System.assertEquals(newContract.Id, lookupData.contractId);

		// Contract_c__c
		lookupData = LEX_PublicNoteController.getLookupValues('Contract_c__c', newContract.Id);
		System.assertEquals(newAccount.Id, lookupData.accountId);
		System.assertEquals(newContract.Id, lookupData.contractId);

		// Asset__c
		lookupData = LEX_PublicNoteController.getLookupValues('Asset__c', asset.Id);
		System.assertEquals(newAccount.Id, lookupData.accountId);
		System.assertEquals(asset.Id, lookupData.assetId);

		// Case
		lookupData = LEX_PublicNoteController.getLookupValues('Case', newCase.Id);
		System.assertEquals(newAccount.Id, lookupData.accountId);
		System.assertEquals(newCase.Id, lookupData.caseId);

		// Opportunity
		lookupData = LEX_PublicNoteController.getLookupValues('Opportunity', opp.Id);
		System.assertEquals(newAccount.Id, lookupData.accountId);
		System.assertEquals(opp.Id, lookupData.opportunityId);

		// VOC__c
		lookupData = LEX_PublicNoteController.getLookupValues('VOC__c', cust.Id);
		System.assertEquals(newAccount.Id, lookupData.accountId);
		System.assertEquals(cust.Id, lookupData.vocId);
		System.assertEquals('Customer Survey', lookupData.noteType);

		Test.stopTest();
	}
}