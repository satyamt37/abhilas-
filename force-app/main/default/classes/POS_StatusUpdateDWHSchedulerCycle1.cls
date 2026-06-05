/*
 * Author: Shankar Vuppula (CatFI)
 * 06/2023
 * Description : Scheduler to run POS_UpdateTransactionCapturingScheduler
 * Cycle 1 code scheduler for CST Timezone: 4PM . 
 * Sends notification to DWH to start the clearning file process for all the pos transactions that are part of Cycle 1(DWHClearingFileNotification__mdt) metadata
 * 
 */
global with sharing class POS_StatusUpdateDWHSchedulerCycle1 implements Schedulable{
    
     global void execute(SchedulableContext sc){
        POS_UpdateTransactionCapturingScheduler dwhClearning = new POS_UpdateTransactionCapturingScheduler('cycle_1');
        database.executeBatch(dwhClearning);
    }

}