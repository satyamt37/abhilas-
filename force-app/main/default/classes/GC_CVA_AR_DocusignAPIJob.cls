/*****************************************************************
* Created Date : 09/17/2024
* Class Name : GC_CVA_AR_DocusignAPIJob
* Version : v1.0
* Description : Final step of the CVA Auto Renewal batch job. Sends contract and payment instructions to the customer via DocuSign integration 
******************************************************************/
public with sharing class GC_CVA_AR_DocusignAPIJob implements Queueable, Database.AllowsCallouts {
    private Opportunity oppRecord;
    private String envelope;

    public GC_CVA_AR_DocusignAPIJob(Opportunity opprec)
    {
        this.oppRecord = opprec;
        this.envelope = 'CVA_Contract_Renewal';
        //this.isSandBox = [SELECT IsSandbox FROM Organization LIMIT 1].isSandbox;
    }
    
    public void execute(QueueableContext context) {
        GC_CVA_Utilities.SecureSave ssv = new GC_CVA_Utilities.SecureSave();
        Opportunity oppToUpdate = new Opportunity();
        oppToUpdate.Id = oppRecord.Id;
        oppToUpdate.Customer_Docs__c = 'USAUTORENEWLTR';
        oppToUpdate.Renewal_Integration_Error__c = oppRecord.Renewal_Integration_Error__c;
        List<Id> oppId = new List<Id>();
        // verify all info needed is present, if not set the error to missing info
        if(String.isBlank(oppRecord.CVA_Contact_Email__c) || String.isBlank(oppRecord.CVA_Contact_First_Name__c) || String.isBlank(oppRecord.CVA_Contact_Last_Name__c) || String.isBlank(oppRecord.CVA_Contact_Mobile__c)) {
            oppToUpdate.Renewal_Batch_Status__c = 'DocuSign Failed';
            oppToUpdate.Renewal_Integration_Error__c = 'Missing Contact Data';
            oppId.add(oppToUpdate.Id);
            GC_CVA_AlertCFASOnMissingContactInfo.createCaseToCFASForMissingContactInfo(oppId);
        }
        else
        {
            oppToUpdate.Renewal_Integration_Error__c = '';
            oppId.add(oppToUpdate.Id);
        }
        try {
            System.debug('Opp: ' + JSON.serializePretty(oppToUpdate));
            ssv.doUpdate(oppToUpdate);
        } catch (Exception e) {
            System.debug('Batch Status update failed on opportunity ' + oppRecord.Id);
            System.debug(e.getMessage());
        }

        //only attempt sending DocuSign if contact info is present
        if(oppToUpdate.Renewal_Integration_Error__c != 'Missing Contact Data') {
            String result = '';
            try {
                System.enqueueJob(new GC_CVA_Docusign_Scheduler(oppRecord.Id, envelope));
            } catch(Exception e){
                oppToUpdate.Renewal_Batch_Status__c = 'DocuSign Failed';
                oppToUpdate.Renewal_Integration_Error__c = 'Docusign callout failed';
                ssv.doUpdate(oppToUpdate);
            }
        }
    }
}