/*
 * Author: Shankar Vuppula (CatFI)
 * 06/2023
 * Description : Scheduler to run POS_UpdateTransactionCapturingScheduler
 * Cycle_2 code scheduler for  4AM CST or 7PM AEST 
 * Sends notification to DWH to start the clearning file process for all the pos transactions that are part of Cycle 2(DWHClearingFileNotification__mdt) metadata
 * 
 */
global with sharing class POS_StatusUpdateDWHSchedulerCycle2 implements Schedulable{
    
    global void execute(SchedulableContext sc){
        POS_UpdateTransactionCapturingScheduler dwhClearning = new POS_UpdateTransactionCapturingScheduler('cycle_2');
        database.executeBatch(dwhClearning);
    }

}