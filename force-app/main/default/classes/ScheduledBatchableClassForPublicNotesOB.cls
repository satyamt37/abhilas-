//Scheduler class for CreatePublicNotesFromOpenBillables ALM 3451
global class ScheduledBatchableClassForPublicNotesOB implements Schedulable {
   global void execute(SchedulableContext sc) {
      CreatePublicNotesFromOpenBillables b = new CreatePublicNotesFromOpenBillables(); 
      database.executebatch(b);
   } 
}