global with sharing class GC_RR_SumUpBalanceToCVR_Batch_Schedule implements Schedulable{
    global void execute(SchedulableContext sc){
        GC_RR_SumUpBalanceToCVR_Batch batchJob = new GC_RR_SumUpBalanceToCVR_Batch(); 
        database.executeBatch(batchJob, 200);
    }
}