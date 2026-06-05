@isTest
public class GC_CVA_Global_FileUploadControllerTest {
    static Account acc1;
    static Opportunity opp;
    static ContentVersion content;
    static ContentDocumentLink contentlink;
    static{
        
        insert new GP_Properties__c(name = 'Portal Manager Overage ID', value__c = '00eF0000000FWu9IAG');
        insert new GP_Properties__c(name = 'Portal Partner ID', value__c = '00eF0000000i6XZIAY'); //ss changed according to Train profile id
        insert new GP_Properties__c(name = 'Admin Profile ID', value__c = '00eF0000000FWu9IAG');
        insert new GP_Properties__c(name = 'NABC Profile ID', value__c = '00eF0000000i6XZIAY'); //ss changed according to Train profile id
        
        Id accRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Unison_Customer_Account_Type').getRecordTypeId();
        acc1= new Account();  
        
        acc1.name='Test';
        acc1.CurrencyIsoCode='USD';
        acc1.source__c = 'US_CFAS_OU';
        acc1.Registry_ID__c = '1234';
        acc1.Account_Country__c  = 'US';
        acc1.recordTypeId = accRecordTypeId;
        insert acc1;
        
        RecordType dealerType = [select Id from RecordType where DeveloperName = 'Aftermarket_Opportunity_Record_Type'];
        
        opp= new Opportunity();
        opp.CS_Transaction_ID__c = '123456';
        opp.Name = 'New Opportunity';
        opp.Account= acc1;
        opp.CloseDate=System.Today()+10;
        opp.StageName='Dealer Quote';
        opp.Expiration_Date__c=system.date.newinstance(2000,10,10);
        opp.Down_Payment__c = 'Paid';
        //opp.Dealer__c = acc1.Id;
        opp.RecordtypeId = dealerType.Id;
        opp.CVA_File_Upload_ID__c='123123';
        insert opp;
        content=new ContentVersion(); 
        content.Title='Header_Picture1'; 
        content.PathOnClient='/' + content.Title + '.jpg'; 
        Blob bodyBlob=Blob.valueOf('Unit Test ContentVersion Body'); 
        content.VersionData=bodyBlob; 
        content.origin = 'H';
        content.isCVADocument__c =true;
        insert content;
        
        contentlink=new ContentDocumentLink();
        contentlink.LinkedEntityId=opp.Id;
        contentlink.contentdocumentid=[select contentdocumentid from contentversion where id =: content.id].contentdocumentid;
        contentlink.ShareType = 'V';
        contentlink.Visibility = 'AllUsers'; 
        insert contentlink;
    }
    static testMethod void testUploadFile() {
        
        
        FileUploadWrapper fileUploadObj = new FileUploadWrapper();
        fileUploadObj.oppid = opp.Id;
        File testFile = new File();
        testFile.name = 'TestFile.pdf';
        fileUploadObj.files = new List<File>{testFile};
            
        String fileUploadString = JSON.serialize(fileUploadObj);
        String currentFileUpload = JSON.serialize(fileUploadObj);
        
        Test.startTest();
        // Call the uploadFile method with the test data
        try {
            //uploadFile method with the test data
            
            
            //fileUploadString, currentFileUpload
            Map<String, Object> payloadMap = new Map<String, Object>{ 'fileUploadString' => fileUploadString , 'currentFileUpload' => currentFileUpload}; 
            String token = JSON.serialize(payloadMap); 
            String base64Token = EncodingUtil.base64Encode(Blob.valueOf(token));
            String encryptedToken = MCF_EncryptionUtility.getsignedEncryption(base64Token);
            
            
            
            GC_CVA_Global_FileUploadController.uploadFile(encryptedToken);
        } catch (AuraHandledException e) {
            System.debug('Error ------' + e.getMessage());
            System.debug(e.getMessage());
        }
        Test.stopTest();
    }
    
    
    static testMethod void testGetFiles() {
        
        Test.startTest();
        List<GC_CVA_Global_FileUploadController.FileWrapper> files;
        files= GC_CVA_Global_FileUploadController.getFiles(contentlink.LinkedEntityId+'');
        Test.stopTest();
        
    }
    
    
    static testMethod void testFileWrapperConstructor() {
        // Create test data
        String testDocumentId = 'TestDocumentId';
        String testName = 'TestName';
        String testType = 'TestType';
        String testStatus = 'TestStatus';
        
        // Create a FileWrapper instance
        GC_CVA_Global_FileUploadController.FileWrapper fileWrapper = new GC_CVA_Global_FileUploadController.FileWrapper(testDocumentId, testName, testType, testStatus);
        
        // Verify the properties of the FileWrapper instance
        System.assertEquals(testDocumentId, fileWrapper.documentId);
        System.assertEquals(testName, fileWrapper.name);
        System.assertEquals(testType, fileWrapper.type);
        System.assertEquals(testStatus, fileWrapper.status);
    }
    
    public class FileUploadWrapper { 
        public List<File> files;
        public String oppid;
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