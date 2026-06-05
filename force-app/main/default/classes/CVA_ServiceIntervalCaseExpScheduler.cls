public class CVA_ServiceIntervalCaseExpScheduler implements schedulable{
    public void execute(SchedulableContext sc) {
        CVA_ServiceIntervalCaseExpirationBatch obj = new CVA_ServiceIntervalCaseExpirationBatch();
        Database.executeBatch(obj, obj.maxBatchSize);
    }
}