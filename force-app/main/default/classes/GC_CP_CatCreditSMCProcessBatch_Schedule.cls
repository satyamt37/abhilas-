global with sharing class GC_CP_CatCreditSMCProcessBatch_Schedule implements Schedulable{
	//System.schedule('Cat Credit SMC Batch', '0 30 0 1 JAN ? *', new GC_CP_CatCreditSMCProcessBatch_Schedule('Cat Credit SMC Batch'));
    public String cycleName;    
    public Integer batchSize;    
    global void execute(SchedulableContext sc){
        GC_CP_CatCreditSMCProcessBatch batchJob = new GC_CP_CatCreditSMCProcessBatch(cycleName); 
        database.executeBatch(batchJob, batchSize);
    }
    
    public GC_CP_CatCreditSMCProcessBatch_Schedule(String paramCycleName, Integer paramBatchSize) {
        if (cycleName == null){
            cycleName = paramCycleName;
        }
        if (batchSize == null){
            batchSize = paramBatchSize;
        }
    }
}