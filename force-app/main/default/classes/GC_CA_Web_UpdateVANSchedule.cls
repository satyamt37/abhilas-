global class GC_CA_Web_UpdateVANSchedule  implements Schedulable{
global void execute(SchedulableContext ctx) {
       	GC_CA_Web_UpdateVAN btch = new GC_CA_Web_UpdateVAN();
        database.executeBatch(btch,500);
    }
}