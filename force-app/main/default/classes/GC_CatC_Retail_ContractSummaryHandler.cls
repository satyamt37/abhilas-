/**
 * @description       : Handler for GET /contracts/summary endpoint         
 * @author            : rodrigo.tornielli@perficient.com
 * @date              : Feb 2026
 */
public with sharing class GC_CatC_Retail_ContractSummaryHandler {

    public static GC_MCF_API_Utility.ApiResponse handle(RestRequest req) {
        try {
            String accountId = req.params.get('accountId');
            system.debug('request uri = ' + req.requestURI);
            if (String.isBlank(accountId)) {
                return GC_MCF_API_Utility.buildMissingFieldError(GC_MCF_API_Constants.FIELD_ACCOUNT_ID);
            }

            // Query contracts for the account
            system.debug('accountId = ' + accountId);
            List<Contract_c__c> contracts = [
                SELECT Id, Name, MCF_Custom_Contract_Title__c, 
                       Next_Payment_Amount__c, Total_OEBS_Contract_Due__c,
                       Next_Invoice_Date__c, Oldest_Reportable_Open_Billable_Date__c,
                       CurrencyIsoCode, Direct_Debit__c, Reportable_Collection_Status__c
                FROM Contract_c__c
                WHERE Account__c = :accountId
                WITH USER_MODE
                ORDER BY Name
            ];
            
            if (contracts.isEmpty()) {
                return new GC_MCF_API_Utility.ApiResponse(
                    GC_MCF_API_Constants.HTTP_404,
                    GC_MCF_API_Constants.ERROR_SUB_CODE_404_001,
                    'No contracts found for this account'
                );
            }
            
            // Get country code and metadata-driven config (GC_Retail_Contract_Summary_Config)
            String countryCode = GC_MCF_API_Utility.getCountryCode();
            NextPaymentFieldConfig fieldConfig = getNextPaymentFieldConfig(countryCode);
            
            // Build response
            GC_CatCentral_RetailApiModels.GetContractSummaryResponse response = new GC_CatCentral_RetailApiModels.GetContractSummaryResponse();
            response.contracts = new List<GC_CatCentral_RetailApiModels.ContractSummary>();
            
            for (Contract_c__c contract : contracts) {
                GC_CatCentral_RetailApiModels.ContractSummary summary = buildContractSummary(contract, fieldConfig);
                response.contracts.add(summary);
            }
            
            return new GC_MCF_API_Utility.ApiResponse(response);
            
        } catch (Exception e) {
            return new GC_MCF_API_Utility.ApiResponse(
                GC_MCF_API_Constants.HTTP_500,
                GC_MCF_API_Constants.ERROR_SUB_CODE_500_001,
                GC_MCF_API_Constants.MSG_UNCAUGHT_ERROR
            );
        }
    }
    
    /**
     * @description       : Builds ContractSummary object with business logic applied.
     *                      Next payment amount uses GC_Retail_Contract_Summary_Config (When_Is_Current__c / When_Is_Past_Due__c).
     * @param contract    : Contract_c__c record
     * @param fieldConfig : Config from GC_Retail_Contract_Summary_Config__mdt (Current_Value_Field__c / Past_Due_Value_Field__c)
     * @return            : ContractSummary object
     */
    private static GC_CatCentral_RetailApiModels.ContractSummary buildContractSummary(Contract_c__c contract, NextPaymentFieldConfig fieldConfig) {
        GC_CatCentral_RetailApiModels.ContractSummary summary = new GC_CatCentral_RetailApiModels.ContractSummary();
        
        summary.contractId = contract.Id;
        summary.contractNumber = contract.Name;
        summary.nickname = contract.MCF_Custom_Contract_Title__c;
        summary.currencyCode = contract.CurrencyIsoCode;
        summary.isAutoPay = contract.Direct_Debit__c == true;
        
        summary.isPastDue = (contract.Reportable_Collection_Status__c == 'Past Due');
        
        if (summary.isPastDue) {
            summary.dueDate = formatDate(contract.Oldest_Reportable_Open_Billable_Date__c);
        } else {
            summary.dueDate = formatDate(contract.Next_Invoice_Date__c);
        }
        
        // Next Payment Amount: field from GC_Retail_Contract_Summary_Config (Current_Value_Field__c / Past_Due_Value_Field__c)
        String amountFieldName = summary.isPastDue ? fieldConfig.whenPastDueField : fieldConfig.whenCurrentField;
        summary.nextPaymentAmount = getContractDecimal(contract, amountFieldName);
        
        return summary;
    }
    
    /**
     * @description       : Resolves next payment field config from GC_Retail_Contract_Summary_Config__mdt by Country_Code__c.
     *                      Tries country record first, then DEFAULT; if none, uses code defaults.
     * @param countryCode : Country code (e.g. US, MX, CA, AU)
     * @return            : Config with Contract_c__c field API names (Current_Value_Field__c / Past_Due_Value_Field__c)
     */
    private static NextPaymentFieldConfig getNextPaymentFieldConfig(String countryCode) {
        final String defaultCurrent = 'Next_Payment_Amount__c';
        final String defaultPastDue = 'Total_OEBS_Contract_Due__c';
        
        List<GC_Retail_Contract_Summary_Config__mdt> configs = [
            SELECT Country_Code__c, Current_Value_Field__c, Past_Due_Value_Field__c
            FROM GC_Retail_Contract_Summary_Config__mdt
            WHERE Country_Code__c = :countryCode
            LIMIT 1
        ];
        if (configs.isEmpty() && String.isNotBlank(countryCode)) {
            configs = [
                SELECT Country_Code__c, Current_Value_Field__c, Past_Due_Value_Field__c
                FROM GC_Retail_Contract_Summary_Config__mdt
                WHERE Country_Code__c = 'DEFAULT'
                LIMIT 1
            ];
        }
        if (configs.isEmpty()) {
            return new NextPaymentFieldConfig(defaultCurrent, defaultPastDue);
        }
        GC_Retail_Contract_Summary_Config__mdt c = configs[0];
        return new NextPaymentFieldConfig(
            String.isNotBlank(c.Current_Value_Field__c) ? c.Current_Value_Field__c : defaultCurrent,
            String.isNotBlank(c.Past_Due_Value_Field__c) ? c.Past_Due_Value_Field__c : defaultPastDue
        );
    }
    
    /**
     * @description       : Reads a Decimal field from Contract_c__c by API name (for metadata-driven field selection).
     */
    private static Decimal getContractDecimal(Contract_c__c contract, String fieldName) {
        if (String.isBlank(fieldName)) return null;
        try {
            Object val = contract.get(fieldName);
            return (val != null && val instanceof Decimal) ? (Decimal) val : null;
        } catch (Exception e) {
            return null;
        }
    }
    
    /** Wrapper for GC_Retail_Contract_Summary_Config: which Contract_c__c field to use for next payment amount. */
    private class NextPaymentFieldConfig {
        private final String whenCurrentField;
        private final String whenPastDueField;
        private NextPaymentFieldConfig(String whenCurrentField, String whenPastDueField) {
            this.whenCurrentField = whenCurrentField;
            this.whenPastDueField = whenPastDueField;
        }
    }
    /**
     * @description       : Formats Date to 'YYYY/MM/DD' format as per Swagger spec
     * @param d           : Date to format
     * @return            : Formatted date string or null
     */
    private static String formatDate(Date d) {
        if (d == null) return null;
        return String.valueOf(d.year()) + '/' + 
               String.valueOf(d.month()).leftPad(2, '0') + '/' + 
               String.valueOf(d.day()).leftPad(2, '0');
    }
    
}