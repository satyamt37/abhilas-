@isTest
public class GC_CVA_RenewalBatchButtonCtrlTest {
    @isTest
    static void testExecuteBatch() {
        
        GC_CVA_Feature_Active__c feature = new GC_CVA_Feature_Active__c(
            Name = 'GC_CVA_AutoRenewalBatch',
            Active__c = true,
            Batch_Run__c = true,
            LastRun__c = Date.today().addDays(-1) 
        );
        insert feature;
        
        GC_CVA_TestUtilities.TestCVAData data = GC_CVA_TestUtilities.generateCvaQuoteTestData();
        List<Opportunity> oppsToUpdate = new List<Opportunity>();
        for(Opportunity opp : data.opportunities) {
            opp.Renewal__c = true;
            opp.Renewal_Batch_Status__c = 'Created by Automation';
            oppsToUpdate.add(opp);
        }
        update oppsToUpdate;
        String currentUserId = UserInfo.getUserId();
        Id apiPermissionId = [SELECT Id FROM PermissionSet WHERE Name = 'API_Enabled_Permission' LIMIT 1].Id;
        Id docuSignPermissionId = [SELECT Id FROM PermissionSet WHERE Name = 'DocuSign_Sender' LIMIT 1].Id;

        GC_CVA_RenewalBatchButtonCtrl.isTestBypass = true;
        
        Test.startTest();      
        
        GC_CVA_RenewalBatchButtonCtrl.executeBatch(oppsToUpdate[0].Id);
        Test.stopTest();
        
        Integer count = [SELECT COUNT() FROM PermissionSetAssignment WHERE AssigneeId = :currentUserId];
        System.assert(count > 0, 'Permissions should be assigned.');
       
    }
    
    @isTest
    static void testNullOpportunityId() {
        Test.startTest();
        Boolean exceptionThrown = false;
        try {
            GC_CVA_RenewalBatchButtonCtrl.executeBatch(null);
        } catch (AuraHandledException e) {
            exceptionThrown = true;
        }
        Test.stopTest();
        System.assert(exceptionThrown, 'Expected AuraHandledException was not thrown');
    }
   
    @isTest
    static void testExecuteBatch_withExistingAssignments() {
        GC_CVA_TestUtilities.TestCVAData data = GC_CVA_TestUtilities.generateCvaQuoteTestData();
        User runAsUser = data.dealers[0]; 
        Opportunity opp = data.opportunities[0];
        System.runAs(runAsUser) {
            Id apiPermissionId = [SELECT Id FROM PermissionSet WHERE Name = 'API_Enabled_Permission' LIMIT 1].Id;
            Id docuSignPermissionId = [SELECT Id FROM PermissionSet WHERE Name = 'DocuSign_Sender' LIMIT 1].Id;
            insert new List<PermissionSetAssignment>{
                new PermissionSetAssignment(PermissionSetId = apiPermissionId, AssigneeId = runAsUser.Id),
                new PermissionSetAssignment(PermissionSetId = docuSignPermissionId, AssigneeId = runAsUser.Id)};
            Test.startTest();
            GC_CVA_RenewalBatchButtonCtrl.executeBatch(opp.Id);
            Test.stopTest();
            
            Integer count = [SELECT COUNT() FROM PermissionSetAssignment WHERE AssigneeId = :runAsUser.Id];
            System.assertEquals(3, count, 'Expected 3 PermissionSetAssignments to exist for the user.');
        }
    }

    @isTest
    static void testExecuteBatch_throwsAuraHandledException() {
        GC_CVA_RenewalBatchButtonCtrl.isTestBypass = true;
        
        Test.startTest();
        try {
            GC_CVA_RenewalBatchButtonCtrl.executeBatch(null); 
            System.assert(false, 'Expected AuraHandledException was not thrown.');
        } catch (AuraHandledException e) {
            System.assertNotEquals(null, e.getMessage(), 'Exception message should not be null');
            
        }
        Test.stopTest();
    }
    
    
}