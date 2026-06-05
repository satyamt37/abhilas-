global class CVA_RegisterCVABatchSchedule implements Schedulable{
	global void execute(SchedulableContext ctx) {
       	CVA_RegisterCVABatch btch = new CVA_RegisterCVABatch();
        database.executeBatch(btch,50);
    }
}