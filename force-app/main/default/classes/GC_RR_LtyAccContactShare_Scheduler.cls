/*
 * Author: Dan Mallerdino (Perficient)
 * 06/2023
 * Description : Scheduler to run GC_RR_LtyAccContactShare_Batch
 * 
 */

 global with sharing class GC_RR_LtyAccContactShare_Scheduler implements Schedulable{
     global void execute(SchedulableContext sc){
        GC_RR_LtyAccContactShare_Batch batchJob = new GC_RR_LtyAccContactShare_Batch(); 
       database.executeBatch(batchJob);
     }
}