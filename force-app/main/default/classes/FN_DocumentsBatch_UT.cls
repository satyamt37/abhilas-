@isTest
private class FN_DocumentsBatch_UT {
    
    public static testmethod void test1(){
        
        Document doc = new Document();                
        doc.Body = Blob.valueOf('Some Text');
        doc.ContentType = 'application/pdf';
        doc.DeveloperName = 'my_document';
        doc.Name = 'My Document';
        String SF_FN_DocumentsFolderId = [SELECT Id, Name FROM Folder WHERE Name like 'SF_FN_Documents%'].id;
        doc.Folderid= SF_FN_DocumentsFolderId;
        System.debug('Folderid-------->' + doc.Folderid);       
        insert doc; 
        System.debug('Document' + doc);        
        System.debug('SF_FN_DocumentsFolderId---->' + SF_FN_DocumentsFolderId);
        
        Test.startTest();
        
        FN_DocumentsBatch f = new FN_DocumentsBatch();
        Id batchId = Database.executeBatch(f);             
        
        Test.stopTest(); 
        AsyncApexJob a = [Select Id, Status,ExtendedStatus,NumberOfErrors, JobItemsProcessed,TotalJobItems, CreatedBy.Email from AsyncApexJob where Id =:batchid];
        System.assertEquals(1, a.TotalJobItems);
    }            
}