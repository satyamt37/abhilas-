global class PCLCheck2_Sch implements System.Schedulable {
  global void execute(SchedulableContext sc) {    
  /*    List<CronTrigger> jobsToAbort = 
          [SELECT Id From CronTrigger Where CronJobDetail.Name like 'Audit Check%'];
      for(CronTrigger ctJob : jobsToAbort) {
          System.abortJob(ctJob.Id);
      }
  */    
  //executes the Batch Class -- scheduled through Setup--> Apex Jobs    
  PCLCheck2 b = new PCLCheck2();
  database.executebatch(b);
  }
}