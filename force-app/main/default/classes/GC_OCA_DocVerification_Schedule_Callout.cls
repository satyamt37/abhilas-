public class GC_OCA_DocVerification_Schedule_Callout implements Queueable {

	private Online_Credit_Application__c ocaData;
   // private Id ocaId;
    private Online_Credit_Application_Owner__c ownerData;
    private Id settingsId;
    private Boolean doEQFBusinessVerificationCall;

   // public GC_OCA_DocVerification_Schedule_Callout(Online_Credit_Application__c ocaRecord, Online_Credit_Application_Owner__c ownerRecord, Id settingsId) {
      public GC_OCA_DocVerification_Schedule_Callout(Online_Credit_Application__c ocaRecord, Online_Credit_Application_Owner__c ownerRecord, Id settingsId, Boolean doEQFBusinessVerificationCall) {
       
        //this.ocaId = ocaId;
        this.ocaData = ocaRecord;
        this.ownerData = ownerRecord;
        this.settingsId = settingsId;
         this.doEQFBusinessVerificationCall = doEQFBusinessVerificationCall;
    }

    public void execute(QueueableContext context) {
        // Fetch the most recent owner record so we have the latest values
        Online_Credit_Application_Owner__c updatedOwner = [
            SELECT Id, Liveness_Status_Ref_Transaction_Id__c,Document_Verification_Trust_Status__c, ID_Check_Complete__c,
            Is_Primary__c
            FROM Online_Credit_Application_Owner__c
            WHERE Id = :ownerData.Id
            LIMIT 1
        ];// WITH USER_MODE will not be feasible when we call this for coapplicant
        
        System.debug('Updated Owner for Doc Verification: ' + updatedOwner);

        // First trigger Doc Verification Status callout
        GC_OCA_Utils.invokeDocVerificationStatusAsync(
            ocaData.Id,
            settingsId,
            updatedOwner.Id,
            updatedOwner.Liveness_Status_Ref_Transaction_Id__c,
            true
        );
        if(updatedOwner.Is_Primary__c ){
          // Then enqueue EQF Status check so it runs after this one
        	System.enqueueJob(
            new GC_OCA_EQFStatusPrimary_Schedule_Callout(ocaData, updatedOwner.Id)//PRIMARY USER
        );  
        }else{
            System.enqueueJob(
                new GC_OCA_EQFStatusCoApp_Schedule_Callout(ocaData, updatedOwner.Id,doEQFBusinessVerificationCall)//COAPP
            );
        }
        
    }
}