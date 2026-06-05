global class GeocodeInstallAtBatchSchedule implements Schedulable {

    global void execute(SchedulableContext sc) {
       
        GeocodeInstallAtBatch batchable = new GeocodeInstallAtBatch();
        Database.executeBatch(batchable, 100);
       
    }
}