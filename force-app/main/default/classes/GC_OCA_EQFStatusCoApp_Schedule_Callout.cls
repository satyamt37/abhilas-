// Created by Aishwarya for enqueue the jobs .
/*<!--
- @author  Perficient
- @date    05 AUG 2025
- @group 
-
- @description
- This Class is used for US Dual IDV ID Verification
- @log
- =======================================================================================
- Date            Developer                               Description       
- =======================================================================================
- 05 AUG 2025     CAT FI Perficient(Aishwarya Chinchkhede)          Initial Creation 
-->*/
public class GC_OCA_EQFStatusCoApp_Schedule_Callout implements Queueable, Database.AllowsCallouts {

    private Online_Credit_Application__c ocaData;
    private Id ownerId;
    private Boolean doEQFBusinessVerificationCall;

    public GC_OCA_EQFStatusCoApp_Schedule_Callout(Online_Credit_Application__c ocaRecord, Id ownerId, Boolean doEQFBusinessVerificationCall) {
        this.ocaData = ocaRecord; 
        this.ownerId = ownerId;
        this.doEQFBusinessVerificationCall = doEQFBusinessVerificationCall;
    }

    public void execute(QueueableContext context) {
        System.debug('Executing GC_OCA_EQFStatusCoApp_Schedule_Callout Queueable for OCA Id: ' + ocaData.Id);

        String userCountry = GC_Utility.currentUserCountry;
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

        // Business Verification Call
        if (doEQFBusinessVerificationCall != null && doEQFBusinessVerificationCall) {
            List<GC_OCA_Callout_Mapping__mdt> settings = GC_OCA_Utils.getCallOutSettingByScreenName('CatCard', userCountry, 'GC_OCA_EQF_CoappBusiness_Verification');
            if (!settings.isEmpty()) {
                GC_OCA_Utils.invokeBusinessVerificationAsync(ocaData.Id, ownerId, settings[0].Id, 'GC_OCA_EQF_CoappBusiness_Verification');
            }
        }

        // CatCard or Dual Callouts
        if (GC_OCA_Utils.isThisOCAOfCatCardType(ocaData)) {
            if (ocaData.Status__c == GC_OnlineCreditAppController.OCA_STATUS_SUBMITTED) {
                GC_OCA_Utils.performCatCardCalloutAsync(ocaData.Id, true);
                System.debug('CatCard type callout triggered');
            }
        } else if (GC_OCA_Utils.isThisOCAOfDualType(ocaData.RecordTypeId)) {
            if (ocaData.Status__c == GC_OnlineCreditAppController.OCA_STATUS_SUBMITTED) {
                GC_OCA_Utils.performCatCardCalloutAsync(ocaData.Id, true);
                GC_OCA_CoApplicantController.SF2CSService(ocaData.Opportunity__c, ocaData.Id);
                System.debug('Dual type callout and SF2CS triggered');
            }
        } else {
            // Retail fallback
            System.debug('Retail callout via SF2CS');
            GC_OCA_CoApplicantController.SF2CSService(ocaData.Opportunity__c, ocaData.Id);
        }
    }

}