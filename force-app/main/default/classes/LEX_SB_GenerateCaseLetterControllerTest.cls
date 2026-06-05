@isTest
private class LEX_SB_GenerateCaseLetterControllerTest {
	@testsetup
	static void setupTestData(){
		SB_TestData.generateCaseData();
		Case testCase = [select Id from Case limit 1];

		SB_Case_Letter__c letterListItem = new SB_Case_Letter__c(Case__c = testCase.Id);
    	insert letterListItem;

    	//create attachment for the letter
    	Blob data = EncodingUtil.base64Decode('VGhpcyBpcyBhIHRlc3QgcGRm');	
		Attachment attachment = new Attachment();
		attachment.Body = data;
		attachment.Name = 'test.pdf';
		attachment.ContentType = 'application/pdf';
		attachment.IsPrivate = false;
		attachment.ParentId = letterListItem.Id;
		insert Attachment;
	}

	/*@isTest 
	static void testGetLetterTypes() {
		Account testAccount = [Select Id from Account Limit 1];
		Case testCase = [select Id from Case limit 1];
		testCase.AccountId = testAccount.Id;
		update testCase;

		List<GC_Utility.PicklistOption> pickListOptions = LEX_SB_GenerateCaseLetterController.getLetterTypes(testCase.Id);
		System.assert(pickListOptions.isEmpty());

		//test with NA source
		testAccount.SOURCE__c = 'US';
		update testAccount;
		pickListOptions = LEX_SB_GenerateCaseLetterController.getLetterTypes(testCase.Id);
		System.assert(!pickListOptions.isEmpty());

		//test with Anzi source
		testAccount.SOURCE__c = 'AU_';
		update testAccount;
		pickListOptions = LEX_SB_GenerateCaseLetterController.getLetterTypes(testCase.Id);
		System.assert(!pickListOptions.isEmpty());
	}*/

	@isTest 
	static void testGenerateCaseLetter() {		
		Case testCase = [select Id from Case limit 1];
		Test.setMock(WebServiceMock.class, new SB_CaseServiceCallMock());
		Test.startTest();

		SB_Case_Letter__c caseLetter = new SB_Case_Letter__c();
		caseLetter.Case__c = testCase.Id;
		caseLetter.Letter_Type__c = 'test letter class 1';

		GC_Utility.DetailedResponse response = LEX_SB_GenerateCaseLetterController.generateCaseLetter('test letter class 1',testCase.Id, caseLetter);

		String att = 'VGhpcyBpcyBhIHRlc3QgcGRm';
		LEX_SB_GenerateCaseLetterController.saveAttachment(att, caseLetter);
		Test.stopTest();
		System.assert([Select count() from SB_Case_Letter__c] > 1);

	}
	
	@isTest 
	static void testGetRepoAgents() {
		Case testCase = [select Id from Case limit 1];
		List<GC_Utility.PicklistOption> pickListOptions = LEX_SB_GenerateCaseLetterController.getRepoAgents();
		System.assert(!pickListOptions.isEmpty());
	}

	@isTest 
	static void testGetDefaultOptions() {
		Case testCase = [select Id from Case limit 1];
		List<GC_Utility.PicklistOption> pickListOptions = LEX_SB_GenerateCaseLetterController.getDefaultOptions();
		System.assert(!pickListOptions.isEmpty());
	}

	@isTest 
	static void testGetRefClass() {
		Case testCase = [select Id from Case limit 1];
        Letter_Reference_Table__mdt testData = [Select Letter_Name__c, class__c, Letter_Code__c, Manual_Fields__c From Letter_Reference_Table__mdt with User_Mode LIMIT 1];
		LEX_SB_GenerateCaseLetterController.RefClassResponseWrapper response = LEX_SB_GenerateCaseLetterController.getRefClass(testData.Letter_Name__c);
		System.assert(response.isSuccess);
	}

	@isTest 
	static void testGetRefClassWithLetterTypeWithNoRef() {
		Case testCase = [select Id from Case limit 1];
		LEX_SB_GenerateCaseLetterController.RefClassResponseWrapper response = LEX_SB_GenerateCaseLetterController.getRefClass('test letter class X');
		System.assert(response.isSuccess == false);
	}

	@isTest 
	static void testGetFieldLabels() {
		LEX_SB_GenerateCaseLetterController.FieldLabels response = LEX_SB_GenerateCaseLetterController.getFieldLabels();
		System.assert(response.letterType != null);
	}

	@isTest 
	static void testGetLetterList() {
		Case testCase = [select Id from Case limit 1];
		List<LEX_SB_GenerateCaseLetterController.CaseLetterVO> letterList = LEX_SB_GenerateCaseLetterController.getLetterList(testCase.Id);
		System.assert(letterList.size() > 0);
	}

	

	
	
}