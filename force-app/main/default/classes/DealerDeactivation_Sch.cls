global class DealerDeactivation_Sch implements Schedulable {
  global void execute(SchedulableContext sc) {
  DealerDeactivation_Batch b = new DealerDeactivation_Batch();
  database.executebatch(b);
  }
}