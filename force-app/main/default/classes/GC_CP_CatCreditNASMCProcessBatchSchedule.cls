global with sharing class GC_CP_CatCreditNASMCProcessBatchSchedule implements Schedulable{
	//System.schedule('Cat Credit SMC Batch', '0 30 0 1 JAN ? *', new GC_CP_CatCreditNASMCProcessBatch('Cat Credit SMC_NA Batch'));
    public String cycleName;    
    public Integer batchSize;    
    global void execute(SchedulableContext sc){
        GC_CP_CatCreditNASMCProcessBatch batchJob = new GC_CP_CatCreditNASMCProcessBatch(cycleName); 
        database.executeBatch(batchJob, batchSize);
    }
    
    public GC_CP_CatCreditNASMCProcessBatchSchedule(String paramCycleName, Integer paramBatchSize) {
        if (cycleName == null){
            cycleName = paramCycleName;
        }
        if (batchSize == null){
            batchSize = paramBatchSize;
        }
    }
}