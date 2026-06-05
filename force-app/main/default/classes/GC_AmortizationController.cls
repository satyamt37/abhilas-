public with sharing class GC_AmortizationController {
    public static final string MCF_AMORTLETTER = 'MCF_AmortLetter_';
    public static contract_c__c contDetails;
    private GP_PDF_Utility toolkit = new GP_PDF_Utility();
    
    @AuraEnabled
    public static Contract_c__c getContractDetails(String contractId) {
        System.debug('contract  ' + contractId);
        list<sObject> accCheck = AccessControllUtil.AccessCheck(contractId);
       
        if(accCheck.size() > 0){
            Contract_c__c contract = [SELECT Account__r.Name,source__c, Account_Name__c, Name, Account__r.CCAN__c,Balance_Remaining_Local_gap__c,Legal_Status_Code__c,UnisonDealer__c, ccan__c,Balance_Remaining__c,Commencement_date__c, Payment_Amount__c, Next_Due_Date__c,Principal_Balance__c, Net_investment__c, Last_Payment_Date__c,
            Invoice_Date__c, Contract_Type__c, Final_Payment_Date__c, Term__c, Gross_Equipment_Cost__c, Past_Due_Total__c, Variable_Payment__c, Contract_status_code__c,
            Active_Assets__c, Past_Due_Rental__c, Program_Type__c, Next_Invoice_Date__c,Termination_Date__c, Oldest_Reportable_Open_Billable_Date__c, Contract_Status__c,
            branch__c,Branch_Code__c,Country_Code__c, currencyisocode,Mod_Flag__c,Last_Financial_Modification_Date__c FROM Contract_c__c WHERE Id = :contractId WITH USER_MODE];
            
            return contract;    
        } else {
            return null;
        }
    }

    @AuraEnabled
    public static GC_Utility.GtmAcctInfo getAccountInfo(Id contractId){
        contractId = String.escapeSingleQuotes(contractId);
        Id acctId = [SELECT Account__c FROM Contract_c__c WHERE id =: contractId WITH USER_MODE].Account__c;
        GC_Utility.GtmAcctInfo result = new GC_Utility.GtmAcctInfo();
        if (acctId != null){
            result = GC_Utility.getAccountInfo(acctId);
        }
        return result;
    }
    
    @AuraEnabled
    public static string getCountry(){
        User currentUser = [select country__c, Portal_Country__c, CWS_ID__c from user where id=:UserInfo.getUserId() WITH USER_MODE];
        String userCountry = currentUser.Portal_Country__c;
        return userCountry;
    }
    
    //SP 10_01 Begins
    @AuraEnabled
	public static List<ContentDocumentLink> getCustomerInvoice() {
        string userLanguage = GC_Utility.getLanguageStr(UserInfo.getLocale());
        //Cookie identifyFormCookie = ApexPages.currentPage().getCookies().get('formLocaleCookie');
        TA_Country__c country = GC_Utility.getCountrySettings();
        List<ContentDocumentLink> formsToDisplay;
        if(String.isNotBlank(country.Message_Box_Documents__c)){
			List<String> docNamesWithExtensions = new List<String>();
            List<String> docNames = new List<String>();
            if(country.Message_Box_Documents__c.contains(';')){
                docNamesWithExtensions = country.Message_Box_Documents__c.split(';');
            }else{
                docNamesWithExtensions.add(country.Message_Box_Documents__c);
            }
			for(String docName : docNamesWithExtensions){
				docNames.add(docName);
				docNames.add(docName.replaceAll('(\\.[a-zA-Z0-9]+)$', ''));
			}
			List<ContentDocumentLink> forms = [
				SELECT Id, ContentDocumentId, LinkedEntityId, ContentDocument.Title 
				FROM ContentDocumentLink 
          		WHERE LinkedEntityId IN (
					SELECT Id FROM TA_Country__c 
					WHERE Country_Code__c = :GC_Utility.getUsersPortalCountry()
				) 
					AND ContentDocument.Title IN :docNames WITH USER_MODE
				ORDER BY ContentDocument.Title
			];
            formsToDisplay = new List<ContentDocumentLink>();
            String pageName = 'gc-amortization';
            if(userLanguage != null) {
                for (ContentDocumentLink att: forms) {
                    if ((att.ContentDocument.Title).containsIgnoreCase(userLanguage) && (att.ContentDocument.Title).containsIgnoreCase(pageName)) {
                        //att.name = att.Description;
                        formsToDisplay.add(att);
                    }
                }
            }
        }
        return formsToDisplay;
        
    }
    //SP 10_01 ends

    @AuraEnabled
	public static String getNLCustomerInvoice(String contractId) {

        String pdfurl;
        try {

            Contract_c__c contract = [SELECT name, CCAN__c, Country_Code__c, SOURCE__c, Account__r.CCAN__c FROM contract_c__c WHERE id =: contractId WITH USER_MODE];
                        
            String ebsInstance = [SELECT EBS_Instance__c FROM EBS_Instance__mdt WHERE DeveloperName = 'Customer_Statement' WITH USER_MODE].EBS_Instance__c; //SP2

            Date dateFrom = Date.today().addDays(-15);
            Date dateTo = Date.today().addDays(15);

            TA_Country__c country = GC_Utility.getCountrySettings();

            String countryCode;
            countryCode = country.Country_Code__c;
            if (contract != null) {
                if(!String.isBlank(contract.Country_Code__c)){
                    countryCode = contract.Country_Code__c;
                }

                Map<String, Object> paramMap=new Map<String, Object>{
                                'transactionId'=>contract.name,
                                'contractNumber'=>contract.name,
                                'ebsInstance' => ebsInstance,
                                'countryCode' => countryCode,
                                'sourceDb'=> contract.SOURCE__c,
                                'documentType'=> 'AM_SCH'
                                };  
        
                GC_Web_GetCustomerStatement.WebResponse result = GC_Web_GetCustomerStatement.getCustomerStatementInfo(paramMap);

                if(result.isSuccess == true && result.resp != null && result.resp.customerStatementPDF != null){
                    pdfurl = encodePDF(result.resp.customerStatementPDF);
                } else {
                    pdfurl = System.Label.GC_AmortNLError;
                }
            } else {
                pdfurl = System.Label.GC_ContractNotFound;
            }
        } catch (Exception e) {
            pdfurl = e.getMessage() +'--------'+e.getLineNumber();
        }
        
        return pdfurl;
    }
    
    
    //Added by Amit Behere 12 AUG 2021 START
   
    @AuraEnabled
	public static TA_Country__c getCountrySettings() {
        return GC_Utility.getCountrySettings();
    }
    
    //Added by Amit Behere 12 AUG 2021 END
    
    @AuraEnabled
    public static string getPathPrefix() {
        String sitePrefix = Site.getPathPrefix();
        return sitePrefix;
    }
    
    @AuraEnabled
    public static string getUrlToRedirect() {
        String redirectUrl = GP_Properties__c.getInstance('MCF_AmortErrorPageURL').long_value__c;
        return redirectUrl;
    }
    
    ///// Following methods where moved from GP_AmortizationController HERE So we can Unify everything in one class
    @AuraEnabled
    public static string getAmortizationData(String contractId){ 
        System.debug('contract  ' + contractId);
        Contract_c__c contDetails = getContractDetails(contractId);
        String result='';
        if (contDetails.source__c == 'BR'){
            result = getBrAmort(contractId);
        }else{
            result = getEbsAmort(contractId);
        }
        return result;
    }
    
    
    public static string getBrAmort(String contractId){
        Contract_c__c contDetails = getContractDetails(contractId);
        Http http = new Http();
        HttpRequest req = new HttpRequest();
        String pdfURL='';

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
            pdfURL = encodePDF(responseWrap.contractMirror);
        }else{
            pdfurl =!String.isblank(Site.getPathprefix())? Site.getPathprefix()+'/s/exception':'/s/exception';
        }

        return pdfUrl;

    }

    public static string getEbsAmort(String contractId){
        Contract_c__c contDetails = getContractDetails(contractId);
        GP_Customerlib_EBS_getAmortSchedule.Letter letterRequest = new GP_Customerlib_EBS_getAmortSchedule.Letter();
        GP_PDF_Utility toolkit = new GP_PDF_Utility();
        String pdfURL='';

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
            //isError = true;
            pdfurl =!String.isblank(Site.getPathprefix())? Site.getPathprefix()+'/s/exception':'/s/exception';
        } else if (wsresponse != null || result == null) { //Success - Write an attachment
            successResult = toolkit.getAttachment(wsresponse);
            
            pdfURL = encodePDF(successResult);
        }
        return pdfUrl;
    }

    public static string encodePDF(string doc){
        String base64pdf='';
        Blob data = EncodingUtil.base64Decode(doc);
        base64pdf = EncodingUtil.base64Encode(data);
        return base64pdf;
    }


    public static String getAmortization(GP_Customerlib_EBS_getAmortSchedule.Letter letterReq, String contractNo, String operatingUnit) {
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
}