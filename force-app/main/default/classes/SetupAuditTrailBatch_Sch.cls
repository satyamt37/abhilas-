global class SetupAuditTrailBatch_Sch implements System.Schedulable{
    
  global void execute(SchedulableContext sc) {
  SetupAuditTrailBatch b = new SetupAuditTrailBatch();
  database.executebatch(b,2000);
  }
}