/*<!--
- @author  CAT FI Perficient
- @date    29 JULY 2025
- @group 
-
- @description
- This is used in the Customer portal side bar and the Account details screen to get and update the modal interactions for the logged in user's Contact
- @log
- =======================================================================================
- Date            Developer                               Description       
- =======================================================================================
- 29 JULY 2025    CAT FI Perficient(Clay Phillips)        Initial Creation 
-->*/

public with sharing class GC_CA_ModalInteractionsController extends GC_CA_DomainLayer{

    @AuraEnabled
    public static Contact getStoredModalInteractions(){
        Contact portalContact;
        User loggedInUser = GC_Utility.currentUser;
        Boolean enableNewFeatureModals = getCountryConfig(loggedInUser.Portal_Country__c);
        if(enableNewFeatureModals == false){
            return null; //return a null contact if the modals shouldn't be enabled
        }

        String contactId = loggedInUser.ContactId;
        try {
            List<Contact> contacts = [SELECT Id, New_Feature_Modal_Interactions__c FROM Contact WHERE Id = :contactId WITH USER_MODE];
            if(contacts != null && contacts.size() > 0){
                portalContact = contacts[0];
            }
        } catch (Exception e) {
            logError(e, 'GC_CA_ModalInteractionsController.getStoredModalInteractions()', '');
        }

        return portalContact;
    }

    @AuraEnabled
    public static String captureModalInteraction(String modalAPIName, String modalInteraction) {
        System.debug('***modalAPIName: ' + modalAPIName + ' ***modalInteraction: ' + modalInteraction);
        String returnMessage;
        Contact portalContact = getStoredModalInteractions();
        if(portalContact != null){
            String modalInteractions = portalContact.New_Feature_Modal_Interactions__c;
            if(String.isNotBlank(modalInteractions)){
                modalInteractions += ';'; //Adds a semi colon to the end of the multi-select list string since values are separated by ';' in SF
            } else{
                modalInteractions = ''; //ensures modalInteractions isn't null so we can use += on it below
            }
            if(modalAPIName == 'viewFullAccountNumbersInfo'){
                if(modalInteraction == 'learnMore'){
                    modalInteractions += 'View Full Account Numbers Info Modal: Clicked Learn More';
                } else{
                    modalInteractions += 'View Full Account Numbers Info Modal: Clicked Close';
                }
            } else if(modalAPIName == 'viewFullAccountNumbers'){
                modalInteractions += 'View Full Account Numbers Modal: Clicked Close';
            }

            portalContact.New_Feature_Modal_Interactions__c = modalInteractions;
            System.debug('portalContact.New_Feature_Modal_Interactions__c: ' + portalContact.New_Feature_Modal_Interactions__c);
            returnMessage = new UpdateContact().updateContact(portalContact);
        }

        return returnMessage;
    }

    private static Boolean getCountryConfig(String portalCountry){
        Boolean enableNewFeatureModals = false;
        try {
            List<TA_Country__c> countries = [SELECT Id,
                                                    Enable_New_Feature_Modals__c
                                                FROM TA_Country__c
                                                WHERE Country_Code__c = :portalCountry
                                                WITH USER_MODE];

            if(countries != null && !countries.isEmpty()){
                enableNewFeatureModals = countries[0].Enable_New_Feature_Modals__c;
            }
        } catch (Exception e) {
            logError(e, 'GC_CA_ModalInteractionsController.getCountryConfig()', '');
        }
        return enableNewFeatureModals;
    }

    private without sharing class UpdateContact{
        private String updateContact(Contact portalContact){
            String returnMessage;
            try {
                update as system portalContact; //Need to use system mode since a portal contact can't update its own Contact record
                returnMessage = 'Success!';
            } catch (Exception e) {
                logError(e, 'GC_CA_ModalInteractionsController.updateContact()', '');
                returnMessage = e.getMessage();
            }

            return returnMessage;
        }
    }
}