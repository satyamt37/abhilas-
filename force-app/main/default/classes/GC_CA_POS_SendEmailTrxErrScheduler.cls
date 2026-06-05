/**
 * @description: Scheduler class for GC_CA_POS_SendEmailForCapturingTrxError 
 * @author: Anupam Shrivastava (Perficient)
 * @date: Mar 2026
 */
public with sharing class GC_CA_POS_SendEmailTrxErrScheduler implements Schedulable {

    List<String> sourceDB = new List<String>();
    public GC_CA_POS_SendEmailTrxErrScheduler(String cycle) {
        List<DWHClearingFileNotification__mdt> sourceMetadataLst = new list<DWHClearingFileNotification__mdt>();
        sourceMetadataLst = [SELECT Cycle__c,Source_Database__c,EmailAddress__c,ccEmailAddress__c FROM DWHClearingFileNotification__mdt 
                                                                  WHERE Cycle__c = :cycle
                                                                WITH USER_MODE];
        if(!sourceMetadataLst.isEmpty() && sourceMetadataLst[0].Source_Database__c != ''){
           this.sourceDB = sourceMetadataLst[0].Source_Database__c.split(',');
        }
    }
    public void execute(SchedulableContext sc) {
        GC_CA_POS_SendEmailForCapturingTrxError batchJob = 
            new GC_CA_POS_SendEmailForCapturingTrxError(this.sourceDB);
        Database.executeBatch(batchJob);
    }

}