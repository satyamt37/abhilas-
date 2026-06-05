/*<!--
- @author  CAT FI Perficient
- @date    11 DEC 2025
- @group 
-
- @description
- This class is used for gc_PortfolioBalanceConfirmation  lwc component
- @log
- =======================================================================================
- Date            Developer                               Description       
- =======================================================================================
- 11 DEC 2025     CAT FI Perficient     		          Initial Creation 
-->*/

public with sharing class GC_PortfolioBalanceController{
    public String pdfurl {
    get;
    set;
    }
  public static final String CUSTOMER_STATEMENT ='CUSTOMER_STATEMENT';
   public static final string PORTFOLIOBALANCE = 'ORDS_TAXLETTER';
    
    @AuraEnabled(cacheable=true)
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
    public static String getPortfolioBalance(String contractId, Date asofDate) { // Added Date parameter
    try {    
        String base64pdf = '';
        // Access Check
        List<sObject> contractAccess = AccessControllUtil.AccessCheck(contractId);
        if(contractAccess.size() == 0) {
            throw new AuraHandledException(System.Label.GC_Insufficient_access);
        }

        Contract_c__c contract = [SELECT Name, SOURCE__c, Country_Code__c, Account_Name__c, Account__r.CCAN__c FROM Contract_c__c WHERE Id = :contractId WITH USER_MODE LIMIT 1];
        String ebsInstance = [SELECT EBS_Instance__c FROM EBS_Instance__mdt WHERE DeveloperName = :CUSTOMER_STATEMENT].EBS_Instance__c;
        System.debug('ebsInstance: '+ebsInstance);
        String countryCode = contract.Country_Code__c;
        if(String.isBlank(countryCode)) {
            TA_Country__c country = GC_Utility.getCountrySettings();
            countryCode = country.Country_Code__c;
        }

        
        String letterCodeName = countryCode + '_' + PORTFOLIOBALANCE;
         System.debug('letterCodeName: '+letterCodeName);
        String letterCode = '';
        List<Letter_Reference_Table__mdt> letterCodeList = [SELECT Letter_Code__c FROM Letter_Reference_Table__mdt WHERE Country_Code__c = :countryCode AND Letter_Name__c = :letterCodeName LIMIT 1];
        if (!letterCodeList.isEmpty()) {
            letterCode = letterCodeList[0].Letter_Code__c;
        }
        System.debug('letterCode: '+letterCode);
        // Mapping the JS selected date to the request
        Map<String, Object> paramMapInvoiceReq = new Map<String, Object>{
            'customerName' => contract.Account_Name__c,
            'accountNumber'=> contract.Account__r.CCAN__c,
            'sourceDb' => contract.SOURCE__c,
            'asOfDate' => asofDate, // Using the date passed from LWC
            'accountingManagerName' => ' ',
            'accountantName' => ' ',
            'ebsInstance' => ebsInstance,
            'countryCode' => countryCode,
            'letterCode' => letterCode,
            'contractNumber' => contract.Name
        };  
        System.debug('paramMapInvoiceReq: '+paramMapInvoiceReq);
        GC_Web_GetCustomerStatement.WebResponse result = GC_Web_GetCustomerStatement.getCustomerStatementInfo(paramMapInvoiceReq);
        System.debug('result: '+result);
        if(result.isSuccess == true && result.resp != null){
            System.debug('base64pdf: '+result.resp.customerStatementPDF);
            base64pdf = result.resp.customerStatementPDF;
        }  

        return base64pdf;
    }
    catch(Exception e){
        throw new AuraHandledException(e.getMessage());
    }
}
   
    }