global class ScheduledBatchableClassForPublicNotes implements Schedulable {
   global void execute(SchedulableContext sc) {
      CreatePublicNotesFromRelatedReciepts b = new CreatePublicNotesFromRelatedReciepts(); 
      database.executebatch(b);
   }
}