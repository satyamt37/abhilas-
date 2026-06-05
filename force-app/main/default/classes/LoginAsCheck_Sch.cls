global class LoginAsCheck_Sch implements Schedulable {
  global void execute(SchedulableContext sc) {    
  /*    List<CronTrigger> jobsToAbort = 
          [SELECT Id From CronTrigger Where CronJobDetail.Name like 'Audit Check%'];
      for(CronTrigger ctJob : jobsToAbort) {
          System.abortJob(ctJob.Id);
      }
  */    
  //executes the Batch Class -- scheduled through Setup--> Apex Jobs    
  LoginAsCheck2 b = new LoginAsCheck2();
  database.executebatch(b);
  }
}