public  class GC_OCA_ScheduleSubmitCallout  implements Queueable, Database.AllowsCallouts{

    String ocaId;
    public GC_OCA_ScheduleSubmitCallout (string recId){
      this.ocaId = recId;
    }

    public void execute(QueueableContext context) {
        System.debug('queue execution.');
        GC_OCA_Utils.performCatCardBlazeCallout(ocaId);
    }
}