/*<!--
- @author  CAT FI Perficient
- @date    03 MAY 2023
- @group 
-
- @description
- This class is used for gc_StatementOfAccount lwc component
- @log
- =======================================================================================
- Date            Developer                               Description       
- =======================================================================================
- 03 MAY 2023     CAT FI Perficient     		          Initial Creation 
-->*/

public with sharing class GC_StatementOfAccountController{
    public String pdfurl {
    get;
    set;
  	}
    
    public static final String CUSTOMER_STATEMENT ='Customer_Statement';
    public static final string SOALETTER = 'ORDS_SOA';
    public static final string SOAEDOCLETTER = 'SOAEDOC_Letter';

 	@AuraEnabled
    static public Contract_c__c getContract(Id contractId) {
        Contract_c__c contract;
        try {
            list<sObject> contractAccess = AccessControllUtil.AccessCheck(contractId);
            if(contractAccess.size() == 0){
                    throw new AuraHandledException(System.Label.GC_Insufficient_access);
            }
        contract = GC_Utility.getContract(contractId);
        system.debug('Contract is: ' + contract);
        return contract;
        } catch (Exception e) {
            system.debug('exception is: ' + e + ' Trace: ' + e.getStackTraceString());
            return null;
          }
    }
    
    @AuraEnabled
    public static String getStatementOfAccountPDF(String contractId) {
    try{    
            String base64pdf='';
            // Access Check
            list<sObject> contractAccess = AccessControllUtil.AccessCheck(contractId);
            if(contractAccess.size() == 0){
                    throw new AuraHandledException(System.Label.GC_Insufficient_access);
            }
            Contract_c__c contract = [select name, CCAN__c, Country_Code__c, SOURCE__c, Account__r.CCAN__c,	Booking_Date__c from contract_c__c where id =: contractId WITH USER_MODE];
            String ebsInstance = [select EBS_Instance__c from EBS_Instance__mdt where DeveloperName =: CUSTOMER_STATEMENT].EBS_Instance__c;
           
            Date dateFrom = contract.Booking_Date__c;
            Date dateTo = system.today();
            String countryCode; 
            TA_Country__c country = GC_Utility.getCountrySettings();
            countryCode = country.Country_Code__c;
            if(!String.isBlank(contract.Country_Code__c)){
                countryCode = contract.Country_Code__c;
            }

            String letterCodeName = countryCode + '_' + SOALETTER;
            String soaEdocLetterCodeName = countryCode  + '_' + SOAEDOCLETTER;
            
            String letterCode = '';
            String companyCode = '';
            if(countryCode == 'IT'){
                List<Letter_Reference_Table__mdt> soaletterCodeList = [
                SELECT Letter_Code__c, Country_Code__c, Company_Code__c, Letter_Name__c
                FROM Letter_Reference_Table__mdt 
                WHERE Country_Code__c = :countryCode AND Letter_Name__c = :soaEdocLetterCodeName WITH USER_MODE
                LIMIT 1
            ];
            if (soaletterCodeList != null && !soaletterCodeList.isEmpty()) {
                letterCode = soaletterCodeList[0].Letter_Code__c;
                companyCode = soaletterCodeList[0].Company_Code__c;
            }
            }
            else{
             // Query LetterReference Metadata
            List<Letter_Reference_Table__mdt> letterCodeList = [
                SELECT Letter_Code__c, Country_Code__c, Company_Code__c, Letter_Name__c
                FROM Letter_Reference_Table__mdt 
                WHERE Country_Code__c = :countryCode AND Letter_Name__c = :letterCodeName WITH USER_MODE
                LIMIT 1
            ];
            if (letterCodeList != null && !letterCodeList.isEmpty()) {
                letterCode = letterCodeList[0].Letter_Code__c;
            } 
            }
           

            Map<String, Object> requestParams;
            if(countryCode == 'IT'){
                requestParams=new Map<String, Object>{
                            'transactionId'=>contract.name,
                            'countryCode'=>countryCode,
                            'contractNumber'=>contract.name,
                            'companyCode'=>companyCode,
                            'letterCode'=>letterCode,
                            'comment'=>'EDOC_Integration'
                           };  
            }
            else{
                requestParams=new Map<String, Object>{
                            'transactionId'=>contract.name,
                            'accountNumber'=>contract.Account__r.CCAN__c,
                            'dateFrom'=>dateFrom,
                            'dateTo'=>dateTo,
                            'ebsInstance'=>ebsInstance,
                            'countryCode'=>countryCode,
                            'sourceDb' => contract.SOURCE__c,
                            'contractNumber'=>contract.name
                           };  
            }
            
            
            GC_Web_GetCustomerStatement.WebResponse result = GC_Web_GetCustomerStatement.getCustomerStatementInfo(requestParams);
                             
            if(result.isSuccess == true && result.resp != null){
                system.debug('@#######'+result.resp.customerStatementPDF);
                String linkToDoc;
                Blob data = EncodingUtil.base64Decode(result.resp.customerStatementPDF);
                
                base64pdf = EncodingUtil.base64Encode(data);
            }  

            return base64pdf;
        }
        catch(Exception e){
            String errorMsg = e.getMessage();
            throw new AuraHandledException(ErrorMsg);
        }
    }

    @AuraEnabled
    public static string getPathPrefix() {
        String sitePrefix = Site.getPathPrefix();
        return sitePrefix;
    }

    @AuraEnabled
    public static GC_Utility.GtmAcctInfo getGtmInfo(Id contractId){
        contractId = String.escapeSingleQuotes(contractId);
        Id acctId = [SELECT Account__c FROM Contract_c__c WHERE id =: contractId WITH USER_MODE].Account__c;
        GC_Utility.GtmAcctInfo result = new GC_Utility.GtmAcctInfo();
        if (acctId != null){
            result = GC_Utility.getAccountInfo(acctId);
        }
        return result;
    }
    
}