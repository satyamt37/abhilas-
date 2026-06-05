@isTest
public class GC_OCA_GBL_FileDocExp_Test {
    @testsetup
    static void testUploadFileSetUp() {
        Online_Credit_Application__c oca = GC_OCA_TestDataGenerator.getOCARecord();
    }
    
    static testMethod void testDocExpressIntegration() {
        test.setMock(HttpCalloutMock.class, new GC_OCA_GBL_FileDocExp_Mock('<?xml version="1.0" encoding="UTF-8"?><SaveDocumentResponse><Id>8638EBA7-27EE-4CB8-9454-8DF7A9E21554</Id><RESPONSE_STATUS><RESPONSE_CODE>FNI-300000</RESPONSE_CODE><RESPONSE_MESSAGE>SUCCESS</RESPONSE_MESSAGE><RESPONSE_SEVERITY>INFO</RESPONSE_SEVERITY></RESPONSE_STATUS></SaveDocumentResponse>',200));
        Online_Credit_Application__c OCA = [SELECT Id, Name, OwnerId, OCA_Locale__c,createdDate,Account__r.Name FROM Online_Credit_Application__c LIMIT 1];
        GC_OCA_GBL_FileDocExp.uploadFileToDocExpress(Blob.valueOf('testFile'),'FileName.png',OCA,null,'OCANumber');
    }
}