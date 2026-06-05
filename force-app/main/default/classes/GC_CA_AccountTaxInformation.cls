/*<!--
- @author  CAT FI
- @date    26 JAN 2024
- @group 
-
- @description
- This Component is used in Account Tax letters  
- @log
- =======================================================================================
- Date            Developer                               Description       
- =======================================================================================
- 26 JAN 2024     CAT FI(Shankar)          Initial Creation 
-->*/
public with sharing class GC_CA_AccountTaxInformation extends GC_CA_DomainLayer{
    public String pdfurl {
        get;
        set;
    }
    
    // Fetch the letter name from custom Metadata and Callout to eDocs to fetch the document
    
    public string getTaxInfoLetter(String LetterName, Account acc){
        try{
            String payload;
            String docId;
            system.debug('**LetterName**'+LetterName);
            list<Letter_Reference_Table__mdt> lstAccLetter = [select Letter_Name__c, Class__c, Letter_Code__c, Country_Code__c, Company_Code__c, Is_Audit__c, Letter_Description__c, Manual_Fields__c
                                                              from Letter_Reference_Table__mdt where MasterLabel =: LetterName with user_mode limit 1];
            if(lstAccLetter.isEmpty()){
                return null;
            }
            Date TodayDate = System.today();
            Integer PreviousYear = TodayDate.year() -1 ;
            system.debug('--PreviousYear--'+PreviousYear);
            // Prepare the Request 
            prepareRequest LetterReq = new prepareRequest();
            LetterReq.transactionId = generateRandomNumber();
            letterInfo ltrInfo = new letterInfo();
            ltrInfo.letterCode = lstAccLetter[0].Letter_Code__c ;
            ltrInfo.letterDescription = lstAccLetter[0].Letter_Description__c;
            ltrInfo.countryCode = lstAccLetter[0].Country_Code__c;
            ltrInfo.userName = '';
            ltrInfo.companyCode = lstAccLetter[0].Company_Code__c;
            LetterReq.letterInfo = ltrInfo;
            // Account Information
            AccountInfo acct = new AccountInfo();
            acct.cardNumber = acc.AccountNumber;
            acct.corporateAccountName = acc.Name;
            acct.corporateAccountNumber = acc.AccountNumber;
            //acct.previousYearAmount = ''; These fields are added by Middleware making a callout to TSYS
            //acct.previousYearInterest = '';
            acct.accountCurrencyCode = acc.CurrencyIsoCode;
            acct.year = String.valueOf(PreviousYear);
            
            // Address Info , you can add more account nodes as needed 
            list<address> lstAddress = new list<address>();
            address addrs = new address();
            addrs.type = 'Billing address';// US:74476- this value should be static hence hardcoded.
            addrs.Street1 = acc.BillingStreet;
            addrs.Street2 = '';
            addrs.Street3 = '';
            addrs.Street4 = '';
            addrs.City = acc.BillingCity;
            addrs.State = acc.BillingState;
            addrs.Zip = acc.BillingPostalCode;
            addrs.Country = acc.BillingCountry;
            lstAddress.add(addrs);
            acct.address = lstAddress;

            //US 71724 Start: Clay Phillips
            GC_CA_Country_API_Configuration__mdt countryConfig = GC_CA_Country_API_Configuration__mdt.getInstance(ltrInfo.countryCode);
            if(countryConfig != null && countryConfig?.API_Service_Name__c == API_POS_Constants.FISV_SERVICE){
                if(acc.Prior_Interest_Charged_YTD__c != null){
                    acct.priorInterestChargedYTD = acc.Prior_Interest_Charged_YTD__c;
                } else{
                    acct.priorInterestChargedYTD = 0.00;
                }
                
                if(acc.Prior_Interest_Charges_Paid_YTD__c != null){
                    acct.priorInterestChargesPaidYTD = acc.Prior_Interest_Charges_Paid_YTD__c;
                } else{
                    acct.priorInterestChargesPaidYTD = 0.00;
                }
            }
            //US 71724 End: Clay Phillips
            LetterReq.AccountInfo = acct;
            
            // Routing Info
            System.Domain d = System.DomainParser.parse(URL.getOrgDomainUrl());
            String sandboxName = d.getSandboxName();
            
            routing routng = new routing();
            routng.sfdcInstance = sandboxName;
            routng.ebsInstance = '';
            routng.dwhInstance = '';
            LetterReq.routing = routng;
            payload = JSON.Serialize(LetterReq);
            system.debug('--payload---'+payload);
            
            // Callout to get response
            
            HttpRequest request = new HttpRequest();
            HttpResponse response = new HttpResponse();
            Http http= new Http();
            /** Starts - US: 74547 */
            String endpoint  = 'callout:GISDataPower_FPDMiddleware_DOCAPI_GenerateLetter';
             /** End  - US: 74547 */
            request.setEndpoint(endpoint);
            system.debug('--endpoint--'+endpoint);
            request.setmethod('POST');
            request.setTimeout(120000);
            request.setBody(payload);
            System.debug('Request@@@@@:'+request.getBody());
            if(!Test.isRunningTest()){
                response = http.send(request);
            }
            System.debug('--Resp---'+response.getBody()+'**getStatusCode****'+response.getStatusCode());
            TaxResponse responseWrap = new TaxResponse();
            //responseWrap =   parseResponse(response.getBody().toString());
            responseWrap =   parseResponse(string.valueof(response.getBody()));
            if( response.getStatusCode() == 200 && responseWrap.status.severity == 'SUCCESS'){
                 docId = saveAttachment(responseWrap.pdfRequest);
            }else{
                system.debug('--Error ----'+responseWrap.status.severity);
                System.debug(String.ValueOf(response));
                return responseWrap.status.severity;
            }
            return docId;
            
        }
        catch(exception e){
            system.debug('***exception**'+e.getMessage());
            return e.getMessage();
        }
        
    }
    // generate unique number for transaction 
    private String generateRandomNumber() {
        // Generate a random number 
        String chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
        String randomNumber = '';
        for (Integer i = 0; i < 6; i++) {
            Integer index = Math.mod(Math.abs(Crypto.getRandomInteger()), chars.length());
            randomNumber += chars.substring(index, index + 1);
        }
        return randomNumber;
    }
    // Wrapper class for request and response
    //Us:74547
    private class PrepareRequest{
        public string transactionId;
        public letterInfo letterInfo;
        public AccountInfo accountInfo;
        public routing routing;
    }
    //US:74547
    private class LetterInfo{
        public string letterCode;
        public string letterDescription;
        public string countryCode;
        public string companyCode;
        public string userName;
        public string userEmail;
        public string sourceDatabase;
    }
    //US:74547
    private class AccountInfo{
        public string cardNumber;
        public string corporateAccountName;
        public string corporateAccountNumber;
        //public string previousYearAmount;
        //public string previousYearInterest;
        public string accountCurrencyCode;
        public string year;
        public list<address> address;
        public decimal priorInterestChargedYTD; //US 71724: Clay Phillips
        public decimal priorInterestChargesPaidYTD; //US 71724: Clay Phillips
    }
    //US:74547
    private class Address{
        public string type;
        public string street1;
        public string street2;
        public string street3;
        public string street4;
        public string city;
        public string state;
        public string zip;
        public string country;
    }
    //US:74547
    private class Routing{
        public string sfdcInstance;
        public string ebsInstance;
        public string dwhInstance;
    }
    //US:74547
    private class TaxResponse{
        public string transactionId;
        public string docName;
        public string docDescription;
        public string pdfRequest;
        public status status;
    }
    //US:74547
    private class Status{
        public string statusCode;
        public string message;
        public string severity;
    }
    
    private string saveAttachment(string doc)
    {
        system.debug('@#######'+doc);
        String linkToDoc;
        String pdfurl;
        Blob data = EncodingUtil.base64Decode(doc);
        string fileName = 'TaxLetter.pdf'; // US:74476- this value should be static hence hardcoded.
        list<Document> AttachmentsForDeletion=[select id from Document where folderId =: UserInfo.getUserId() and Name =: fileName WITH USER_MODE limit 1];
        //delete AttachmentsForDeletion;
        // running delete in SYSTEM_MODE as USER_MODE doesn't allow delete for customer users
		Database.delete(AttachmentsForDeletion, System.AccessLevel.SYSTEM_MODE);
        
        Document fileDoc = null;
        fileDoc = new Document();
        fileDoc.name = fileName;
        fileDoc.body = data;
        fileDoc.folderId = UserInfo.getUserId();
        fileDoc.ContentType = 'application/pdf';        
        //upsert fileDoc;
        // running upsert in SYSTEM_MODE as USER_MODE restricts field edit/create access for customer users
	    Database.upsert(fileDoc, System.AccessLevel.SYSTEM_MODE);
        System.debug('file ID: ' + fileDoc.id);
        return fileDoc.Id;
        
    }
    public String generatePdfurl(string docId){
        if(GP_Utility.isInternalPortalUser())
            pdfurl = '/servlet/servlet.FileDownload?file=' + docId + '&type=invoice_pdf';
        else
            pdfurl = '/global/servlet/servlet.FileDownload?file=' + docId + '&type=invoice_pdf';
        
        system.debug('linkToDoc---------------------------------------------'+pdfurl );
        return pdfurl;
    }
    public static TaxResponse parseResponse(String json){
        return (TaxResponse) System.JSON.deserialize(json, TaxResponse.class);
    }
}