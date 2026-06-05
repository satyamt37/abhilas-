@isTest
public with sharing class GC_CPC_AttachmentListControllerTest {
    //Update
    @isTest
    public static void getAttachmentTest() {
        List<Account> tstAcc = GC_TestUtil.createCPCProgramsList(1);
        
        ContentVersion cv = new ContentVersion();
        
        cv.PathOnClient = 'test_file.txt';
        cv.Title = 'test file ' + DateTime.now();
        cv.VersionData = Blob.valueOf('test file body');
        insert cv;
        
        ContentDocumentLink cdl = new ContentDocumentLink();
        cdl.ContentDocumentId = [SELECT Id, ContentDocumentId FROM ContentVersion WHERE Id =: cv.Id].ContentDocumentId;
        cdl.LinkedEntityId = tstAcc[0].Id;
        cdl.ShareType = 'V';
        insert cdl;
        
        
        String prgmName;
        String tokenData = '{"accountId":"' + tstAcc[0].Id + '"}'; 
        String resString = prepareEncodedData(tokenData);
        Test.startTest();
        GC_CPC_AttachmentListController.WrapAttachmentList result = GC_CPC_AttachmentListController.getData(resString);
        prgmName = result.programName;
        Test.stopTest();
        
        System.assertEquals('Test Program 0', prgmName);
        
    }
    
    static String prepareEncodedData(String tokenData) {
        // tokenData => JSON object
        // Convert the JSON string to a Blob
        Blob jsonBlob = Blob.valueOf(tokenData);
        
        // Encode the Blob to base-64
        String rawDataForToken2 = EncodingUtil.base64Encode(jsonBlob);
        
        // Call the getsignedEncryption method and return the result
        String encData = MCF_EncryptionUtility.getsignedEncryption(rawDataForToken2);
        return encData;
    }
    @isTest
    public static void testGetData_RecordIdIsNull() {
        String tokenData = '{}'; 
        String resString = GC_CPC_AttachmentListControllerTest.prepareEncodedData(tokenData);
        
        Test.startTest();
        GC_CPC_AttachmentListController.WrapAttachmentList result = GC_CPC_AttachmentListController.getData(resString);
        Test.stopTest();
        
        System.assertNotEquals(null, result, 'Expected a result object even if recordId is null');
        System.assertEquals(null, result.prgmId, 'Program ID should be null');
    }
    
    @isTest
    public static void testGetData_CPCPrepaidProgramPath() {
        CPC_Prepaid_Program__c program = new CPC_Prepaid_Program__c(
            Name = 'MX CPC Program',
            Source__c = 'MX_CPC',
            Country__c = 'MX',
            Program_Owner__c = 'Cat Financial',
            Facility_Code__c = 'SB',
            FPD_Legal_Entity__c = 'XYZ',
            Distribution_Expense_Code__c = 'Test'
        );
        insert program;
        
        ContentVersion cv = new ContentVersion(
            PathOnClient = 'test_file.txt',
            Title = 'test file ' + DateTime.now(),
            VersionData = Blob.valueOf('test file body')
        );
        insert cv;
        
        ContentDocumentLink cdl = new ContentDocumentLink(
            ContentDocumentId = [SELECT ContentDocumentId FROM ContentVersion WHERE Id = :cv.Id].ContentDocumentId,
            LinkedEntityId = program.Id,
            ShareType = 'V'
        );
        insert cdl;
        
        String tokenData = '{"accountId":"' + program.Id + '"}';
        String resString = GC_CPC_AttachmentListControllerTest.prepareEncodedData(tokenData);
        
        Test.startTest();
        GC_CPC_AttachmentListController.WrapAttachmentList result = GC_CPC_AttachmentListController.getData(resString);
        Test.stopTest();
        
        System.assertEquals(program.Name, result.programName, 'Expected program name to match');
    }
}