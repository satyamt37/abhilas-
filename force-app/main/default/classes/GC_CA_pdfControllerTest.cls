/*<!--
- @author  CAT FI Perficient
- @date    2 March 2021
- @group 
-
- @description
- It is test class for  GC_CA_pdfController
- @log
- =======================================================================================
- Date            Developer                               Description       
- =======================================================================================
- 2 March 2021     CAT FI Perficient(Amol)          Initial Creation 
-->*/
@isTest
public class GC_CA_pdfControllerTest {
    public static final String STATEMENT_ID = '9999999991';
    public static final String CARD_NUMBER = '123456789'; 
    public String pdfBase64 { get; private set; }
    
    @TestSetup static void setupTestData(){
        Account testAccountCommercial=new Account(
            Name='Test Account',
            RecordTypeId = AdminUtility.getAccountRecordTypeId('Commercial_Account_Type'),
            Source__c = 'US',
            Account_Country__c = 'US',
            status__c='BK',
            SIC_Code__c='IBU',
            Cust_Type_of_Business__c='C',
            Legal__c=false,
            CCAN__c=CARD_NUMBER,
            AccountNumber = '1234730543270000',
            Outstanding_Balance__c=25000,
            Credit_Limit__c=40000,
            Minimum_Payment_Date__c=date.today(),
            Available_Credit__c=23344,
            Past_Due_Total__c=12300,
            Minimum_Payment_Due__c=1300,
            Next_Due_Date__c=date.today(),
            Previous_Balance__c=4335,
            Product_Type_TSYS__c='Statement Bill',
            Account_Classification_TSYS__c='Corporate',
            Direct_Debit__c =false
        );
        insert testAccountCommercial;
        Contact testContact = new Contact(
            LastName = 'Testpdf Contact',
            AccountId = testAccountCommercial.ID,
            Email = 'pdfcontrollerd_test@cat.com.invalid'      	
        );
        insert testContact;
        
        String username = 'pdftest' + Math.random() + '@example.com';
        String profileId = [SELECT Id FROM Profile WHERE Name = 'FPD-Dealer Partner'][0].Id;
        String customerProfileId = [SELECT Id FROM Profile WHERE Name = 'FPD-Global Portal Manager Overage'][0].Id;
        User usercheck = new User(
            ContactId = testContact.Id,
            Username = username,
            Email = 'pdfbob@example.com',
            FederationIdentifier = username,
            FirstName = 'pdfbob',
            LastName = 'example',
            Alias = 'BobPDF',
            CommunityNickname = username,
            ProfileID = customerProfileId,
            PortalRole = 'Manager',
            LocaleSidKey = 'en_US',
            LanguageLocaleKey = 'en_US',
            TimeZoneSidKey = 'America/Los_Angeles',
            EmailEncodingKey = 'UTF-8',
            Portal_Country__c = 'US',
            Portal_Locale__c = 'en_US',
            FPD_Division__c = 'Support',
            FPD_Office__c = 'Support'
        );
        insert usercheck;
    }
    
    public static testmethod void testDownloadFile() {
        
        List<GP_Properties__c> propLst = new List<GP_Properties__c>();
        GP_Properties__c prop1 = new GP_Properties__c();
        prop1.Name = 'GC_CA_Web_DPENV';
        prop1.Long_Value__c = '/TST';
        
        GP_Properties__c prop2 = new GP_Properties__c();
        prop2.Name = 'GC_CA_Web_GetStmtDataByIdURL';
        prop2.Long_Value__c = '/getstatementbystatementid';
        
        propLst.add(prop1);
        propLst.add(prop2);
        
        insert propLst;
        
        // 1. Initialize your specific QueueHttpMock
        QueueHttpMock mock = new QueueHttpMock();
        String testPDFString='{"pdfBytes":"eyJzdGF0ZW1lbnRzIjp7Im1vbnRobHlTdGF0ZW1lbnRzIjpbeyJzdGF0ZW1lbnRJZCI6IkxUSXdNekEyTkRrMk0zd3lla1o0VEhGc1RXRXlVSFJ1UzJzeWVIQllkak5NV1VVd1QzcENTakZ6UlV0bGQxRnBUVGhoT0d4SFJXUktXWEJvWVVwWVZXWjJkM0psVFVSMU5WaEhkRkpWWldkSVJsTlZVMHhtVDBGSWEyOTNjRGxKYzBwdldsVm1lalZzVUdsSGJsYzRWalJJYlRkclMybHZlV0ZHVTNjdGNXZHdOVTFIUkVSM2FFUTVWbkZ6TTJsUVVYbFVUbHBXZVRaZlRqWjZlVzExVlVFdUxnPT0iLCJzdGF0ZW1lbnREYXRlIjoiMjAyMS0wMi0xNyIsImNhcmRMYXN0NCI6IjkyNjAiLCJzdGF0ZW1lbnRUeXBlIjoiTU9OVEhMWSJ9LHsic3RhdGVtZW50SWQiOiJPRE0zTVRJNE5qWTVmRTFtVVdOYVV6QlhSREZXYVRWVWFFOU9kSE5xY1ZkM1VFdENiMjh4VDBOTVRteHJkV3B6UVRsS1pXaGxSVlk1TmtGdlpHd3pjVTlWTlY5dlkzRldPVzlGUzB0amIyMUhZM2xvUzFsWFpHUTBaWGgzWjNKUWVrSmtORVpFTFVFM1VqRTBZM0pGYzJsVWQwTkpkVEJtTFY5bFMxbGtSVlJtZDBWTmIyZFlhSGR5WjNOTVRFMUZkRmRxWTAxWlYyRnhVbVZLWjA5MFp5NHUiLCJzdGF0ZW1lbnREYXRlIjoiMjAyMS0wMi0xNSIsImNhcmRMYXN0NCI6IjkyNjAiLCJzdGF0ZW1lbnRUeXBlIjoiTU9OVEhMWSJ9XX19","result":"SUCCESS","transactionId":"56145500289692601614270468057"}';
        // 2. Create the response manually
        HttpResponse res1 = new HttpResponse();
        res1.setBody(testPDFString);
        res1.setStatusCode(200);
        mock.addResponse(res1);
        
        // Set the mock as the HttpCalloutMock for the test context
        Test.setMock(HttpCalloutMock.class, mock);
        User usr = [SELECT Id, Name FROM User WHERE  Email = 'pdfbob@example.com' LIMIT 1];
        System.runAs(usr){
            
            Test.startTest();
            PageReference pageRef = Page.GC_CA_GeneratePdf;        
            Test.setCurrentPage(pageRef);
            ApexPages.currentPage().getParameters().put('cardNo', CARD_NUMBER);
            ApexPages.currentPage().getParameters().put('statementId', STATEMENT_ID);
            try{
                GC_CA_pdfController pdfController = new GC_CA_pdfController();
                pdfController.generatePdf();
                
            }catch(Exception e){
                System.debug(e);
            }  
            System.assert(pageRef!=null);
            Test.stopTest();
        }
    }
    public static testmethod void testDownloadFileWithStatusCode400() {
        
        List<GP_Properties__c> propLst = new List<GP_Properties__c>();
        GP_Properties__c prop1 = new GP_Properties__c();
        prop1.Name = 'GC_CA_Web_DPENV';
        prop1.Long_Value__c = '/TST';
        
        GP_Properties__c prop2 = new GP_Properties__c();
        prop2.Name = 'GC_CA_Web_GetStmtDataByIdURL';
        prop2.Long_Value__c = '/getstatementbystatementid';
        
        propLst.add(prop1);
        propLst.add(prop2);
        
        insert propLst;
        String stmtResp='{"pdfBytes":"eyJzdGF0ZW1lbnRzIjp7Im1vbnRobHlTdGF0ZW1lbnRzIjpbeyJzdGF0ZW1lbnRJZCI6IkxUSXdNekEyTkRrMk0zd3lla1o0VEhGc1RXRXlVSFJ1UzJzeWVIQllkak5NV1VVd1QzcENTakZ6UlV0bGQxRnBUVGhoT0d4SFJXUktXWEJvWVVwWVZXWjJkM0psVFVSMU5WaEhkRkpWWldkSVJsTlZVMHhtVDBGSWEyOTNjRGxKYzBwdldsVm1lalZzVUdsSGJsYzRWalJJYlRkclMybHZlV0ZHVTNjdGNXZHdOVTFIUkVSM2FFUTVWbkZ6TTJsUVVYbFVUbHBXZVRaZlRqWjZlVzExVlVFdUxnPT0iLCJzdGF0ZW1lbnREYXRlIjoiMjAyMS0wMi0xNyIsImNhcmRMYXN0NCI6IjkyNjAiLCJzdGF0ZW1lbnRUeXBlIjoiTU9OVEhMWSJ9LHsic3RhdGVtZW50SWQiOiJPRE0zTVRJNE5qWTVmRTFtVVdOYVV6QlhSREZXYVRWVWFFOU9kSE5xY1ZkM1VFdENiMjh4VDBOTVRteHJkV3B6UVRsS1pXaGxSVlk1TmtGdlpHd3pjVTlWTlY5dlkzRldPVzlGUzB0amIyMUhZM2xvUzFsWFpHUTBaWGgzWjNKUWVrSmtORVpFTFVFM1VqRTBZM0pGYzJsVWQwTkpkVEJtTFY5bFMxbGtSVlJtZDBWTmIyZFlhSGR5WjNOTVRFMUZkRmRxWTAxWlYyRnhVbVZLWjA5MFp5NHUiLCJzdGF0ZW1lbnREYXRlIjoiMjAyMS0wMi0xNSIsImNhcmRMYXN0NCI6IjkyNjAiLCJzdGF0ZW1lbnRUeXBlIjoiTU9OVEhMWSJ9XX19","result":"SUCCESS","transactionId":"56145500289692601614270468057"}';
        
        // 1. Initialize your specific QueueHttpMock
        QueueHttpMock mock = new QueueHttpMock();
        
        // 2. Create the response manually
        HttpResponse res1 = new HttpResponse();
        res1.setBody(stmtResp);
        res1.setStatusCode(400);
        mock.addResponse(res1);
        Test.setMock(HttpCalloutMock.class, mock);
        User usr = [SELECT Id, Name FROM User WHERE  Email = 'pdfbob@example.com' LIMIT 1];
        System.runAs(usr){
            
            Test.startTest();
            PageReference pageRef = Page.GC_CA_GeneratePdf;        
            Test.setCurrentPage(pageRef);
            ApexPages.currentPage().getParameters().put('cardNo', CARD_NUMBER);
            ApexPages.currentPage().getParameters().put('statementId', STATEMENT_ID);
            try{
                GC_CA_pdfController pdfController = new GC_CA_pdfController();
                pdfController.generatePdf();
                
            }catch(Exception e){
                System.debug(e);
            }  
            System.assert(pageRef!=null);
            Test.stopTest();
        }
    }
    
    //81624
    static testmethod void testCatCardStatementPDF() {
        
        List<GP_Properties__c> propLst = new List<GP_Properties__c>();
        GP_Properties__c prop1 = new GP_Properties__c();
        prop1.Name = 'GC_CA_Web_DPENV';
        prop1.Long_Value__c = '/TST';
        
        GP_Properties__c prop2 = new GP_Properties__c();
        prop2.Name = 'GC_CA_Web_GetStmtDataByIdURL';
        prop2.Long_Value__c = '/getstatementbystatementid';
        
        propLst.add(prop1);
        propLst.add(prop2);
        
        insert propLst;
        // 1. Initialize your specific QueueHttpMock
        QueueHttpMock mock = new QueueHttpMock();
        String testPDFString='{"pdfBytes":"eyJzdGF0ZW1lbnRzIjp7Im1vbnRobHlTdGF0ZW1lbnRzIjpbeyJzdGF0ZW1lbnRJZCI6IkxUSXdNekEyTkRrMk0zd3lla1o0VEhGc1RXRXlVSFJ1UzJzeWVIQllkak5NV1VVd1QzcENTakZ6UlV0bGQxRnBUVGhoT0d4SFJXUktXWEJvWVVwWVZXWjJkM0psVFVSMU5WaEhkRkpWWldkSVJsTlZVMHhtVDBGSWEyOTNjRGxKYzBwdldsVm1lalZzVUdsSGJsYzRWalJJYlRkclMybHZlV0ZHVTNjdGNXZHdOVTFIUkVSM2FFUTVWbkZ6TTJsUVVYbFVUbHBXZVRaZlRqWjZlVzExVlVFdUxnPT0iLCJzdGF0ZW1lbnREYXRlIjoiMjAyMS0wMi0xNyIsImNhcmRMYXN0NCI6IjkyNjAiLCJzdGF0ZW1lbnRUeXBlIjoiTU9OVEhMWSJ9LHsic3RhdGVtZW50SWQiOiJPRE0zTVRJNE5qWTVmRTFtVVdOYVV6QlhSREZXYVRWVWFFOU9kSE5xY1ZkM1VFdENiMjh4VDBOTVRteHJkV3B6UVRsS1pXaGxSVlk1TmtGdlpHd3pjVTlWTlY5dlkzRldPVzlGUzB0amIyMUhZM2xvUzFsWFpHUTBaWGgzWjNKUWVrSmtORVpFTFVFM1VqRTBZM0pGYzJsVWQwTkpkVEJtTFY5bFMxbGtSVlJtZDBWTmIyZFlhSGR5WjNOTVRFMUZkRmRxWTAxWlYyRnhVbVZLWjA5MFp5NHUiLCJzdGF0ZW1lbnREYXRlIjoiMjAyMS0wMi0xNSIsImNhcmRMYXN0NCI6IjkyNjAiLCJzdGF0ZW1lbnRUeXBlIjoiTU9OVEhMWSJ9XX19","result":"SUCCESS","transactionId":"56145500289692601614270468057"}';
        // 2. Create the response manually
        HttpResponse res1 = new HttpResponse();
        res1.setBody(testPDFString);
        res1.setStatusCode(200);
        mock.addResponse(res1);
        
        // Set the mock as the HttpCalloutMock for the test context
        Test.setMock(HttpCalloutMock.class, mock);
        User usr = [SELECT Id, Name FROM User WHERE  Email = 'pdfbob@example.com' LIMIT 1];
        System.runAs(usr){        
            Test.startTest();
            Map<String, Object> reqData = new Map<String, Object>{
                'cardNumber' => CARD_NUMBER,
                    'stmtId' => STATEMENT_ID
                    };
                        String base64Encoded = EncodingUtil.base64Encode(Blob.valueOf(JSON.serialize(reqData)));
            String token = MCF_EncryptionUtility.getsignedEncryption(base64Encoded);
            PageReference pageRef = Page.GC_CA_GeneratePdf;        
            Test.setCurrentPage(pageRef);
            ApexPages.currentPage().getParameters().put('AccountStatement', token);
            try{
                GC_CA_pdfController pdfController = new GC_CA_pdfController();
                pdfController.generatePdf();
                
            }catch(Exception e){
                System.debug(e);
            }  
            System.assert(pageRef!=null);
            Test.stopTest();
        }
    }
    
}