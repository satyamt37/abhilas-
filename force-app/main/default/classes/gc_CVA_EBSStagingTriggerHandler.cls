public with sharing class gc_CVA_EBSStagingTriggerHandler {  
    public static final String SUCCESS_STATUS = 'S';
    
    public static void updateOpportunityStage(List<CVA_EBS_Staging__c> stagingRecords) {
        Set<Id> opportunityIds = new Set<Id>();
        
        for (CVA_EBS_Staging__c stagingRecord : stagingRecords) {
            opportunityIds.add(stagingRecord.Opportunity_Name__c);
        }
        
        List<Opportunity> opportunitiesToUpdate = [SELECT Id, StageName, Reason_for_Loss__c FROM Opportunity WHERE Id IN :opportunityIds];
        
        for (Opportunity opp : opportunitiesToUpdate) {
            Boolean allStagingRecordsAreS = true;
            
            for (CVA_EBS_Staging__c stagingRecord : stagingRecords) {
                if (stagingRecord.Opportunity_Name__c == opp.Id) {
                    if (stagingRecord.Staging_Status__c == null || !SUCCESS_STATUS.equals(stagingRecord.Staging_Status__c)) {
                        allStagingRecordsAreS = false;
                        break;
                    }
                }
            }
            
            if (allStagingRecordsAreS) {
                opp.StageName = 'Closed Won';
                opp.Reason_for_Loss__c = 'Price';
            }
        }
        
        if (!opportunitiesToUpdate.isEmpty()) {
            try {
                update opportunitiesToUpdate;
            } catch (Exception e) {
                System.debug('Error updating Opportunity records: ' + e.getMessage());
            }
        }
        system.debug(opportunitiesToUpdate);
    }
    
    
    
}