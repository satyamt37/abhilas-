/*
*  Created By      :   Anupam Shrivastava
*  Created Date    :   2025-10-31
*  @description    :   This class deletes unnecessary and legacy records for memory optimization
******************************************************************************
* Date             Developer                               Description       
******************************************************************************
* 2025-10-31     CAT FI Perficient ( Anupam Shrivastava)       Initial Creation
*/
public with sharing class GC_RecordCleanUpBatch implements Database.Batchable<SObject>, Database.stateful {
public final String recordTypeName = 'Point of Sale';
public Id recordTypeId;

public GC_RecordCleanUpBatch() {
    recordTypeId = [SELECT Id FROM RecordType WHERE SObjectType = 'Integration_Logs__c' AND Name = :recordTypeName LIMIT 1].Id;
}

public Database.QueryLocator start(Database.BatchableContext BC) {
    GC_POS_Integration_Log_Cleaning_Filter__mdt filter = [SELECT Id, Target_Days__c FROM GC_POS_Integration_Log_Cleaning_Filter__mdt LIMIT 1];
    Date cutoffDate = Date.today().addDays(-Integer.valueOf(filter.Target_Days__c));
    return Database.getQueryLocator([
        SELECT Id FROM Integration_Logs__c 
        WHERE RecordTypeId = :recordTypeId 
        AND CreatedDate <= :cutoffDate
    ]);
}

public void execute(Database.BatchableContext BC, List<Integration_Logs__c> scope) {
    try {
            delete scope;
        }
    catch (Exception e) {}
}

public void finish(Database.BatchableContext BC) {
}
}