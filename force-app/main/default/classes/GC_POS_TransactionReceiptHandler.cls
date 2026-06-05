/*
- @author  CAT FI 
- @date    24 JUNE 2024
- @group 
-
- @description
- This class is used for POS Transaction receipt component  : 31803
- @log
- =======================================================================================
- Date            Developer                               Description       
- =======================================================================================
- 24 JUNE 2024     CAT FI (Shankar)          Initial Creation 
- 13 AUG 2024      Sanfiya,Dimpy             us-45448(removed user mode from without sharing class TrxDetails)
- 06 JAN 2025      Clay Phillips             us-55668 (added user mode on one of the queries and added access check on POS Transaction Details)
*/
public with sharing class GC_POS_TransactionReceiptHandler extends GC_CA_DomainLayer{
    private String pdfurl {
        get;
        set;
    }
    
    // Fetch the letter name from custom Metadata and Callout to eDocs to fetch the document
    //Needs to be public since its referenced in gc_POS_ProcessTransactionModalController
    public string getTransactionLetter(String LetterName, List<String> trxIds){
        try{
            String payload;
            String docId;
            list<Letter_Reference_Table__mdt> lstAccLetter = [select Letter_Name__c, Class__c, Letter_Code__c, Country_Code__c, Company_Code__c, Is_Audit__c, Letter_Description__c, Manual_Fields__c
                                                              from Letter_Reference_Table__mdt where MasterLabel =: LetterName with user_mode limit 1];
            if(lstAccLetter.isEmpty()){
                return null;
            }
            
                
            /*List<POS_Transaction_Details__c> posTrxLst = [select Id,Name,Transaction_Type__c,Transaction_Status__c,Dealer_Name__c,Dealer_Location_Name__c,Account__r.Name,CurrencyISOCode,
                                                          Transacting_Account_Name__c,Transacting_Account_Number__c,createddate,Dealer_Invoice_Type__c,Dealer_Invoice_Number__c,Purchase_Order_Number__c,Dealer_Customer_Number__c,
                                                          Tender_Amount__c,Financing_Offer__c,Credit_Invoice_Number__c from POS_Transaction_Details__c where id IN : trxId]; */
            
            List<String> escapedTrxIds = new List<String>();
            for (string trxId : trxIds) {
                escapedTrxIds.add(String.escapeSingleQuotes(trxId));
            }
            List<POS_Transaction_Details__c> posTrxLst = new TrxDetails().getTrxDetails(escapedTrxIds);
            // system.debug('**posTrxLst***'+posTrxLst);
            Set<ID> dealerId = new Set<ID>();
            if(posTrxLst.isEmpty()){
                return null;
            } // Start: US 45448
            else{ 						
                for(POS_Transaction_Details__c trx : posTrxLst){
                    dealerId.add(trx.Dealer_Location__c);
                }
                User usr = [SELECT Id, ContactId FROM User WHERE Id =: UserInfo.getUserId() WITH USER_MODE];
                List<POS_Dealer_Locations__c> posAccessList = [SELECT Id, Contact__c, Dealer_Location_Name__c,Dealer_Location__c,Dealer_Name__c,Dealer_Location_Code__c FROM POS_Dealer_Locations__c WHERE (Contact__c =: usr.ContactId AND Dealer_Location__c IN: dealerId) WITH USER_MODE];
                if(posAccessList.isEmpty()){
                    return null;
                }else{
                    Map<Id, POS_Dealer_Locations__c> posAccessMap = new Map<Id, POS_Dealer_Locations__c>();
                    for(POS_Dealer_Locations__c posAccess : posAccessList){
							posAccessMap.put(posAccess.Dealer_Location__c,posAccess);                        
                    }
                    for(Id dealId:  dealerId){
                        if(!posAccessMap.containsKey(dealId)){
                            return null;
                        }              
                    }
                }
            } //end: US 45448
            Map<string,string> mapTranslation = new Map<string,string>();
            for(TranslationFromCustomLabel__mdt translation : [select Id,customLabelName__c,Service__c,Value__c from TranslationFromCustomLabel__mdt where Service__c = 'POS' with user_mode]){
                mapTranslation.put(translation.Value__c,translation.customLabelName__c);
            }
            
            // Prepare the Request 
            prepareRequest LetterReq = new prepareRequest();
            LetterReq.transactionId = generateRandomNumber();
            LetterReq.corporateAccount = posTrxLst[0].Account__r.Name;
            LetterReq.individualAccount = posTrxLst[0].Transacting_Account_Name__c  ;
            LetterReq.accountEndingIn = (posTrxLst[0].Transacting_Account_Number__c != null && posTrxLst[0].Transacting_Account_Number__c != '') ? posTrxLst[0].Transacting_Account_Number__c.right(4) : '' ;
            LetterReq.dealerName = posTrxLst[0].Dealer_Name__c ;
            LetterReq.dealerLocation = posTrxLst[0].Dealer_Location_Name__c;
            
            letter ltrInfo = new letter();
            ltrInfo.letterCode = lstAccLetter[0].Letter_Code__c ;
            ltrInfo.letterDescription = lstAccLetter[0].Letter_Description__c;
            ltrInfo.countryCode = lstAccLetter[0].Country_Code__c;
            ltrInfo.companyCode = lstAccLetter[0].Company_Code__c;
            
            LetterReq.letter = ltrInfo;
            // transactions Information
            list<transactions> lstLetter = new list<transactions>();
            // system.debug('**pos translated***'+label.CPC_POS_Sale);
            for(POS_Transaction_Details__c posTrx: posTrxLst){
                // system.debug('**posTrx***'+posTrx);
                transactions transactionInfo = new transactions();
                string translatedLabel = mapTranslation.containsKey(posTrx.Transaction_Type__c) ? label.get(null,mapTranslation.get(posTrx.Transaction_Type__c)) : posTrx.Transaction_Type__c;
                // system.debug('**translatedLabel**'+translatedLabel);
                transactionInfo.transactionType =  translatedLabel ;//posTrx.Transaction_Type__c;
                transactionInfo.invoiceType = mapTranslation.containsKey(posTrx.Dealer_Invoice_Type__c) ? label.get(null,mapTranslation.get(posTrx.Dealer_Invoice_Type__c)) : posTrx.Dealer_Invoice_Type__c;//posTrx.Dealer_Invoice_Type__c;
                transactionInfo.invoiceNumber = posTrx.Dealer_Invoice_Number__c;
                transactionInfo.poNumber = posTrx.Purchase_Order_Number__c;
                transactionInfo.dealerCustomerNumber = posTrx.Dealer_Customer_Number__c;
                transactionInfo.totalAmount = posTrx.Tender_Amount__c != null? string.valueOf(posTrx.Tender_Amount__c) : '';
                transactionInfo.amount = posTrx.Tender_Amount__c != null? string.valueOf(posTrx.Tender_Amount__c) : '';
                transactionInfo.currencyCode = posTrx.currencyISOCode;
                string userTimeZone = string.valueOf(userinfo.getTimeZone());
                // system.debug('**timezone**'+userTimeZone);
                //transactionInfo.transactionDate = posTrx.createddate.format('MM/dd/yy h:mm a',userTimeZone); //yyyy-MM-dd h:mm a
                //transactionInfo.transactionDate = posTrx.createddate.format();
                
          		String dateLongformat = posTrx.Transaction_Date__c.formatLong();
                //System.debug('dateLongformat>>'+dateLongformat);
                List<String> parts = dateLongformat.split(' ');
                String formattedTrxDate;
                if (parts.size() == 4) { //if it includes CST, eg 15/04/2025 2:54:13 AM CST, remove CST
                    formattedTrxDate = dateLongformat.substring(0, dateLongformat.lastIndexOf(' '));
                }else{
                    formattedTrxDate = dateLongformat;
                }
               // String formattedTrxDate = dateLongformat.substring(0, dateLongformat.lastIndexOf(' '));
                String[] dateTimeParts = formattedTrxDate.split(' ', 2);
				transactionInfo.transactionDate = dateTimeParts[0] + '\n' + dateTimeParts[1];    

                transactionInfo.financingOffer = posTrx.Financing_Offer__r.Name;
                transactionInfo.originalInvoiceNumber = posTrx.Dealer_Invoice_Number__c;
                transactionInfo.creditInvoiceNumber = posTrx.Credit_Invoice_Number__c;
                transactionInfo.transactionStatus = mapTranslation.containsKey(posTrx.Transaction_Status__c) ? label.get(null,mapTranslation.get(posTrx.Transaction_Status__c)) : posTrx.Transaction_Status__c; //posTrx.Transaction_Status__c;
                lstLetter.add(transactionInfo);
            }
            LetterReq.transactions = lstLetter;
            
            // Routing Info
            System.Domain d = System.DomainParser.parse(URL.getOrgDomainUrl());
            String sandboxName = d.getSandboxName();
            
            routing routng = new routing();
            routng.sfdcInstance = sandboxName;
            routng.ebsInstance = '';
            routng.dwhInstance = '';
            LetterReq.routing = routng;
            payload = JSON.Serialize(LetterReq);
            // system.debug('--payload---'+payload);
            
            // Callout to get response
            
            HttpRequest request = new HttpRequest();
            HttpResponse response = new HttpResponse();
            Http http= new Http();
            String namedCred  = 'callout:GISDataPower_FPDMiddleware_DOCAPI_Letter';
            String addUri = GP_Properties__c.getInstance('GC_POS_TransactionLetter').long_value__c;
            String endpoint = namedCred  + addUri;
            request.setEndpoint(endpoint);
            // system.debug('--endpoint--'+endpoint);
            request.setmethod('POST');
            request.setTimeout(120000);
            request.setBody(payload);
            // System.debug('Request@@@@@:'+request.getBody());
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
    private class PrepareRequest{
        public string transactionId;
        public letter letter;
        public string  corporateAccount;
        public string individualAccount;
        public string accountEndingIn;
        public string dealerName;
        public string dealerLocation;
        public list<transactions> transactions;
        public routing routing;
    }
    private class letter{
        public string letterCode; 
        public string letterDescription;
        public string countryCode;
        public string companyCode;
        public string sourceDatabase;
    }
    private class transactions{
        public string transactionType;
        public string invoiceType;
        public string invoiceNumber;
        public string poNumber;
        public string dealerCustomerNumber;
        public string totalAmount;
        public string amount;
        public string currencyCode;
        public string transactionDate;
        public string financingOffer;
        public string originalInvoiceNumber;
        public string creditInvoiceNumber;
        public string transactionStatus;
    }
    private class Routing{
        public string sfdcInstance;
        public string ebsInstance;
        public string dwhInstance;
    }
    private class TaxResponse{
        public string transactionId;
        public string docName;
        public docDescription docDescription;
        public string pdfRequest;
        public status status;
    }
    private class Status{
        public string statusCode;
        public string message;
        public string severity;
    }
    private class docDescription{
        
    }
    @TestVisible
    private string saveAttachment(string doc)
    {
        // system.debug('@#######'+doc);
        String linkToDoc;
        String pdfurl;
        Blob data = EncodingUtil.base64Decode(doc);
        string fileName = 'POSTransactionReceipt.pdf'; 
        list<Document> AttachmentsForDeletion=[select id from Document where folderId =: UserInfo.getUserId() and Name =: fileName with system_mode limit 1];
        Database.delete(AttachmentsForDeletion, AccessLevel.SYSTEM_MODE);
        
        Document fileDoc = null;
        fileDoc = new Document();
        fileDoc.name = fileName;
        fileDoc.body = data;
        fileDoc.folderId = UserInfo.getUserId();
        fileDoc.ContentType = 'application/pdf';    
        Database.upsert(fileDoc, AccessLevel.SYSTEM_MODE);    
        // System.debug('file ID: ' + fileDoc.id);
        return fileDoc.Id;
        
    }
    @TestVisible
    private String generatePdfurl(string docId){
        if(GP_Utility.isInternalPortalUser())
            pdfurl = '/servlet/servlet.FileDownload?file=' + docId + '&type=invoice_pdf';
        else
            pdfurl = '/global/servlet/servlet.FileDownload?file=' + docId + '&type=invoice_pdf';
        
        // system.debug('linkToDoc---------------------------------------------'+pdfurl );
        return pdfurl;
    }
    private static TaxResponse parseResponse(String json){
        return (TaxResponse) System.JSON.deserialize(json, TaxResponse.class);
    }

    /**
     * @description: Trampoline to "bounce" up into "with sharing" context.
     * @param: List<String> , transaction details Id
     * @return: Record data from POS_Transaction_Details__c.
     **/
    private without sharing class TrxDetails{
        private List<POS_Transaction_Details__c> getTrxDetails(List<String> trxId){
            
            List<POS_Transaction_Details__c> posTrxLst = [select Id,Name,toLabel(Transaction_Type__c),Transaction_Status__c,Dealer_Location__c, Dealer_Name__c,Dealer_Location_Name__c,Account__r.Name,CurrencyISOCode,
                                                          Transacting_Account_Name__c,Transacting_Account_Number__c,createddate,Dealer_Invoice_Type__c,Dealer_Invoice_Number__c,Purchase_Order_Number__c,Dealer_Customer_Number__c,
                                                          Tender_Amount__c,Financing_Offer__c,Financing_Offer__r.Name,Credit_Invoice_Number__c, Transaction_Date__c from POS_Transaction_Details__c where id IN : trxId with system_mode];
            // system.debug('**Translated label**'+posTrxLst[0].Transaction_Type__c);

            return posTrxLst;
        }
    }
}