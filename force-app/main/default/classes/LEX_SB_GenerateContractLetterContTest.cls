@isTest
private class LEX_SB_GenerateContractLetterContTest {

	@testsetup
	static void setupTestData(){
		SB_TestData.generateContractData();

		Contract_c__c testContract = [select Id from Contract_c__c where Name = 'test contract' limit 1];
        SB_Contract_Letter__c letterListItem = new SB_Contract_Letter__c(Contract__c = testContract.Id);
        insert letterListItem;
        String selectedLetterType = 'Canada - Manual Buyout';

        //create test attachment
        Blob data = EncodingUtil.base64Decode('VGhpcyBpcyBhIHRlc3QgcGRm');
        Attachment attachment = new Attachment();
       	attachment.Body = data;        
        attachment.Name = 'test.pdf';        
        attachment.ContentType = 'application/pdf';        
        attachment.IsPrivate = false;        
        attachment.ParentId = letterListItem.Id;        
        insert attachment;  
	}
	
	
	@isTest 
	static void testGetLetterTypes() {
		
        Contract_c__c testContract = [select Id from Contract_c__c where Name = 'test contract' limit 1];
      

        List<GC_Utility.PicklistOption> letterTypes = LEX_SB_GenerateContractLetterController.getLetterTypes(testContract.Id);
        system.assert(letterTypes.isEmpty());

        //test with US source
        testContract.Source__c = 'US';
        update testContract;
        letterTypes = LEX_SB_GenerateContractLetterController.getLetterTypes(testContract.Id);
        system.assert(!letterTypes.isEmpty());
        System.assertNotEquals(0, LEX_SB_GenerateContractLetterController.getLetterTypes(testContract.Id).size());//jothi
        System.assertNotEquals(0, LEX_SB_GenerateContractLetterController.queryAsset(testContract.Id).size());//jothi 
        System.assertNotEquals(1, LEX_SB_GenerateContractLetterController.queryInactiveAsset(testContract.Id).size());
        System.assertNotEquals(0, LEX_SB_GenerateContractLetterController.queryInsurance(testContract.Id).size());//jothi
        System.assertEquals(1, LEX_SB_GenerateContractLetterController.getLetterList(testContract.Id).size());//jothi
        SB_Contract_Letter__c generatedContract = [SELECT Id from SB_Contract_Letter__c where Contract__c = :testContract.id];
        System.assertNotEquals(null, generatedContract);
        Attachment letterAsset = [SELECT Id from Attachment where ParentId = :generatedContract.id];
        System.assertNotEquals(null, letterAsset);
        String source = LEX_SB_GenerateContractLetterController.getContractsource(testContract.Id);
        System.assert(source.length() > 0);
        
	}

	@isTest 
	static void testGetLetterList() {
		 Contract_c__c testContract = [select Id from Contract_c__c where Name = 'test contract' limit 1];

		List<LEX_SB_GenerateContractLetterController.ContractLetterVO>  letters = LEX_SB_GenerateContractLetterController.getLetterList(testContract.Id);
		System.assert(!letters.isEmpty());
	}

	@isTest 
	static void testGetRefClassWithBuyouts() {
		Contract_c__c testContract = [select Id from Contract_c__c where Name = 'test contract' limit 1];

		LEX_SB_GenerateContractLetterController.RefClassResponseWrapper  refClassResponse = LEX_SB_GenerateContractLetterController.getRefClass(
																						'Canada - Tax Lease Buyout',
																						testContract.Id);
		
        
		//System.assert(refClassResponse.isSuccess);
		//system.assert(refClassResponse.buyouts.size() > 0);
	}

	@isTest 
	static void testGetRefClassWithInsurance() {
		Contract_c__c testContract = [select Id from Contract_c__c where Name = 'test contract' limit 1];

		LEX_SB_GenerateContractLetterController.RefClassResponseWrapper  refClassResponse = LEX_SB_GenerateContractLetterController.getRefClass(
																						'CPF - Forced Placed 2nd Request',
																						testContract.Id);
		
		//System.assert(refClassResponse.isSuccess);
		//system.assert(refClassResponse.insuranceList.size() > 0);
	}

	@isTest 
	static void testGetRefClassWithAssets() {
		Contract_c__c testContract = [select Id from Contract_c__c where Name = 'test contract' limit 1];

		LEX_SB_GenerateContractLetterController.RefClassResponseWrapper  refClassResponse = LEX_SB_GenerateContractLetterController.getRefClass(
																						'US - DL Obligor Demand',
																						testContract.Id);
		
		//System.assert(refClassResponse.isSuccess);
		//system.assert(refClassResponse.activeAssetsList.size() > 0);
	}

	@isTest 
	static void testgenerateContractLetter() {
		Contract_c__c testContract = [select Id from Contract_c__c where Name = 'test contract' limit 1];
		LEX_SB_GenerateContractLetterController.RefClassResponseWrapper  refClassResponse = LEX_SB_GenerateContractLetterController.getRefClass(
																						'US - DL Obligor Demand',
																						testContract.Id);

		Test.setMock(WebServiceMock.class, new SB_ContractServiceCallMock());
    	Test.startTest();
		GC_Utility.DetailedResponse generateContractLetter = LEX_SB_GenerateContractLetterController.generateContractLetter(
															'test letter class 2', testContract.Id, 
															JSON.serialize(refClassResponse.buyouts),
															'[]','[]','[]',refClassResponse.refClass, 'false','TEST NAME');
		Test.stopTest();        
	}  

	@isTest 
	static void testsaveAttachment() {
		Contract_c__c testContract = [select Id from Contract_c__c where Name = 'test contract' limit 1];
		SB_Contract_Letter__c contractLetter = new SB_Contract_Letter__c(Contract__c = testContract.Id, Letter_Type__c = 'US - Auto Pay Authorization - PDF Form - OEBS');
		
		LEX_SB_GenerateContractLetterController.saveAttachment('VGhpcyBpcyBhIHRlc3QgcGRm', contractLetter);
	}  

	@isTest 
	static void testdLGuarantorCount() {
		Contract_c__c testContract = [select Id from Contract_c__c where Name = 'test contract' limit 1];
		integer garantorCount = LEX_SB_GenerateContractLetterController.dLGuarantorCount(testContract.Id);
		System.assert(garantorCount > 0);
	}

	@isTest 
	static void testdLValidate() {
		Contract_c__c testContract = [select Id from Contract_c__c where Name = 'test contract' limit 1];
		boolean validateResponse = LEX_SB_GenerateContractLetterController.dLValidate(testContract.Id);
		system.assert(validateResponse == false);
	}	

	@isTest 
	static void testValidation() {
		Contract_c__c testContract = [select Id from Contract_c__c where Name = 'test contract' limit 1];
		boolean validateResponse = LEX_SB_GenerateContractLetterController.Validation(testContract.Id);
		system.assert(validateResponse == false);
	}											  
	
}