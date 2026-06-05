@isTest
public class FN_ViewDocumentController_UT {
    
    static testMethod void testMethod1() 
    {
        List <Attachment__c> lstatt = new List<Attachment__c>();
        Attachment__c att = new Attachment__c();
        
        att.Document_Type__c = 'No PII';
        att.Name = 'My Document';               
        lstatt.add(att);       
        insert att;
        
        
        ApexPages.StandardController stdSetController = new ApexPages.StandardController(att);
        FN_ViewDocumentController ext = new FN_ViewDocumentController(stdSetController);
        
        PageReference pageRef = Page.FN_ViewDocument;
        
        pageRef.getparameters().put('recordId', att.id);  
        
        Test.setCurrentPage(pageRef);
        ApexPages.currentPage().getParameters().put('id',att.id);
        Test.setCurrentPage(Page.FN_DeleteDocument);
        
        Test.startTest();
        string userProfileName = [select name from profile where id=:userInfo.getProfileId()].name;
        userProfileName = userProfileName.toLowerCase();
        
      //  ext.DocConfig.FN_Admin_PII_Access__c = 'system adminstrator;delegated admin(bt)';
        Test.setMock(HttpCalloutMock.class, new FN_ViewDocumentController_Mock());
        ext.downloadFileFromServer();
        ext.DeleteDcoumentCache();
        System.assertEquals(att,ext.document);
        Test.stopTest();
    }
}