public class PL_AssetSchedule implements Schedulable {

    public void execute(SchedulableContext ctx){
        PL_AssetHandler pla1 = new PL_AssetHandler();
        pla1.operationMode = 'executeSchedule';
        Id jobId = System.enqueueJob(pla1);
        System.debug('Calling PL_AssetHandler with jobId: ' + jobId);
    }
}