global class ExpiringLeases_Sch implements Schedulable{
     global void execute(SchedulableContext sc) {
  ExpiringLeases_Batch b = new ExpiringLeases_Batch();
  database.executebatch(b,20000);
  }

}