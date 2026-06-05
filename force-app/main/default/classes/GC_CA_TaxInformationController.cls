/**
 * This calss is called from GC_CA_TaxInformation VF page
 */ 
public with sharing class GC_CA_TaxInformationController {
    public String pdfBase64 { get; private set; }
    //46044 - Fix for showing Tax Information in Mobile
    public Boolean isMobile { get; set; }
 
    
    // fetch the document from the id
    public void generatePdf() {
        String docId = System.currentPageReference().getParameters().get('id'); // set the id
        system.debug('***docId**'+docId);
        //46044 - Fix for showing Tax Information in Mobile
        isMobile = GP_Utility.detectDevice();
        system.debug('***isMobile**'+isMobile);
        if(docId !=null ){
            list<Document> lstDoc = [SELECT Id, Body FROM Document WHERE Id =: docId with user_mode];
            system.debug('**lstDoc**'+lstDoc); 
            if(!lstDoc.isEmpty()){
               pdfBase64 = EncodingUtil.base64Encode(lstDoc[0].Body); 
            }else{
                pdfBase64 = 'error';
            }
            system.debug('**cd**'+pdfBase64);  
        }
    }
}