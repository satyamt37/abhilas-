@isTest
private class LEX_SB_GenerateCreditLetterContTest {
	
	@isTest static void testGetLetterTypes() {
		List<GC_Utility.PicklistOption> letterTypes = LEX_SB_GenerateCreditLetterController.getLetterTypes();
		System.assert(letterTypes.size() > 0);
	}
	
	@isTest static void testGenerateCreditLetter() {
		SB_TestData.generateCreditData();
        Credit_App__c testCredit = [select Id from Credit_App__c limit 1];
        SB_Credit_Letter__c letterListItem = new SB_Credit_Letter__c(Credit__c = testCredit.Id);
        insert letterListItem;

        //insert attachment for credit letter
        Blob data = EncodingUtil.base64Decode('VGhpcyBpcyBhIHRlc3QgcGRm');	
        Attachment attachment = new Attachment();
		attachment.Body = data;
		attachment.Name = 'test.pdf';
		attachment.ContentType = 'application/pdf';
		attachment.IsPrivate = false;
		attachment.ParentId = letterListItem.Id;
		insert attachment;

     
        
        Test.setMock(WebServiceMock.class, new SB_CreditServiceCallMock());
        Test.startTest();
        List<LEX_SB_GenerateCreditLetterController.CreditLetterVO> letterList = LEX_SB_GenerateCreditLetterController.getLetterList(testCredit.Id);

        GC_Utility.DetailedResponse response = LEX_SB_GenerateCreditLetterController.generateCreditLetter('test letter type', 
        																								testCredit.Id);       
  
        LEX_SB_GenerateCreditLetterController.saveAttachment('VGhpcyBpcyBhIHRlc3QgcGRm', testCredit.Id, 'test letter type');


        Test.stopTest();

        System.assert(letterList.size() > 0);
		
	}
	
}