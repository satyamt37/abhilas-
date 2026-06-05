global with sharing class GC_CVA_Web_ReimburseCalloutScheduler implements Schedulable{
    global void execute(SchedulableContext sc) {
        GC_CVA_Web_ReimburseCalloutBatch obj = new GC_CVA_Web_ReimburseCalloutBatch();
        Database.executeBatch(obj);
    }
}