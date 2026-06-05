public class GC_OCA_GBL_FileDocExp {
    public static String uploadFileToDocExpress(blob ufile, String filename, Online_Credit_Application__c OCA, String documentFolder, String documentType){
        String response;
        string DocCountry = GC_OCA_Utils.getLanguageLocale(OCA.OCA_Locale__c);
        HttpRequest req = new HttpRequest();
        HttpResponse res = new HttpResponse();
        Http http = new Http();
        
        req.setMethod('POST');
        req.setTimeout(120000);
      //  system.debug('before callout:'+Limits.getHeapSize());
        String encodedfilename = EncodingUtil.urlEncode(filename, 'UTF-8'); // ALM 2351 - Allow file names with &, <, >, ' - SM    
      //  system.debug('before callout1:'+Limits.getHeapSize());
        String body;
        if(DocCountry == 'MX'){
            String propYear = System.Label.get(null, 'GC_OCA_MX_propYear');
            body = '<SaveDocument><DocumentBytes>'+EncodingUtil.base64Encode(ufile)+'</DocumentBytes><DocTitle>'+filename+'</DocTitle><Country>'+DocCountry+'</Country><Source>'+'CatCard'+'</Source><Folder>'+documentFolder+'</Folder><Properties><Property><Key>'+'OCANumber'+'</Key><Value>'+OCA.Name+'</Value></Property><Property><Key>'+'OCADocumentType'+'</Key><Value>'+documentType+'</Value></Property></Properties></SaveDocument>';
        }
        else{
        	body = '<SaveDocument><DocumentBytes>'+EncodingUtil.base64Encode(ufile)+'</DocumentBytes><DocTitle>'+filename+'</DocTitle><Country>'+DocCountry+'</Country><Source>'+'CatCard'+'</Source><Folder>'+documentFolder+'</Folder><Properties><Property><Key>'+'OCANumber'+'</Key><Value>'+OCA.Name+'</Value></Property><Property><Key>'+'DocumentType'+'</Key><Value>'+documentType+'</Value></Property></Properties></SaveDocument>';
        }
      //  system.debug('heap after body:'+limits.getHeapSize());
        req.setBody(body);
      //  system.debug('after callout:'+Limits.getHeapSize());
        req.setEndpoint('callout:GISDataPower_FPDMiddleware_FN_SaveDocument');
      //  system.debug('Doc Country upload file :'+DocCountry);
      //  system.debug('request = ' + req.getBody());
        res = http.send(req);
      //  system.debug('Response ~~~:' +res.getStatusCode());

    String responseBody = res.getBody(); //  IMPORTANT
 //   System.debug('Response Body: ' + responseBody);

    if (res.getStatusCode() == 200) {
        try {
            XmlDom responseDoc = new XmlDom(responseBody);
            XmlDom.Element[] responseElements = responseDoc.getElementsByTagName('SaveDocumentResponse');
            if (!responseElements.isEmpty()) {
                String responseElementID = responseElements[0].getvalue('Id');
               // System.debug('Parsed DocExpress ID: ' + responseElementID);
                return responseElementID; // Return the DocExpress ID only
            }
        } catch (Exception ex) {
            System.debug('Error parsing XML response: ' + ex.getMessage());
            // Fall through to return the original raw response
        }
    }

    return responseBody; // if status is not 200 or parsing fails
	}
}