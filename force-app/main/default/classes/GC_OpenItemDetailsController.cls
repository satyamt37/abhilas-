public with sharing class GC_OpenItemDetailsController {

    @AuraEnabled
    public static CountrySettingsWrapper getCountrySettings(Id contractId) {
        contractId = string.escapeSingleQuotes(contractId);
        try  {  
        list<sObject> contractAccess = AccessControllUtil.AccessCheck(contractId);
        if(contractAccess.size() == 0){
                throw new AuraHandledException(System.Label.GC_Insufficient_access);
            }
        CountrySettingsWrapper countrySettingsWrapper = new CountrySettingsWrapper();
        countrySettingsWrapper.country = GC_Utility.getCountrySettings();
        Contract_c__c contract = [SELECT CurrencyIsoCode FROM Contract_c__c WHERE Id = :contractId WITH USER_MODE LIMIT 1];
        countrySettingsWrapper.currencyIsoCode = contract.CurrencyIsoCode;
            return countrySettingsWrapper;
        }
            catch(Exception e){
            String errorMsg = e.getMessage();
            throw new AuraHandledException(ErrorMsg);
        }
    }

    public class CountrySettingsWrapper {
        @AuraEnabled public String currencyIsoCode {get;set;}
        @AuraEnabled public TA_Country__c country {get;set;}
    }
    
    @AuraEnabled
    public static string getOpenItemVerbiage() {
        return GC_Utility.getOpenItemsVerbage();
    }

    // Retrieve a contract from a contract ID
    @AuraEnabled
    public static Contract_c__c getContractDetails(ID contractId) {
        contractId = string.escapeSingleQuotes(contractId);  
        try{
            list<sObject> contractAccess = AccessControllUtil.AccessCheck(contractId);
        if(contractAccess.size() == 0){
                throw new AuraHandledException(System.Label.GC_Insufficient_access);
            }
        Contract_c__c contract = [select Account__r.Name, Account_Name__c, Name, Account__r.CCAN__c,Balance_Remaining_Local_gap__c,Legal_Status_Code__c,UnisonDealer__c, ccan__c,Balance_Remaining__c,Commencement_date__c, Payment_Amount__c, Next_Due_Date__c,Principal_Balance__c, Net_investment__c, Last_Payment_Date__c,
                Invoice_Date__c, Contract_Type__c, Final_Payment_Date__c, Term__c, Gross_Equipment_Cost__c, Past_Due_Total__c, Variable_Payment__c, Contract_status_code__c,
                Active_Assets__c, Past_Due_Rental__c, Program_Type__c, Next_Invoice_Date__c,Termination_Date__c, Oldest_Reportable_Open_Billable_Date__c, Contract_Status__c from Contract_c__c where id = :contractId WITH USER_MODE LIMIT 1];
        return contract;
         }catch(exception ex){
            System.debug('Exception trace-'+ex.getStackTraceString()+ 'Error msg --' + ex.getMessage());
            throw new AuraHandledException(ex.getMessage());
        }
         }

    // Return the open items for a contract for the default and LC versions
    @AuraEnabled
    public static List < DecimalOpenItem > getOpenItemsHistory(ID contractId) {
        if (contractId != null) {
            Contract_c__c contract = getContractDetails(contractId);

            GP_CustomerLibEbsCustomerservice.EBS_CustomerServiceExport_EBS_CustomerServiceHttpPort service = new GP_CustomerLibEbsCustomerservice.EBS_CustomerServiceExport_EBS_CustomerServiceHttpPort();
            service.timeout_x = 60000;

            GP_CustomerLibOpenbillables.OpenBillablesRequest request = new GP_CustomerLibOpenbillables.OpenBillablesRequest();
            request.contractNumber = new list < String >{
                    contract.Name
            };

            GP_CustomerLibOpenbillables.OpenBillablesResponse response = service.getOpenBillables(request);
            System.debug('----------------------');
            System.debug('input contract Id = ' + contractId);
            System.debug('request = ' + request);
            System.debug('response = ' + response);
            System.debug('----------------------');
            if (response == null || response.OpenBillablesList == null) {
                return null;
            }

            List < GP_CustomerLibOpenbillables.OpenBillablesList > openItems = response.OpenBillablesList;
            List <DecimalOpenItem> decimalOpenItemsList = new List < DecimalOpenItem > ();
            if (openItems != null) {
                integer listId = 0;
                for (GP_CustomerLibOpenbillables.OpenBillablesList oid : openItems) {
                    decimalOpenItemsList.add(new DecimalOpenItem(String.valueOf(listId), oid));
                    listId++;
                }
            }

            return decimalOpenItemsList;
        } else {
            return null;
        }
    }

    // Return the offsystem (brazil) open item details for a contract ID
    @AuraEnabled
    public static List <DecimalOpenItem> getOpenItemsHistoryOffsystem(ID contractId) {
        if (contractId != null) {
            Contract_c__c contract = getContractDetails(contractId);

            GP_OpenBIllables_Brazil.iib_APP_DWH_getNonEBSOpenBillablesSOAP service = new GP_OpenBIllables_Brazil.iib_APP_DWH_getNonEBSOpenBillablesSOAP();
            service.timeout_x = 60000;

            GP_OpenBIllables_Brazil.OpenBillablesResponseType response = service.getNonEBSOpenBillables(Contract.Name, '1026');

            if (response == null || response.OpenBillables == null) {
                return null;
            }

            List <GP_OpenBIllables_Brazil.BillableType> openItems = response.OpenBillables.Billable;
            List <DecimalOpenItem> decimalOpenItemsList = new List <decimalOpenItem> ();

            if (openItems != null) {
                integer listId = 0;
                for (GP_OpenBIllables_Brazil.BillableType oid : openItems) {
                    decimalOpenItemsList.add(new decimalOpenItem(String.valueOf(listId), oid));
                    listId++;
                }
            }
            return decimalOpenItemsList;
        } else {
            return null;
        }
    }

    public class DecimalOpenItem {
        @AuraEnabled public string Id {get;set;}
        @AuraEnabled public Long dueDate {get;set;}
        @AuraEnabled public Decimal lineAmount {get;set;}
        @AuraEnabled public Decimal lineTaxAmount {get;set;}
        @AuraEnabled public Decimal totalDueAmount {get;set;}
        @AuraEnabled public String invoiceLineType {get;set;}
        @AuraEnabled public Decimal lineAmountApplied {get;set;}
        @AuraEnabled public Decimal remainingAmount {get;set;}
        @AuraEnabled public String invoiceNumber {get;set;}
        @AuraEnabled public String invoiceNumbers {get;set;}
        @AuraEnabled public Decimal invoiceAmount {get;set;}
        @AuraEnabled public String streamGroupNameLocal {get;set;}


        @TestVisible private DecimalOpenItem(string vListId, GP_OpenBIllables_Brazil.BillableType oid) {
            setParameters(vListId, oid.dueDate, null, null, null, null, null, null, oid.invoiceNumbers, oid.InvoiceAmount, null);
        }

        @TestVisible private DecimalOpenItem(string vListId, GP_CustomerLibOpenbillables.OpenBillablesList oid) {
            setParameters(vListId, oid.dueDate, oid.lineAmount, oid.lineTaxAmount, oid.totalDueAmount, UserInfo.getLocale().startsWithIgnoreCase('en_') ? oid.streamGroupNameEnglish : oid.streamGroupNameLocal, oid.lineAmountApplied, oid.remainingAmount, oid.invoiceNumbers, null, oid.streamGroupNameLocal);
        }

        @TestVisible private DecimalOpenItem(string vListId, String vdueDate, Decimal vlineAmount, Decimal vlineTaxAmount, String vtotalDueAmount, String vinvoiceLineType, String vlineAmountApplied, String vremainingAmount) {
            setParameters(vListId, vdueDate, vlineAmount, vlineTaxAmount, vtotalDueAmount, vinvoiceLineType, vlineAmountApplied, vremainingAmount, null, null, null);
        }

        @TestVisible private DecimalOpenItem(string vListId, String vdueDate, String vinvoiceNumber, String vinvoiceAmount) {
            setParameters(vListId, vdueDate, null, null, null, null, null, null, vinvoiceNumber, vinvoiceAmount, null);
        }

        // Translate properties into decimal versions for currency
        @TestVisible private Void setParameters(string vListId, String vdueDate, Decimal vlineAmount, Decimal vlineTaxAmount, String vtotalDueAmount, String vinvoiceLineType, String vlineAmountApplied, String vremainingAmount, String vinvoiceNumber, String vinvoiceAmount, string vStreamGroupNameLocal) {
            Id = vListId;

            if (!String.isEmpty(vdueDate)) {
                dueDate = DateTime.newInstanceGmt(Date.ValueOf(vdueDate), Time.newInstance(0, 0, 0, 0)).getTime();
            }
            lineAmount = vlineAmount;
            lineTaxAmount = vlineTaxAmount;
            streamGroupNameLocal = vStreamGroupNameLocal;
            if (!String.isEmpty(vtotalDueAmount)) {
                totalDueAmount = Decimal.ValueOf(vtotalDueAmount);
            }
            invoiceLineType = vinvoiceLineType;
            if (!String.isEmpty(vlineAmountApplied)) {
                lineAmountApplied = Decimal.ValueOf(vlineAmountApplied);
            }

            if (!String.isEmpty(vremainingAmount)) {
                remainingAmount = Decimal.ValueOf(vremainingAmount);
            }
            if (!String.isEmpty(vinvoiceAmount)) {
                invoiceAmount = Decimal.ValueOf(vinvoiceAmount);
            }
            invoiceNumbers = vinvoiceNumber;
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
}