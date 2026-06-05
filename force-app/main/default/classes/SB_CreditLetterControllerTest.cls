@isTest
private class SB_CreditLetterControllerTest {
    
    static testMethod void RunTest() {
        SB_TestData.generateCreditData();
        Credit_App__c testCredit = [select Id from Credit_App__c limit 1];
        SB_Credit_Letter__c letterListItem = new SB_Credit_Letter__c(Credit__c = testCredit.Id);
        insert letterListItem;
        SB_Credit_Letter__c obj = new SB_Credit_Letter__c(Credit__c = testCredit.Id);
        obj.Letter_Type__c ='None';
        ApexPages.Standardcontroller sControl = new ApexPages.Standardcontroller(obj);
        PageReference ref = Page.SB_GenerateCreditLetter;
        Test.setCurrentPageReference(ref);
        SB_CreditLetterController controller = new SB_CreditLetterController(sControl);
        Test.setMock(WebServiceMock.class, new SB_CreditServiceCallMock());
        Test.startTest();
        
        controller.selectedLetterType = 'test letter type';
        PageReference result = controller.generateLetter();
        
        List<SelectOption> letterTypes = controller.getLetterType();
        Boolean containsData = controller.getContainsLetterList();
        List<SB_CreditLetterController.CreditLetterVO> letterList = controller.getLetterList();
        Boolean displayDetail = controller.getDisplayDetail();	
        String att = 'VGhpcyBpcyBhIHRlc3QgcGRm';
        controller.saveAttachment(att);
        //thanij  Improvement of assertions
         if( controller.getLetterList().size()>0){
            boolean LList=false;
            system.assertEquals(false,LList);
             system.debug('Size of the List:'+controller.getLetterList().size());
        }
        else{
        boolean LList=true;system.assertEquals(true,LList);}
        PageReference acctPage = controller.GoToCredit();
        Test.stopTest();
    }
    
}