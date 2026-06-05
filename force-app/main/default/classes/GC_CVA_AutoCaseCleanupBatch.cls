global with sharing class GC_CVA_AutoCaseCleanupBatch implements Database.Batchable<SObject> {
    private Datetime startTime;
    private Id userId;
    private Boolean CAN_RUN = false;
    global GC_CVA_AutoCaseCleanupBatch(Id batchId) {
        userId = System.UserInfo.getUserId();
        if(Test.isRunningTest() && batchId == null){
            startTime = Datetime.now().addHours(-1);
            CAN_RUN = true;
        } else {
            List<AsyncApexJob> job = [
                SELECT Id, CreatedDate FROM AsyncApexJob 
                WHERE Id = :batchId AND CreatedById = :userId AND Status = 'Completed'
                AND ApexClass.Name = 'GC_CVA_AutoServiceIntervalCreationBatch' AND JobType = 'BatchApex'
                WITH USER_MODE
                ORDER BY CreatedDate DESC LIMIT 1
            ];
            if(!job.isEmpty()){
                startTime = job[0].CreatedDate;
                CAN_RUN = true;
            }
        }
    }
    global Database.QueryLocator start(Database.BatchableContext bc){
        userId = System.UserInfo.getUserId();
        if(CAN_RUN){
            Id recTypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Customer Services').getRecordTypeId();
            return Database.getQueryLocator([
                SELECT Id, Preventative_Maintenance__r.Asset__c, Preventative_Maintenance__r.Asset__r.Contract_Number__c,
                    (SELECT Id, Asset__c FROM CaseAssets__r), (SELECT Id, Contract__c FROM CaseContracts__r)
                FROM Case
                WHERE RecordTypeId = :recTypeId AND Type = 'Service Interval'
                AND CreatedDate > :startTime AND CreatedById = :userId
                WITH USER_MODE
            ]);
        } else {
            return Database.getQueryLocator([SELECT Id FROM Case WHERE CALENDAR_YEAR(CreatedDate) = 1111 WITH USER_MODE]);
        }
    }
    global void execute(Database.BatchableContext BC, List<sObject> scope){
        List<SObject> junctionsToInsert = new List<SObject>();
        List<SObject> junctionsToDelete = new List<SObject>();
        for(Case c : (List<Case>) scope){
            Boolean hasValid = false;
            if(! c.CaseAssets__r.isEmpty()){
                for(CaseAssets__c ca : c.CaseAssets__r){
                    if(ca.Asset__c != c.Preventative_Maintenance__r.Asset__c){
                        junctionsToDelete.add(ca);
                    } else {
                        hasValid = true;
                    }
                }
            }
            if(! hasValid){
                junctionsToInsert.add(
                    new CaseAssets__c(
                        Case__c = c.Id,
                        Asset__c = c.Preventative_Maintenance__r.Asset__c
                    )
                );
            }
            hasValid = false;
            if(! c.CaseContracts__r.isEmpty()){
                for(CaseContract__c cc : c.CaseContracts__r){
                    if(cc.Contract__c != c.Preventative_Maintenance__r.Asset__r.Contract_Number__c){
                        junctionsToDelete.add(cc);
                    } else {
                        hasValid = true;
                    }
                }
            }
            if(! hasValid){
                junctionsToInsert.add(
                    new CaseContract__c(
                        Case__c = c.Id,
                        Contract__c = c.Preventative_Maintenance__r.Asset__r.Contract_Number__c
                    )
                );
            }
        }
        if(! junctionsToDelete.isEmpty()){
            Database.delete(junctionsToDelete, false, System.AccessLevel.USER_MODE);
        }
        if(! junctionsToInsert.isEmpty()){
            Database.insert(junctionsToInsert, false, System.AccessLevel.USER_MODE);
        }
    }
    global void finish(Database.BatchableContext bc){}
}