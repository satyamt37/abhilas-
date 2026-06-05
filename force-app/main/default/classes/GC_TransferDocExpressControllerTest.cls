@isTest
public class GC_TransferDocExpressControllerTest {

    @isTest
    static void testGetFilesToUpload() {
       
        Account acc = GC_TestUtil.createCustomerAccount('XX Test Account');
        Contact con = new Contact(LastName = 'Test', AccountId = acc.Id, Email = 'contact@test.com');
        insert con;

        User u = GC_TestUtil.createUser(acc);
        // Parent Message
        MCF_Secure_Message_Center__c parentMsg = new MCF_Secure_Message_Center__c(
            Contact__c = con.Id,
            Account__c = acc.Id,
            OwnerId = u.Id
        );
        insert parentMsg;
        // child message 
        MCF_Secure_Message_Center__c smc = new MCF_Secure_Message_Center__c(
            Parent_Message__c = parentMsg.Id
        );
        insert smc;

        ContentVersion cv = new ContentVersion(
            Title = 'TestFile',
            PathOnClient = 'TestFile.txt',
            VersionData = Blob.valueOf('Test data'),
            Uploaded_to_DocExpress__c = false
        );
        insert cv;

        ContentDocument cd = [SELECT Id, LatestPublishedVersionId FROM ContentDocument WHERE LatestPublishedVersionId = :cv.Id LIMIT 1];

        insert new ContentDocumentLink(
            ContentDocumentId = cd.Id,
            LinkedEntityId = smc.Id,
            ShareType = 'V',
            Visibility = 'AllUsers'
        );

        Test.startTest();
        List<GC_TransferDocExpressController.FileDataWrapper> result = GC_TransferDocExpressController.getFilesToUpload(smc.Id);
        Test.stopTest();

        System.assertNotEquals(null, result);
        System.assertEquals(1, result.size());
    }

    @isTest
    static void testGetCountryCodeMW() {
        String code = GC_TransferDocExpressController.getCountryCodeMW('UY');
        System.assertEquals('SOCO-SMC', code);
    }

    @isTest
    static void testDeleteFile() {
        ContentVersion cv = new ContentVersion(
            Title = 'ToDelete',
            PathOnClient = 'delete.txt',
            VersionData = Blob.valueOf('delete me')
        );
        insert cv;

        ContentDocument cd = [SELECT Id FROM ContentDocument WHERE LatestPublishedVersionId = :cv.Id LIMIT 1];

        Test.startTest();
        GC_TransferDocExpressHelper.deleteFile(cv.Id);
        Test.stopTest();

        Boolean exists = [SELECT COUNT() FROM ContentDocument WHERE Id = :cd.Id] > 0;
        System.assertEquals(false, exists);
    }
    
    @isTest
    static void testUpdateFileTransferStatus() {
        GC_TestUtil.createTestDataCountry();
        Account testAccount = GC_TestUtil.createCustomerAccount('XX Test Account');
        Contact testContact = GC_TestUtil.createContact(testAccount); 
        MCF_Secure_Message_Center__c testMessage = GC_TestUtil.createSecureMessageCenter(testAccount ,testContact);
        MCF_Secure_Message_Center__c testMessage2 = GC_TestUtil.createSecureMessageCenter(testAccount ,testContact);
        testMessage2.recordTypeId = Schema.SObjectType.MCF_Secure_Message_Center__c.getRecordTypeInfosByName().get('SMC Reply').getRecordTypeId();
        testMessage2.Parent_Message__c = testMessage.Id;
        update testMessage2;
        Test.startTest();
        GC_TransferDocExpressController.updateFileTransferStatus(testMessage2.Id);
        Test.stopTest();
    }
 

    public class MockHttpResponseGenerator implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'text/xml');
            res.setBody('<SaveDocumentResponse><RESPONSE_STATUS><RESPONSE_CODE>FNI-300000</RESPONSE_CODE><RESPONSE_MESSAGE>SUCCESS</RESPONSE_MESSAGE><RESPONSE_SEVERITY>INFO</RESPONSE_SEVERITY></RESPONSE_STATUS></SaveDocumentResponse>');
            res.setStatusCode(200);
            return res;
        }
    }

    @isTest
    static void testUploadFileToDocExpress() {
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());

        Account acc = GC_TestUtil.createCustomerAccount('XX Test Account');
        Contact con = new Contact(LastName = 'Test', AccountId = acc.Id, Email = 'contact@test.com');
        insert con;

        User u = GC_TestUtil.createUser(acc);
        // Parent Message
        MCF_Secure_Message_Center__c parentMsg = new MCF_Secure_Message_Center__c(
            Contact__c = con.Id,
            Account__c = acc.Id,
            OwnerId = u.Id
        );
        insert parentMsg;
        // child message 
        MCF_Secure_Message_Center__c smc = new MCF_Secure_Message_Center__c(
            Parent_Message__c = parentMsg.Id
        );
        insert smc;

        String folderName = 'Secure Message Center Inbound';

        Blob fileData = Blob.valueOf('Mock file data');
        String filename = 'mockfile.txt';

        Test.startTest();
        String result = GC_TransferDocExpressController.uploadFileToDocExpress(fileData, filename, smc, folderName);
        Test.stopTest();

        System.assertEquals('SUCCESS', result);
    }

    @isTest
    static void testSendFileToDocExpress_Success() {
        // Crear los datos necesarios
        Account acc = GC_TestUtil.createCustomerAccount('XX Test Account');
        Contact con = new Contact(LastName = 'Test', AccountId = acc.Id, Email = 'contact@test.com');
        insert con;

        User u = GC_TestUtil.createUser(acc);
        // Parent Message
        MCF_Secure_Message_Center__c parentMsg = new MCF_Secure_Message_Center__c(
            Contact__c = con.Id,
            Account__c = acc.Id,
            OwnerId = u.Id
        );
        insert parentMsg;
        // child message 
        MCF_Secure_Message_Center__c smc = new MCF_Secure_Message_Center__c(
            Parent_Message__c = parentMsg.Id
        );
        insert smc;

        ContentVersion cv = new ContentVersion(
            Title = 'testfile',
            PathOnClient = 'testfile.txt',
            VersionData = Blob.valueOf('Test content'),
            Uploaded_to_DocExpress__c = false
        );
        insert cv;

        // Crea el JSON como lo haría el componente
        Map<String, Object> payload = new Map<String, Object>{
            'secureMessageId' => smc.Id,
            'cvId' => cv.Id,
            'existingFilesList' => JSON.serialize(new List<GC_TransferDocExpressController.FileDataWrapper>())
        };

        String jsonString = JSON.serialize(payload);     
        Blob jsonBlob = Blob.valueOf(jsonString);  
     
        String base64Token = EncodingUtil.base64Encode(jsonBlob);
        String encryptedToken = MCF_EncryptionUtility.getsignedEncryption(base64Token);
       

        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());

        Test.startTest();
        List<GC_TransferDocExpressController.FileDataWrapper> result = GC_TransferDocExpressController.sendFileToDocExpress(encryptedToken);
        Test.stopTest();
        //debug result
        System.assertNotEquals(null, result, 'result must not be null');
    }

    @isTest
    static void testExecute_TransferDocExpressQueueable() {
        Test.setMock(HttpCalloutMock.class, new GC_TransferDocExpressControllerTest.MockHttpResponseGenerator());

        // Crear datos necesarios
        Account acc = GC_TestUtil.createCustomerAccount('XX Test Account');
        Contact con = new Contact(LastName = 'Test', AccountId = acc.Id, Email = 'contact@test.com');
        insert con;

        User u = GC_TestUtil.createUser(acc);

        MCF_Secure_Message_Center__c parentMsg = new MCF_Secure_Message_Center__c(
            Contact__c = con.Id,
            Account__c = acc.Id,
            OwnerId = u.Id
        );
        insert parentMsg;

        MCF_Secure_Message_Center__c smc = new MCF_Secure_Message_Center__c(
            Parent_Message__c = parentMsg.Id
        );
        insert smc;

        ContentVersion cv = new ContentVersion(
            Title = 'Test File',
            PathOnClient = 'TestFile.txt',
            VersionData = Blob.valueOf('Test file data'),
            Uploaded_to_DocExpress__c = false
        );
        insert cv;

        ContentDocument cd = [SELECT Id FROM ContentDocument WHERE LatestPublishedVersionId = :cv.Id LIMIT 1];
        insert new ContentDocumentLink(
            ContentDocumentId = cd.Id,
            LinkedEntityId = smc.Id,
            ShareType = 'V',
            Visibility = 'AllUsers'
        );

        List<GC_TransferDocExpressController.FileDataWrapper> wrapperList = new List<GC_TransferDocExpressController.FileDataWrapper>{
            new GC_TransferDocExpressController.FileDataWrapper()
        };
        wrapperList[0].Id = cv.Id;
        wrapperList[0].title = 'TestFile.txt';
        wrapperList[0].extension = 'txt';
        wrapperList[0].size = '1024'; 
        wrapperList[0].sentToDocExpress = false;
        wrapperList[0].documentFolder = 'TestFolder';
        wrapperList[0].documentType = 'TestType';

        GC_TransferDocExpressController.FileWrapper wrapper = new GC_TransferDocExpressController.FileWrapper(
            smc.Id,
            cv.Id,
            'TestFile.txt',
            'txt',
            'Pending'
        );

        Map<String, Object> payload = new Map<String, Object>{
            'secureMessageId' => smc.Id,
            'cvId' => cv.Id,
            'existingFilesList' => JSON.serialize(wrapperList)
        };
        String jsonString = JSON.serialize(payload);
        Blob jsonBlob = Blob.valueOf(jsonString);
        String base64Token = EncodingUtil.base64Encode(jsonBlob);
        String encryptedToken = MCF_EncryptionUtility.getsignedEncryption(base64Token);

        Test.startTest();
        System.enqueueJob(new GC_TransferDocExpressQueueable(encryptedToken));
        Test.stopTest();

        List<ContentVersion> updatedCV = [SELECT Id,Uploaded_to_DocExpress__c FROM ContentVersion WHERE Id = :cv.Id];
        System.assertEquals(true, updatedCV.isEmpty() , 'file deleted');
    }



}