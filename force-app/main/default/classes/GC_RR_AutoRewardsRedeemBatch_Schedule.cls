global with sharing class GC_RR_AutoRewardsRedeemBatch_Schedule implements Schedulable{
    //System.schedule('Auto Rewards Redeem Cycle 1', '0 30 0 1 JAN ? *', new GC_RR_AutoRewardsRedeemBatch_Schedule('Cycle_1'));
   public String cycleNumber;
   public Boolean isTestRun;
   public Integer limitSize;
   public String originationName;

    global void execute(SchedulableContext sc){
        GC_RR_AutoRewardsRedeemBatch batchJob = new GC_RR_AutoRewardsRedeemBatch(cycleNumber, isTestRun, limitSize, originationName); 
        database.executeBatch(batchJob);
    }

    public GC_RR_AutoRewardsRedeemBatch_Schedule(String paramCycleNumber, Boolean paramIsTest, Integer paramLimitSize, String paramOrigination) {
        if (cycleNumber == null){
            cycleNumber = paramCycleNumber;
        }
        if (isTestRun == null){
            isTestRun = paramIsTest;
        }
        if (limitSize == null){
            limitSize = paramLimitSize;
        }
        if (originationName == null){
            originationName = paramOrigination;
        }
    }
}