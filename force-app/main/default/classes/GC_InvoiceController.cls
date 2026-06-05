public with sharing class GC_InvoiceController extends GC_CA_DomainLayer{
     
	public static final String INVOICE ='Invoice';
    public static final String CUSTOMER_STATEMENT ='Customer_Statement';
    public static final string INVOICELETTER = 'ORDS_InvoiceLetterCode';
        
    @AuraEnabled
    public static Contract_c__c getContractDetails(Id cId) {
        contract_c__c contract = [select Id, Name, Account__r.Name, Account__r.RR_CCID__c, source__c,CurrencyIsoCode, Country_Code__c from contract_c__c where id = :cId WITH USER_MODE]; 
        // Added CurrencyISO Code to send currency code of contract to MCF Invoices - ALM2685 - SM
        System.debug('Contract' + contract);
        return contract;
    }

    @AuraEnabled
    public static GC_Utility.userInfoWrapper getUserInfo() {
        GC_Utility.userInfoWrapper result = new  GC_Utility.userInfoWrapper();
        boolean isDealer = GC_Utility.isDealerPortalUser();
        if(isDealer){
            result = GC_Utility.getUserInfo();
        }
        return result;
    }

    @AuraEnabled
    public static GC_Utility.GtmAcctInfo getAccountInfo(){
        GC_Utility.GtmAcctInfo result = new GC_Utility.GtmAcctInfo();
        result = GC_Utility.getAccountInfo(GC_Utility.CurrentUser.Contact.AccountId);
        return result;
    }
    
    @AuraEnabled
    public static TA_Country__c getCountrySettings(){
        return GC_Utility.getCountrySettings();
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
            String pageName = 'gc-invoice';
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
    
    //US 10174
    @AuraEnabled
    public static List<GC_Web_GetInvoices.InvoiceDetails> getInvoicesData(Id cId,String invoiceView) {
        try{
            //Contract_c__c contract = [select name, source__c from contract_c__c where id =: cId];
            Contract_c__c contract = [select name, source__c, HOV_Invoices__c, Profit_Center_Code__c,Country_Code__c from contract_c__c where id =: cId WITH USER_MODE];
            String ebsInstance = [select EBS_Instance__c from EBS_Instance__mdt where DeveloperName =: INVOICE WITH USER_MODE].EBS_Instance__c;
            
            Map<String, Object> paramMapInvoiceReq=new Map<String, Object>{
                        'transactionId'=>contract.name,
                        'sourceId'=>null,
                        'operatingUnit'=>contract.source__c,
                        'contractNumber'=>contract.name,
                        'ebsInstance'=>ebsInstance
                       };
            
            System.debug('paramMapInvoiceReq: '+paramMapInvoiceReq);               
            GC_Web_GetInvoices.WebResponse invoiceData = GC_Web_GetInvoices.getInvoiceInfo(paramMapInvoiceReq);
            System.debug('invoiceData: '+invoiceData); 
            if( invoiceData != null && invoiceData.resp != null && invoiceData.resp.invoiceList != null){
                 List<GC_Web_GetInvoices.InvoiceDetails> invoiceList= invoiceData.resp.invoiceList;
                string invoiceNums;
                for (GC_Web_GetInvoices.InvoiceDetails inv : invoiceList){
                    invoiceNums += ',' + inv.invoiceNumber;
                }
                GP_ContractSharing gpShare = new GP_ContractSharing();
                if (invoiceNums != null && (contract.HOV_Invoices__c == null || invoiceNums != contract.HOV_Invoices__c)){
                    gpShare.updateContractInvoices(contract, invoiceNums);
                }
                System.debug('the size at init ' + invoiceList.size());
                return getInvoiceDataPages(contract, invoiceList,invoiceView);
            }            
           return null;
        }
    	catch(Exception e){
            System.debug(Logginglevel.ERROR, e.getMessage());
            logError(e,'getInvoicesData','');
            throw new AuraHandledException(e.getMessage());
        }
    }
    
    
    //SP 10_01 ends
    @AuraEnabled
    public static List<GP_hovIntegration.hovDocument> getInvoices(Id cId) {
        
        List<GP_hovIntegration.hovDocument> invoiceList = new List<GP_hovIntegration.hovDocument>();
        string invoiceNums;
        System.debug('contract ID is ' + cId);
        Contract_c__c contract = [select name, source__c, HOV_Invoices__c, Profit_Center_Code__c,  Account__r.name, Account__r.Id, currencyIsoCode from contract_c__c where id =: cId WITH USER_MODE];
        User u = [select Country__c from user where id = :UserInfo.getUserId() WITH USER_MODE];
        Account acc = [select id, name, CCAN__c from account where id =: contract.Account__r.id WITH USER_MODE];
        String customerNumber = acc.CCAN__c;

        system.debug('current contract = ' + contract.Name);
        system.debug('current contract list = ' + contract);
        string profitcentercode = String.isNotBlank(contract.Profit_Center_Code__c) ? contract.Profit_Center_Code__c.substring(0,4) : contract.Profit_Center_Code__c;
		string SourceDatabase = contract.source__c;
        system.debug('SourceDatabase SourceDatabase = ' + SourceDatabase);
       

        GP_hovIntegration HI =  new GP_hovIntegration();
        string SourceCountry = u.Country__c;
        try {
            if (contract.source__c.startswith('CA'))
            {
                SourceCountry = 'CANADA';
            }
            
            invoiceList = HI.getInvoices(contract.name,customerNumber, SourceCountry, profitcentercode, SourceDatabase );
            system.debug('#@Invoice List size: ' + invoiceList.size());
            system.debug('#@Invoice List: ' + invoiceList);
        
            //Make note of all the invoice numbers for this contract and save to HOV field.
            // this is used later on the invoice details page to decide whether or not to render a PDF link
            for (GP_hovIntegration.hovDocument inv : invoiceList){
                invoiceNums += ',' + inv.CA_GIN;
            }
            GP_ContractSharing gpShare = new GP_ContractSharing();
            if (invoiceNums != null && (contract.HOV_Invoices__c == null || invoiceNums != contract.HOV_Invoices__c)){
                gpShare.updateContractInvoices(contract, invoiceNums);
            }
            System.debug('the size at init ' + invoiceList.size());
            return getInvoicePages(contract, invoiceList);            
        }
        catch (System.CalloutException coe){
            string error = 'Summary constructor: '+ coe.getMessage() + ' Trace: ' + coe.getStackTraceString();
            system.debug('Error: ' + error);
            GP_Utility.sendEmail(error); 
            throw coe;
        }       
        
    }
    
    private static List<GP_hovIntegration.hovDocument> getInvoicePages(Contract_c__c contract, GP_hovIntegration.hovDocument[] invoiceList) {    
        
        system.debug('contract' + contract);
        system.debug('contract.id' + contract.id);
        string ProfitCode = contract.Profit_Center_Code__c;
        system.debug('current ProfitCode = ' + ProfitCode);
        string profitcentercode = String.isNotBlank(contract.Profit_Center_Code__c) ? contract.Profit_Center_Code__c.substring(0,4) : contract.Profit_Center_Code__c;
		string SourceDatabase = contract.source__c;
        system.debug('SourceDatabase SourceDatabase = ' + SourceDatabase);        
         Boolean isFCC;
        if (profitcentercode == '006 US - Direct'){
             isFCC = true;
            
        } else{
             isFCC = false;

            
        }
                              system.debug('isFCC isFCC = ' + isFCC);

        try{
            Boolean isSandbox = [Select isSandbox from Organization].isSandbox;
            List<GP_hovIntegration.hovDocument> invoicePages = new List<GP_hovIntegration.hovDocument>();
            system.debug('##@Invoice List is ' + invoiceList);                      
            if(invoiceList!=null){
                if(invoiceList.size()>=0){
                            system.debug('invoice list size ' + invoiceList.size());                
                    List<GP_hovIntegration.hovDocument> workingList = new List<GP_hovIntegration.hovDocument>();                                
                    workingList.addAll(invoiceList);                    
                    if(workingList.size()>0){
                        for(GP_hovIntegration.hovDocument xp:workingList){
                            if(isSandbox){
                                xp.COMMUNITY_URL = '../apex/mycatfinancial/GC_InvoicePDF?recordid=' + contract.Id + '&invoiceNum=' + xp.CA_GIN + '&source=' + contract.source__c  + '&isFCC=' + isFCC + '&ProfitCode=' + ProfitCode + + '&SourceDatabase=' + SourceDatabase;
                            }else{
                                xp.COMMUNITY_URL = '/apex/GC_InvoicePDF?recordid=' + contract.Id + '&invoiceNum=' + xp.CA_GIN + '&source=' + contract.source__c + '&isFCC=' + isFCC + '&ProfitCode=' + ProfitCode + + '&SourceDatabase=' + SourceDatabase;
                            }
                               
                            invoicePages.add(xp);
                         }
                    }

                }       
            }                
            return invoicePages;
            
        }catch (Exception e){
            string error = 'getinvpages : '+ e.getMessage() + ' Trace: ' + e.getStackTraceString();
            system.debug('Error: ' + error);
            GP_Utility.sendEmail(error);
            throw e;
        } 
    
    }
    
    private static List<GC_Web_GetInvoices.InvoiceDetails> getInvoiceDataPages(Contract_c__c contract, List<GC_Web_GetInvoices.InvoiceDetails> invoiceList, String invoiceView) {        
        system.debug('contract' + contract);
        system.debug('contract.id' + contract.id);
        string ProfitCode = contract.Profit_Center_Code__c;
        system.debug('current ProfitCode = ' + ProfitCode);
        string profitcentercode = String.isNotBlank(contract.Profit_Center_Code__c) ? contract.Profit_Center_Code__c.substring(0,4) : contract.Profit_Center_Code__c;
		string SourceDatabase = contract.source__c;
        system.debug('SourceDatabase SourceDatabase = ' + SourceDatabase);        
         Boolean isFCC;
        if (profitcentercode == '006 US - Direct'){
             isFCC = true;
            
        } else{
             isFCC = false;

            
        }
                              system.debug('isFCC isFCC = ' + isFCC);

        try{
            Boolean isSandbox = [Select isSandbox from Organization].isSandbox;
            List<GP_hovIntegration.hovDocument> invoicePages = new List<GP_hovIntegration.hovDocument>();
            GP_hovIntegration.hovDocument invoicePage = new GP_hovIntegration.hovDocument();
            system.debug('##@Invoice List is ' + invoiceList);                      
            if(invoiceList!=null){
                if(invoiceList.size()>=0){
                            system.debug('invoice list size ' + invoiceList.size());                
                
                        for(GC_Web_GetInvoices.InvoiceDetails inv:invoiceList){
                          /*if(isSandbox){
                                inv.communityUrl ='../apex/mycatfinancial/GC_InvoiceDataPDF?invoiceNum=' + inv.invoiceNumber + '&source=' + contract.source__c  + '&transactionId=' +  contract.name  + '&isFCC=' + isFCC + '&ProfitCode=' + ProfitCode + + '&SourceDatabase=' + SourceDatabase;
                                }
                            else{
                                inv.communityUrl = '/apex/GC_InvoiceDataPDF?invoiceNum=' + inv.invoiceNumber + '&source=' + contract.source__c + '&transactionId=' +  contract.name  +  '&isFCC=' + isFCC + '&ProfitCode=' + ProfitCode + + '&SourceDatabase=' + SourceDatabase;
                            }*/
                             String  pathPrefix = getPathPrefix();
                             pathPrefix = pathPrefix.replace('/s',''); 
                             //String resourceUrl = 'invoiceNum=' + inv.invoiceNumber + '&source=' + contract.source__c + '&transactionId=' +  contract.name  + '&contractCountry=' +  contract.Country_Code__c  + '&isFCC=' + isFCC + '&ProfitCode=' + ProfitCode + + '&SourceDatabase=' + SourceDatabase;
                             String resourceUrl = 'source=' + contract.source__c + '&contractId='+ contract.id + '&invoiceNum=' + inv.invoiceNumber + '&transactionId=' +  contract.name  + '&contractCountry=' +  contract.Country_Code__c  + '&isFCC=' + isFCC + '&ProfitCode=' + ProfitCode + '&SourceDatabase=' + SourceDatabase;
                           
                             String pathUrl;
                             
                             if(invoiceView == 'getFrInvoices'){
                                pathUrl= '/apex/mycatfinancial/GC_InvoiceDetailsPDF?';
                             }else{
                                pathUrl= '/apex/mycatfinancial/GC_InvoiceDataPDF?';
                             }

                             String encodedUrl=EncodingUtil.urlEncode(resourceUrl, 'UTF-8');
                             system.debug('pathPrefix is ' + pathPrefix); 
                             inv.communityUrl=pathPrefix+pathUrl+encodedUrl;
                             System.debug('inv.communityUrl'+inv.communityUrl);
                         }

                }       
            }                
            return invoiceList;
            
        }catch (Exception e){
            string error = 'getinvpages : '+ e.getMessage() + ' Trace: ' + e.getStackTraceString();
            system.debug('Error: ' + error);
            GP_Utility.sendEmail(error);
            throw e;
        } 
    
    }
    @AuraEnabled
    public static string getPathPrefix() {
        String sitePrefix = Site.getPathPrefix();
        System.debug('sitePrefix: '+sitePrefix);
        return sitePrefix;
    }
    
    @AuraEnabled
    public static string getUrlToRedirect() {
        String redirectUrl = GP_Properties__c.getInstance('MCF_ErrorPageURL').long_value__c;
        System.debug('redirectUrl: '+redirectUrl);
        return redirectUrl;
    }
    
    public PageReference getFrInvoices() {
        try {
            // We need to process the Parameters comming in the URL because 
            // if we try to get the parameters using the ApexPages.CurrentPage().getParameters().get('contractId'); syntax 
            // we are getting an error caused by an extra character (=) comming in the URL. In the method below we cast 
            // the map<string><string> from getParamaters to a String and then extract the two values needed (contractId and invoiceNumber) 

            Map<String,String> resourceMap = ApexPages.CurrentPage().getParameters();
            String resourseUrl = String.valueOf(resourceMap); 

            // remove `{}` to keep just the parameters
            resourseUrl = resourseUrl.substring(1, resourseUrl.length() - 1);

            // convert to list splited by  "&"
            List<String> parameters = resourseUrl.split('&');

            String contractId = '';
            String invoiceNumber = '';

            
            for (String param : parameters) {
                // split in key value pairs 
                List<String> keyValue = param.split('=');
                // Check if the key is contractId o invoiceNum and assing the value
                if (keyValue[0] == 'contractId') {
                    contractId = keyValue[1];
                } else if (keyValue[0] == 'invoiceNum') {
                    invoiceNumber = keyValue[1];
                }
            }
 
        	Contract_c__c contract = [select name, CCAN__c, Country_Code__c, SOURCE__c, Account__r.CCAN__c from contract_c__c where id =: contractId WITH USER_MODE];
            
            String ebsInstance = [select EBS_Instance__c from EBS_Instance__mdt where DeveloperName =: CUSTOMER_STATEMENT WITH USER_MODE].EBS_Instance__c;
            System.debug('ebs'+ ebsInstance + 'and contract' + contract); 
            
            Date dateFrom = Date.today().addDays(-15);
            Date dateTo = Date.today().addDays(15);
            
            TA_Country__c country = GC_Utility.getCountrySettings();
            
            String countryCode;            
            countryCode = country.Country_Code__c;
            if(!String.isBlank(contract.Country_Code__c)){
                countryCode = contract.Country_Code__c;
            }
            String letterCodeName = countryCode + '_' + INVOICELETTER;
            system.debug('New Letter Code' + letterCodeName);
            String letterCode = '';

            List<Letter_Reference_Table__mdt> letterCodeList = [
                SELECT Letter_Code__c, Country_Code__c, Letter_Name__c
                FROM Letter_Reference_Table__mdt 
                WHERE Country_Code__c = :countryCode AND Letter_Name__c = :letterCodeName WITH USER_MODE
                LIMIT 1
            ];
            if (!letterCodeList.isEmpty()) {
                letterCode = letterCodeList[0].Letter_Code__c;
            }
             system.debug('Final Letter Code---->' +letterCode);
           // String letterCode = 'EBS_'+ contract.Country_Code__c + '_TAX_INVOICE';
            Map<String, Object> paramMapInvoiceReq=new Map<String, Object>{
                            'transactionId'=>contract.name,
                            'accountNumber'=>contract.Account__r.CCAN__c,
                            'sourceDb' => contract.SOURCE__c,
                            'countryCode' => countryCode,
                            'dateFrom'=>dateFrom,
                            'dateTo'=>dateTo,
                            'ebsInstance'=>ebsInstance,
                            'contractNumber'=>contract.name,
                            'invoiceNumber'=> invoiceNumber,
                            'letterCode'=>letterCode
                           };  
             
            GC_Web_GetCustomerStatement.WebResponse result = GC_Web_GetCustomerStatement.getCustomerStatementInfo(paramMapInvoiceReq);
            system.debug('result: ' + result);
            
        	    String pdfurl;
            if(result.isSuccess == true && result.resp != null){
                system.debug('@#######'+result.resp.customerStatementPDF);
                
                String linkToDoc;
                Blob data = EncodingUtil.base64Decode(result.resp.customerStatementPDF);
                System.debug('data: '+data);
                string fileName = 'Invoice.pdf'; 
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
                pdfurl = '/servlet/servlet.FileDownload?file=' + fileDoc.id + '&type=CustomerStatement_pdf';
                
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

 	@AuraEnabled
    public static TA_Country__c getCountrySettingForContract(Id cId) {
        TA_Country__c country = new TA_Country__c();
        contract_c__c contract = [select Id, Name, Country_Code__c from contract_c__c where id = :cId WITH USER_MODE]; 
        if (contract != null && contract.Country_Code__c!=null) {
            country = [select Id, Name, Country_Code__c, GC_Invoice_View__c from TA_Country__c where Country_Code__c = :contract.Country_Code__c WITH USER_MODE];
            if (country != null && country.GC_Invoice_View__c!=null) {
               return country;
            }   
            else{return null;}
        }
        else{
            country = GC_Utility.getCountrySettings();
            return country;
        }
    }
    
    @AuraEnabled
    public static String getPDFMobileFromHovIntegration(String invoiceNum, String country, String isFCC, String ProfitCode, String Database,Id recordId) {    
        list<sObject> accCheck = AccessControllUtil.AccessCheck(recordId);
        if (accCheck.size() == 0){
            return null;
        }

        List<GP_hovIntegration.hovDocument> invoiceList = GC_InvoicePDF.getInvoicesMobile(recordId);
        ProfitCode = String.isNotBlank(ProfitCode) ? ProfitCode.substring(0,4) : ProfitCode;

        GP_hovIntegration HI = new GP_hovIntegration();
        PageReference PageRef = null;
    
        for(GP_hovIntegration.hovDocument inv : invoiceList){
            System.debug(inv.CA_GIN); 

            if(inv.CA_GIN == invoiceNum){
                PageRef = HI.getPDF(invoiceNum, country, isFCC, ProfitCode, Database); 
                break;
            } else {
                continue;
            }
        }
        return PageRef.getUrl();
    }
}