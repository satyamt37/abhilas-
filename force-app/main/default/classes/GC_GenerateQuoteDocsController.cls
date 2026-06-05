public with sharing class GC_GenerateQuoteDocsController {
    public String requestPremium { get; set; }
    public Date quoteDelivered { get; set; }
    public String errorMessage { get; set; }
    public String recordMessage { get; set; }
    
    public GC_GenerateQuoteDocsController() {
        String reqId = System.currentPageReference().getParameters().get('id');
        if (reqId != null) {
            Request__c reqRecord = [SELECT Id, Insurance_Premium__c, Quote_Delivered__c FROM Request__c WHERE Id = :reqId with user_mode];
            if (reqRecord != null && reqRecord.Insurance_Premium__c != null) {
                requestPremium = String.valueOf(reqRecord.Insurance_Premium__c); 
            } 
            if (reqRecord != null && reqRecord.Quote_Delivered__c != null) {
                quoteDelivered = reqRecord.Quote_Delivered__c;
                errorMessage = 'Quote Docs have been sent via Docusign';
            }
            if (String.isEmpty(requestPremium)) {
                errorMessage = 'Premium field must be populated to generate the Quote Docs';
            }
        }
    }
    
    public void generateQuoteDocs() {
        if (!String.isEmpty(requestPremium) && quoteDelivered == null) {
            //TODO: Add logic to generate docs
            try {
                recordMessage = 'Quote Docs successfully generated';
            } catch (Exception ex) {
                errorMessage = 'An error has occurred, please try again or contact your support representative';
            }
        } else {
            //TODO: Add logic if needed
        }
  }

    @AuraEnabled
    public static void generateDocs(String recordId) {
        try {
            //TODO: Add logic to generate docs
            System.debug('Generating docs for record==> ' + recordId);
        } catch (Exception e) {
            throw new AuraHandledException('Error when trying to generate the docs: ' + e.getMessage());
        }
    }

}