global with sharing class GC_CVA_SOC_Batch implements Database.Batchable<Preventative_Maintenance__c>, Database.AllowsCallouts {
    global list<Preventative_Maintenance__c> pmContext;
    global integer maxBatchSize = 25;
    private Boolean rerunBatch = false;
    
    global GC_CVA_SOC_Batch(List<Preventative_Maintenance__c> context) {
		this.pmContext = context;
    }
    global Iterable<Preventative_Maintenance__c> start(Database.BatchableContext BC) {
        return pmContext;
    }
    global void execute(Database.BatchableContext BC, List<Preventative_Maintenance__c> scope) {
        system.debug('context = ' + scope);
        GC_CVA_SOC_API_Callout.SOCcallout(scope);
    }
    global void finish(Database.BatchableContext BC){
    }
}