global class GC_AuditTrailMonitor_Sch implements Schedulable {
  global void execute(SchedulableContext sc) {    
  /*    List<CronTrigger> jobsToAbort = 
          [SELECT Id From CronTrigger Where CronJobDetail.Name like 'Audit Check%'];
      for(CronTrigger ctJob : jobsToAbort) {
          System.abortJob(ctJob.Id);
      }
  */    
  //executes the Batch Class -- scheduled through Setup--> Apex Jobs    
  GC_AuditTrailMonitor_Bch b = new GC_AuditTrailMonitor_Bch();
  database.executebatch(b);
  }
}