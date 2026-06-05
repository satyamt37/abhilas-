/*
 * Author: Niraj Baghele (Perficient)
 * 20/02/2023
 * Description : Scheduler to run GC_RR_AutoEnrollCatCard_Batch
 * 
 */

global class GC_RR_AutoEnrollCatCard_Scheduler implements Schedulable{
    
    public string cycleNumber;
    public Integer batchSize;

    public GC_RR_AutoEnrollCatCard_Scheduler(String cycle, Integer size){
        if(cycle != null){
            cycleNumber = cycle;
        }
        if(size != null){
            batchSize = size;
        } else{
            batchSize = 50;
        }
    }
    global void execute(SchedulableContext sc) {
        // Get the CST time zone
        Timezone tz = Timezone.getTimeZone('America/Chicago');
        integer offset = tz.getOffset(System.now());
        system.debug(tz.getOffset(System.now()));   //offset value in milliseconds
        Datetime cstDatetime = System.now().addSeconds(offset/1000);
        String checkTime = cstDatetime.formatGMT('HH:mm:ss');
        System.debug('[#] checkTime: '+ checkTime);

        // Condition 1
        // if(checkTime >= '03:00:00' && checkTime < '03:05:00'){
            Database.executeBatch(new GC_RR_AutoEnrollCatCard_Batch(cycleNumber),batchSize);
        // }
    }
}