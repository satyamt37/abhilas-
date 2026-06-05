public with sharing class GP_BuyoutController extends GP_ContractController {
    
    private GP_PDF_Utility toolkit = new GP_PDF_Utility();
    public boolean isError {
        get;
        set;
    }
    
    public GP_Customerlib_EBS_getBuyoutQuote.BuyoutQuoteResponse buyout {
        get;
        set;
    }
    public String renderAs {
        get;
        set;
    }
    public string reason {
        get;
        set;
    }
    public string buttonLanguage {
        get;
        set;
    }
    public boolean isMobileDetect {
        get;
        set;
    }
    public string user_locale {
        get;
        set;
    }
    public string lang1 {
        get;
        set;
    }
    public string lang2 {
        get;
        set;
    }
    public contract_c__c contDetails {
        get;
        set;
    }
    public String pdfurl1 {
        get;
        set;
    }
    public String pdfurl {
        get;
        set;
    }
    public string errMessage {
        get;
        set;
    }
    public string CurrencyCode {
        get;
        set;
    }
    public string date_format {
        get;
        set;
    }
    
    public string number_format {
        get;
        set;
    }
    public TA_Country__c settings {
        get;
        set;
    }
    
    public boolean buyoutError {
        get;
        set;
    }
    public Boolean displayLetter {
        get;
        set;
    }
    public Boolean displayLetter1 {
        get;
        set;
    }
    
    public date quotedate {
        get;
        set;
    }
    public string current_Date {
        get;
        set;
    }
    
    public Case proxyObject {
        get;
        set;
    }
    
    public boolean isDealerUser {
        get {
            return GP_Utility.isDealerPortalUser();
        }
        set;
    }
    
    public boolean isInternalUser {
        get {
            return GP_Utility.isInternalPortalUser();
        }
        set;
    }
    
    public string isInternal {
        get;
        set;
    }
    public Map < String, String > lm = new Map < String, String > ();
    
    Date startDate;
    Date endDate;
    
    public Case getProxyObject() {
        if (proxyObject == null) proxyObject = new Case(CurrencyIsoCode = 'AUD');
        return proxyObject;
    }
    @TestVisible public Boolean isShowErrorMessage {
        get;
        private set;
    }
    public PageReference pageRef = ApexPages.currentPage();
    
    public void dateFilter() {
        if (proxyObject.Start_Date__c > proxyObject.End_Date__c) {
            ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.Warning, system.Label.GP_Start_Date_must_be_less_than_End_Date));
        } else if (proxyObject.Start_Date__c == null || proxyObject.End_Date__c == null) {
            ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.Warning, system.Label.GP_Please_enter_both_a_Start_Date_and_an_End_Date));
        } else {
            startDate = proxyObject.Start_Date__c;
            endDate = proxyObject.End_Date__c;
            page_num = null;
            getbuyoutPages();
        }
    }
    
    public void clearDateFilter() {
        page_num = '1';
        page_size = page_size_select;
        startDate = null;
        endDate = null;
        proxyObject.Start_Date__c = null;
        proxyObject.End_Date__c = null;
        getbuyoutPages();
    }
    
    public GP_BuyoutController() {
        isError = false;
        proxyObject = getProxyObject();
        renderAs = ApexPages.currentPage().getParameters().get('renderAs');
        string country = GP_Utility.getCountryBySource(contract.source__c);
        displayLetter = false;
        isInternal = ApexPages.currentPage().getParameters().get('isInternal');
        
        settings = GP_Utility.getCountrySettings(country);
        // date_format = settings.GP_Date_Format__c;
        date_format = GP_Utility.getDualDateFormat();
        
        number_format = GP_Utility.getCurrencyFormat(contract.currencyIsoCode, settings.GP_Currency_Format__c);
        current_Date = system.now().format(date_format);
        system.debug('current date = ' + current_Date);
        string contractCountry = contract.Source__c;
        
        isMobileDetect = GP_Utility.detectDevice();
        if (contractId != null) {
            contDetails = [select id,Account__r.Name,source__c, branch__c,Oldest_Reportable_Open_Billable_Date__c,Product_Description__c,Next_Invoice_Date__c, Branch_Code__c, name,Country_Code__c, currencyisocode, Active_Assets__c from contract_c__c where id = :contractId]; // SOQL Injection - SM
            System.debug('contract :' + contract);
        }
        
    }
    
    public static String getReasonType(String reason) {
        System.debug('reason**********:' + reason);
        
        if (reason.equalsIgnoreCase('Reprise')) {
            return 'Trading In';
        }
        else if (reason.equalsIgnoreCase('Autres options de financement')) {
            return 'Alternate Financing';
        }
        else if (reason.equalsIgnoreCase('Vendre l’équipement')) {
            return 'Selling the Equipment';
        }
        else if (reason.equalsIgnoreCase('Réclamation d’assurance')) {
            return 'Insurance Claim';
        }
        else if (reason.equalsIgnoreCase('Paiement anticipé')) {
            return 'Early Payout';
        }
        
        else if (reason.equalsIgnoreCase('Autre')) {
            return 'Other';
        }
        
        else {
            
            return reason;
        }
    }
    
    public List < Asset__c > getAssets() {
        return GP_ContractSharing.getAssets(contractId);
    }
    public PageReference generatePDF() {
        String dealerLettercode1, dealerLettercode2;
        String QuoteBuyoutReason = getReasonType(reason);
        // String QuoteBuyoutReason = reason;
        
        String wsresponse,wsresponse1, result, successResult, RequestedBy;
        Date QuoteTermDate = proxyObject.Start_Date__c;
        Date NextInvoiceDate = contDetails.Oldest_Reportable_Open_Billable_Date__c; //added by san in request for vishnu
        String ProductDescription = contDetails.Product_Description__c;//3345
        Date DueDate = contDetails.Next_Invoice_Date__c;//3345
        decimal LateCharges = 0;
        decimal ProcessingFees = 0;
        
        
        GP_Customerlib_EBS_getBuyoutQuote.Letter letterRequest = new GP_Customerlib_EBS_getBuyoutQuote.Letter();
        GP_Customerlib_EBS_getBuyoutQuote.AssetNumbers AssetNumberstype = new GP_Customerlib_EBS_getBuyoutQuote.AssetNumbers();
        
        list < GP_CountrySettings__c > vals = GP_CountrySettings__c.getall().values();
        vals.sort();   
        for (GP_CountrySettings__c con: vals) {
            if (con.GP_Country_Code__c == contDetails.Country_Code__c) {
                system.debug('------>'+con+'@@@@@@@@###'+con.GP_Available_languages__c+'--->'+con.name);
                String[] lang = con.GP_Available_languages__c.split(';',-1);
                system.debug('lang*****'+lang);
                
                if (lang.size() == 1 && lang[0] != null) {
                    lang1 = GP_Utility.getEndonym(lang[0]);
                    system.debug('lang1*****'+lang1);
                    system.debug('langlang[0]*****'+lang[0]);
                    
                    lm.put(lang1, lang[0]);
                }
                system.debug('#########################' + lang1 + '########' + lang2);
                //if (con.GP_Country_Code__c == 'CA'){
                if (lang.size() ==2 && lang[1] != null) {
                    lang2 = GP_Utility.getEndonym(lang[1]);
                    lm.put(lang2, lang[1]);
                } 
                //  }
                
                system.debug('#########################' + lang1 + '########' + lang2);
                
                letterRequest.RequestId = '' + System.currentTimeMillis();
                letterRequest.CompanyCode = con.GP_PayoffCompanyCode__c;
                letterRequest.CountryCode = con.GP_PayoffCountryCode__c;
                
                if (isDealerUser || isInternalUser) {
                    
                    string[] lang1 = con.GP_PayoffLetterCode__c.split(';');
                    if (lang1[0] != null) {
                        
                        String[] lcode = lang1[0].split('~');
                        system.debug('############### lcode  #############' + lcode );
                        
                        //letterRequest.LetterCode = lcode[1];
                        dealerLettercode1 = lcode[1];
                        system.debug('############### dealerLettercode1 #############' + dealerLettercode1 );
                        
                    }
                    if (lang1[1] != null) {
                        String[] lcode = lang1[1].split('~');
                        system.debug('############### lcode2  #############' + lcode );
                        
                        //letterRequest.LetterCode = lcode[1];
                        dealerLettercode2 = lcode[1];
                        system.debug('############### dealerLettercode2 #############' + dealerLettercode2 );
                        
                    }
                    
                } else {
                    for (string lang1: con.GP_PayoffLetterCode__c.split(';')) {
                        if (lang1 != null) {
                            String[] lcode = lang1.split('~');
                            if (lcode[0] == UserInfo.getLocale())
                                letterRequest.LetterCode = lcode[1];
                        }
                    }
                }
                system.debug('########## Web service Request ##################' + letterRequest.RequestId + '#' + letterRequest.LetterCode + '#' + letterRequest.CompanyCode + '#' + letterRequest.CountryCode);
            }
        }
        if (!isDealerUser && !isInternalUser) {
            
            wsresponse = getPayoff(letterRequest, 'OEBS', contDetails.name, contDetails.Source__c, false + '', AssetNumberstype, NextInvoiceDate, LateCharges, ProcessingFees, QuoteTermDate, QuoteBuyoutReason, 'Online Payoff Request -' + UserInfo.getFirstName() + UserInfo.getLastName(),ProductDescription ,DueDate);
            system.debug('####QuoteBuyoutReason123' + QuoteBuyoutReason);
            
            system.debug('############### Web service Response #############' + wsresponse); 
            
            if (wsresponse != null)
                result = toolkit.getError(wsresponse);
            
            if (wsresponse == null || result != null) { //Failure
                
                //put the apex severity error message
                
                
                pageRef.getParameters().put('buyoutError','true');
                pageRef.getParameters().put('errMsg',Label.GP_Buyout_Not_Available);
                pageRef.getParameters().put('purpose','Payoff or Disposed Contract');
                return pageRef;
                
            } else if (wsresponse != null || result == null) { //Success - Write an attachment
                successResult = toolkit.getAttachment(wsresponse);
                saveAttachment(successResult);
            }
        } 
        else if (isDealerUser || isInternalUser) {
            QuoteBuyoutReason = getReasonType(reason);
            // QuoteBuyoutReason = reason;
            
            letterRequest.LetterCode = dealerLettercode1;
            system.debug('####dealerLettercode1' + dealerLettercode1);
            wsresponse = getPayoff(letterRequest, 'OEBS', contDetails.name, contDetails.source__c, false + '', AssetNumberstype, NextInvoiceDate, LateCharges, ProcessingFees, QuoteTermDate, QuoteBuyoutReason, 'Online Payoff Request -' + UserInfo.getFirstName() + UserInfo.getLastName(),ProductDescription ,DueDate);
            system.debug('####QuoteBuyoutReason' + QuoteBuyoutReason);
            
            system.debug('############### Web service Response #############' + wsresponse);
            
            
            letterRequest.LetterCode = dealerLettercode2;
            system.debug('####dealerLettercode2' + dealerLettercode2);
            
            wsresponse1 = getPayoff(letterRequest, 'OEBS', contDetails.name, contDetails.source__c, false + '', AssetNumberstype, NextInvoiceDate, LateCharges, ProcessingFees, QuoteTermDate, QuoteBuyoutReason, 'Online Payoff Request -' + UserInfo.getFirstName() + UserInfo.getLastName(),ProductDescription ,DueDate);
            system.debug('####QuoteBuyoutReason1' + QuoteBuyoutReason);
            
            system.debug('############### Web service Response #############' + wsresponse1);
            
            if (wsresponse != null)
                result = toolkit.getError(wsresponse);
            
            if (wsresponse == null || result != null) { //Failure
                
                
                pageRef.getParameters().put('buyoutError','true');
                pageRef.getParameters().put('errMsg',Label.GP_Buyout_Not_Available);
                pageRef.getParameters().put('purpose','Payoff or Disposed Contract');
                return pageRef;
                //put the apex severity error message
                
            } else if (wsresponse != null || result == null) { //Success - Write an attachment
                successResult = toolkit.getAttachment(wsresponse);
                saveAttachment(successResult);
            }
            
            
            
            
            
            if (wsresponse1 != null)
                result = toolkit.getError(wsresponse1);
            
            if (wsresponse1 == null || result != null) { //Failure
                //isError = true;
                
                //put the apex severity error message
                
                pageRef.getParameters().put('buyoutError','true');
                pageRef.getParameters().put('errMsg',Label.GP_Buyout_Not_Available);
                pageRef.getParameters().put('purpose','Payoff or Disposed Contract');
                return pageRef;
                
            } else if (wsresponse1 != null || result == null) { //Success - Write an attachment
                successResult = toolkit.getAttachment(wsresponse1);
                saveAttachment1(successResult);
            }
            
        }
        return null;
    }
    public void getbuyoutPages() {}
    
    public List < SelectOption > getReasonList() {
        List < SelectOption > options = new List < SelectOption > ();
        options.add(new SelectOption('', 'Select '));
        options.add(new SelectOption('Trading In', system.Label.Trading_In));
        options.add(new SelectOption('Alternate Financing', system.Label.Alternate_Financing));
        options.add(new SelectOption('Selling the Equipment', system.Label.Selling_the_Equipment));
        options.add(new SelectOption('Insurance Claim', system.Label.Insurance_Claim));
        options.add(new SelectOption('Other', system.Label.Other));
        
        return options;
    }
    public void requestBuyout1() {
        displayLetter1 = true;
        system.debug('letter : ' + displayLetter1);
    }
    public PageReference saveAttachment(string doc) {
        system.debug('@#######' + doc);
        String linkToDoc;
        //Blob data = EncodingUtil.base64Decode(doc);
        Blob data = Test.isRunningTest() ? Blob.valueOf('ABC') : EncodingUtil.base64Decode(doc);
        string fileName = 'Payoff.pdf';
        list < Document > AttachmentsForDeletion = [select id from Document where folderId = : UserInfo.getUserId() and Name = : fileName limit 1];
        delete AttachmentsForDeletion;
        
        Document fileDoc = null;
        fileDoc = new Document();
        fileDoc.name = fileName;
        fileDoc.body = data;
        fileDoc.folderId = UserInfo.getUserId();
        fileDoc.ContentType = 'application/pdf';
        upsert fileDoc;
        if (GP_Utility.isInternalPortalUser())
            pdfurl = '/servlet/servlet.FileDownload?file=' + fileDoc.id + '&type=pdf';
        else
        {
            pdfurl = '/global/servlet/servlet.FileDownload?file=' + fileDoc.id + '&type=pdf';
            GP_Properties__c urlProp= GP_Properties__c.getValues('GP_PayoffPDFURL');
            pdfurl = urlProp.Long_Value__c + fileDoc.id;
        }
        system.debug('linkToDoc---------------------------------------------' + pdfurl);
        
        return null;
        
    }
    
    public PageReference saveAttachment1(string doc) {
        system.debug('@#######' + doc);
        String linkToDoc;
        //Blob data = EncodingUtil.base64Decode(doc);
        Blob data = Test.isRunningTest() ? Blob.valueOf('test') : EncodingUtil.base64Decode(doc);
        string fileName = 'Payoff1.pdf';
        list < Document > AttachmentsForDeletion = [select id from Document where folderId = : UserInfo.getUserId() and Name = : fileName limit 1];
        delete AttachmentsForDeletion;
        
        Document fileDoc = null;
        fileDoc = new Document();
        fileDoc.name = fileName;
        fileDoc.body = data;
        fileDoc.folderId = UserInfo.getUserId();
        fileDoc.ContentType = 'application/pdf';
        upsert fileDoc;
        if (GP_Utility.isInternalPortalUser())
            pdfurl1 = '/servlet/servlet.FileDownload?file=' + fileDoc.id;
        else
        {
            pdfurl1  = '/global/servlet/servlet.FileDownload?file=' + fileDoc.id;
            GP_Properties__c urlProp= GP_Properties__c.getValues('GP_PayoffPDFURL');
            pdfurl1 = urlProp.Long_Value__c + fileDoc.id;
        }
        system.debug('linkToDoc---------------------------------------------' + pdfurl1);
        return null;
        
    }
    public PageReference sendRequest() {
        system.debug('reason::::' + reason);
        
        
        system.debug('proxyObject.Start_Date__c::::' + proxyObject.Start_Date__c);
        if (reason == null || reason == '' || proxyObject.Start_Date__c == null) {
            if (proxyObject.Start_Date__c == null) {
                ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR, system.Label.GP_Buyout_Date_is_required));
            }
            if (reason == null || reason == '') {
                ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR, system.Label.GP_Buyout_Reason_is_required));
            }
            return ApexPages.currentPage();
        }
        
        
        if (proxyObject.Start_Date__c != null && (proxyObject.Start_Date__c < system.today() || proxyObject.Start_Date__c > system.today().addDays(30))) {
            ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR, system.Label.GP_Buyout_Date_must_be_greater_than_todays_date));
            return ApexPages.currentPage();
        }
        Date myDate = date.newinstance(proxyObject.Start_Date__c.year(), proxyObject.Start_Date__c.month(), proxyObject.Start_Date__c.day());
        system.debug('myDate ::::' + myDate);
        Date NextInvoiceDate = contDetails.Oldest_Reportable_Open_Billable_Date__c; //added by san in request for vishnu
        system.debug('NextInvoice date::::' + NextInvoiceDate);
        
        
        
        if (buyout != null) {
            
            //displayLetter = true;
        }
        
        system.debug('buyout ::::' + buyout);
        system.debug('generatePDF::::');
        generatePDF();
        displayLetter = true;
        return pageRef;
        
    }
    public PageReference renderPDFwithLang() {
        String languageCode = lm.get(buttonLanguage);
        system.debug('*****************' + buttonLanguage + '=====' + languageCode);
        
        PageReference pageRef = renderLetter();
        pageRef.getParameters().put('renderAs', 'PDF');
        pageRef.getParameters().put('localeFromScreen', 'true');
        return pageRef;
    }
    
    public PageReference renderLetter() {
        PageReference pageRef = null;
        return pageRef;
    }
    
    public String getPayoff(GP_Customerlib_EBS_getBuyoutQuote.Letter letterReq, String System_x, String contractNo, String OperatingUnit, 
                            String PartialTermFlag, GP_Customerlib_EBS_getBuyoutQuote.AssetNumbers AssetNumberstype, 
                            Date NextInvoiceDate, decimal LateCharges, decimal ProcessingFees, Date QuoteTermDate,
                            String QuoteBuyoutReason, String RequestedBy, String ProductDescription, Date DueDate) 
    {
        String response = null;
        String ebsInstance = 'UAT2';
        GP_Customerlib_EBS_getBuyoutQuote.BuyoutQuoteRequestType request = new GP_Customerlib_EBS_getBuyoutQuote.BuyoutQuoteRequestType();
        System.debug('request1 :' + request);
        List < String > assetName = new List < String > ();
        GP_Customerlib_EBS_getBuyoutQuote.Assets assetList = new GP_Customerlib_EBS_getBuyoutQuote.Assets();
        List<GP_Customerlib_EBS_getBuyoutQuote.Asset> assets = new List<GP_Customerlib_EBS_getBuyoutQuote.Asset>();
        for (Asset__c a: getAssets()) {
            assetName.add(a.name);
            GP_Customerlib_EBS_getBuyoutQuote.Asset mAsset = new GP_Customerlib_EBS_getBuyoutQuote.Asset();
            mAsset.Make = a.Manufacturer__c;
            mAsset.Model = a.Model__c;
            mAsset.VIN = a.VIN__c != null && a.VIN__c != '' ? a.VIN__c : a.SerialNumber__c;
            mAsset.AssetNumber = a.name;
            assets.add(mAsset);
        }
        assetList.asset = assets;
        AssetNumberstype.AssetNumber = assetName;
        GP_Customerlib_EBS_getBuyoutQuote.BuyoutQuoteResponse response_x = new GP_Customerlib_EBS_getBuyoutQuote.BuyoutQuoteResponse();
        
        GP_Customerlib_EBS_getBuyoutQuote.iib_APP_EBS_getBuyoutQuoteSOAP service = new GP_Customerlib_EBS_getBuyoutQuote.iib_APP_EBS_getBuyoutQuoteSOAP();
        try {
            system.debug('AssetNumberstype Letter Request--->' + letterReq + AssetNumberstype);
            response_x = service.GetBuyoutQuote(letterReq, 'OEBS', contractNo,OperatingUnit, false + '', AssetNumberstype,
                                                QuoteTermDate, QuoteBuyoutReason, LateCharges, ProcessingFees, NextInvoiceDate,
                                                'Online Payoff Request -' + UserInfo.getFirstName() + UserInfo.getLastName(),
                                                ebsInstance,ProductDescription, DueDate, assetList);
            
            /*if(!test.isrunningtest())
            response =service.GetAmortSchedule(letterReq, contractNo, 'OEBS');
            else
            response ='<documentResponse docRequestId="1501602079098" sourceSystem="SF"><documentList><Document num="1"><docType>P</docType><docName>AUOAMAMORTLTR</docName><copies>1</copies><printMode>S</printMode><docDescription>OAM Amortization Letter</docDescription></Document></documentList><Error><ErrorCode/><ErrorDescription>SUCCESS</ErrorDescription><DisplayMessage/></Error><pdfRequest>CnN0YXJ0eHJlZgoxMjMyNgolJUVPRgo=</pdfRequest>';
			*/
            
        } catch (Exception e) {
            system.debug('Payoff Webservice Exception ' + e);
        }
        
        return response_x.DocumentResponse; 
    }
    public static String getPayoff1(GP_Customerlib_EBS_getBuyoutQuote.Letter letterReq, String System_x, String contractNo, String OperatingUnit, 
                                    String PartialTermFlag, GP_Customerlib_EBS_getBuyoutQuote.AssetNumbers AssetNumberstype,
                                    Date NextInvoiceDate, Decimal LateCharges, Decimal ProcessingFees, Date QuoteTermDate,
                                    String QuoteBuyoutReason, String RequestedBy , String ProductDescription , Date DueDate,
                                    GP_Customerlib_EBS_getBuyoutQuote.Assets assets) {
        String response = null;
        String ebsInstance = 'UAT2';
        GP_Customerlib_EBS_getBuyoutQuote.BuyoutQuoteRequestType request = new GP_Customerlib_EBS_getBuyoutQuote.BuyoutQuoteRequestType();
        System.debug('request1 :' + request);
        List < String > assetName = new List < String > ();
        /*for (Asset__c a: getAssets()) {
        assetName.add(a.name);
        }*/
        AssetNumberstype.AssetNumber = assetName;
        GP_Customerlib_EBS_getBuyoutQuote.BuyoutQuoteResponse response_x = new GP_Customerlib_EBS_getBuyoutQuote.BuyoutQuoteResponse();
        
        GP_Customerlib_EBS_getBuyoutQuote.iib_APP_EBS_getBuyoutQuoteSOAP service = new GP_Customerlib_EBS_getBuyoutQuote.iib_APP_EBS_getBuyoutQuoteSOAP();
        try {
            system.debug('AssetNumberstype Letter Request--->' + letterReq + AssetNumberstype);
            
            response_x = service.GetBuyoutQuote(letterReq, 'OEBS', contractNo,OperatingUnit, false + '', AssetNumberstype, QuoteTermDate, QuoteBuyoutReason, LateCharges, ProcessingFees, NextInvoiceDate,  'Online Payoff Request -' + UserInfo.getFirstName() + UserInfo.getLastName(), ebsInstance ,ProductDescription ,DueDate,assets);
            
            /*if(!test.isrunningtest())
            response =service.GetAmortSchedule(letterReq, contractNo, 'OEBS');
            else
            response ='<documentResponse docRequestId="1501602079098" sourceSystem="SF"><documentList><Document num="1"><docType>P</docType><docName>AUOAMAMORTLTR</docName><copies>1</copies><printMode>S</printMode><docDescription>OAM Amortization Letter</docDescription></Document></documentList><Error><ErrorCode/><ErrorDescription>SUCCESS</ErrorDescription><DisplayMessage/></Error><pdfRequest>CnN0YXJ0eHJlZgoxMjMyNgolJUVPRgo=</pdfRequest>';
            */
            
        } catch (Exception e) {
            system.debug('Payoff Webservice Exception ' + e);
        }
        
        return response;
    }
}