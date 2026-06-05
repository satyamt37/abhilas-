public with sharing class GP_AmortizationMobileController {
    private GP_PDF_Utility toolkit = new GP_PDF_Utility();
    public static final string MCF_AMORTLETTER = 'MCF_AmortLetter_';

    public GP_AmortizationMobileController(String contractId) {
        this.contractId = contractId;
        if (String.isNotBlank(contractId)) {
            contDetails = [
                SELECT Id, Name, Account__c, Account__r.Name, CurrencyIsoCode, Country_Code__c, Source__c, Branch__c, Branch_Code__c, Active_Assets__c
                FROM contract_c__c
                WHERE Id = :contractId
                WITH USER_MODE
                LIMIT 1
            ];
        } else {
            contDetails = null;
        }
    }

    public contract_c__c contDetails { get; set;}
    public boolean isError { get;set;}
    public String pdfurl { get;set;}
    public String contractId { get; set; } 

    public PageReference generatePDFLightningMobile() {
        System.debug('Amortization Mobile Controller - generatePDFLightningMobile');
        GP_PDF_Utility toolkit = new GP_PDF_Utility();
        GP_Customerlib_EBS_getAmortSchedule.Letter letterRequest = new GP_Customerlib_EBS_getAmortSchedule.Letter();
        try{
            User user = [SELECT Id,LanguageLocaleKey FROM User WHERE Id = :UserInfo.getUserId() WITH USER_MODE];
            String usercountry = GC_CVA_Utilities.getUserCountry(user.Id);
            String letterType= usercountry + '_'+ MCF_AMORTLETTER + user.LanguageLocaleKey;
            List<Letter_Reference_Table__mdt> letterList =  [SELECT Company_Code__c, Country_Code__c,Letter_Code__c FROM Letter_Reference_Table__mdt WHERE DeveloperName =: letterType WITH USER_MODE ];
            Letter_Reference_Table__mdt letterDetails = null;

                if(!letterList.isEmpty()){
                    letterDetails = letterList[0];
                } 
                if (Test.isRunningTest()) {
                        // create a mock letter details for testing
                        letterDetails = new Letter_Reference_Table__mdt(
                            Letter_Code__c = 'TEST_CODE',
                            Company_Code__c = 'CAT',
                            Country_Code__c = 'US'
                        );
                } 
            
                if(letterDetails!=null){
                    letterRequest.RequestId = '' + System.currentTimeMillis();
                    if(letterDetails.Letter_Code__c!=null){
                        letterRequest.LetterCode = letterDetails.Letter_Code__c;
                    }
                    if(letterDetails.Company_Code__c!=null){
                        letterRequest.CompanyCode =letterDetails.Company_Code__c;
                    }  
                    if(letterDetails.Country_Code__c!=null){
                        letterRequest.CountryCode =letterDetails.Country_Code__c;
                    } 
                    system.debug('########## Web service Request New ##################' + letterRequest.RequestId + '#' + letterRequest.LetterCode + '#' + letterRequest.CompanyCode + '#' + letterRequest.CountryCode);
                }
            }
        catch (Exception e) {
        System.debug(Logginglevel.ERROR, e.getMessage());
        System.debug(Logginglevel.ERROR, e.getStackTraceString());
        if(!Test.isRunningTest()){
            throw new AuraHandledException(e.getMessage());
        }
        }
        String wsresponse,result, successResult;
        wsresponse = getAmortization(letterRequest, contDetails.name, contDetails.source__c);
        system.debug('############### Web service Response #############' +wsresponse );
        
        if (wsresponse != null)
            result = toolkit.getError(wsresponse);
            system.debug('result: '+result);
        if (wsresponse == null || result != null) { //Failure
            isError = true;
            pdfurl =!String.isblank(Site.getPathprefix())? Site.getPathprefix()+'/s/exception':'/s/exception';
        } else if (wsresponse != null || result == null) { //Success - Write an attachment
            successResult = toolkit.getAttachment(wsresponse);
            System.debug('###--------- successResult GET  Attachment -----------' +successResult );
            string pdfURL = saveAttachment(successResult);
            PageReference pr = new PageReference(pdfurl.remove('/global'));
            this.pdfurl =!String.isblank(Site.getPathprefix())? Site.getPathprefix()+pdfURL.remove('/global'):pdfURL.remove('/global') ;
        }
       
        return new PageReference(this.pdfurl);
    }

    public string saveAttachment(string doc){
        system.debug('@#######'+doc);
        String linkToDoc;
        Blob data = EncodingUtil.base64Decode(doc);
        string fileName = 'Amortization.pdf'; 
        list<Document> AttachmentsForDeletion=[select id from Document where folderId =: UserInfo.getUserId() and Name =: fileName limit 1];
        delete AttachmentsForDeletion;
       
        Document fileDoc = null;
        fileDoc = new Document();
        fileDoc.name = fileName;
        fileDoc.body = data;
        fileDoc.folderId = UserInfo.getUserId();
        fileDoc.ContentType = 'application/pdf';        
        upsert fileDoc;
        
        System.debug('file ID: ' + fileDoc.id);
        if(GP_Utility.isInternalPortalUser()){
            pdfurl = '/servlet/servlet.FileDownload?file=' + fileDoc.id + '&type=invoice_pdf';
        }
        else{
            pdfurl = '/global/servlet/servlet.FileDownload?file=' + fileDoc.id + '&type=invoice_pdf';
        }
                    
        system.debug('linkToDoc---------------------------------------------'+pdfurl );

        return pdfurl;        
        
    }

    public String getAmortization(GP_Customerlib_EBS_getAmortSchedule.Letter letterReq, String contractNo, String operatingUnit) {
        String response = null;
        GP_Customerlib_EBS_getAmortSchedule.AmortizationScheduleRequestType request = new GP_Customerlib_EBS_getAmortSchedule.AmortizationScheduleRequestType();
        GP_Customerlib_EBS_getAmortSchedule.iib_APP_EBS_getAmortScheduleSOAP service = new GP_Customerlib_EBS_getAmortSchedule.iib_APP_EBS_getAmortScheduleSOAP();
        service.timeout_x=120000;
        try {
            response =service.GetAmortSchedule(letterReq, contractNo, 'OEBS', operatingUnit);
        /*if(!test.isrunningtest())
            response =service.GetAmortSchedule(letterReq, contractNo, 'OEBS');
        else
            response ='<documentResponse docRequestId="1501602079098" sourceSystem="SF"><documentList><Document num="1"><docType>P</docType><docName>AUOAMAMORTLTR</docName><copies>1</copies><printMode>S</printMode><docDescription>OAM Amortization Letter</docDescription></Document></documentList><Error><ErrorCode/><ErrorDescription>SUCCESS</ErrorDescription><DisplayMessage/></Error><pdfRequest>CnN0YXJ0eHJlZgoxMjMyNgolJUVPRgo=</pdfRequest>';
        */ 
        system.debug('response-->'+response);
    
        } catch (Exception e) {
        system.debug('response'+response);
        
        system.debug('Amort Webservice Exception ' + e);
        }

        return response;
    }

}