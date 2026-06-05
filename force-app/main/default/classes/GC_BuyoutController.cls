/**
* @author  dbacher, salesforce.com
* @date    8/23/18
* @group   
*
* @description
* Summary:      Copied from GP_BuyoutController due to ApexPage references
* Test Class:   GC_BuyoutControllerTest
*
* @changes
* -----------------------------------------------------------------------------
* Date         Developer           Description
* -----------------------------------------------------------------------------
* 8/23/18      dbacher     
*/

public with sharing class GC_BuyoutController {
    
    public static String amountToPay { get; set; }
    private static final String FILE_NAME_1 = 'Payoff.pdf';
    private static final String FILE_NAME_2 = 'Payoff1.pdf';
    public static boolean twoLanguages = False;
    private static final String EBS_ERROR_TEST_CASE = 'EBS: Error Test case';
    private static final String EBS_UNHANDLED_TEST_CASE = 'Unhandled Test case';
    
    @AuraEnabled
    static public Contract_c__c getContract(String contractId) {
        contractId = string.escapeSingleQuotes(contractId); // added shankar
        try{
            list<sObject> contractAccess = AccessControllUtil.AccessCheck(contractId);
            if(contractAccess.size() == 0){
                throw new AuraHandledException(System.Label.GC_Insufficient_access);
            }
            Contract_c__c contract = [
                SELECT Id, Name, Account__r.Name, Account_Name__c, Source__c, Branch__c, Oldest_Reportable_Open_Billable_Date__c,Product_Description__c,Next_Invoice_Date__c, Branch_Code__c, Country_Code__c, CurrencyIsoCode, Active_Assets__c,Payments_Made__c
                FROM Contract_c__c
                WHERE Id = :contractId WITH USER_MODE
                LIMIT 1
            ];
            // added with user_mode shankar
            return contract;
            
        }catch(exception ex){
            System.debug('Exception trace-'+ex.getStackTraceString()+ 'Error msg --' + ex.getMessage());
            throw new AuraHandledException(ex.getMessage());
        }
    }
    
    @AuraEnabled
    public static TA_Country__c getCountrySettings(){
        return GC_Utility.getCountrySettings(); 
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
    public static String getErrorText(String ebsError){       
      List<GC_NEUR_Payoff__mdt> neurMetadataList = [SELECT DeveloperName,
                                                            English_Version__c,
                                                            Dutch_Version__c,
                                                            EBS_Message_Format__c
	                                                 FROM GC_NEUR_Payoff__mdt
                                                     WITH USER_MODE];  
   
        String currentUserLanguage = UserInfo.getLanguage();
        String resultText = '';
        String ebsErrorFormatted = '';
        String errorPrefix = '';

        for (GC_NEUR_Payoff__mdt neurError : neurMetadataList) {
            errorPrefix = String.isEmpty(neurError.EBS_Message_Format__c) ? 'EBS :' : neurError.EBS_Message_Format__c;
            ebsErrorFormatted = ebsError.remove(errorPrefix);
            if (neurError.English_Version__c.contains(ebsErrorFormatted)){
                if (currentUserLanguage == 'nl_NL'){
                    resultText = neurError.Dutch_Version__c;
                    break;
                }
                else {
                    resultText = neurError.English_Version__c;
                    break;
                }
            }
        }

        //Added this in case there are EBS messages we do not have in the metadata yet
        if (resultText == '') {
            resultText = ebsErrorFormatted;
        }
        return resultText;
    }
    
    @AuraEnabled
    public static DataWrapper sendRequest(String throughDateString, String payoffReason, Contract_c__c contDetails, Boolean isMobile){
        throughDateString = string.escapeSingleQuotes(throughDateString);
        payoffReason = string.escapeSingleQuotes(payoffReason);
        try{
            list<sObject> contractAccess = AccessControllUtil.AccessCheck(contDetails.Id);
                if(contractAccess.size() == 0){
                    throw new AuraHandledException(System.Label.GC_Insufficient_access);
                }        
            DataWrapper result = new DataWrapper();
            Date throughDate = Date.valueOf(throughDateString);
            System.debug('throughDate ' + throughDate);
            System.debug('payoffReason ' + payoffReason);
            TA_Country__c getCountrySetting = GC_Utility.getCountrySettings();  
            if(getCountrySetting.GC_PayoffMonthCheck__c != true){                
            if (throughDate != null && (throughDate < System.today() || throughDate > System.today().addDays(30))) {
                result.isSuccess = false;
                result.message = Label.GP_Buyout_Date_must_be_greater_than_todays_date;
                return result;
            }}
            // Added by Avinash starts ALM 2762
            // Contract_c__c> lstOfContracts1 = new List<Contract_c__c>();
            Contract_c__c contractDetails = [SELECT id, Net_Investment__c, Source__c from Contract_c__c where ID=:contDetails.Id WITH USER_MODE]; //added with usermode Shankar
            //TA_Country__c getCountrySetting = GC_Utility.getCountrySettings();
            if(getCountrySetting.Net_Investment_Check__c == TRUE && contractDetails.Net_Investment__c <=100)
            {
                System.debug('Inside Error');
                throw new AuraHandledException(Label.GP_Buyout_Canada_Payoff);   
            }
            // Added by Avinash Ends ALM 2762
            
            //US 61766
            String pdfGenerationErrors = generatePDF(throughDate, payoffReason, contDetails, result, isMobile);
            if (pdfGenerationErrors != null) {
                if(pdfGenerationErrors.contains('EBS') ) {
                    result.isSuccess = false;
                    result.message = pdfGenerationErrors.replace('EBS: ', '');
                    return result;
                } else if(pdfGenerationErrors == 'success') {
                    result.isSuccess = true;
                } else {
                    result.isSuccess = false;
                    result.message = pdfGenerationErrors;
                    return result;
                }
               
            }
            //write method for payment section for payoff (pass total amount)
            result.displayLetter = true;
            
        
            result.TotalBuyoutAmount = TotalBuyoutAmount;
            
            result.assets = getAssets(contDetails.Id);
                        
            string CountryCode = contDetails.SOURCE__c.substring(0,2);

            if(CountryCode == 'US'){
                result.wireAddress = GC_WesternUnion.getWireAddress(contDetails.SOURCE__c, contDetails.Branch__c);
                result.overnightAddress = GC_WesternUnion.getOvernightAddress(contDetails.SOURCE__c, contDetails.Branch__c);
                result.speedpay = GC_WesternUnion.getIsSpeedpay(contDetails.SOURCE__c, contDetails.Branch__c);
            }
            return result;        
        }catch(exception ex){
            // US 61766
            throw new AuraHandledException(ex.getMessage());
        }
    }
    // payoff payment section starts here
    private static Decimal getDecimal(String valueString){
        Decimal value = 0;
        if(String.isNotBlank(valueString)){
            value = Decimal.valueOf(valueString);
        }
        return value;
    }
    
    private static String generatePDF(Date throughDate, String payoffReason, Contract_c__c contDetails, DataWrapper dataWrapper, Boolean isMobile) {
        
        
        if(Test.isRunningTest() && payoffReason == 'Test Case Failure'){
            return EBS_ERROR_TEST_CASE;
        }
        if(Test.isRunningTest() && payoffReason == 'Test Case Unhandled'){
            return EBS_UNHANDLED_TEST_CASE;
        }
        
        GP_PDF_Utility toolkit = new GP_PDF_Utility();
        Map<String, String> lm = new Map<String, String>();
        
        String dealerLettercode1, dealerLettercode2;
        String QuoteBuyoutReason = GP_BuyoutController.getReasonType(payoffReason);
        
        String wsresponse, wsresponse1, result, successResult, RequestedBy;
        Date QuoteTermDate = throughDate;
        String ebsInstance = 'UAT2';
        //String ebsInstance = [select EBS_Instance__c from EBS_Instance__mdt where DeveloperName = 'Buyout_Letters'].EBS_Instance__c;
        Date NextInvoiceDate = contDetails.Oldest_Reportable_Open_Billable_Date__c; //added by san in request for vishnu
        String ProductDescription = contDetails.Product_Description__c;//3345 
        Date DueDate = contDetails.Next_Invoice_Date__c;//3345
        Decimal LateCharges = 0;
        Decimal ProcessingFees = 0;
        
        GP_Customerlib_EBS_getBuyoutQuote.Letter letterRequest = new GP_Customerlib_EBS_getBuyoutQuote.Letter();
        GP_Customerlib_EBS_getBuyoutQuote.AssetNumbers AssetNumberstype = new GP_Customerlib_EBS_getBuyoutQuote.AssetNumbers();
        
        List<GP_CountrySettings__c> vals = GP_CountrySettings__c.getAll().values();
        vals.sort();
        for (GP_CountrySettings__c con: vals) {
            string CountryCode = contDetails.SOURCE__c.substring(0,2);
            
            /* Contract_SourceDB__c is a new field on GP_CountrySettings__c created for US 12639*/
            if(!String.isBlank(con.Contract_SourceDB__c)){
                if(con.Contract_SourceDB__c == contDetails.SOURCE__c){
                    CountryCode = con.GP_Country_Code__c; 
                }
                else{
                    CountryCode =' ';
                }
            }
            
            if (CountryCode == 'UK'){
                CountryCode = 'GB';                         
            }
            else
            {
                CountryCode = CountryCode;
            }
            
            System.debug('Country code After conversion Source Database'+ CountryCode);
            
            if (con.GP_Country_Code__c == CountryCode) {
                system.debug('------>'+con+'@@@@@@@@###'+con.GP_Available_languages__c+'--->'+con.name);
                String[] lang = con.GP_Available_languages__c.split(';',-1);
                System.debug('lang*****'+lang);
                
                if (lang.size() >= 1 && lang[0] != null) {
                    dataWrapper.lang1 = GP_Utility.getEndonym(lang[0]);
                    System.debug('lang1*****'+dataWrapper.lang1);
                    System.debug('langlang[0]*****'+lang[0]);
                    
                    lm.put(dataWrapper.lang1, lang[0]);
                }
                
                if (lang.size() == 2 && lang[1] != null) {
                    dataWrapper.lang2 = GP_Utility.getEndonym(lang[1]);
                    lm.put(dataWrapper.lang2, lang[1]);
                }
                
                letterRequest.RequestId = '' + System.currentTimeMillis();
                letterRequest.CompanyCode = con.GP_PayoffCompanyCode__c;
                letterRequest.CountryCode = con.GP_PayoffCountryCode__c;
                
                if (dataWrapper.isDealerUser || dataWrapper.isInternalUser) {
                    String[] lang1 = con.GP_PayoffLetterCode__c.split(';');
                    
                    if (lang1[0] != null) {
                        String[] lcode = lang1[0].split('~');
                        dealerLettercode1 = lcode[1];
                    }
                    if (lang1.size() > 1 && lang1[1] != null) {
                        String[] lcode = lang1[1].split('~');
                        dealerLettercode2 = lcode[1];
                    }
                } 
                else {
                    for (String lang1: con.GP_PayoffLetterCode__c.split(';')) {
                        if (lang1 != null) {
                            String[] lcode = lang1.split('~');
                            if (lcode[0] == UserInfo.getLocale()) {
                                letterRequest.LetterCode = lcode[1];
                            }
                        }
                    }
                }
                System.debug('########## Web service Request ##################' + letterRequest.RequestId + '#' + letterRequest.LetterCode + '#' + letterRequest.CompanyCode + '#' + letterRequest.CountryCode);
            }
        }
        
        if (!dataWrapper.isDealerUser && !dataWrapper.isInternalUser) {
            wsresponse = getPayoff(letterRequest, 'OEBS', contDetails.Id, contDetails.Name, 'false', AssetNumberstype, NextInvoiceDate, LateCharges, ProcessingFees, QuoteTermDate, QuoteBuyoutReason, 'Online Payoff Request -' + UserInfo.getFirstName() + UserInfo.getLastName(), ebsInstance,ProductDescription ,DueDate);
            
            if (wsresponse != null){ 
                result = toolkit.getError(wsresponse);
            }
            
            //Failure
            if (wsresponse == null || result != null) {
                // US 61766
                return result;
            }
            else if (wsresponse != null || result == null) { //Success - Write an attachment
                successResult = toolkit.getAttachment(wsresponse);
                dataWrapper.pdfurl = isMobile ? saveAttachmentMobile(FILE_NAME_1, successResult) : saveAttachment(FILE_NAME_1, successResult);
            }
        }
        else if (dataWrapper.isDealerUser || dataWrapper.isInternalUser) {
            QuoteBuyoutReason = GP_BuyoutController.getReasonType(payoffReason);
            letterRequest.LetterCode = dealerLettercode1;
            letterRequest.LetterCode2 = dealerLettercode2;
            // Code Changed By Avinash for 2 Callouts starts for ALM 2847
            wsresponse = getPayoff(letterRequest, 'OEBS', contDetails.Id, contDetails.Name, 'false', AssetNumberstype, NextInvoiceDate, LateCharges, ProcessingFees, QuoteTermDate, QuoteBuyoutReason, 'Online Payoff Request -' + UserInfo.getFirstName() + UserInfo.getLastName(), ebsInstance,ProductDescription ,DueDate);
            List<String> lstOfwsResponse = new List<String>();
            if(wsresponse!= NULL) {
                lstOfwsResponse = wsresponse.split('<<<>>>');    
            }            
            if(!lstOfwsResponse.isEmpty() && lstOfwsResponse.size()>1) {
                wsresponse = lstOfwsResponse[0];
                wsresponse1 = lstOfwsResponse[1];
            }
  
            // Code Changed By Avinash for 2 Callouts ends for ALM 2847
            if (wsresponse != null){
                result = toolkit.getError(wsresponse);
            }
            
            //Failure
            if (wsresponse == null || result != null) {
                // US 61766
                return result;
            }
            else if (wsresponse != null || result == null) { //Success - Write an attachment
                successResult = toolkit.getAttachment(wsresponse);
                dataWrapper.pdfurl = isMobile ? saveAttachmentMobile(FILE_NAME_1, successResult) : saveAttachment(FILE_NAME_1, successResult);
            }
            
            if (wsresponse1 != null){
                result = toolkit.getError(wsresponse1);
            }
            if(lstOfwsResponse.size()>1) {
                //Failure
                if (wsresponse1 == null || result != null) {
                    // US 61766
                    return result;
                }
                //Success - Write an attachment
                else if (wsresponse1 != null || result == null) {
                    successResult = toolkit.getAttachment(wsresponse1);
                    dataWrapper.pdfurl1 = isMobile ? saveAttachmentMobile(FILE_NAME_2, successResult) : saveAttachment(FILE_NAME_2, successResult);
                }
            } 
        }
        return 'success';
    }
    
    private static String getPayoff(GP_Customerlib_EBS_getBuyoutQuote.Letter letterReq, String System_x, String contractId, String contractNo, String PartialTermFlag, GP_Customerlib_EBS_getBuyoutQuote.AssetNumbers AssetNumberstype, Date NextInvoiceDate, decimal LateCharges, decimal ProcessingFees, Date QuoteTermDate, String QuoteBuyoutReason, String RequestedBy, String ebsInstance ,String ProductDescription , Date DueDate) {
        // updated shankar 1) added try catch to the top and added return null if exception or no contract found CSIRT#897 9/17/24
        try {  
            String response = null;
            // Added shankar 9/17/24 : CSIRT#987
            contractId = String.escapeSingleQuotes(contractId);
            // Added By Avinash for 2 Callouts starts for ALM 2847
            String resToBeSent = '';
            // Added By Avinash for 2 Callouts ends for ALM 2847
            System.debug('### Test getPayoff');
            GP_Customerlib_EBS_getBuyoutQuote.BuyoutQuoteResponse response_x = new GP_Customerlib_EBS_getBuyoutQuote.BuyoutQuoteResponse();
            GP_Customerlib_EBS_getBuyoutQuote.BuyoutQuoteRequestType request = new GP_Customerlib_EBS_getBuyoutQuote.BuyoutQuoteRequestType();
            System.debug('request1 :' + request);
            List < String > assetName = new List < String > ();
            GP_Customerlib_EBS_getBuyoutQuote.Assets assetList = new GP_Customerlib_EBS_getBuyoutQuote.Assets();
            List<GP_Customerlib_EBS_getBuyoutQuote.Asset> assets = new List<GP_Customerlib_EBS_getBuyoutQuote.Asset>();
            // Updated : Shankar
            list<Contract_c__c> contract = [
                SELECT Id, Name, Payments_Made__c, Source__c
                FROM Contract_c__c
                WHERE Id = :contractId WITH USER_MODE
                LIMIT 1
            ];
            if(contract.isEmpty()){
                return null;
            }
            for (Asset__c a: getAssets(contract[0].Id)) {
                assetName.add(a.name);
                GP_Customerlib_EBS_getBuyoutQuote.Asset mAsset = new GP_Customerlib_EBS_getBuyoutQuote.Asset();
                mAsset.Make = a.Manufacturer__c;
                mAsset.Model = a.Model__c;
                mAsset.VIN = a.VIN__c != null && a.VIN__c != '' ? a.VIN__c : a.SerialNumber__c;
                mAsset.AssetNumber = a.name;
                mAsset.Description = a.Description__c;
                mAsset.Manufacturer = a.Manufacturer__c;
                mAsset.EquipmentCost = ConverterUtil.toString(a.Equipment_Cost__c);
                mAsset.SerialNumber = a.SerialNumber__c;
                assets.add(mAsset);
            }
            assetList.Asset = assets;
            AssetNumberstype.AssetNumber = assetName;
            
            GP_Customerlib_EBS_getBuyoutQuote.iib_APP_EBS_getBuyoutQuoteSOAP service = new GP_Customerlib_EBS_getBuyoutQuote.iib_APP_EBS_getBuyoutQuoteSOAP();
            service.timeout_x = 120000;
            
            /* commented by Shankar and moved to above section
             * Contract_c__c contract = [
            SELECT Id, Name, Payments_Made__c
            FROM Contract_c__c
            WHERE Id = :contractId
            LIMIT 1
            ];*/
            Integer PaymentsMade;
            if(contract != null && contract[0].Payments_Made__c != null) {
                PaymentsMade = contract[0].Payments_Made__c.intValue();
            } else {
                PaymentsMade = null;
            }
            /** system.debug('AssetNumberstype Letter Request--->' + letterReq + AssetNumberstype);
response_x = service.GetBuyoutQuote(letterReq, 'OEBS', contractNo, false + '', AssetNumberstype,
QuoteTermDate, QuoteBuyoutReason, LateCharges, ProcessingFees, NextInvoiceDate, 
'Online Payoff Request -' + UserInfo.getFirstName() + UserInfo.getLastName(), ebsInstance,
ProductDescription ,DueDate, assetList);**/
            system.debug('AssetNumberstype Letter Request--->' + letterReq + AssetNumberstype);
            response_x = service.GetBuyoutQuoteCEA(letterReq, 'OEBS', contract[0].Name, contract[0].source__c, false + '', AssetNumberstype,
                                                   QuoteTermDate, QuoteBuyoutReason, LateCharges, ProcessingFees, NextInvoiceDate, 
                                                   'Online Payoff Request -' + UserInfo.getFirstName() + UserInfo.getLastName(), ebsInstance,
                                                   ProductDescription ,DueDate, assetList, PaymentsMade);
            system.debug('Payoff TotalBuyoutAmount response_x ' + response_x);
            
            TotalBuyoutAmount = response_x.TotalBuyoutAmount;
            // Added By Avinash for 2 Callouts starts for ALM 2847
            system.debug('Payoff TotalBuyoutAmount Exception ' + response_x.TotalBuyoutAmount);
            
            if(response_x.NumberOfDocuments > 1) {
                resToBeSent = response_x.DocumentResponse1 +'<<<>>>'+response_x.DocumentResponse2;
                System.debug('### resToBeSent '+resToBeSent);
            } else {
                if(twoLanguages) {
                    System.debug('### response_x.DocumentResponse '+response_x.DocumentResponse1);
                    return response_x.DocumentResponse1;                
                } else {
                    System.debug('### response_x.DocumentResponse '+response_x.DocumentResponse);
                    return response_x.DocumentResponse;
                } 
                
                
            }
            
            return resToBeSent;
            // Added By Avinash for 2 Callouts ends for ALM 2847
        }
        catch (Exception e) {
            system.debug('Payoff Webservice Exception ' + e);
            return null;
        }
        
    }
    
    public static decimal TotalBuyoutAmount;
    
    
    
    private static List<Asset__c> getAssets(String contractId) {
        //return GP_ContractSharing.getAssets(contractId);
        return [Select name, SerialNumber__c, Model__c, Contract_Number__c, Contract_Number__r.Name, Description__c, Return_Type__c,VIN__c,Manufacturer__c,Equipment_Cost__c
                From Asset__c where Contract_Number__c = : contractId WITH USER_MODE
               ]; // MED Changes - SM
    }
    
    @TestVisible
    private static String saveAttachment(String fileName, String doc) {
        String pdfurl;
        
        System.debug('@#######' + doc);
        String linkToDoc;
        Blob data = EncodingUtil.base64Decode(doc);
        // Using SYSTEM MODE to delete the documents since profiles dont have delete access on Document object and we are pulling the docs using USER_MODE
        List<Document> AttachmentsForDeletion = [SELECT Id FROM Document WHERE FolderId = :UserInfo.getUserId() AND Name = :fileName LIMIT 1];
        Database.delete(AttachmentsForDeletion,System.AccessLevel.SYSTEM_MODE);
        //delete AttachmentsForDeletion;
        
        
        Document fileDoc = null;
        fileDoc = new Document();
        fileDoc.Name = fileName;
        fileDoc.Body = data;
        fileDoc.FolderId = UserInfo.getUserId();
        fileDoc.ContentType = 'application/pdf';
         // Using SYSTEM MODE to upsert the documents since profiles dont have delete access on Document object and we are pulling the docs using USER_MODE
        Database.upsert(fileDoc,System.AccessLevel.SYSTEM_MODE);
        //upsert fileDoc;
      

        
        
        pdfurl = '../servlet/servlet.FileDownload?file=' + fileDoc.id + '&type=pdf';
        System.debug('linkToDoc---------------------------------------------' + pdfurl);
        
        return pdfurl;
    }

    @TestVisible
    private static String saveAttachmentMobile(String fileName, String doc) {
        String pdfurl;
        
        System.debug('@#######' + doc);
        String linkToDoc;
        Blob data = EncodingUtil.base64Decode(doc);
       
        String base64Data = EncodingUtil.base64Encode(data);
        return base64Data;
    }
    
    public class DataWrapper {
        @AuraEnabled public Boolean isDealerUser {get; set;}
        @AuraEnabled public Boolean isInternalUser {get; set;}
        @AuraEnabled public Boolean displayLetter {get; set;}
        @AuraEnabled public String pdfurl {get; set;}
        @AuraEnabled public String pdfurl1 {get; set;}
        @AuraEnabled public String lang1 {get; set;}
        @AuraEnabled public String lang2 {get; set;}
        @AuraEnabled public Boolean isSuccess {get; set;}
        @AuraEnabled public String message {get; set;}
        @AuraEnabled public String currencyCode {get; set;}
        @AuraEnabled public List<Asset__c> assets {get; set;}
        @AuraEnabled public String wireAddress {get; set;}
        @AuraEnabled public String overnightAddress {get; set;}
        @AuraEnabled public Boolean speedpay {get;set;}
        @AuraEnabled public decimal TotalBuyoutAmount {get; set;}
        
        
        public DataWrapper(){
            isDealerUser = GC_Utility.isDealerPortalUser();
            isInternalUser = GC_Utility.isInternalPortalUser();
            isSuccess = true;
            message = '';
            speedpay = false;
        }
        
    }
   
    /*  public DetailedResult(CP_IL_PayoffResp.ContractPayoffDetails details, Contract_c__c contract){

//  if(details!= null){
contractLateCharges = getDecimal(details.contractLateCharges);
contractOpenItems = getDecimal(details.contractOpenItems);
contractPayoff = getDecimal(details.contractPayoff);
contractPayoffPerDiem = getDecimal(details.contractPayoffPerDiem);
contractProcessingFee = getDecimal(details.contractProcessingFee);
contractPPF = getDecimal(details.contractPPF);
contractSalesTax = getDecimal(details.contractSalesTax);
contractTMR = getDecimal(details.contractTMR);
hstTax = getDecimal(details.hstTax);
gstTax = getDecimal(details.gstTax);
pstTax = getDecimal(details.pstTax);

//MM/dd/yyyy -> y, m, d
List<String> parsedDate = details.contractPayoffDate.split('/');
Integer year = Integer.valueof(parsedDate[2]);
Integer month = Integer.valueof(parsedDate[0]);
Integer day = Integer.valueof(parsedDate[1]);
contractPayoffDate = Datetime.newInstanceGmt(year, month, day, 0, 0, 0).getTime();

currencyCode = String.isNotBlank(details.currency_x) ? details.currency_x: contract.CurrencyIsoCode;

customerName = details.mailingAddress.customerName;
mailingAddressLineOne = details.mailingAddress.addressLineOne;
mailingAddressLineTwo = details.mailingAddress.addressLineTwo;
mailingCity = details.mailingAddress.city;
mailingStateProvince = details.mailingAddress.stateProvince;
mailingPostalCode = details.mailingAddress.postalCode;
mailingCountry = details.mailingAddress.country;

lockBoxAddressLineOne = details.lockBoxAddressLineOne;
lockBoxAddressLineTwo = details.lockBoxAddressLineTwo;
lockBoxCity = details.lockBoxCity;
lockBoxStateProvince = details.lockBoxStateProvince;
lockBoxPostalCode = details.lockBoxPostalCode;
lockBoxCountry = details.lockBoxCountry;
}

}
}
*/    
        
}