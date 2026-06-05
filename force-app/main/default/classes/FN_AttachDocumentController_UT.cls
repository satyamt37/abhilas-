@isTest
public class FN_AttachDocumentController_UT 
{
    static testMethod void testMethod1() 
    {
        
        String txt = '';
        list<account> acc_lst = new list<account>();     
        Account acc = new Account(Name = 'Test Account');
        acc_lst.add(acc);
        insert acc;
        Blob txtBlob = Blob.valueOf(txt); 
        
        Attachment attach = new Attachment(); 
        attach.Name ='text.pdf';  
        attach.Body = txtBlob;
        attach.ContentType= 'application/pdf'; 
        attach.parentID = acc.id;
        insert attach;
        
        Test.startTest();
        pagereference p = Page.FN_AttachDocument;
        Test.setCurrentPage(p);     
        apexpages.currentpage().getparameters().put('id' , acc.id);
        //System.debug('parentRecordId------>'+ parentRecordId);
        ApexPages.StandardSetController stdSetController = new ApexPages.StandardSetController(acc_lst);
        
        stdSetController.setSelected(acc_lst);
        FN_AttachDocumentController ext = new FN_AttachDocumentController(stdSetController);
        ext.ufile = txtBlob;
        ext.filename = 'test.pdf';
        ext.DocSobjectType = Account.sObjectType;
       // ext.DocConfig.FN_Related_Obj_field_Mappings__c = 'Contract_c__c=>contract__c;account=>Account__c';
        ext.selectedOption = 'YES';
        ext.verifyUserSelection();
        System.assertEquals('PII', ext.DocType);
        System.assertEquals(true, ext.isPII);
        Test.setMock(HttpCalloutMock.class, new FN_AttchDocumentController_Mock()); 
        ext.uploadfile();
        Test.stopTest();
        
    }
}