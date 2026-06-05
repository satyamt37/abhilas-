@isTest
public class GC_CVA_AR_DocusignAPIJobTest {
    @TestSetup
    static void makeData(){
        GC_CVA_TestUtilities.generateCvaQuoteTestData();
    }
    
    
    @IsTest
    static void testDocuSignAPIJob(){
        dfsle.TestUtils.setMock(new dfsle.ESignatureAPIMock());
        Test.startTest();
        Opportunity opp = [select id,Renewal_Integration_Error__c,CVA_Contact_Email__c,CVA_Contact_First_Name__c,CVA_Contact_Last_Name__c,CVA_Contact_Mobile__c from opportunity where name like '%Test Dealer Quote%' limit 1];
        
        opp.CVA_Contact_Email__c = 'test@gmail.com';
        opp.CVA_Contact_First_Name__c='test first name';
        opp.CVA_Contact_Last_Name__c = 'test last name';
        opp.CVA_Contact_Mobile__c = '18787878786';
        update opp;
        
        User testUser = GC_CVA_TestUtilities.generateTestUserForCountry('US');
        GC_CVA_TestUtilities.assignMcfCvaOperatorPermissionSet(testUser.Id);
        string apiPermissionId = [Select Id from PermissionSet where name = 'API_Enabled_Permission'  limit 1].Id;
        string DocuSignPermissionId = [Select Id from PermissionSet where name = 'DocuSign_Sender'  limit 1].Id;
        System.runAs(new User(Id=UserInfo.getUserId())){
            insert new PermissionsetAssignment(PermissionSetId=apiPermissionId,AssigneeId=testUser.Id);
            insert new PermissionsetAssignment(PermissionSetId=DocuSignPermissionId,AssigneeId=testUser.Id);
        }
        system.debug('oppid = ' + opp.id);
        Opportunity_Letter__c OpportunityLetter = new Opportunity_Letter__c();
        OpportunityLetter.Letter_Type__c = 'CVA Non-Financed Contract Letter';
        OpportunityLetter.Opportunity__c = Opp.id;
        Blob valueBlob = Blob.valueOf('Testing');
        String att = EncodingUtil.base64Encode(valueBlob);  
        GC_Utility.DetailedResponse doc  = GenerateOppController.saveAttachment(att,OpportunityLetter, opp.id );
        System.runAs(testUser){
            
            System.enqueueJob(new GC_CVA_AR_DocusignAPIJob(opp));      
        }
        Test.stopTest();
        //system.assertnotequals(result.status, null);
    }
    
    @IsTest
    static void testDocuSignAPIJobError(){
        dfsle.TestUtils.setMock(new dfsle.ESignatureAPIMock());
        Test.startTest();
        Opportunity opp = [select id,Renewal_Integration_Error__c,CVA_Contact_Email__c,CVA_Contact_First_Name__c,CVA_Contact_Last_Name__c,CVA_Contact_Mobile__c from opportunity where name like '%Test Dealer Quote%' limit 1];
        User testUser = GC_CVA_TestUtilities.generateTestUserForCountry('US');
        GC_CVA_TestUtilities.assignMcfCvaOperatorPermissionSet(testUser.Id);
        string apiPermissionId = [Select Id from PermissionSet where name = 'API_Enabled_Permission'  limit 1].Id;
        string DocuSignPermissionId = [Select Id from PermissionSet where name = 'DocuSign_Sender'  limit 1].Id;
        System.runAs(new User(Id=UserInfo.getUserId())){
            insert new PermissionsetAssignment(PermissionSetId=apiPermissionId,AssigneeId=testUser.Id);
            insert new PermissionsetAssignment(PermissionSetId=DocuSignPermissionId,AssigneeId=testUser.Id);
        }
        system.debug('oppid = ' + opp.id);
        Opportunity_Letter__c OpportunityLetter = new Opportunity_Letter__c();
        OpportunityLetter.Letter_Type__c = 'CVA Non-Financed Contract Letter';
        OpportunityLetter.Opportunity__c = Opp.id;
        Blob valueBlob = Blob.valueOf('Testing');
        String att = EncodingUtil.base64Encode(valueBlob);  
        GC_Utility.DetailedResponse doc  = GenerateOppController.saveAttachment(att,OpportunityLetter, opp.id );
        System.runAs(testUser){
            System.enqueueJob(new GC_CVA_AR_DocusignAPIJob(opp));      
        }
        Test.stopTest();
        Opportunity oppr = [select id,Renewal_Integration_Error__c,CVA_Contact_Email__c,CVA_Contact_First_Name__c,CVA_Contact_Last_Name__c,CVA_Contact_Mobile__c from opportunity where name like '%Test Dealer Quote%' limit 1];
        
        system.assertEquals(oppr.Renewal_Integration_Error__c, 'Missing Contact Data');
    }
}