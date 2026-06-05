public with sharing class GC_CVA_DocusignPaymentCallout implements Database.AllowsCallouts {

    //Updates the opportunity with the Payment Method if the callout was succesfull
    private static void updateOppPaymentMethod(Id oppId, String payMethod, String renewalOptOut, Boolean hasRenewalOptOut) {
        Opportunity oppToUpdate = new Opportunity();
        oppToUpdate.Id = oppId;
        Boolean regenerateStagingRecords = false;
        if(payMethod == 'Check') {
            oppToUpdate.Payment_Method__c = 'Check by Mail';
        } else if (payMethod == 'ACH') {
            oppToUpdate.Payment_Method__c = 'ACH';
        } else if (payMethod == 'CatCard') {
            oppToUpdate.Payment_Method__c = 'Cat Card';
        } else if (payMethod == 'Credit') {
            oppToUpdate.Payment_Method__c = 'Credit Card';
        } else if (payMethod == 'MoreInfo') {
            oppToUpdate.Customer_Requested_Info__c = Date.today();
            oppToUpdate.Docusign_Envelope_Status__c = 'Complete';
            oppToUpdate.StageName = 'Docs in the Field';
            oppToUpdate.Docusign_Envelope_Complete__c = true;

            List<CVA_EBS_Staging__c> oldStagingObjs = new List<CVA_EBS_Staging__c>();
            oldStagingObjs = [SELECT Id, Opportunity_ID__c FROM CVA_EBS_Staging__c WHERE Opportunity_ID__c = :String.escapeSingleQuotes(oppId) with USER_MODE];
            if(oldStagingObjs.size() > 0) {
                try{
                    Database.delete(oldStagingObjs, false, System.AccessLevel.USER_MODE);
                } catch(DmlException e) {
                    System.debug('Unable to delete old Staging records');
                    System.debug(e);
                }
            }
        }
        if(hasRenewalOptOut){
            if(renewalOptOut.toUpperCase() == 'X'){
                oppToUpdate.Renewal_Opt_Out__c = true;
                regenerateStagingRecords = true;
            } else {
                oppToUpdate.Renewal_Opt_Out__c = false;
            }
        }

        try{
            Database.update(oppToUpdate, System.AccessLevel.USER_MODE);
            if(regenerateStagingRecords){
                GC_CVA_CreateStagingObjects.createNewStagings(new List<Id>{oppId});
            }
        } catch(Exception e) {
            System.debug('Error updating Opportunity');
            System.debug(e.getMessage());
        }
    }
    
    @InvocableMethod(label='GC_CVA_DocusignPaymentCallout' description='method used to callout to the DocuSign REST API and return the payment method the signer chose on the CVA contract')
    public static void getPaymentMethod(List<Id> dsStatusId) {
        dfsle__EnvelopeStatus__c envStatus = [SELECT Id, dfsle__DocuSignId__c, dfsle__SourceId__c FROM dfsle__EnvelopeStatus__c WHERE Id = :String.escapeSingleQuotes(dsStatusId[0]) WITH USER_MODE];
        String envId = envStatus.dfsle__DocuSignId__c;
        Id oppId = envStatus.dfsle__SourceId__c;
        doPayMethodCallout(envId, oppId);
    }

    @future(callout=true)
    private static void doPayMethodCallout(String envId, Id oppId) {
        Http http = new Http();
        HttpRequest request = new HttpRequest();
        String timeoutString = GC_CVA_Utilities.getSetting('Setting', 'docusign_timeout', 'GC_CVA_DocusignPaymentCallout');
		Integer timeoutValue = (timeoutString!=null) ? Integer.valueOf(timeoutString) : 30000;
        String dsAccountId = GC_CVA_Utilities.getSetting('Setting', 'docusign_account', 'GC_CVA_DocusignPaymentCallout');
        String url = GC_CVA_Utilities.getSetting('Setting', 'docusign_endpoint', 'GC_CVA_DocusignPaymentCallout');
        String endpoint = url + dsAccountId + '/envelopes/' + envId + '/form_data';

        request.setMethod('GET');
        request.setTimeout(timeoutValue);
        request.setEndpoint(endpoint);

        EnvelopeFormDataResponse result = new EnvelopeFormDataResponse();
        try{
            HttpResponse response = http.send(request);
            System.debug('got response? ' + JSON.serializePretty(JSON.deserializeUntyped(response.getBody())));
            
            String jsonStr = response.getBody();  

            Integer resStatusCode = response.getStatusCode();
            System.debug(jsonStr);
            if(resStatusCode != 200){
                if(resStatusCode == 400) {
                    result = (EnvelopeFormDataResponse)JSON.deserialize(jsonStr, EnvelopeFormDataResponse.class);
                } else {
                    result.errorDetails.message = response.getStatus();
                    result.errorDetails.errorCode = String.valueOf(response.getStatusCode());
                }
            }
            if(String.isNotBlank(response.getBody())){
                result = (EnvelopeFormDataResponse)JSON.deserialize(jsonStr, EnvelopeFormDataResponse.class);
            }
        }catch (Exception e){
            System.debug(e.getMessage());
        }

        if(result.errorDetails != null && result.errorDetails.errorCode != null) {
            System.debug('Error retrieving payment method: ' + result.errorDetails.errorCode);
            System.debug(result.errorDetails.message);
        } else {
            String paymentMethod = '';
            String renewalOptOut = '';
            Boolean hasRenewalOptOut = false;
            for(EnvelopeFormDataObject formData : result.formData) {
                if(formData.name == 'PaymentOptionTab') {
                    paymentMethod = formData.value;
                }
                if(formData.name == 'RenewalOptOut'){
                    renewalOptOut = formData.value;
                    hasRenewalOptOut = true;
                }
            }
            updateOppPaymentMethod(oppId, paymentMethod, renewalOptOut, hasRenewalOptOut);
        }
    }

    //Wrappers for the response from the Docusign API
    public inherited sharing class EnvelopeFormDataResponse {
        List<EnvelopeFormDataObject> formData;
        EnvelopePrefillFormData prefillFormData;
        String envelopeId;
        String status;
        String emailSubject;
        String sentDateTime;
        List<EnvelopeRecipientFormData> recipientFormData;
        EnvelopeError errorDetails;
    }

    public inherited sharing class EnvelopeFormDataObject {
        String name;
        String value;
        String originalValue;
    }

    public inherited sharing class EnvelopeRecipientFormData {
        List<EnvelopeFormDataObject> formData;
        String recipientId;
        String name;
        String email;
        String signedTime;
        String deliveredTime;
        String declinedTime;
    }

    public inherited sharing class EnvelopePrefillFormData {
        List<EnvelopeFormDataObject> formData;
        String senderUserId;
        String senderName;
        String senderEmail;
    }

    public inherited sharing class EnvelopeError {
        String errorCode;
        String message;
    }
}