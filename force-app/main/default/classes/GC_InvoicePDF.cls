public with sharing class GC_InvoicePDF {
    public GC_InvoicePDF() {        
    }

    private static List<GP_hovIntegration.hovDocument> getInvoices(Id cId) {
        
        List<GP_hovIntegration.hovDocument> invoiceList = new List<GP_hovIntegration.hovDocument>();
        Contract_c__c contract = [select name, source__c, HOV_Invoices__c, Profit_Center_Code__c, Account__r.name, Account__r.Id, currencyIsoCode from contract_c__c where id =: cId WITH USER_MODE];
        User u = [select Country__c from user where id = :UserInfo.getUserId() WITH USER_MODE];
        string profitcentercode = String.isNotBlank(contract.Profit_Center_Code__c) ? contract.Profit_Center_Code__c.substring(0,4) : contract.Profit_Center_Code__c;
		string SourceDatabase = contract.source__c;
        Account acc = [select id, name, CCAN__c from account where id =: contract.Account__r.id WITH USER_MODE];
        String customerNumber = acc.CCAN__c;


        GP_hovIntegration HI =  new GP_hovIntegration();
        string SourceCountry = u.Country__c;
        try {
            if (contract.source__c.startswith('CA'))
            {
                SourceCountry = 'CANADA';
            }
            
            invoiceList = HI.getInvoices(contract.name, customerNumber,SourceCountry, profitcentercode, SourceDatabase );
            return invoiceList;           
        }
        catch (System.CalloutException coe){
            string error = 'Summary constructor: '+ coe.getMessage() + ' Trace: ' + coe.getStackTraceString();
            system.debug('Error: ' + error);
            GP_Utility.sendEmail(error); 
            throw coe;
        }       
        
    }
    
    public PageReference getPDFLightning(){
        boolean isOffSystem = ApexPages.currentPage().getParameters().get('isOffSystem') == 'true' ? true : false;
        PageReference PageRef = null;
        if(GC_utility.isSandbox){
            PageRef = new PageReference('/mycatfinancial/s/exception');    
        } else{
            PageRef = new PageReference('/s/exception');
        }
        
        if(!isOffSystem) {
            try {
                //PageReference pr = new PageReference(ApexPages.currentPage().getHeaders().get('Referer'));
                
                string recordid = ApexPages.currentPage().getParameters().get('recordid'); // add per csirt #887
                string invoiceNum = ApexPages.currentPage().getParameters().get('invoiceNum');
                string source = ApexPages.currentPage().getParameters().get('source');
                string isFCC = ApexPages.currentPage().getParameters().get('isFCC');
                string ProfitCode = ApexPages.currentPage().getParameters().get('ProfitCode');
                //SP ALM2921
                ProfitCode = String.isNotBlank(ProfitCode) ? ProfitCode.substring(0,4) : ProfitCode;
                string Database = ApexPages.currentPage().getParameters().get('source');
                
                GP_hovIntegration HI =  new GP_hovIntegration();
                Contract_c__c cRec = [select id, name, source__c, HOV_Invoices__c, Profit_Center_Code__c,  Account__r.name, currencyIsoCode 
                                             from contract_c__c 
                                             where id =: recordid WITH USER_MODE];

                if(cRec == null){
                    return PageRef; // do not use PageRef = null 
                }
                
                // PER CSIRT #887 only allow to ask HOV for invoices where the customer has sharing to this contract
                List<GP_hovIntegration.hovDocument> invoiceList = getInvoices(cRec.Id);
                //System.debug(invoiceList);
                //System.debug(invoiceNum);
                for(GP_hovIntegration.hovDocument inv : invoiceList){
                    System.debug(inv.CA_GIN);
                    
                    //System.debug(inv.CA_GIN == invoiceNum);
                    if(inv.CA_GIN == invoiceNum){
                        PageRef = HI.getPDF(invoiceNum, source, isFCC, ProfitCode, Database); 
                        break;
                    } else {
                        continue;
                    }
                }
            	
                //System.debug(invoiceNum);
                //.debug(source);
                //System.debug(ProfitCode);
                //System.debug(Database);
                
                return PageRef; //HI.getPDF(invoiceNum, source, isFCC, ProfitCode, Database); // do not always call out anyway
            }
            catch (Exception e){
                string error = 'getPDF : '+ e.getMessage() + ' Trace: ' + e.getStackTraceString();
                system.debug('Error: ' + error);
                GP_Utility.sendEmail(error);
                //pdfError = true;
                return PageRef;
            }
        }
        else {
            try {
                Id contractId = ApexPages.currentPage().getParameters().get('contractId');
                //string contractNum = [SELECT Id, Name FROM Contract_c__c where Id =:  contractId][0].Name;
                Contract_c__c contractRecord = [SELECT Id, Name, Next_Invoice_Date__c
                FROM Contract_c__c
                WHERE Id = :contractId WITH USER_MODE];
                string contractNum = contractRecord.Name;

                User currentUser = [select Name, FirstName, LastName, Portal_Country__c from user where id=:userInfo.getUserId() WITH USER_MODE];
                String firstName = currentUser.FirstName != null ? currentUser.FirstName.replaceAll('\\s+', '_') : '';
                String lastName = currentUser.LastName != null ? currentUser.LastName.replaceAll('\\s+', '_') : '';
                String fullName = 'MCF_' + firstName + '_' + lastName;
                Long timestamp = DateTime.now().getTime();
                String timestampStr = String.valueOf(timestamp);
                String dueDateStr;
                String payload;
                String docId;
                dueDateStr = String.valueOf(contractRecord.Next_Invoice_Date__c);

                 prepareRequest calloutReq = new prepareRequest();
                 calloutReq.TransactionId = timestampStr;
                 calloutReq.User = fullName;
                 calloutReq.Contract = contractNum;
                 calloutReq.DueDate = dueDateStr;
                 calloutReq.PwdProtect = 'false';
                 calloutReq.InstallmentNumber = '';

                 payload = JSON.Serialize(calloutReq);
                 //system.debug('Request body----->'+payload);
                
                String endpoint = 'callout:GISDataPower_FPDMiddleware_Brazil_Invoice';
                Http http = new Http();
                HttpRequest req = new HttpRequest();
                req.setEndpoint(endpoint);
                req.setMethod('POST');
                req.setTimeout(120000);
                req.setHeader('Content-Type', 'application/json');
                req.setBody(payload);

                HttpResponse res = http.send(req);
               // system.debug('Response callout----->'+res);
                InvoiceResponse responseWrap = new InvoiceResponse();
                responseWrap =   parseResponse(string.valueof(res.getBody()));
                if( res.getStatusCode() == 200 && responseWrap.Invoice != '' && responseWrap.status.severity == 'INFO'){
                    return saveAttachment(responseWrap.Invoice);
                }
                else{
                return PageRef;
             }
            }
            catch(System.Exception ex) {
                return PageRef;
            }
        }        
        
    } 	
    public static InvoiceResponse parseResponse(String json){
        return (InvoiceResponse) System.JSON.deserialize(json, InvoiceResponse.class);
    }
    public class PrepareRequest{
        public string TransactionId;
        public string  User;
        public string Contract;
        public string PwdProtect;
        public string DueDate;
        public string InstallmentNumber;
    }
    public class InvoiceResponse{
        public string TransactionId;
        public string Invoice;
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
        string fileName = 'Invoice' + date.today()+'.pdf'; 
        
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
            docURL =  new PageReference('/servlet/servlet.FileDownload?file=' + fileDoc.id + '&type=invoice_pdf');
           // system.debug('fileDoc.id: '+fileDoc.id);
           // system.debug('fileDoc.name: '+filename);
           // system.debug('fileDoc.id: '+docURL);
           // system.debug('fileDoc.folderId: '+UserInfo.getUserId());
            return docURL;
        }
        else
          return null;           
    }
    
    public static List<GP_hovIntegration.hovDocument> getInvoicesMobile(Id cId) {
        return getInvoices(cId);
    }
    
}