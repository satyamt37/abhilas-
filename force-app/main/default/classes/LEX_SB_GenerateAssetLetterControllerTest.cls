@isTest
private class LEX_SB_GenerateAssetLetterControllerTest {
	
	@isTest 
	static void testGetLetterTypes() {
        SB_TestData.generateAssetData();
        Asset__c testAsset = [select Id from Asset__c where Name = 'test Asset' limit 1];
		System.assert(LEX_SB_GenerateAssetLetterController.getLetterTypes(testAsset.Id).size() > 0);
	}
	
	@isTest 
	static void testGetNotaris() {
		System.assert(LEX_SB_GenerateAssetLetterController.getNotaris().size() > 0);
	}

	@isTest 
	static void testGetFieldLabels() {
		System.assert(LEX_SB_GenerateAssetLetterController.getFieldLabels().letterType != null);
	}

	@isTest
	static void testGenerateLetter() {
        SB_TestData.generateAssetData();
        Asset__c testAsset = [select Id from Asset__c where Name = 'test Asset' limit 1];

        SB_Asset_Letter__c letterListItem = new SB_Asset_Letter__c(Asset__c = testAsset.Id);
        insert letterListItem;

        SB_Asset_Letter__c obj = new SB_Asset_Letter__c(Asset__c = testAsset.Id);
        obj.Letter_Type__c ='test letter type';
        obj.Asset__c =testAsset.Id;
        
        Test.setMock(WebServiceMock.class, new SB_AssetServiceCallMock());
        Test.startTest();

        List<LEX_SB_GenerateAssetLetterController.AssetLetterVO> letterList = LEX_SB_GenerateAssetLetterController.getLetterList(testAsset.Id);
        
        GC_Utility.DetailedResponse response = LEX_SB_GenerateAssetLetterController.generateAssetLetter('test letter type', testAsset.Id, obj);
        
        
        String att = 'VGhpcyBpcyBhIHRlc3QgcGRm';
        LEX_SB_GenerateAssetLetterController.saveAttachment(att, obj);
        
        string source = LEX_SB_GenerateAssetLetterController.getSourceOfAsset(testAsset.Id);
        
        Test.stopTest();
    }

    @isTest
    static void TestErrors() {
        SB_TestData.generateAccountData();
        Asset__c testAsset = [select Id from Asset__c where Name = 'test Asset' limit 1];
        
        insert new SB_Ref_Table__c(Name = 'RKMT - NOS Letters (Private)', Country_Code__c = 'test', Object__c = 'test object',
                                    Company_Code__c = 'testcode', Letter_Code__c = 'test NOS Letters', Letter_Description__c = 'test', Class__c = 'test');
        insert new SB_Ref_Table__c(Name = 'RKMT - NOS Letters (Public)', Country_Code__c = 'test', Object__c = 'test object',
                                    Company_Code__c = 'testcode', Letter_Code__c = 'RKMT - NOS Letters (Public)', Letter_Description__c = 'test', Class__c = 'test');
        insert new SB_Ref_Table__c(Name = 'RKMT - NOS Letters (Insurance)', Country_Code__c = 'test', Object__c = 'test object',
                                    Company_Code__c = 'testcode', Letter_Code__c = 'RKMT - NOS Letters (Insurance)', Letter_Description__c = 'test', Class__c = 'test');
        insert new SB_Ref_Table__c(Name = 'test Invoice', Country_Code__c = 'test', Object__c = 'test object',
                                    Company_Code__c = 'testcode', Letter_Code__c = 'test Invoice', Letter_Description__c = 'test', Class__c = 'test');
        insert new SB_Ref_Table__c(Name = 'test Cat Used', Country_Code__c = 'test', Object__c = 'test object',
                                    Company_Code__c = 'testcode', Letter_Code__c = 'test Cat Used', Letter_Description__c = 'test', Class__c = 'test');
        
        SB_Asset_Letter__c obj = new SB_Asset_Letter__c(Asset__c = testAsset.Id);
        
        
        Test.setMock(WebServiceMock.class, new SB_AssetServiceCallMock());
        Test.startTest();
        
        GC_Utility.DetailedResponse response = LEX_SB_GenerateAssetLetterController.generateAssetLetter('RKMT - NOS Letters (Private)', testAsset.Id, obj);

        response = LEX_SB_GenerateAssetLetterController.generateAssetLetter('RKMT - NOS Letters (Public)', testAsset.Id, obj);
        System.assert(response.isSuccess == false);

        response = LEX_SB_GenerateAssetLetterController.generateAssetLetter('test Invoice Canada', testAsset.Id, obj);
        System.assert(response.isSuccess == false);

        response = LEX_SB_GenerateAssetLetterController.generateAssetLetter('test Cat Used', testAsset.Id, obj);
        System.assert(response.isSuccess == false);
        
        Test.stopTest();
     }
	
}