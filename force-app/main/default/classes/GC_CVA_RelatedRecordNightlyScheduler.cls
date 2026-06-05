global with sharing class GC_CVA_RelatedRecordNightlyScheduler implements schedulable {
    global void execute(SchedulableContext cs){
		GC_CVA_RelatedRecordNightlyBatch nightlyBatch = new GC_CVA_RelatedRecordNightlyBatch();
		Database.executeBatch(nightlyBatch);
	}
}