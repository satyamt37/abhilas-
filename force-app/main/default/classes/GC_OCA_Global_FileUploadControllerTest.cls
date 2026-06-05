@isTest
public class GC_OCA_Global_FileUploadControllerTest {  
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
        
        ContentDocumentLink contentlink=new ContentDocumentLink();
        contentlink.LinkedEntityId=oca.Id;
        contentlink.contentdocumentid=[select contentdocumentid from contentversion where id =: content.id].contentdocumentid;
        contentlink.ShareType = 'V';
        contentlink.Visibility = 'AllUsers'; 
        insert contentlink;
            
        FileUploadWrapper fileUploadObj = new FileUploadWrapper();
        fileUploadObj.ocaId = oca.Id;
        File testFile = new File();
        testFile.name = 'TestFile.pdf';
        fileUploadObj.files = new List<File>{testFile};

        String fileUploadString = JSON.serialize(fileUploadObj);
        String currentFileUpload = JSON.serialize(fileUploadObj);

        Test.startTest();
        // Call the uploadFile method with the test data
        try {
            //uploadFile method with the test data
            GC_OCA_Global_FileUploadController.FileUploadWrapper fUW = new GC_OCA_Global_FileUploadController.FileUploadWrapper();
            
            List<GC_OCA_Global_FileUploadController.File> fs = new List<GC_OCA_Global_FileUploadController.File>();
            
            GC_OCA_Global_FileUploadController.File f = new GC_OCA_Global_FileUploadController.File();
            f.name = 'Test File';
            fs.add(f);
            
            fUW.ocaId = oca.Id;
            fUW.files = fs;
            
            
            Map<String, Object> payloadMap = new Map<String, Object>{ 'fileUploadString' => JSON.serialize(fUW), 'currentFileUpload' => JSON.serialize(fUW), 'uploadSection' => 'OCA ID' }; 
            String token = JSON.serialize(payloadMap); 
            String base64Token = EncodingUtil.base64Encode(Blob.valueOf(token));
            String encryptedToken = MCF_EncryptionUtility.getsignedEncryption(base64Token);
            GC_OCA_Global_FileUploadController.uploadFile(encryptedToken);
        } catch (AuraHandledException e) {
            // System.debug('Error ------' + e.getMessage());
            // System.assert(e.getMessage());
        }
        Test.stopTest();
    }

    @isTest
    static void testGetFiles() {
        Online_Credit_Application__c oca = GC_OCA_TestDataGenerator.getOCARecord();
        ContentVersion content=new ContentVersion(); 
        content.Title='Header_Picture1'; 
        content.PathOnClient='/' + content.Title + '.jpg'; 
        Blob bodyBlob=Blob.valueOf('Unit Test ContentVersion Body'); 
        content.VersionData=bodyBlob; 
        content.origin = 'H';
        content.OCA_Category__c = 'OCA ID';
        content.Uploaded_to_DocExpress__c = false;
        insert content;
        
        ContentDocumentLink contentlink=new ContentDocumentLink();
        contentlink.LinkedEntityId=oca.Id;
        contentlink.contentdocumentid=[select contentdocumentid from contentversion where id =: content.id].contentdocumentid;
        contentlink.ShareType = 'V';
        contentlink.Visibility = 'AllUsers'; 
        insert contentlink;
        
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new GC_OCA_GBL_FileDocExp_Mock('<?xml version="1.0" encoding="UTF-8"?><SaveDocumentResponse><Id>8638EBA7-27EE-4CB8-9454-8DF7A9E21554</Id><RESPONSE_STATUS><RESPONSE_CODE>FNI-300000</RESPONSE_CODE><RESPONSE_MESSAGE>SUCCESS</RESPONSE_MESSAGE><RESPONSE_SEVERITY>INFO</RESPONSE_SEVERITY></RESPONSE_STATUS></SaveDocumentResponse>',200));
       
        List<GC_OCA_Global_FileUploadController.FileWrapper> files = GC_OCA_Global_FileUploadController.getFiles(oca.id, 'OCA ID');
        GC_OCA_Global_FileUploadController.getFilesToUpload(oca.Id);
        try{
            GC_OCA_Global_FileUploadController.FileDataWrapper fdw = new GC_OCA_Global_FileUploadController.FileDataWrapper();
            fdw.Id = content.Id;
            fdw.title = 'Header_Picture1';
            fdw.sentToDocExpress = false;
            List<GC_OCA_Global_FileUploadController.FileDataWrapper> lstFdw = new List<GC_OCA_Global_FileUploadController.FileDataWrapper>{fdw};
            String listFdw = JSON.serialize(lstFdw);
            Map<String, Object> payloadMap = new Map<String, Object>{ 'ocaId' => oca.Id, 'cvId' => content.Id, 'existingFilesList' => listFdw }; 
            String token = JSON.serialize(payloadMap); 
            String base64Token = EncodingUtil.base64Encode(Blob.valueOf(token));
            String encryptedToken = MCF_EncryptionUtility.getsignedEncryption(base64Token);
        	GC_OCA_Global_FileUploadController.sendFileToDocExpress(encryptedToken);
        	//GC_OCA_Global_FileUploadController.sendFileToDocExpress('4647hygrr7887');
        }
        catch(exception e){}
        
        Test.stopTest();

    }

    
    @isTest
    public static void testDeleteFile() {
        Online_Credit_Application__c oca = GC_OCA_TestDataGenerator.getOCARecord();
        ContentVersion content=new ContentVersion(); 
        content.Title='Header_Picture1'; 
        content.PathOnClient='/' + content.Title + '.jpg'; 
        Blob bodyBlob=Blob.valueOf('Unit Test ContentVersion Body'); 
        content.VersionData=bodyBlob; 
        content.origin = 'H';
        content.OCA_Category__c = 'OCA ID';
        content.Uploaded_to_DocExpress__c = false;
        insert content;
        
        ContentDocumentLink contentlink=new ContentDocumentLink();
        contentlink.LinkedEntityId=oca.Id;
        contentlink.contentdocumentid=[select contentdocumentid from contentversion where id =: content.id].contentdocumentid;
        contentlink.ShareType = 'V';
        contentlink.Visibility = 'AllUsers'; 
        insert contentlink;
        
        Test.startTest();
        
        try {
            GC_OCA_Global_FileUploadController.deleteFile(content.Id, contentlink.contentdocumentid);
            GC_OCA_Global_FileUploadController.updateContentVersion(content.Id);
            GC_OCA_Global_FileUploadController.fileSizeToString(1025);
            GC_OCA_Global_FileUploadController.fileSizeToString(1024*1024*2);
        } catch(Exception ex) {}
        Test.stopTest();
    }

    @isTest
    static void testFileWrapperConstructor() {
        // Create test data
        String testDocumentId = 'TestDocumentId';
        String testName = 'TestName';
        String testType = 'TestType';
        String testStatus = 'TestStatus';
        String cvId = 'Testocdoc';
         // Create a FileWrapper instance
        GC_OCA_Global_FileUploadController.FileWrapper fileWrapper = new GC_OCA_Global_FileUploadController.FileWrapper(testDocumentId, cvId, testName, testType, testStatus);
           
        // Verify the properties of the FileWrapper instance
        System.assertEquals(testDocumentId, fileWrapper.documentId);
        System.assertEquals(testName, fileWrapper.name);
        System.assertEquals(testType, fileWrapper.type);
        System.assertEquals(testStatus, fileWrapper.status);
    }
    
    public class FileUploadWrapper { 
        public List<File> files;
        public String ocaId;
        public List<String> documentIds;
    }

    public class File {
        public String name;
        public String documentId;
        public String contentVersionId;
        public String contentBodyId;
        public String mimeType;
    }


}