/*
 * Author: Dan Mallerdino (Perficient)
 * 06/2023
 * Description : Scheduler to run GC_RR_YTD_Cat_Rewards_Reset_Batch
 * Cycle 1 code scheduler for CST Timezone: //System.schedule('YTD Cat Rewards Reset Cycle 1', '0 30 0 1 JAN ? *', new GC_RR_YTD_Cat_Rewards_Reset_Scheduler('Cycle_1'));
 * 
 */

 global with sharing class GC_RR_YTD_Cat_Rewards_Reset_Scheduler implements Schedulable{
    public String cycleNumber;

    global void execute(SchedulableContext sc){
        System.debug('Running Scheduler');
        System.debug('Cycle scheduled to run: ' + cycleNumber);
        System.debug(LoggingLevel.ERROR, cycleNumber );
        GC_RR_YTD_Cat_Rewards_Reset_Batch batchJob = new GC_RR_YTD_Cat_Rewards_Reset_Batch(cycleNumber); 
        database.executeBatch(batchJob);
    }

    public GC_RR_YTD_Cat_Rewards_Reset_Scheduler(String paramCycleNumber) {
        if (cycleNumber == null){
            cycleNumber = paramCycleNumber;
        }
    }
}