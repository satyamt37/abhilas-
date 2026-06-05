@isTest
public class GC_OCA_Global_GuestFileUpload_Test {
	@isTest
    static void testUploadFile() {
        Online_Credit_Application__c oca = GC_OCA_TestDataGenerator.getOCARecord();
        
        ContentVersion content=new ContentVersion(); 
        content.Title='Header_Picture1'; 
        content.PathOnClient='/' + content.Title + '.jpg'; 
        Blob bodyBlob=Blob.valueOf('Unit Test ContentVersion Body'); 
        content.VersionData=bodyBlob; 
        content.origin = 'H';
        insert content;
        
        /*ContentDocumentLink contentlink=new ContentDocumentLink();
        contentlink.LinkedEntityId=oca.Id;
        contentlink.contentdocumentid=[select contentdocumentid from contentversion where id =: content.id].contentdocumentid;
        contentlink.ShareType = 'V';
        contentlink.Visibility = 'AllUsers'; 
        insert contentlink;*/
            
        GC_OCA_Global_FileUploadController.FileUploadWrapper fileUploadObj = new GC_OCA_Global_FileUploadController.FileUploadWrapper();
        fileUploadObj.ocaId = oca.Id;
        GC_OCA_Global_FileUploadController.File testFile = new GC_OCA_Global_FileUploadController.File();
        testFile.name = 'Header_Picture1.jpg';
        testFile.contentVersionId = content.Id;
        fileUploadObj.files = new List<GC_OCA_Global_FileUploadController.File>{testFile};

        String fileUploadString = JSON.serialize(fileUploadObj);
        String currentFileUpload = JSON.serialize(fileUploadObj);

        Test.startTest();
        GC_OCA_Global_GuestFileUpload.handleFile(fileUploadString, currentFileUpload, null);
        Test.stopTest();
    }
}