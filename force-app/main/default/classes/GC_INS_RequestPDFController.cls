public with sharing class GC_INS_RequestPDFController {
    public String pdfBase64 { get; private set; }
    public void generatePdf() {
        String docId = System.currentPageReference().getParameters().get('id'); // set the id
        docId = string.escapeSingleQuotes(docId);
        List<ContentVersion> cd;
        if (docId != null) {
            cd = [select id,VersionData from ContentVersion where ContentDocumentId = :docId 
                and title ='InsuranceRequest' WITH USER_MODE ];
        }
        if (cd != null && !cd.isEmpty()) {
            pdfBase64 = EncodingUtil.base64Encode(cd[0].VersionData);
        } else {
            pdfBase64 = 'error';
        }
    }
}