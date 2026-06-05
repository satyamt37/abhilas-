/*
- @author  CAT FI 
- @date    24 JUNE 2024
- @group 
-
- @description
- This class is used for POS Transaction receipt vfpage  
- @log
- =======================================================================================
- Date            Developer                               Description       
- =======================================================================================
- 24 JUNE 2024     CAT FI (Shankar)          Initial Creation 
*/

public with sharing class GC_POS_TransactionReceiptController {
    public String pdfBase64 { get; private set; }
    
    
    // fetch the document from the id
    public void generatePdf() {
        String docId = System.currentPageReference().getParameters().get('id'); // set the id
        system.debug('***docId**'+docId);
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