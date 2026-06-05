global with sharing class GC_CVA_RecordSharingNightlyScheduler implements schedulable {
    global void execute(SchedulableContext cs){
		GC_CVA_RecordSharingNightlyBatch nightlyBatch = new GC_CVA_RecordSharingNightlyBatch();
		Database.executeBatch(nightlyBatch, nightlyBatch.maxBatchSize());
	}
}