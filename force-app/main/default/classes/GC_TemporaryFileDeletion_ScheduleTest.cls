@isTest
public class GC_TemporaryFileDeletion_ScheduleTest {
     @isTest
    static void testschedule() {
       Test.StartTest();
       GC_TemporaryFileDeletion_Batch testsche = new GC_TemporaryFileDeletion_Batch();
        String sch = '0 0 23 * * ?';
       system.schedule('Test status Check', sch, testsche );
        Test.stopTest();
    }
     @isTest
    static void testtemporayfiledelete(){
        Document d = New Document();
        d.Name='LLportalPDFsampledocument';
        d.Body = Blob.valueOf('Some Text');
        d.ContentType = 'application/pdf';
        d.DeveloperName = 'my_document';
        d.IsPublic = true;
    	d.FolderId =[select Id from folder where  Type = 'Document' LIMIT 1].Id;
        insert d;
           Datetime yesterdayset = Datetime.now().addDays(-1);
           Test.setCreatedDate(d.Id, yesterdayset); 
            Test.StartTest();
		   GC_TemporaryFileDeletion_Batch temptfile = new GC_TemporaryFileDeletion_Batch();
		   ID batchprocessid = Database.executeBatch(temptfile);
        Document deleteddoc = [SELECT Id, IsDeleted FROM Document WHERE Id = :d.Id ALL ROWS];
        System.assertEquals(deleteddoc.IsDeleted, false);
		Test.StopTest();
    }
    


}