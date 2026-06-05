public with sharing class GC_InvoiceDataController {
    public String pdfurl {
    get;
    set;
  	}
    public static final String InvoicePDF ='InvoicePDF';
    public PageReference generateInvoiceDataPDF() {
        try{
            
            string url = ApexPages.currentPage().getUrl();
            string requestParamUrl=url.substringAfter('?');
            string decodedUrl = EncodingUtil.urlDecode(requestParamUrl, 'UTF-8');
            system.debug('decodedUrl= ' + decodedUrl);
            string invoiceNum;
            string source;
            String transactionId;
            string contractCountry;
            for ( String str : decodedUrl.split( '&' ) ) {
                if(str.contains('invoiceNum=')){
                    invoiceNum = str.substringAfter('=');
                }
                else if(str.contains('source=')){
                    source = str.substringAfter('=');
                }
                else if(str.contains('transactionId=')){
                    transactionId = str.substringAfter('=');
                }
                else if(str.contains('contractCountry=')){
                    contractCountry = str.substringAfter('=');
                }
            }
            // string invoiceNum = EncodingUtil.urlDecode(ApexPages.currentPage().getParameters().get('invoiceNum'), 'UTF-8');
            // string source = EncodingUtil.urlDecode(ApexPages.currentPage().getParameters().get('source'), 'UTF-8');
            // String transactionId =EncodingUtil.urlDecode(ApexPages.currentPage().getParameters().get('transactionId'), 'UTF-8');
            String countryCode=null;
            String letterCode=null;
            String CompanyCode=null;
            String letterDescription=null;
            
            User user = [SELECT LanguageLocaleKey FROM User WHERE Id = :UserInfo.getUserId() WITH SECURITY_ENFORCED];
            
                        
            /*TA_Country__c country = [select Name, Country_Code__c from TA_Country__c where Source_DB__c =: source WITH SECURITY_ENFORCED];*/
            TA_Country__c country = new TA_Country__c();
            if (contractCountry != null) {
                country = GC_Utility.getCountrySettings(contractCountry);
            }
            else{
                country = GC_Utility.getCountrySettings();
            }
            if (country != null && country.Country_Code__c!=null) {
                countryCode=country.Country_Code__c;
              system.debug('countryCode= ' + countryCode);
            }
            
            
            GP_CountrySettings__c countrySetting = GP_CountrySettings__c.getInstance(country.Name);
           if (countrySetting != null && countrySetting.GC_InvoiceLetterCode__c !=null){
           
               for (String lang: countrySetting.GC_InvoiceLetterCode__c.split(';')) {
            if (lang != null) {
              String[] lcode = lang.split('~');
               system.debug('user.LanguageLocaleKey' + user.LanguageLocaleKey );
                if( lcode!=null && lcode.size() == 2)
                {
                if (lcode[0] == user.LanguageLocaleKey){
                    letterCode = lcode[1];}
                else if(lcode[0].containsIgnoreCase(country.GP_Available_Language_Codes__c))
                {letterCode = lcode[1];
                }
                }
                system.debug('letterCode' + letterCode );
            }
            }
          }
           
            
            if (countrySetting != null && countrySetting.GC_InvoiceCompanyCode__c !=null){
                CompanyCode=countrySetting.GC_InvoiceCompanyCode__c;
                letterDescription=countrySetting.GC_InvoiceLetterDescription__c;
            }

             system.debug('countrySetting = ' + countrySetting );
         
            String ebsInstance = [select EBS_Instance__c from EBS_Instance__mdt where DeveloperName =: InvoicePDF WITH SECURITY_ENFORCED].EBS_Instance__c;
            Map<String, Object> paramMapInvoiceReq=new Map<String, Object>{
                            'transactionId'=>transactionId,
                            'companyCode'=>CompanyCode,
                            'letterCode'=>letterCode,
                            'letterDescription'=>letterDescription,
                            'countryCode'=>countryCode,
                            'operatingUnit'=>source,
                            'invoiceNumber'=>invoiceNum,
                            'ebsInstance'=>ebsInstance
                            };  
                   
             system.debug('invoiceReq' + paramMapInvoiceReq);
            GC_Web_GetInvoiceData.WebResponse result = GC_Web_GetInvoiceData.getInvoiceData(paramMapInvoiceReq);
            system.debug('result: ' + result);
                             
            if(result.isSuccess == true && result.resp != null){
                system.debug('@#######'+result.resp.pdfRequest);
                
                String linkToDoc;
                Blob data = EncodingUtil.base64Decode(result.resp.pdfRequest);
                System.debug('data: '+data);              
                string fileName = 'InvoiceData.pdf'; 
                
                list<Document> AttachmentsForDeletion=[select id from Document where folderId =: UserInfo.getUserId() and Name =: fileName WITH SECURITY_ENFORCED limit 1];
                
                delete AttachmentsForDeletion;
                
               
                Document fileDoc = null;
                fileDoc = new Document();
                fileDoc.name = fileName;
                fileDoc.body = data;
                fileDoc.folderId = UserInfo.getUserId();
                fileDoc.ContentType = 'application/pdf';        
                upsert fileDoc;
                
                System.debug('file ID: ' + fileDoc.id);
                pdfurl = '/servlet/servlet.FileDownload?file=' + fileDoc.id + '&type=InvoiceData_pdf';
                
                system.debug('linkToDoc---------------------------------------------'+pdfurl );
            }
            PageReference pr = new PageReference(pdfurl);
            return pr;
        }
        catch(Exception e){
            String errorMsg = e.getMessage();
            throw new AuraHandledException(ErrorMsg);
        }
    }
    //New Method added to return pdfData to CATCentral API
    public class RetailEBSInvoiceResponse {
        public String docName;
        public String docPdf;
        public String errorMessage;
    }
public static RetailEBSInvoiceResponse generateInvoiceDataPDF(Id contractId, String invoiceNumber, String countryCode) {
    RetailEBSInvoiceResponse response = new RetailEBSInvoiceResponse();
    if (contractId == null || String.isBlank(invoiceNumber) ||  String.isBlank(countryCode)) {
            response.errorMessage = 'Invalid input';
            return response;
        }
        Contract_c__c contract = [SELECT Id, source__c, Name FROM Contract_c__c WHERE Id = :contractID Limit 1];

        String transactionId = contract.Name;
        String operatingUnit = contract.source__c;
        String letterCode=null;
        String CompanyCode=null;
        String letterDescription=null;
        
        User user = [SELECT LanguageLocaleKey FROM User WHERE Id = :UserInfo.getUserId() WITH SECURITY_ENFORCED];
        TA_Country__c country = new TA_Country__c();
            if (countryCode != null) {
                country = GC_Utility.getCountrySettings(countryCode);
            }
        GP_CountrySettings__c countrySetting = GP_CountrySettings__c.getInstance(country.Name);
           if (countrySetting != null && countrySetting.GC_InvoiceLetterCode__c !=null){
                for (String lang: countrySetting.GC_InvoiceLetterCode__c.split(';')) {
                    if (lang != null) {
                    String[] lcode = lang.split('~');
                    system.debug('user.LanguageLocaleKey' + user.LanguageLocaleKey );
                    if( lcode!=null && lcode.size() == 2)
                    {
                        if (lcode[0] == user.LanguageLocaleKey){
                            letterCode = lcode[1];}
                        else if(lcode[0].containsIgnoreCase(country.GP_Available_Language_Codes__c)){
                        letterCode = lcode[1];
                        }
                    }
                    system.debug('letterCode' + letterCode );
                    }  
                }
           }  
            if (countrySetting != null && countrySetting.GC_InvoiceCompanyCode__c !=null){
                CompanyCode=countrySetting.GC_InvoiceCompanyCode__c;
                letterDescription=countrySetting.GC_InvoiceLetterDescription__c;
            }
             system.debug('countrySetting = ' + countrySetting );
            String ebsInstance = [select EBS_Instance__c from EBS_Instance__mdt where DeveloperName =: InvoicePDF WITH SECURITY_ENFORCED].EBS_Instance__c;
    try {
        Map<String, Object> paramMapInvoiceReq = new Map<String, Object>{
            'transactionId' => transactionId,
            'companyCode' => CompanyCode,
            'letterCode' => letterCode,
            'letterDescription' => letterDescription,
            'countryCode' => countryCode,
            'operatingUnit' => operatingUnit,
            'invoiceNumber' => invoiceNumber,
            'ebsInstance' => ebsInstance
        };

        GC_Web_GetInvoiceData.WebResponse result = GC_Web_GetInvoiceData.getInvoiceData(paramMapInvoiceReq);
        if (result == null) {
            response.errorMessage = 'Invoice document not available';
            return response;
        }

        if (result.isSuccess == true && result.resp != null) {
            response.docPdf = result.resp.pdfRequest;
            response.docName = result.resp.docName;
        }
    } catch (Exception e) {
        response.errorMessage = e.getMessage();
    }
    return response;
    }
}