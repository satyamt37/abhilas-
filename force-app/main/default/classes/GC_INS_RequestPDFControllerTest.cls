@IsTest
private with sharing class GC_INS_RequestPDFControllerTest {
    @isTest
    static void testGeneratePDF() {
        GC_INS_RequestPDFController controllerInstance = new GC_INS_RequestPDFController();
        Test.startTest();
        Account testAccount = new Account(Name = 'Test Account');
        insert testAccount;
        Request__c testRequest = new Request__c(Account__c = testAccount.Id);
        insert testRequest;
        ContentVersion content=new ContentVersion(); 
        content.Title='InsuranceRequest'; 
        content.PathOnClient='/' + content.Title + '.pdf'; 
        Blob bodyBlob=Blob.valueOf('Unit Test ContentVersion Body'); 
        content.VersionData=bodyBlob; 
        content.origin = 'H';
        insert content;
        List<ContentDocument> documents = [SELECT Id, Title, LatestPublishedVersionId FROM ContentDocument];
        ContentDocumentLink contentlink=new ContentDocumentLink();
        contentlink.LinkedEntityId=testRequest.id;
        contentlink.contentdocumentid=documents[0].id;
        contentlink.ShareType = 'I';
        contentlink.Visibility = 'AllUsers'; 
        insert contentlink;
        PageReference ref = Page.GC_INS_RequestPDF;
        ApexPages.currentPage().getParameters().put('Id',documents[0].id);
        controllerInstance.generatePdf();
        Test.stopTest();
        Assert.areNotEqual('error', controllerInstance.pdfBase64);
    }

    @isTest
    static void testGeneratePDFWithError() {
        GC_INS_RequestPDFController controllerInstance = new GC_INS_RequestPDFController();
        Test.startTest();
        Account testAccount = new Account(Name = 'Test Account');
        insert testAccount;
        Request__c testRequest = new Request__c(Account__c = testAccount.Id);
        insert testRequest;
        ContentVersion content=new ContentVersion(); 
        content.Title='InsuranceRequest'; 
        content.PathOnClient='/' + content.Title + '.pdf'; 
        Blob bodyBlob=Blob.valueOf('Unit Test ContentVersion Body'); 
        content.VersionData=bodyBlob; 
        content.origin = 'H';
        insert content;
        List<ContentDocument> documents = [SELECT Id, Title, LatestPublishedVersionId FROM ContentDocument];
        ContentDocumentLink contentlink=new ContentDocumentLink();
        contentlink.LinkedEntityId=testRequest.id;
        contentlink.contentdocumentid=documents[0].id;
        contentlink.ShareType = 'I';
        contentlink.Visibility = 'AllUsers'; 
        insert contentlink;
        PageReference ref = Page.GC_INS_RequestPDF;
        ApexPages.currentPage().getParameters().put('Id','fakeId');
        controllerInstance.generatePdf();
        Test.stopTest();
        Assert.areEqual('error', controllerInstance.pdfBase64);
    }
}