public with sharing class GC_OCA_Schedule_docusign_Callout  implements Queueable, Database.AllowsCallouts{
    Online_Credit_Application__c ocaData ;
    private GC_OCALandingController.downloadedDocWrapper docWrap;

    public GC_OCA_Schedule_docusign_Callout(Online_Credit_Application__c ocaRecord,GC_OCALandingController.downloadedDocWrapper docWrap) {
        this.ocaData = ocaRecord;
        this.docWrap = docWrap;
    }
   
    public void execute(QueueableContext context) {
        System.debug('queue execution.');
        GC_OCA_Utils.performDocuSignCallout(ocaData,docWrap);
    }
      
       
        
}