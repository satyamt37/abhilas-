global class GC_CA_Web_PrepaidAccountSchedule implements Schedulable {
    global void execute(SchedulableContext ctx) {
       	GC_CA_Web_PrepaidAccount btch = new GC_CA_Web_PrepaidAccount();
        database.executeBatch(btch,500);
    }
}