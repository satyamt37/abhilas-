/*
 * This is for VAT Schedule 
*/
@isTest
public class GC_VATScheduleDisplayFileControllerTest {
    @testsetup
    static void setup(){
        string fileName = 'VatScheduleTest-Schedule.pdf';
        Blob data = EncodingUtil.base64Decode('abcd');
        Document fileDoc = new Document();
        
        fileDoc.name = fileName;
        fileDoc.body = data;
        fileDoc.folderId = UserInfo.getUserId();
        fileDoc.ContentType = 'application/pdf';
        
        INSERT fileDoc;
    }
    
    static testMethod void testConstructor() {
        Test.startTest();
        PageReference pageRef = Page.GC_VATScheduleDisplayFiles;  
        
        Document doc = [SELECT Id FROM Document LIMIT 1];
        pageRef.getParameters().put('ids', doc.Id);
        Test.setCurrentPage(pageRef);
        
        GC_VATScheduleDisplayFileController con = new GC_VATScheduleDisplayFileController();
        con.displayFile();
        
        Test.stopTest();
    }
}