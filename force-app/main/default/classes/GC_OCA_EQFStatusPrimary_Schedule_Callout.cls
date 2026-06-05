public class GC_OCA_EQFStatusPrimary_Schedule_Callout implements Queueable, Database.AllowsCallouts {
	
    private Online_Credit_Application__c ocaData;
    private Id ownerId;

    public GC_OCA_EQFStatusPrimary_Schedule_Callout(Online_Credit_Application__c ocaRecord,Id ownerId) {
        this.ocaData = ocaRecord; 
        this.ownerId = ownerId;
    }
        public void execute(QueueableContext context) {
           //Added below if condition as part of TASK 76621 -START
            Online_Credit_Application_Owner__c updatedOwner = [
            SELECT Id, Document_Verification_Trust_Status__c, ID_Check_Complete__c
            FROM Online_Credit_Application_Owner__c
            WHERE Id = :ownerId WITH USER_MODE
            LIMIT 1
        ];
        System.debug('Updated Doc Verification Trust Status: ' + updatedOwner.Document_Verification_Trust_Status__c);
		if (String.isBlank(updatedOwner.Document_Verification_Trust_Status__c) 
            || updatedOwner.Document_Verification_Trust_Status__c == 'N') {
            
            updatedOwner.ID_Check_Complete__c = 'No';
            //update updatedOwner;
                Database.update(updatedOwner, false, System.AccessLevel.SYSTEM_MODE);
        }
            System.debug('Updated updatedOwner.ID_Check_Complete__c: ' + updatedOwner.ID_Check_Complete__c);
		
          //Added below if condition as part of TASK 76621 -END  
        System.debug('Executing GC_OCA_EQFStatusCoApp_Schedule_Callout Queueable for OCA Id: ' + ocaData.Id);
		  if(GC_OCA_Utils.isThisOCAOfCatCardType(ocaData)&& ocaData.OCA_Locale__c != 'en_AU'){ 
                // System.debug('Callout for catCard:isThisOCAOfCatCardType');
                if(GC_OCA_Utils.isThisOCASubmitted((ocaData))){
                    // System.debug('Callout for catCard:isThisOCASubmitted');
                    GC_OCA_Utils.performCatCardCalloutAsync(ocaData.id, true);
                    
                }
            }
            else if(GC_OCA_Utils.isThisOCAOfDualType(ocaData.RecordTypeId) && ocaData.OCA_Locale__c != 'en_AU'){
                if(GC_OCA_Utils.isThisOCASubmitted((ocaData))){
                    //System.debug('Callout for Dual:');
                    GC_OCA_Utils.performCatCardCalloutAsync(ocaData.id, true);
                    GC_OCA_ApplicantInformationController.SF2CSService(ocaData.Opportunity__c, ocaData.id);
                }
            }
            else if(ocaData.OCA_Locale__c != 'en_AU'){
                //System.debug('Callout for Retail:');
                GC_OCA_ApplicantInformationController.SF2CSService(ocaData.Opportunity__c, ocaData.id);
            }
    }
}