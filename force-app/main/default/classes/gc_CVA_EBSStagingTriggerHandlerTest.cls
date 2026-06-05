@isTest
public with sharing class gc_CVA_EBSStagingTriggerHandlerTest {
    @isTest
    static void testUpdateOpportunityStage() {
        
        Opportunity testOpportunity = new Opportunity(
            Name = 'Test Opportunity',
            StageName = 'Prospecting',
            CloseDate = Date.today() + 30
        );
        insert testOpportunity;
        List<CVA_EBS_Staging__c> stagingRecords = new List<CVA_EBS_Staging__c>();
        for (Integer i = 0; i < 5; i++) {
            stagingRecords.add(new CVA_EBS_Staging__c(
                Opportunity_Name__c = testOpportunity.Id,
                Staging_Status__c = 'S'
            ));
        }
        insert stagingRecords;
        gc_CVA_EBSStagingTriggerHandler.updateOpportunityStage(stagingRecords);

        Opportunity updatedOpportunity = [SELECT StageName, Reason_for_Loss__c FROM Opportunity WHERE Id = :testOpportunity.Id];

        System.assertEquals('Closed Won', updatedOpportunity.StageName);
        System.assertEquals('Price', updatedOpportunity.Reason_for_Loss__c);
    }
}