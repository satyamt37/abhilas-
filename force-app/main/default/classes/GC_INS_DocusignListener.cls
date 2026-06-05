/**
 * @author Perficient Inc.
 * @date 4/10/2025
 * @description Rest Resource for the DocuSign to update Salesforce Insurance Requests after the customer has signed documents
 */

@RestResource(urlMapping='/docusignlistener/gcINS')
global with sharing class GC_INS_DocusignListener {
    @HttpPost
    global static void updateRequest() {
        Request__c reqToUpdate = new Request__c();

        GC_INS_DocuSignWrapper docuSign = (GC_INS_DocuSignWrapper) System.JSON.deserialize(RestContext.request.requestBody.toString(), GC_INS_DocuSignWrapper.class);
        for(GC_INS_DocuSignWrapper.textCustomFields cf : docuSign.data.envelopeSummary.customFields.textCustomFields){
            if(cf.name == 'ReqId') {
                reqToUpdate.Id = cf.value;
            }
        }

        if(docuSign.event == 'envelope-sent') {
            reqToUpdate.Request_Status__c = 'Quote Delivered';
            reqToUpdate.Quote_Delivered__c = Date.today();
        } else if(docuSign.event == 'recipient-declined') {
            reqToUpdate.Request_Status__c = 'Customer Declined';
            reqToUpdate.Customer_Declined__c = Date.today();
        } else if(docuSign.event == 'recipient-completed') {
            reqToUpdate.Request_Status__c = 'Customer Signed';
            reqToUpdate.Customer_Signed__c = Date.today();

            GC_INS_DocusignWrapper.radioGroupTabs rgtPaymentMethod = new GC_INS_DocusignWrapper.radioGroupTabs();
            GC_INS_DocusignWrapper.radioGroupTabs rgtDisposition = new GC_INS_DocusignWrapper.radioGroupTabs();
            
            for(GC_INS_DocusignWrapper.radioGroupTabs radioGroup : docuSign.data.envelopeSummary.recipients.signers[0].tabs.radioGroupTabs) {
                if(radioGroup.groupName == 'paymentMethod') {
                    rgtPaymentMethod = radioGroup;
                }else if(radioGroup.groupName == 'disposition'){
                    rgtDisposition = radioGroup;
                    for(GC_INS_DocusignWrapper.radios radio : rgtDisposition.radios) {
                        if(radio.selected == 'true'){
                            if(radio.value == 'ContactMoreInfo'){
                                reqToUpdate.More_Information_Needed__c = Date.today();
                                reqToUpdate.Request_Status__c = 'Customer Requested Info';
                                reqToUpdate.Customer_Signed__c = null;
                                }else if(radio.value == 'PaymentDeclined') {
                                reqToUpdate.Request_Status__c = 'Customer Declined';
                                reqToUpdate.Customer_Signed__c = null;
                                reqToUpdate.Customer_Declined__c = Date.today();
                            }
                        }
                    }
                    
                }
            }
            
            for(GC_INS_DocusignWrapper.radios radio : rgtPaymentMethod.radios) {
            system.debug('radio ::'+radio );
                if(radio.selected == 'true') {
                system.debug('Entering Loop');
                    if(radio.value == 'CustomerPayByAccount') { 
                        reqToUpdate.Payment_Method__c = 'ACH';
                    } else if(radio.value == 'paybyCreditCard') {
                        reqToUpdate.Payment_Method__c = 'Credit Card';
                    } else if(radio.value == 'CustomerPayByCheck') { 
                        reqToUpdate.Payment_Method__c = 'Check';
                    } else if(radio.value == 'paybyCatCard') {
                        reqToUpdate.Payment_Method__c = 'Cat Card';
                    } else if(radio.value == 'paybyAccountName') {
                        reqToUpdate.Payment_Method__c = 'ACH';
                    }
                }
            }
        } else if(docuSign.event == 'recipient-autoresponded') {
        if(reqToUpdate.Id != null) {
                createAutorespondCase(reqToUpdate.Id);
            }
        }
        if(reqToUpdate.Id != null) {
            GC_CVA_Utilities.SecureSave ssv = new GC_CVA_Utilities.SecureSave(System.AccessLevel.USER_MODE);
            ssv.doUpdate(reqToUpdate);
        }
    }

    private static void createAutorespondCase(Id requestId) {
        GC_CVA_Utilities.SecureSave ssv = new GC_CVA_Utilities.SecureSave(System.AccessLevel.USER_MODE); 
        Id recordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Origination').getRecordTypeId();
        Id queueId = [SELECT Id FROM Group WHERE DeveloperName = 'Direct_CE_Insurance' AND Type = 'Queue' WITH USER_MODE LIMIT 1].Id;
        Request__c request = [SELECT Id, Account__c, Name FROM Request__c WHERE Id = :requestId WITH USER_MODE LIMIT 1];
        Case objCase = new Case();
        objCase.OwnerId = queueId;
        objCase.RecordTypeId = recordTypeId;
        objCase.Type = 'Deal Review';
        objCase.FPD_Division__c = 'CFIS';
        objCase.FPD_Office__c = 'CFIS';
        objCase.Origin = 'Online';
        objCase.Status = 'Open';
        objCase.Country__c = 'US';
        objCase.Subject = 'Direct CE Undeliverable Email - Req#' + request.Name;
        objCase.Priority = 'Medium';
        objCase.Reason = 'New';
        objCase.AccountId = request.Account__c;
        objCase.Description = 'The message was most likely undeliverable due to an unreachable email server, the recipient\'s email box is full, or an incorrect email address.';
        objCase.Request__c = request.Id;
        try{
            //insert objCase;
            insert objCase;
            
        }catch(exception e){
            throw new AuraHandledException(e.getMessage());
        }
        Case existingCase = [Select Id, FPD_Office__c, FPD_Division__c from Case where Id = :objCase.Id WITH USER_MODE LIMIT 1];
        if(existingCase != null){
            existingCase.FPD_Division__c = 'CFIS';
            existingCase.FPD_Office__c = 'CFIS';
        }
        try{
        update existingCase;
        }catch(exception e){
            throw new AuraHandledException(e.getMessage());
        }
    } 
}