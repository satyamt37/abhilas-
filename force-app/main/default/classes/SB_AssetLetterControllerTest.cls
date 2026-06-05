@isTest(SeeAllData=false)
private class SB_AssetLetterControllerTest {

    static testMethod void RunTest() {
        SB_TestData.generateAssetData();
        Asset__c testAsset = [select Id from Asset__c where Name = 'test Asset' limit 1];
        SB_Asset_Letter__c letterListItem = new SB_Asset_Letter__c(Asset__c = testAsset.Id);
        insert letterListItem;
        SB_Asset_Letter__c obj = new SB_Asset_Letter__c(Asset__c = testAsset.Id);
        obj.Letter_Type__c ='None';
        ApexPages.Standardcontroller sControl = new ApexPages.Standardcontroller(obj);
        PageReference ref = Page.SB_GenerateAssetLetter;
        Test.setCurrentPageReference(ref);
        SB_AssetLetterController controller = new SB_AssetLetterController(sControl);
        Test.setMock(WebServiceMock.class, new SB_AssetServiceCallMock());
        Test.startTest();
        
        controller.selectedLetterType = 'test letter type';
        controller.createdDate = system.today();
        
        PageReference result = controller.generateLetter();
        List<SelectOption> letterTypes = controller.getLetterType();
        Boolean containsData = controller.getContainsLetterList();
        List<SB_AssetLetterController.AssetLetterVO> letterList = controller.getLetterList();
        Boolean displayDetail = controller.getDisplayDetail();  
        String att = 'VGhpcyBpcyBhIHRlc3QgcGRm';
        controller.saveAttachment(att);
        
        testAsset.SOURCE__c = 'test';
        controller.getSourceOfAsset(testAsset.Id);
        PageReference acctPage = controller.GoToAsset();
        SB_AssetLetterController.AssetLetterVO vo = new SB_AssetLetterController.AssetLetterVO();
        vo.attId = 'test';
        vo.link = 'test';
        Test.stopTest();
    }
    
     static testMethod void TestErrors() {
        SB_TestData.generateAssetData();
        Asset__c testAsset = [select Id from Asset__c where Name = 'test Asset' limit 1];
        SB_Asset_Letter__c letterListItem = new SB_Asset_Letter__c(Asset__c = testAsset.Id);
        insert letterListItem;
       /* insert new SB_Ref_Table__c(Name = 'RKMT - NOS Letters (Private)', Country_Code__c = 'test', Object__c = 'test object',
                                    Company_Code__c = 'testcode', Letter_Code__c = 'test NOS Letters', Letter_Description__c = 'test', Class__c = 'test');
        insert new SB_Ref_Table__c(Name = 'RKMT - NOS Letters (Public)', Country_Code__c = 'test', Object__c = 'test object',
                                    Company_Code__c = 'testcode', Letter_Code__c = 'RKMT - NOS Letters (Public)', Letter_Description__c = 'test', Class__c = 'test');
        insert new SB_Ref_Table__c(Name = 'RKMT - NOS Letters (Insurance)', Country_Code__c = 'test', Object__c = 'test object',
                                    Company_Code__c = 'testcode', Letter_Code__c = 'RKMT - NOS Letters (Insurance)', Letter_Description__c = 'test', Class__c = 'test');
        insert new SB_Ref_Table__c(Name = 'test Invoice', Country_Code__c = 'test', Object__c = 'test object',
                                    Company_Code__c = 'testcode', Letter_Code__c = 'test Invoice', Letter_Description__c = 'test', Class__c = 'test');
        insert new SB_Ref_Table__c(Name = 'test Cat Used', Country_Code__c = 'test', Object__c = 'test object',
                                    Company_Code__c = 'testcode', Letter_Code__c = 'test Cat Used', Letter_Description__c = 'test', Class__c = 'test');
       */ 
        
        SB_Asset_Letter__c obj = new SB_Asset_Letter__c(Asset__c = testAsset.Id);
        obj.Letter_Type__c ='None';
        ApexPages.Standardcontroller sControl = new ApexPages.Standardcontroller(obj);
        PageReference ref = Page.SB_GenerateAssetLetter;
        Test.setCurrentPageReference(ref);
        SB_AssetLetterController controller = new SB_AssetLetterController(sControl);
        Test.setMock(WebServiceMock.class, new SB_AssetServiceCallMock());
        Test.startTest();
        
        controller.selectedLetterType = 'None';
        PageReference result = controller.generateLetter();
        
        controller.selectedLetterType = 'RKMT - NOS Letters (Private)';
        result = controller.generateLetter();
        
        controller.selectedLetterType = 'RKMT - NOS Letters (Public)';
        result = controller.generateLetter();
        
        controller.selectedLetterType = 'RKMT - NOS Letters (Insurance)';
        result = controller.generateLetter();
        
        controller.selectedLetterType = 'test Invoice';
        result = controller.generateLetter();
        
        controller.selectedLetterType = 'test Cat Used';
        result = controller.generateLetter();
        
        Test.stopTest();
     }
}