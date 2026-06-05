/* This is a controller class for GC_OCAAdditionalOwnerForm Lighting component which is the parent component that 
allows users listed as additional owners on an online credit application review and submit the application. The
users will have opportunity to update their portion of ownership information and a read only view about the overall 
application information.*/
public without sharing class GC_OCAAdditionalOwnerFormController {
    public static final String ACCOUNT_NUMBER_MASKING_STRING = '******';
    public static final integer ACCOUNT_NUMBER_UNMASKED_STRING_LENGTH = 4;

    @AuraEnabled
    public static GC_Credit_App_Setting__mdt getCreditApplicationSetting() {
        return GC_OnlineCreditAppController.getCreditApplicationSetting();
    }

    @AuraEnabled
    public static GC_Credit_App_Ownership_Setting__mdt getOwnershipSetting(Id creditAppSettingId, String businessType) {
        return GC_OnlineCreditAppController.getOwnershipSetting(creditAppSettingId,businessType );
    }
    @AuraEnabled
    public static GC_Credit_App_Sign_Submit_Setting__mdt getSignSubmitSetting() {
        return GC_OnlineCreditAppController.getSignSubmitSetting();
    }
    
    @AuraEnabled
    public static List<GC_OnlineCreditAppController.PicklistOption> getCountryList(){
        return GC_OnlineCreditAppController.getCountryList();
    }

    @AuraEnabled
    public static List<GC_OnlineCreditAppController.PicklistOption> getStateList(){
        return GC_OnlineCreditAppController.getStateList();
    }

    /* A user can update an online credit application using the Additional owner form only when the following 
    conditions are met:
    * 1) user's contact record should be listed as one of the owners in the oca
    * 2) The user should not be the owner of the oca (the person who started the oca)
    * 3) The user has not yet reviewed and signed the credit application
    *
    * The getApplication method returns an error if the above conditions are not met.
    */
    
    /***
    @AuraEnabled
    public static OCAAdditionalOwnerResponseWrapper getApplication(String ocaSFDCId){
        OCAAdditionalOwnerResponseWrapper response = new OCAAdditionalOwnerResponseWrapper();
        User currentUser = GC_Utility.currentUser;
        try{
            if(String.isNotBlank(ocaSFDCId)){
                Online_Credit_Application__c oca = GC_OnlineCreditAppController.getOCAById(ocaSFDCId);
                List<Online_Credit_Application_Owner__c> ocaOwners = GC_OnlineCreditAppController.getOwnerByContactOCAId(ocaSFDCId, currentUser.ContactId);
                List<Online_Credit_Application_Bank_Reference__c> ocaBankReferences = GC_OnlineCreditAppController.getBankReferencesByOCAId(ocaSFDCId);

                if(additionalOwnerCanEditOCA(oca, currentUser.contactId, currentUser.Id, ocaOwners)){
                    response.isSuccess = true;
                    // Commented the method in GC_OCA_DetailController class as well.
                    //GC_OCA_DetailController.maskBankAccountNumbers(ocaBankReferences);
                    
                    response.oca = oca;
                    //update OCA owner name on response
                    populateOCAOwnerName(oca, response);

                    if(!ocaOwners.isEmpty()) {
                        if (currentUser.ContactId == ocaOwners[0].Contact__c && !ocaOwners[0].Signed__c) {
                            response.ownerContactInfo = ocaOwners[0];
                        }
                    }
                }
                else{
                    response.isSuccess = false;
                    response.errorMessage = Label.GC_OCA_Additional_Owner_No_Edit_Allowed_On_OCA_Error_Message;
                }
            }
            else{
                response.isSuccess = false;
                response.errorMessage = Label.GC_OCA_Additional_Owner_Invalid_OCA_Id_Error_Message;
            }
        }
        catch(Exception ex){
            response.isSuccess = false;
            response.errorMessage = ex.getMessage();
        }
        return response;
    }

*****/

  /****
    @AuraEnabled
    public static OCAAdditionalOwnerResponseWrapper submitAdditionalOwnerForm(String ocaSFDCId, Online_Credit_Application_Owner__c ownerOCAInfo){
        OCAAdditionalOwnerResponseWrapper response = new OCAAdditionalOwnerResponseWrapper();

        try{
            ownerOCAInfo.Signed__c = true;
            update ownerOCAInfo;

            String oppid = [Select Opportunity__c from Online_Credit_Application__c where id = :ocaSFDCId 
                            WITH SECURITY_ENFORCED
                           ].Opportunity__c;
            System.debug(oppid  + 'oppid');
            SF2CSService(oppid, ocaSFDCId);

            response.isSuccess = true;
        }
        catch(Exception ex){
            response.isSuccess = false;
            response.errorMessage = ex.getMessage();
        }

        return response;
    } 

    @AuraEnabled
    public static OCAAdditionalOwnerResponseWrapper saveOwnershipInfo(String ocaSFDCId, Online_Credit_Application_Owner__c ownerOCAInfo){
        OCAAdditionalOwnerResponseWrapper response = new OCAAdditionalOwnerResponseWrapper();
        try{
            update ownerOCAInfo;

            // save updated contact information
            if(ownerOCAInfo.Contact__c != null && ownerOCAInfo.Contact__r != null){
                ownerOCAInfo.Contact__r.Id = ownerOCAInfo.Contact__c;
                update ownerOCAInfo.Contact__r;
            }

            return getApplication(ocaSFDCId);
        }
        catch(Exception ex){
            System.debug(ex.getMessage());
            System.debug(ex.getStackTraceString());
            response.isSuccess = false;
            response.errorMessage = ex.getMessage();
        }
        return response;
    }
    
    ***/
 /*   @TestVisible
    private static Boolean additionalOwnerCanEditOCA(Online_Credit_Application__c oca, Id contactId, Id userId, List<Online_Credit_Application_Owner__c> ocaOwners){
        Boolean ownerCanEditOCA = false;

        if(GC_OnlineCreditAppController.OCA_STATUS_WAITING_COAPPLICANTS.equalsIgnoreCase(oca.Status__c) && oca.OwnerId != userId && contactId != null){
            for(Online_Credit_Application_Owner__c ocaOwner : ocaOwners){
                if(contactId == ocaOwner.Contact__c && !ocaOwner.Signed__c){
                    ownerCanEditOCA = true;
                    break;
                }
            }
        }

        return ownerCanEditOCA;
    } */

    /*owner name is populated in a separate query because sending the OCA with the owner name to the lighting component is
    failing when the oca comes back to the server and gets deserialized */
   /* @TestVisible
    private static void populateOCAOwnerName(Online_Credit_Application__c oca, OCAAdditionalOwnerResponseWrapper wrapper){
        try{
            wrapper.ocaOwnerName = [select Owner.Name from Online_Credit_Application__c where Id =: oca.Id 
                                    WITH SECURITY_ENFORCED
                                   ][0].Owner.Name;
        }
        catch(Exception ex){
        }
    }

    @Future(callout=true)
    @TestVisible
    private static void SF2CSService(String oppid, String ocaid){
        //Deserialize the list and cast it to Service__c list.

        String ocastatus = [Select Status__c from Online_Credit_Application__c where Id = :ocaid 
                            WITH SECURITY_ENFORCED
                           ].Status__c;
        system.debug(ocastatus  + 'ocastatus ');
        if(ocastatus == GC_OnlineCreditAppController.OCA_STATUS_SUBMITTED){

            try {
                String webserviceResult = CS_SF2CS_Create.SFtoCSOpp(oppid, 'SFDC_OCA', '');
                system.debug ('service call result = ' + webserviceResult);
            }

            catch (exception e) {
                throw e;    //update the Service__c
            }
        }
    } */

    public class OCAAdditionalOwnerResponseWrapper implements GC_Aattributeable {
        @AuraEnabled
        public Boolean isSuccess {get;set;}

        @AuraEnabled
        public String errorMessage {get;set;}

        @AuraEnabled
        public String ocaOwnerName {get;set;}

        @AuraEnabled
        public Online_Credit_Application__c oca {get;set;}

        @AuraEnabled
        public Online_Credit_Application_Owner__c ownerContactInfo {get;set;}
    }

}