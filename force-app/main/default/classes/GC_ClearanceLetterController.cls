/*<!--
- @author  Cedric Caldwell
- @date    24 MAY 2023
- @group 
-
- @description
- This class is used for GC_ClearanceLetter lwc component
- @log
- =======================================================================================
- Date            Developer                               Description       
- =======================================================================================
- 7 June 2023     Cedric Caldwell                 Initial Creation 
-->*/

public with sharing class GC_ClearanceLetterController {
        public String pdfurl {
    get;
    set;
  	}
    
    public static final String CLEARANCE_LETTER ='Clearance_Letter';
    public static final String DOC_TYPE ='PAID_IN_FULL';
    public static final String OBJECT_TYPE ='CONTRACT';
    @AuraEnabled
    static public Contract_c__c getContract(Id contractId) {
        Contract_c__c contract = GC_Utility.getContract(contractId);
        system.debug('Contract is: ' + contract);
        return contract;
    }
     public PageReference generateClearanceLetter() {
    try{
            string contractId = ApexPages.CurrentPage().getParameters().get('contractId');
            Contract_c__c contract = [SELECT name, CCAN__c, Country_Code__c, SOURCE__c, Account__r.CCAN__c,	Booking_Date__c FROM contract_c__c WHERE id =: contractId WITH USER_MODE];
            String ebsInstance = [SELECT EBS_Instance__c FROM EBS_Instance__mdt WHERE DeveloperName =: CLEARANCE_LETTER  WITH USER_MODE].EBS_Instance__c;
            system.debug('ebsInstance is: ' + ebsInstance);
            String countryCode; 
            TA_Country__c country = GC_Utility.getCountrySettings();
            countryCode = country.Country_Code__c;
            if(!String.isBlank(contract.Country_Code__c)){
                countryCode = contract.Country_Code__c;
            }
            String transactionId;
            transactionId = countryCode+'-'+CLEARANCE_LETTER+'-'+contract.name;
            Map<String, Object> paramMapInvoiceReq=new Map<String, Object>{
                            'transactionId'=>transactionId,
                            'contractNumber'=>contract.name,
                            'ebsInstance'=>ebsInstance,
                            'docType'=>DOC_TYPE,
                            'objectType'=>OBJECT_TYPE
                           }; 
            GC_Web_GetClearanceLetter.WebResponse result = GC_Web_GetClearanceLetter.getClearanceLetter(paramMapInvoiceReq);
            system.debug('result: ' + result);
                             
            if(result.isSuccess == true && result.resp != null){
                String linkToDoc;
                Blob data = EncodingUtil.base64Decode(result.resp.pdf);
                System.debug('data: '+data);
                string fileName = '.pdf'; 
                list<Document> AttachmentsForDeletion=[SELECT id FROM Document WHERE folderId =: UserInfo.getUserId() AND Name =: fileName WITH USER_MODE LIMIT 1];
                delete AttachmentsForDeletion;
               
                Document fileDoc = null;
                fileDoc = new Document();
                fileDoc.name = fileName;
                fileDoc.body = data;
                fileDoc.folderId = UserInfo.getUserId();
                fileDoc.ContentType = 'application/pdf';        
                upsert fileDoc;
                
                System.debug('file ID: ' + fileDoc.id);
                pdfurl = '/servlet/servlet.FileDownload?file=' + fileDoc.id + '&type=ClearanceLetter_pdf';
                
                system.debug('linkToDoc---------------------------------------------'+pdfurl );
                return new PageReference(pdfurl);
            }
        else{
            return new PageReference(Site.getPathprefix() + '/s/exception');
        }
            
        }
        catch(Exception e){
            String errorMsg = e.getMessage();
            throw new AuraHandledException(ErrorMsg);
        }
    }
    @AuraEnabled
    public static string getPathPrefix() {
        String sitePrefix = Site.getPathPrefix();
        System.debug('sitePrefix: '+sitePrefix);
        return sitePrefix;
    }
}