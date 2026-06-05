/**
 * @description Service class for retrieving Fiserv account statements from Data Warehouse
 * @author Rajesh Meda
 * @date 07/2024
 * 
 * Handles integration with Fiserv DWH API to fetch account statement dates for corporate accounts.
 * Validates account access, formats date parameters, and processes API responses.
 */
public with sharing class GC_CA_Web_FISV_GetStatements {
    public static final String AU_STATEMENT_PDF_LETTER_REFERENCE_TABLE_NAME = 'AU_Cat_Card_Statement_Letter';

    @AuraEnabled
    public static boolean isFisvService(){
        try {
            String accountCountry = GC_Utility.currentUserCountry;
            GC_CA_Country_API_Configuration__mdt countryConfig = API_POS_Utility.getCountryAPIConfigs(accountCountry);
            return countryConfig?.API_Service_Name__c == API_POS_Constants.FISV_SERVICE ? true : false;
        } catch (Exception e) {
            System.debug('Exception: '+ e.getMessage() + ' Stack Trace:' + e.getStackTraceString());
            throw new AuraHandledException(Label.Error_occured_processing_request);
        }
    }
    @AuraEnabled
    public static WebResponse getDWHFisvAccountStatementsList(String accId, String filterDates){
        try {
            if(String.isBlank(accId) || String.isBlank(filterDates) || (String.isNotBlank(filterDates) && (!filterDates.containsIgnoreCase('fromDate') || !filterDates.containsIgnoreCase('toDate')))) {
                return null;
            }
            
            Account queriedAccount = validateAndGetAccount(accId);
            if(queriedAccount == null) {
                return null;
            } 

            Account corporateAccount = getCorporateAccount(accId);
            if(corporateAccount == null) {
                return null;
            }
            
            String corporateAccountNumber = getCorporateAccountNumber(corporateAccount);
            if(String.isBlank(corporateAccountNumber)) {
                return null;
            }
            
            Map<String, Object> paramFiltersDatesMap = (Map<String, Object>) JSON.deserializeUntyped(filterDates);
            
            HttpRequest request = buildHttpRequestForStatementsList(corporateAccountNumber, paramFiltersDatesMap);
            HttpResponse response = executeHttpRequest(request);
            System.debug('Response: '+response.getBody());
            
            WebResponse webResp = processStatementsListResponse(response);
            webResp.accList = new List<Account>();
            webResp.accList.add(queriedAccount);
            webResp.isInvoice = queriedAccount.SIC_Code__c == 'IBU' || queriedAccount.SIC_Code__c == 'IBC'  ? true  : false;
            return webResp;
        } catch(Exception e){
            System.debug('Exception: '+ e.getMessage() + ' Stack Trace:' + e.getStackTraceString());
            throw new AuraHandledException(Label.Error_occured_processing_request);
        }
    }
    
    private static Account validateAndGetAccount(String accId) {
        accId = String.escapeSingleQuotes(accId);
        List<Account> lstAccount = [Select Id, Name, SIC_Code__c From Account Where Id = :accId WITH USER_MODE];
        return lstAccount.isEmpty() ? null : lstAccount[0];
    }

    private static Account getCorporateAccount(String accountId) {
        accountId = String.escapeSingleQuotes(accountId);
        List<Account> catCardCorporateAccountList = [SELECT Id, AccountNumber, Account_Classification_TSYS__c, Company_Number_TSYS__c FROM Account WHERE (Id= :accountId OR ParentId= :accountId) AND Account_Classification_TSYS__c = :API_POS_Constants.CORPORATE WITH USER_MODE ORDER BY CreatedDate DESC];
        return catCardCorporateAccountList.isEmpty() ? null : catCardCorporateAccountList[0];
    }
    
    private static String getCorporateAccountNumber(Account corporateAccount) {
        if(String.isBlank(corporateAccount.Account_Classification_TSYS__c) || String.isBlank(corporateAccount.AccountNumber)){
            return null;
        }
        string fisvAccPrefix = GC_CA_Web_Fiserv_Utilty.getFiservAccountNumberPrefix(corporateAccount);
        string fisvAccNumber = fisvAccPrefix + corporateAccount.AccountNumber;
        return fisvAccNumber; 
    }
    
    private static HttpRequest buildHttpRequestForStatementsList(String corporateAccountNumber, Map<String, Object> paramFiltersDatesMap) {
        HttpRequest req = new HttpRequest();
        req.setMethod('POST');
        req.setEndpoint('callout:GISDataPower_FPDMiddleware_DWAPI_Account_Statements_List_Fiserv');
        req.setTimeout(120000);
        
        GetDWHFisvAccountStatementsListRequest reqBody = buildRequestBodyForStatementsList(corporateAccountNumber, paramFiltersDatesMap);
        System.debug('Request Body: '+JSON.serializePretty(reqBody));
        req.setBody(JSON.serialize(reqBody, true));
        
        return req;
    }
    
    private static GetDWHFisvAccountStatementsListRequest buildRequestBodyForStatementsList(String corporateAccountNumber, Map<String, Object> paramFiltersDatesMap) {
        Map<String, String> formattedDatesMap = getFormattedDates(paramFiltersDatesMap);
        
        RoutingInfo routing = new RoutingInfo();
        routing.dwhInstance = GC_Utility.isSandbox ? GP_Properties__c.getInstance('GC_CA_Statements_DWH_Fiserv_Non_Prod').Value__c : GP_Properties__c.getInstance('GC_CA_Statements_DWH_Fiserv_Prod').Value__c;
        
        GetDWHFisvAccountStatementsListRequest reqBody = new GetDWHFisvAccountStatementsListRequest();
        reqBody.transactionId = corporateAccountNumber + '' + DateTime.now().getTime();
        reqBody.accountNumber = corporateAccountNumber;
        reqBody.fromDate = formattedDatesMap.get('fromDate');
        reqBody.toDate = formattedDatesMap.get('toDate');
        reqBody.routing = routing;
        
        return reqBody;
    }
    
    private static HttpResponse executeHttpRequest(HttpRequest req) {
        Http http1 = new Http();
        try {
            return http1.send(req);
        } catch (System.CalloutException e) {
            System.debug('Exception: '+ e.getMessage() + ' Stack Trace:' + e.getStackTraceString());
            throw e;
        }
    }
    
    private static WebResponse processStatementsListResponse(HttpResponse res) {
        WebResponse response = new WebResponse();
        
        try {
            GetDWHFisvAccountStatementsListResponse stmtListResp = (GetDWHFisvAccountStatementsListResponse) JSON.deserialize(res.getBody(), GetDWHFisvAccountStatementsListResponse.class);
            String mwStatusErrorMessage = stmtListResp?.status?.statusCode != null && stmtListResp.status.statusCode != '200' ? stmtListResp?.status?.message : '';
            
            if (res.getStatusCode() != 200 || String.isNotBlank(mwStatusErrorMessage)) {
                response.isSuccess = false;
                response.message = Label.Error_occured_processing_request;
            } else {
                response.isSuccess = true;
                response.statementDates = stmtListResp.StatementDates;
            }
        } catch (System.CalloutException e) {
            System.debug('Exception: '+ e.getMessage() + ' Stack Trace:' + e.getStackTraceString());
            response.isSuccess = false;
            response.message = Label.Error_occured_processing_request;
        }
        
        return response;
    }

    private static Map<String, String> getFormattedDates(Map<String, Object> paramMap){
        Map<String, String> datesMap = new Map<String, String>();
        String fromDateFormatted = '';
        if(paramMap.get('fromDate') != null){
            String fromDateStr = String.valueOf(paramMap.get('fromDate'));
            fromDateFormatted = getISOFormattedDate(fromDateStr);
        }
        datesMap.put('fromDate', fromDateFormatted); // YYYY-MM-DD

        String toDateFormatted = '';
        if(paramMap.get('toDate') != null){
            String toDateStr = String.valueOf(paramMap.get('toDate'));
            toDateFormatted = getISOFormattedDate(toDateStr);
        }
        datesMap.put('toDate', toDateFormatted); // YYYY-MM-DD
        return datesMap;
    }
    
    private static String getISOFormattedDate(String dateStr){
        Date dateObj = Date.valueOf(dateStr);
        String dayStr = String.valueOf(dateObj.day()).leftPad(2, '0');
        String monthStr = String.valueOf(dateObj.month()).leftPad(2, '0');
        String yearStr = String.valueOf(dateObj.year());
        
        String isoFormattedDate = yearStr + '-' + monthStr + '-' + dayStr;
        return isoFormattedDate;
    }

    @AuraEnabled
    public static WebResponse getDWHFisvAccountStatementPDFLetter(String accId, String statementDate){
        try {
            if(String.isBlank(accId) || String.isBlank(statementDate)) {
                return null;
            }
            
            Account queriedAccount = validateAndGetAccount(accId);
            if(queriedAccount == null) {
                return null;
            }

            Account corporateAccount = getCorporateAccount(accId);
            if(corporateAccount == null) {
                return null;
            }

            String corporateAccountNumber = getCorporateAccountNumber(corporateAccount);
            if(String.isBlank(corporateAccountNumber)) {
                return null;
            }

            String corporateAccountCompanyNumber = corporateAccount.Company_Number_TSYS__c;
            if(String.isBlank(corporateAccountCompanyNumber)) {
                return null;
            }

            Letter_Reference_Table__mdt statementPDFLetterConfig = Letter_Reference_Table__mdt.getInstance(AU_STATEMENT_PDF_LETTER_REFERENCE_TABLE_NAME);
            if(statementPDFLetterConfig == null ||
                String.isBlank(statementPDFLetterConfig.Letter_Code__c) ||
                String.isBlank(statementPDFLetterConfig.Country_Code__c) ||
                String.isBlank(statementPDFLetterConfig.Company_Code__c)
            ) {
                return null;
            }
            

            HttpRequest request = buildHttpRequestForStatementPDFLetter(statementPDFLetterConfig, corporateAccount, statementDate);
            HttpResponse response = executeHttpRequest(request);
            System.debug('Response: '+response.getBody());
            
            WebResponse webResp = processStatementPDFLetterResponse(response);
            return webResp;
        } catch(Exception e){
            System.debug('Exception: '+ e.getMessage() + ' Stack Trace:' + e.getStackTraceString());
            throw new AuraHandledException(Label.Error_occured_processing_request);
        }
    }

    private static HttpRequest buildHttpRequestForStatementPDFLetter(Letter_Reference_Table__mdt statementPDFLetterConfig, Account corporateAccount, String statementDate) {
        HttpRequest req = new HttpRequest();
        req.setMethod('POST');
        req.setEndpoint('callout:GISDataPower_FPDMiddleware_DWAPI_Account_Statements_Data_Fiserv');
        req.setTimeout(120000);
        
        GetDWHFisvAccountStatementPDFLetterRequest reqBody = buildRequestBodyForStatementPDFLetter(statementPDFLetterConfig, corporateAccount, statementDate);
        String body = JSON.serialize(reqBody, true);
        System.debug('Request Body: '+body);
        req.setBody(body);
        
        return req;
    }

    private static GetDWHFisvAccountStatementPDFLetterRequest buildRequestBodyForStatementPDFLetter(Letter_Reference_Table__mdt statementPDFLetterConfig, Account corporateAccount, String statementDate) {
        String fisvAccPrefix = GC_CA_Web_Fiserv_Utilty.getFiservAccountNumberPrefix(corporateAccount);
        String corporateAccountNumber = fisvAccPrefix + corporateAccount.AccountNumber;
        
        LetterInfo letter = new LetterInfo();
        letter.letterCode = statementPDFLetterConfig.Letter_Code__c;
        letter.countryCode = statementPDFLetterConfig.Country_Code__c;
        letter.companyCode = statementPDFLetterConfig.Company_Code__c;
        
        RoutingInfo routing = new RoutingInfo();
        routing.dwhInstance = GC_Utility.isSandbox ? GP_Properties__c.getInstance('GC_CA_Statements_DWH_Fiserv_Non_Prod').Value__c : GP_Properties__c.getInstance('GC_CA_Statements_DWH_Fiserv_Prod').Value__c;
        
        GetDWHFisvAccountStatementPDFLetterRequest reqBody = new GetDWHFisvAccountStatementPDFLetterRequest();
        reqBody.transactionId = corporateAccountNumber + '' + DateTime.now().getTime();
        reqBody.letter = letter;
        reqBody.accountNumber = corporateAccountNumber;
        reqBody.relationshipNumber = corporateAccount.Company_Number_TSYS__c;
        reqBody.StatementDate = statementDate;
        reqBody.routing = routing;
        
        return reqBody;
    }

    private static WebResponse processStatementPDFLetterResponse(HttpResponse res) {
        WebResponse response = new WebResponse();
        
        try {
            GetDWHFisvAccountStatementPDFLetterResponse stmtPDFLetterResp = (GetDWHFisvAccountStatementPDFLetterResponse) JSON.deserialize(res.getBody(), GetDWHFisvAccountStatementPDFLetterResponse.class);
            String mwStatusErrorMessage = stmtPDFLetterResp?.status?.statusCode != null && stmtPDFLetterResp.status.statusCode != '200' ? stmtPDFLetterResp?.status?.message : '';
            
            if (res.getStatusCode() != 200 || String.isNotBlank(mwStatusErrorMessage)) {
                response.isSuccess = false;
                response.message = Label.Error_occured_processing_request;
            } else {
                response.isSuccess = true;
                response.base64EncodedPdfStatementLetter = stmtPDFLetterResp.pdfRequest;
            }
        } catch (System.CalloutException e) {
            System.debug('Exception: '+ e.getMessage() + ' Stack Trace:' + e.getStackTraceString());
            response.isSuccess = false;
            response.message = Label.Error_occured_processing_request;
        }
        
        return response;
    }

    public class GetDWHFisvAccountStatementsListRequest {
        public String transactionId;
        public String accountNumber;
        public String fromDate;
        public String toDate;
        public RoutingInfo routing;
    }

    public class RoutingInfo{
        public string sfdcInstance;
        public string dwhInstance;
    }

    public class GetDWHFisvAccountStatementsListResponse {
        public String transactionId;
        public String accountNumber;
        public List<String> StatementDates;
        public MW_Status status;
    }
    
    public class MW_Status{
        public string statusCode;
        public string message;
        public string severity;
    }

    public class GetDWHFisvAccountStatementPDFLetterRequest {
        public String transactionId;
        public LetterInfo letter;
        public String accountNumber;
        public String relationshipNumber;
        public String statementDate;
        public RoutingInfo routing;
    }
    
    public class LetterInfo {
        public String sourceDatabase;
        public String letterDescription;
        public String letterCode;
        public String countryCode;
        public String companyCode;
    }

    public class GetDWHFisvAccountStatementPDFLetterResponse {
        public String transactionId;
        public String docName;
        public String docDescription;
        public String pdfRequest;
        public MW_Status status;
    }

    public class WebResponse{
        @AuraEnabled public Boolean isSuccess;
        @AuraEnabled public String message;
        @AuraEnabled public List<String> statementDates;
        @AuraEnabled public List<Account> accList;
        @AuraEnabled public Boolean isInvoice;
        @AuraEnabled public String base64EncodedPdfStatementLetter;
        public WebResponse(){}
    }
}