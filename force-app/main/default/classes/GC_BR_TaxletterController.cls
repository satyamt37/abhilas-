public with sharing class GC_BR_TaxletterController {
    public String pdfurl {
    get;
    set;
    }
@AuraEnabled
    static public Contract_c__c getContract(Id contractId) {
        contractId = String.escapeSingleQuotes(contractId);
        Contract_c__c contract;
        try {
            list<sObject> contractAccess = AccessControllUtil.AccessCheck(contractId);
            if(contractAccess.size() == 0){
                    throw new AuraHandledException(System.Label.GC_Insufficient_access);
            }
        contract = GC_Utility.getContract(contractId);
        return contract;
        } catch (Exception e) {
            system.debug('exception is: ' + e + ' Trace: ' + e.getStackTraceString());
            return null;
          }
    }
    public PageReference getBRtaxletter(){
        PageReference PageRef;
        try{
                
                if(GC_utility.isSandbox){
                PageRef = new PageReference('/mycatfinancial/s/exception');    
                } else{
                    PageRef = new PageReference('/s/exception');
                }
                Id contractId = ApexPages.currentPage().getParameters().get('contractId');
                //string contractNum = [SELECT Id, Name FROM Contract_c__c where Id =:  contractId][0].Name;
                Contract_c__c contractRecord = [SELECT Id, Name, CCAN__c
                FROM Contract_c__c
                WHERE Id = :contractId WITH USER_MODE];
                string contractCCAN = contractRecord.CCAN__c;

                User currentUser = [select Name, FirstName, LastName, Portal_Country__c from user where id=:userInfo.getUserId() WITH USER_MODE];
                String firstName = currentUser.FirstName != null ? currentUser.FirstName.replaceAll('\\s+', '_') : '';
                String lastName = currentUser.LastName != null ? currentUser.LastName.replaceAll('\\s+', '_') : '';
                String fullName = 'MCF_' + firstName + '_' + lastName;
            
                Long timestamp = DateTime.now().getTime();
                String timestampStr = String.valueOf(timestamp);
               
                String payload;
                String docId;
                

                 prepareRequest calloutReq = new prepareRequest();
                 calloutReq.TransactionId = timestampStr;
                 calloutReq.User = fullName;
                 calloutReq.Cnpj_Cpf = contractCCAN;
                
                 payload = JSON.Serialize(calloutReq);
                 system.debug('Request body----->'+payload);
                
                String endpoint = 'callout:GISDataPower_FPDMiddleware_Brazil_TaxLetter';
                Http http = new Http();
                HttpRequest req = new HttpRequest();
                req.setEndpoint(endpoint);
                req.setMethod('POST');
                req.setTimeout(120000);
                req.setHeader('Content-Type', 'application/json');
                req.setBody(payload);

                HttpResponse res = http.send(req);
                system.debug('Response callout----->'+res);
                TaxLetterResponse responseWrap = new TaxLetterResponse();
                responseWrap =   parseResponse(string.valueof(res.getBody()));
                if( res.getStatusCode() == 200 && responseWrap.AuditLetter != '' && responseWrap.status.severity == 'INFO'){
                    return saveAttachment(responseWrap.AuditLetter);
                }
                else{
                return PageRef;
             }
            }
            catch(System.Exception ex) {
                return PageRef;
            }       
    }   
    public static TaxLetterResponse parseResponse(String json){
        return (TaxLetterResponse) System.JSON.deserialize(json, TaxLetterResponse.class);
    }
    public class PrepareRequest{
        public string TransactionId;
        public string  User;
        public string Cnpj_Cpf;
        
    }
    public class TaxLetterResponse{
        public string TransactionId;
        public string AuditLetter;
        public Status status;
    }
     public class Status{
        public string statusCode;
        public string message;
        public string severity;
    }
    
    public PageReference saveAttachment(string doc)
    {
       
        Blob data = EncodingUtil.base64Decode(doc);
        string fileName = 'Taxletter' + date.today()+'.pdf'; 
        
        Document fileDoc = null;
        fileDoc = new Document();
        fileDoc.name = fileName;
        fileDoc.body = data;
        fileDoc.folderId = UserInfo.getUserId();
        fileDoc.ContentType = 'application/pdf';
        // Using SYSTEM MODE to upsert the documents since profiles dont have delete access on Document object and we are pulling the docs using USER_MODE
        Database.upsert(fileDoc, System.AccessLevel.SYSTEM_MODE);  
        PageReference docURL = null;
        if (fileDoc != null){
            docURL =  new PageReference('/servlet/servlet.FileDownload?file=' + fileDoc.id + '&type=taxletter_pdf');
            return docURL;
        }
        else
          return null;           
    }
    @AuraEnabled
    public static string getPathPrefix() {
        String sitePrefix = Site.getPathPrefix();
        System.debug('sitePrefix: '+sitePrefix);
        return sitePrefix;
    }
    
}