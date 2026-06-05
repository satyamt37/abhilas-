public class GC_OCA_Schedule_Callout implements Queueable, Database.AllowsCallouts{
    
    Online_Credit_Application__c ocaData ;
    List<Online_Credit_Application_Owner__c> newOwnerList;
    public GC_OCA_Schedule_Callout (Online_Credit_Application__c ocaRecord, List<Online_Credit_Application_Owner__c> newOwnerList){
        this.ocaData = ocaRecord;
        this.newOwnerList = newOwnerList;
        System.debug('queue constructor.');
    }

    public void execute(QueueableContext context) {
        System.debug('queue execution.');
        GC_OCA_Utils.performCatCardCallout(ocaData, newOwnerList);
    }
}