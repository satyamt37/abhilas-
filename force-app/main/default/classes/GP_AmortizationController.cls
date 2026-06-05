public with sharing class GP_AmortizationController extends GP_ContractController {
    public static final string MCF_AMORTLETTER = 'MCF_AmortLetter_';
    private GP_PDF_Utility toolkit = new GP_PDF_Utility();
    public boolean isError {
        get;
        set;
    }
    
    public String renderAs {
        get;
        set;
    }
    public boolean isMobileDetect {
        get;
        set;
    }

    public contract_c__c contDetails {
        get;
        set;
    }
    public String pdfurl {
        get;
        set;
    }
    public GP_AmortizationController(Integer param) {
        super(param);
    
    }

    public GP_AmortizationController() {
        // Constructor for Visualforce pages - maintains ApexPages dependency
        isError = false;
        isMobileDetect = GP_Utility.detectDevice();
        if (contractId != null) {
        contDetails = [select id,Account__r.Name,source__c, branch__c,Branch_Code__c, name,Country_Code__c, currencyisocode, Active_Assets__c from contract_c__c where id = :contractId WITH USER_MODE]; // SOQL Injection - SM
        System.debug('contract :' + contract);
        //generatePDF();
        }
        
    }

    public GP_AmortizationController(String contractId) {
       this.contractId = contractId;
    }

    public PageReference generatePDF() {
        String wsresponse,result, successResult;
        GP_Customerlib_EBS_getAmortSchedule.Letter letterRequest = new GP_Customerlib_EBS_getAmortSchedule.Letter();
        list < GP_CountrySettings__c > vals = GP_CountrySettings__c.getall().values();
        vals.sort();
        for (GP_CountrySettings__c con: vals) {
            System.debug('con = ' + con.GP_Country_Code__c + ' condetails = ' + contDetails.Country_Code__c);
            System.debug('contDetails.SOURCE__c - Source Database'+ contDetails.SOURCE__c.substring(0,2));
        
            string CountryCode = contDetails.SOURCE__c.substring(0,2);
            
            if (CountryCode == 'UK'){
                CountryCode = 'GB';                         
                }
            else
            {
                CountryCode = CountryCode;
                
            }
            
                        System.debug('Country code After conversion Source Database'+ CountryCode);

            if (con.GP_Country_Code__c == CountryCode) {
            letterRequest.RequestId = '' + System.currentTimeMillis();
            letterRequest.CompanyCode = con.GP_CompanyCode__c;
            letterRequest.CountryCode = con.GP_Country_Code__c;
            for (String lang: con.GP_LetterCode__c.split(';')) {
                if (lang != null) {
                String[] lcode = lang.split('~');
                if (lcode[0] == UserInfo.getLocale())
                    letterRequest.LetterCode = lcode[1];
                }
            }
            system.debug('########## Web service Request ##################' + letterRequest.RequestId + '#' + letterRequest.LetterCode + '#' + letterRequest.CompanyCode + '#' + letterRequest.CountryCode);
            }
        }
        wsresponse = getAmortization(letterRequest, contDetails.name, contDetails.source__c);
        system.debug('############### Web service Response #############' +wsresponse );
        
        if (wsresponse != null)
            result = toolkit.getError(wsresponse);

        if (wsresponse == null || result != null) { //Failure
            isError = true;
            return null;
        } else if (wsresponse != null || result == null) { //Success - Write an attachment
            successResult = toolkit.getAttachment(wsresponse);
            saveAttachment(successResult);
        }
        return null;
    }
    
    public void generatePDFLightning() {
        if (contDetails.source__c == 'BR'){
            getBrAmort();
        }else{
            getEbsAmort();
        }
        
    }

    public void getBrAmort(){
        Http http = new Http();
        HttpRequest req = new HttpRequest();
        try{
            BrAmortRequest request =  new BrAmortRequest();
            Long timestamp = DateTime.now().getTime();
            String timestampStr = String.valueOf(timestamp);
            request.TransactionId = timestampStr;
            request.Contract = contDetails.name;
            request.user = 'MCF_' + UserInfo.getUserName();
            String payload = JSON.Serialize(request);
            String endpoint = 'callout:GISDataPower_FPDMiddleware_Brazil_Amort';
            
            req.setEndpoint(endpoint);
            req.setMethod('POST');
            req.setTimeout(120000);
            req.setHeader('Content-Type', 'application/json');
            req.setBody(payload);

            


        }catch (Exception e) {
            System.debug(Logginglevel.ERROR, e.getMessage());
            System.debug(Logginglevel.ERROR, e.getStackTraceString());
            if(!Test.isRunningTest()){
                throw new AuraHandledException(e.getMessage());
            }
        }
        HttpResponse res = http.send(req);
        AmortResponse responseWrap = new AmortResponse();
        responseWrap = parseResponse(string.valueof(res.getBody()));
        if( res.getStatusCode() == 200 && responseWrap.contractMirror != '' && responseWrap.status.severity == 'INFO'){
            string pdfURL = saveAttachment(responseWrap.contractMirror);
            PageReference pr = new PageReference(pdfurl.remove('/global'));
            this.pdfurl =!String.isblank(Site.getPathprefix())? Site.getPathprefix()+pdfURL.remove('/global'):pdfURL.remove('/global') ;
        }else{
            isError = true;
            this.pdfurl =!String.isblank(Site.getPathprefix())? Site.getPathprefix()+'/s/exception':'/s/exception';
        }

    }

    public void getEbsAmort(){
        GP_Customerlib_EBS_getAmortSchedule.Letter letterRequest = new GP_Customerlib_EBS_getAmortSchedule.Letter();
        try{
            User user = [SELECT Id,LanguageLocaleKey FROM User WHERE Id = :UserInfo.getUserId() WITH USER_MODE];
            system.debug('user language' + user);
            //String usercountry = GC_Utility.getCountryCode(user.LanguageLocaleKey);
            String usercountry = GC_CVA_Utilities.getUserCountry(user.Id);
            system.debug('usercountry' + usercountry);
            String letterType= usercountry + '_'+ MCF_AMORTLETTER + user.LanguageLocaleKey;
            system.debug('New Letter Type' + letterType);
            List<Letter_Reference_Table__mdt> letterList =  [SELECT Company_Code__c, Country_Code__c,Letter_Code__c FROM Letter_Reference_Table__mdt WHERE DeveloperName =: letterType WITH USER_MODE ];
            Letter_Reference_Table__mdt letterDetails = null;
                if(!letterList.isEmpty()){
                    letterDetails = letterList[0];
                }
                system.debug('letterDetails' + letterDetails);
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
            string pdfURL = saveAttachment(successResult);
            PageReference pr = new PageReference(pdfurl.remove('/global'));
            this.pdfurl =!String.isblank(Site.getPathprefix())? Site.getPathprefix()+pdfURL.remove('/global'):pdfURL.remove('/global') ;
        }
        //return null;
    }

    public string saveAttachment(string doc)
    {
        system.debug('@#######'+doc);
        String linkToDoc;
        Blob data = EncodingUtil.base64Decode(doc);
        string fileName = 'Amortization.pdf'; 
       
        list<Document> AttachmentsForDeletion=[select id from Document where folderId =: UserInfo.getUserId() and Name =: fileName WITH USER_MODE limit 1];
        // Using SYSTEM MODE to delete the documents since profiles dont have delete access on Document object and we are pulling the docs using USER_MODE
        Database.delete(AttachmentsForDeletion, System.AccessLevel.SYSTEM_MODE);
        
        Document fileDoc = null;
        fileDoc = new Document();
        fileDoc.name = fileName;
        fileDoc.body = data;
        fileDoc.folderId = UserInfo.getUserId();
        fileDoc.ContentType = 'application/pdf';
        // Using SYSTEM MODE to upsert the documents since profiles dont have delete access on Document object and we are pulling the docs using USER_MODE
        Database.upsert(fileDoc, System.AccessLevel.SYSTEM_MODE);  
        
        System.debug('file ID: ' + fileDoc.id);
        if(GP_Utility.isInternalPortalUser())
              pdfurl = '/servlet/servlet.FileDownload?file=' + fileDoc.id + '&type=invoice_pdf';
        else
              pdfurl = '/global/servlet/servlet.FileDownload?file=' + fileDoc.id + '&type=invoice_pdf';
        
        system.debug('linkToDoc---------------------------------------------'+pdfurl );
         //If a file was successfully created , can be used to redirect to the URL
       /* PageReference docURL = null;
        if (fileDoc != null){
            docURL =  new PageReference(+'./servlet/servlet.FileDownload?file=' + fileDoc.id);
            docURL.setRedirect(true);
            system.debug('fileDoc.id: '+docURL);
            //linkToDoc='/servlet/servlet.FileDownload?file=' + fileDoc.id;
            //system.debug('linkToDoc---------------------------------------------'+linkToDoc);
        }*/
       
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
    public class BrAmortRequest{
        public string transactionId;
        public string user;
        public string contract;
    }
    public class AmortResponse{
        public string transactionId;
        public string contractMirror;
        public Status status;
    }
     public class Status{
        public string statusCode;
        public string message;
        public string severity;
    }
    public static AmortResponse parseResponse(String json){
        return (AmortResponse) System.JSON.deserialize(json, AmortResponse.class);
    }

    public class RetailAmortizationResponse {
        public String docName;
        public String docPdf;
        public String errorMessage;
    }

    public static RetailAmortizationResponse getRetailAmortizationForApi(Contract_c__c contract, String countryCode) {
        RetailAmortizationResponse result = new RetailAmortizationResponse();
        if (contract == null || String.isBlank(contract.Name) || String.isBlank(contract.SOURCE__c) || String.isBlank(countryCode)) {
            result.errorMessage = 'Invalid input';
            return result;
        }

        String normalizedCountry = countryCode.toUpperCase();
        String likePattern = normalizedCountry + '_MCF_AmortLetter%';

        List<Letter_Reference_Table__mdt> letterList = [
            SELECT Company_Code__c, Country_Code__c, Letter_Code__c
            FROM Letter_Reference_Table__mdt
            WHERE Country_Code__c = :normalizedCountry
            AND DeveloperName LIKE :likePattern
            WITH USER_MODE
            LIMIT 1
        ];

        if (letterList.isEmpty()) {
            result.errorMessage = 'LETTER_NOT_FOUND';
            return result;
        }

        Letter_Reference_Table__mdt letterDetails = letterList[0];

        GP_Customerlib_EBS_getAmortSchedule.Letter letterRequest = new GP_Customerlib_EBS_getAmortSchedule.Letter();
        letterRequest.RequestId = '' + System.currentTimeMillis();
        letterRequest.CompanyCode = letterDetails.Company_Code__c;
        letterRequest.CountryCode = letterDetails.Country_Code__c;
        letterRequest.LetterCode = letterDetails.Letter_Code__c;

        String wsresponse;
        try {
            // Controller instance without ApexPages dependency
            GP_AmortizationController controller = new GP_AmortizationController(0);
            controller.contractId = contract.Id;
            controller.contDetails = contract;
            wsresponse = controller.getAmortization(letterRequest, contract.Name, contract.SOURCE__c);
        } catch (Exception e) {
            result.errorMessage = e.getMessage();
            return result;
        }

        GP_PDF_Utility toolkit = new GP_PDF_Utility();
        if (wsresponse == null) {
            result.errorMessage = 'Amortization document not available';
            return result;
        }

        String errorResult = toolkit.getError(wsresponse);
        if (String.isNotBlank(errorResult)) {
            result.errorMessage = errorResult;
            return result;
        }

        String docPdf = toolkit.getAttachment(wsresponse);
        if (String.isBlank(docPdf)) {
            result.errorMessage = 'Amortization document not available';
            return result;
        }

        result.docName = normalizedCountry + ' Amortization';
        result.docPdf = docPdf;
        return result;
    }
}