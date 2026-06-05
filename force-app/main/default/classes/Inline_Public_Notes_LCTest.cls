@isTest
private class Inline_Public_Notes_LCTest {
	
	@isTest 
	static void testUtilityMethods() {
		Account testAccount = GC_TestUtil.createCustomerAccount('test account');

		Contract_c__c testContract = GC_TestUtil.createContract(testAccount);

		Case testCase = new Case(status = 'New', Type = 'Audit Letter', Origin = 'Web', AccountId = testAccount.Id);
		insert testCase;

		List<Public_Note__c> testPublicNotes = new List<Public_Note__c>();
		for(Integer i=0; i< 5; i++){
			testPublicNotes.add(new Public_Note__c(
				Account__c = testAccount.Id,
				Comments__c = 'test comments',
				Subject__c = 'Subject' + i,
				Note_Type__c = 'General Note',
				Contract__c = testContract.Id,
				Case__c = testCase.Id)
			);
		}
		insert testPublicNotes;


		Test.startTest();
		//test get methods
		list<Public_Note__c> notesByAccountId = Inline_Public_Notes_LC.getpnss(testAccount.Id);
		System.assert(notesByAccountId.size() == 5);
		list<Public_Note__c> notesByContractId = Inline_Public_Notes_LC.getPublicNotesForContracts(testContract.Id);
		System.assert(notesByContractId.size() == 5);
		list<Public_Note__c> notesByCase = Inline_Public_Notes_LC.getPNSSforCase(testCase.Id);
		System.assert(notesByContractId.size() == 5);

		//test get account id methods
		System.assert(Inline_Public_Notes_LC.getAccountIdForContract(testContract.Id) == testAccount.Id);
		System.assert(Inline_Public_Notes_LC.getAccountId(testCase.Id) == testAccount.Id);

		//test delete methods
		list<Public_Note__c> deleteNoteResponse = Inline_Public_Notes_LC.deletePN(testPublicNotes[0].Id, testAccount.Id);
		System.assert(deleteNoteResponse.size() == 4);
		list<Public_Note__c> deleteNoteForCaseResponse = Inline_Public_Notes_LC.deletePNforCase(testPublicNotes[1].Id, testCase.Id);
		System.assert(deleteNoteForCaseResponse.size() == 3);
		Test.stopTest();

	}
	
}