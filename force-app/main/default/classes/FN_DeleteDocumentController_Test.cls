@isTest
public class FN_DeleteDocumentController_Test 
{
    static testMethod void testMethod1() 
    {
        Attachment__c att = new Attachment__c();       
        att.Document_Type__c = 'Test';
        att.Name = 'My Document';        
        
        insert att; 
        
        Test.startTest();
        test.setMock(httpcalloutmock.class, new FN_DeleteDocumentMockController());
        PageReference pageRef = Page.FN_DeleteDocument;             
        Test.setCurrentPage(pageRef);        
        apexpages.currentpage().getparameters().put('retURL' , pageref.getUrl()); 
        ApexPages.StandardController stdSetController = new ApexPages.StandardController(att);
        FN_DeleteDocumentController ext = new FN_DeleteDocumentController(stdSetController); 
        System.assertEquals(att,ext.attachment);
        ext.deleteAttachment();        
        Test.stopTest();
         
    }
}