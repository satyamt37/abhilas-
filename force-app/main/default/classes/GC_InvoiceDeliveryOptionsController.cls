public with sharing class GC_InvoiceDeliveryOptionsController {
    public class accountWrapper { 
        @AuraEnabled public string id {get;set;}
        @AuraEnabled public string AccountName {get;set;}
        @AuraEnabled public string CCAN {get;set;}
        public accountWrapper(Account acct) {      
            id = acct.Id;
            AccountName = acct.Name;
            CCAN = acct.CCAN__c;
        }
    }

    @AuraEnabled
    public static DataWrapper getInit(){
        DataWrapper result = new DataWrapper();
        TA_Country__c settings = GP_Utility.getCountrySettings();
        if (settings.GP_is_InvoiceDeliveryPhysicalFormRequire__c) {
            result.showInvoiceDeliveryForm = true;
        }
        
        // get invoice delivery form link
        result.invoiceDeliveryFormLinkURL = GP_Utility.getInvoiceDeliveryFormLink(GP_Utility.getUsersPortalCountry());

        return result;
    }

    @AuraEnabled
    public static List<accountWrapper> getAccounts() {
        list<accountWrapper> result = new list<accountWrapper>();
        List<Account> accts;

        //For Internal users, just grab the currently searched Account
        if (GC_Utility.isInternalPortalUser() && GP_Session_Data__c.getInstance().text_value__c != null) {
            accts = [select Id, name, ccan__c, source__c from account where id = : GP_Session_Data__c.getInstance().text_value__c WITH USER_MODE];
        } else {
            accts = [select Id, name, ccan__c, source__c from account where recordtypeid != : AdminUtility.getAccountRecordTypeId('Commercial_Account_Type')
            and ccan__c != null and source__c !='US_CFAS_OU' WITH USER_MODE
            ];
        }
        for (account a: accts){
            result.add(new accountWrapper(a));
        }
        return result;
    }

    // Version update did not allow method overloading on AuraEnabled methods.Commenting it out as it was found to be used only in test class.
    /*<@AuraEnabled
     public static GC_Utility.DetailedResponse saveInvoiceDeliveryOptions(String accountNumbers, String choice, String email) {
    return saveInvoiceDeliveryOptions(new List<String> {accountNumbers}, choice, email);
    }>*/

    @AuraEnabled
    public static GC_Utility.DetailedResponse saveInvoiceDeliveryOptions(List<String> accountNumbers, String choice, String email) {
        choice = string.escapeSingleQuotes(choice);
        email = string.escapeSingleQuotes(email);
        GC_Utility.DetailedResponse response = new GC_Utility.DetailedResponse();
        try{
        System.debug('saveInvoiceDeliveryOptions : Account numbers = ' + accountNumbers);
        // US 53588 - Input parameter accountNumbers is list of ccan. Checking for access and replacing the parameter accountNumbers with ccanList.
        List<Account> acctsList =[SELECT ccan__c from Account where ccan__c IN :accountNumbers WITH USER_MODE];
        if(acctsList.size() == 0){
                throw new AuraHandledException(System.Label.GC_Insufficient_access);
            }
        List<String> ccanList = new List<String>();
        for(Account a:acctsList){ 
            ccanList.add(a.ccan__c);
            }
        getCases caseclass = new getCases();
        list<case> openCases = caseclass.findOpenCases(ccanList);
        set<string> openCaseAccounts = new set<string>();
        for (case c: openCases){
            string accts = c.description.substringafter('Full list of ccans to change: \n');
            system.debug('accts in description ' + accts);
            accts.replace('\r', '');
            accts.replace('\n', '');
            system.debug('accts in description ' + accts);
            list<string> acctList = accts.split('\n');
            system.debug('accts in list '+ acctList);
            openCaseAccounts.addall(acctList);
        }
        for (string a: ccanList){
            if (openCaseAccounts.contains(a)){
                //throw new AuraHandledException(system.Label.GC_Invoice_Delivery_Error);
                response.message = system.Label.GC_Invoice_Delivery_Error;
                response.isSuccess = false;

                return response;
            }
        } 
        String source = [SELECT source__c FROM Account WHERE CCAN__c = :ccanList[0] WITH USER_MODE LIMIT 1][0].source__c;
        GP_SiebelServiceRequest siebelService = new GP_SiebelServiceRequest();
        siebelService.invoiceDeliverySR(ccanList, '', choice, email, GP_Utility.getCountryBySource(source, null));
        
        response.message = system.Label.GP_Invoice_delivery_option_saved;
        response.isSuccess = true;

        return response;
        } catch(exception e){
            system.debug(e.getMessage());
            throw new AuraHandledException(e.getMessage());
        }
    }

    public class DataWrapper implements GC_Aattributeable{
        @AuraEnabled public Boolean showInvoiceDeliveryForm {get; set;}
        @AuraEnabled public String invoiceDeliveryFormLinkURL {get; set;}

        public DataWrapper(){
            showInvoiceDeliveryForm = false;
        }
    }
    private without sharing class getCases{
        private list<case> findOpenCases(list<string> accountNumbers){
            return [select id, description from case where type='Invoice Delivery Option' and status =  'open' order by createddate limit 1000];// Exception in adding user mode inside private class.
        }
    }
}