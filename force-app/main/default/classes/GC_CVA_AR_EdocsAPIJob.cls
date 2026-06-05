public class GC_CVA_AR_EdocsAPIJob implements Queueable, Database.AllowsCallouts {
    
    private Opportunity currOppty;
    public String pdfBase64 { get; private set; }
    
    public GC_CVA_AR_EdocsAPIJob(Opportunity currentOpportunity) {
        this.currOppty = currentOpportunity;
    }
    
    public void execute(QueueableContext context) {
        generateEDoc();
    }
    
    public void generateEDoc() {
        String contractTypeValues = 'Auto Quote,Auto Quote-New,Auto Quote-Used';
        List<String> contractTypes = contractTypeValues.split(',');
        if(contractTypes.contains(this.currOppty.CVA_Contract_Type__c)) {
            generatePdf();
        }
    }
    
    public void generatePdf() {
        String id = this.currOppty.Id; // set the id
        String type = 'CVA_Auto_Renewal_Letter'; // set the typE
        String result = '';
        if(id!=null ){
            String quoteLetterName = GC_CVA_Utilities.getSetting('Setting', 'CVA_Auto_Renewal_Letter', null);
            
            Id oppId = [SELECT Id FROM Opportunity WHERE Id = :id WITH USER_MODE].Id;
            Letter_Reference_Table__mdt ref1 = [
                SELECT Id, MasterLabel, DeveloperName, Class__c, Letter_Code__c, Country_Code__c, Company_Code__c,
                Letter_Description__c, Manual_Fields__c
                FROM Letter_Reference_Table__mdt WHERE MasterLabel = :quoteLetterName 
                WITH USER_MODE LIMIT 1
            ];
            List<QuoteLineItem> QItemswraper = new List<QuoteLineItem>();
            try{
                GC_Utility.DetailedResponse response = GenerateOppController.generateOpportunityLetter(quoteLetterName, oppId, null, QItemswraper, ref1);
                Opportunity opptoUpdate = new Opportunity();
                GC_CVA_Utilities.SecureSave ssv = new GC_CVA_Utilities.SecureSave(System.AccessLevel.USER_MODE);
                opptoUpdate.id= oppId;
                if(response.isSUccess)
                {
                    result = response.message;
                    opptoUpdate.Renewal_Batch_Status__c = 'DocuSign Failed';
                    opptoUpdate.Renewal_Integration_Error__c = '';
                }
                else{
                    result = response.message;
                    opptoUpdate.id= oppId;
                    opptoUpdate.Renewal_Batch_Status__c = 'Docs Failed';
                    opptoUpdate.Renewal_Integration_Error__c = result;
                }
                try{
                    ssv.doUpdate(opptoUpdate);
                }catch(Exception e){
                    System.debug( e+ 'Batch Status update failed on opportunity  ' +opptoUpdate);
                }
            } catch(Exception e){
                System.debug(e.getLineNumber());
                System.debug(e.getMessage());
            }
            if(result !=''){
                ContentDocument cd = [SELECT Id, LatestPublishedVersion.VersionData FROM ContentDocument WHERE Id = :result];
                pdfBase64 = EncodingUtil.base64Encode(cd.LatestPublishedVersion.VersionData);
                EventBus.publish (new GC_CVA_CalloutResult__e(Status__c = 'Success', Type__c = type, Record_Id__c = id, Message__c = result));
                System.enqueueJob(new GC_CVA_AR_DocusignAPIJob(currOppty));
            }
        }
    }     
}