/**
* @author  dbacher, salesforce.com
* @date    8/24/18
* @group   
*
* @description
* Summary:      Copied from GP_ChangeAddressController due to ApexPage references
* Test Class:   GC_ChangeAddressControllerTest
*
* @changes
* -----------------------------------------------------------------------------
* Date         Developer           Description
* -----------------------------------------------------------------------------
* 8/24/18      dbacher             US274
*/

public with sharing class GC_ChangeAddressController {
    
    @AuraEnabled
    public static DataWrapper init(Id accId){
        DataWrapper result = new DataWrapper();
        // set boolean values
        TA_Country__c settings = GP_Utility.getCountrySettings();
         //Added By Amit Amol on 18 AUG 2021 START
        List<GC_Utility.PicklistOption> addressTypeList = new List<GC_Utility.PicklistOption>();//to store checkbox options of address type
        
        addressTypeList.add(new GC_Utility.PicklistOption(Label.GP_Business, Label.GP_Business));
        addressTypeList.add(new GC_Utility.PicklistOption(Label.GP_Billing, Label.GP_Billing));
        addressTypeList.add(new GC_Utility.PicklistOption(Label.GP_EquipLocation, Label.GP_EquipLocation));
                          
                                
       //If cat card is enable for country then add following options
            if(settings.GC_CA_Enable_Cat_Card__c){
              addressTypeList.add(new GC_Utility.PicklistOption(Label.GP_CAT_CARD_BUSINESS, Label.GP_CAT_CARD_BUSINESS));
              addressTypeList.add(new GC_Utility.PicklistOption(Label.GP_CAT_CARD_BILLING, Label.GP_CAT_CARD_BILLING));
        	} 
            result.addressType=addressTypeList;
            
        //Added By Amit Amol on 18 AUG 2021 END
        
                 result.allContractsOptions = new List<GC_Utility.PicklistOption>{
                        new GC_Utility.PicklistOption('true', Label.GP_Yes),
                            new GC_Utility.PicklistOption('false', Label.GP_No)
                            };
              
        if (settings.GP_isAddress_Change_Physical_Form_Req__c) {
            result.showAddressChangeForm = true;
            result.allContracts = false;
            result.enableAddressChangeSelectContract = false;
        }
        else if (settings.GP_DisableAddressChangeSelectContarct__c) {
            result.showAddressChangeForm = false;
            result.allContracts = true;
            result.enableAddressChangeSelectContract = false;
        }
        else{
            result.showAddressChangeForm = false;
            result.allContracts = true;
            result.enableAddressChangeSelectContract = true;
        }
        
        // get change address form link
        String country = GP_Utility.getUsersPortalCountry();
        result.country = country;
        result.changeAddressFormLinkURL = GP_Utility.getChangeAddressFormLink(country);
        
        if(result.allContracts){
            // get active contracts
			/* exclude aftermarket contracts - US 29331 */
			String AFTERMARKET_CONTRACT_RECORD_TYPE = GC_CVA_Utilities.getSetting('Record Type', 'Contract', null);
			Id aftermarketContractRecTypeId = Schema.SObjectType.Contract_c__c.getRecordTypeInfosByDeveloperName().get(AFTERMARKET_CONTRACT_RECORD_TYPE).getRecordTypeId();

            result.activeContracts = [SELECT Id, Name, Active_Assets__c, Commencement_Date__c, Next_Due_Date__c, Balance_Remaining__c,
                Net_Investment__c, Principal_Balance__c, Contract_AR_Country__c, source__c, currencyisocode,
                Past_Due_Total__c, Past_Due_Rental__c, Contract_status_code__c, Program_Type__c, Mask_NetInvestment__c,
                Next_Invoice_Date__c, Oldest_Reportable_Open_Billable_Date__c, Term__c, Contract_Type__c, Final_Payment_Date__c
                FROM Contract_c__c
                WHERE Active_Assets__c > 0 AND Account__c =: accId AND RecordTypeId!=:aftermarketContractRecTypeId WITH USER_MODE
                ORDER BY Commencement_Date__c DESC NULLS LAST
                LIMIT 10000];
            
            // get inactive contracts
            result.inactiveContracts = [
                SELECT Id, Name, Active_Assets__c, Commencement_Date__c, Next_Due_Date__c, Balance_Remaining__c,
                Net_Investment__c, Principal_Balance__c, Contract_AR_Country__c, source__c, currencyisocode,
                Past_Due_Total__c, Past_Due_Rental__c, Contract_status_code__c, Program_Type__c, Mask_NetInvestment__c,
                Next_Invoice_Date__c, Oldest_Reportable_Open_Billable_Date__c, Term__c, Contract_Type__c, Final_Payment_Date__c
                FROM Contract_c__c
                WHERE (Active_Assets__c = 0 OR Active_Assets__c = null) AND Account__c =: accId AND RecordTypeId!=:aftermarketContractRecTypeId WITH USER_MODE
                ORDER BY Commencement_Date__c DESC NULLS LAST
                LIMIT 10000];
        }
        
        for(Account a: [SELECT id, name, CCAN__c, comm_acct_num__c, Available_Credit__c, Outstanding_Balance__c, Credit_Limit__c,GC_CA_MCF_Custom_Title__c,
                        Past_Due_Total__c, Minimum_Payment_Due__c, Minimum_Payment_Date__c, Available_Credit_Comm_Acct__c, Next_Due_Date__c, Previous_Balance__c, SIC_Code__c, status__c, Legal__c, Direct_Debit__c
                        FROM Account 
                        WHERE recordTypeId =: AdminUtility.getAccountRecordTypeId('Commercial_Account_Type')
                        AND(Cust_Type_of_Business__c = 'C'
                            OR Cust_Type_of_Business__c = 'F') 
                        AND Legal__c != true WITH USER_MODE ORDER BY Cust_Type_of_Business__c LIMIT 10000] ){
                            AccountsWrapper objAcc = new AccountsWrapper(a.Id, a.Comm_Acct_Num__c?.right(4), a.Name, a.Outstanding_Balance__c, a.Credit_Limit__c, a.Minimum_Payment_Date__c);
                            result.statmentAccountWrapper.add(objAcc);
                        }
        return result;
    }
    @AuraEnabled
    public static boolean isSandbox(){
        return GC_Utility.isSandbox;
    } 
    @AuraEnabled
    public static void changeAddressAccount(String addressJson, String selectedAccount, String accountName){
        ChangeAddress address = (ChangeAddress)JSON.deserialize(addressJson, ChangeAddress.Class);
        List < AccountsWrapper > accounts = (List < AccountsWrapper >)JSON.deserialize(selectedAccount, List < AccountsWrapper >.Class);
        System.debug('selectedAccount::' + selectedAccount);
        System.debug('addressChange::' + address);
        List<String> accountNames = new List<String>();
        list<Id> acctIdList = new list<Id>();
        for (AccountsWrapper a: accounts){
            acctIdList.add(a.Id);
        }
        list<Account> acctList = [SELECT Id, Comm_Acct_Num__c, Name, Outstanding_Balance__c, Credit_Limit__c, Minimum_Payment_Date__c
                                    FROM Account
                                    WHERE Id IN: acctIdList
                                    WITH USER_MODE];        
        list<AccountsWrapper> aw = new list<AccountsWrapper>();
        for(Account acc: acctList){
            accountNames.add(acc.name +'-'+acc.Comm_Acct_Num__c?.right(4));
            aw.add(new AccountsWrapper(acc.Id, acc.Comm_Acct_Num__c?.right(4), acc.Name, acc.Outstanding_Balance__c, acc.Credit_Limit__c, acc.Minimum_Payment_Date__c));
        }
        string selectedAccountStr = JSON.serialize(aw, false);
        //US 28182 Null check on addressOptions
        String addressOptions = '';
        if(address.addressOption != null){
        for(String ao : address.addressOption){
            addressOptions += ao.toUppercase() + ' '; // Chetts1 ALM 2535
        }}
        String country = GP_Utility.getUsersPortalCountry();
        String locale = country;
        //US 28182 Null check on name
        String name;
        if(address.firstName != null && address.lastName != null){
        name = address.firstName + ' ' + address.lastName;}
        String phone;
        if(address.phone != null && address.code != null){
        phone ='+'+ address.code + ' '+ address.phone;}
        System.debug('phone::' + phone);
        GP_SiebelServiceRequest service = new GP_SiebelServiceRequest();
        service.addressChangeSR(selectedAccountStr, name, accountNames, address.emailAddr, phone, addressOptions, address.street1, address.street2, address.city, address.state, address.postalCode, country, locale);
        
    }
    
    @AuraEnabled
    public static void changeAddress(Boolean allContracts, String addressJson, List<Contract_c__c> activeContracts, List<Contract_c__c> inactiveContracts){
        ChangeAddress address = (ChangeAddress)JSON.deserialize(addressJson, ChangeAddress.Class);
        System.debug('activeContracts::' + activeContracts);
        System.debug('inactiveContracts::' + inactiveContracts);
        String country = GP_Utility.getUsersPortalCountry();
        String locale = country;
        String name ='';
        if(address.firstName != '' && address.lastName != '' && address.lastName != null && address.firstName != null){
           name = address.firstName + ' ' + address.lastName;
        }
        GP_SiebelServiceRequest service = new GP_SiebelServiceRequest();
        
        Set<String> contractSet = new Set<String>();
        if (activeContracts != null) {
            for(Contract_c__c c : activeContracts){
            	contractSet.add(c.source__c == 'FCC' ? 'CS' + c.Name: c.Name);
            }
        }
        if (inactiveContracts != null) {
            for(Contract_c__c c : inactiveContracts){
            	contractSet.add(c.source__c == 'FCC' ? 'CS' + c.Name: c.Name);
            }
        }
         String addressOptions = '';
         if(address.addressOption != null){
        for(String ao : address.addressOption){
            addressOptions += ao.toUppercase() + ' '; // Chetts1 ALM 2535
        }
         }
        System.debug('Contract Set::' + contractSet);
        if (!GP_Utility.isCustomerPortalUser()) {
            throw new AuraHandledException(Label.GP_Preferences_only_saved_for_customer_users);
        }
        else if (allContracts) {
            List<Contract_c__c> allContractsList = new List<Contract_c__c>();
            allContractsList.addAll(activeContracts);
            allContractsList.addAll(inactiveContracts);
            service.addressChangeByCCANSR(getCCANs(), allContractsList[0].Name, name, address.emailAddr, '+'+address.code+' '+ address.phone, addressOptions, address.street1, address.street2, address.city, address.state, address.postalCode, country, locale);
        }
        else if (contractSet.isEmpty()) {
            throw new AuraHandledException(Label.GP_Please_select_at_least_one_contract);
        }
        else {
            service.addressChangeSR(new List<String>(contractSet), name, address.emailAddr,'+'+address.code+' '+ address.phone, addressOptions, address.street1, address.street2, address.city, address.state, address.postalCode, country, locale);
        }
    }
    //Code Change Starts for 45516
    @AuraEnabled
    public static boolean findExistingCaseForContract(List<String> contractNames,String caseSubject) {
        try {
            if(caseSubject!= null){
            caseSubject = String.escapeSingleQuotes(caseSubject);
            }           
            List<String> contractNameList = new List<String>();
            for (String str : contractNames) {
             if(str!= null && str!= ''){
            contractNameList.add(str.replaceAll('\'', '\\\''));
             }
        }
        Id AccountId = [SELECT Id,Name,Account__c FROM Contract_c__c WHERE Name IN :contractNameList WITH USER_MODE LIMIT 1].Account__c;
        Boolean foundDuplicateCase = new CaseUtil().hasDuplicateCase(AccountId, contractNameList,caseSubject);
        if (foundDuplicateCase) {
            return true;
        }
        return false;
            } catch(Exception e) {
                    System.debug(Logginglevel.ERROR, e.getMessage());
                    System.debug(Logginglevel.INFO, e.getStackTraceString());
                    throw new AuraHandledException(e.getMessage());
                }
    }
        
    private without sharing class CaseUtil {

        // Helper method to check duplicate case
        public Boolean hasDuplicateCase(Id accountId,List<String> contractNames,String caseSubject) {
                List<Case> caseList = new List<Case>();
                try {
                    caseList = [
                        SELECT Id, Description 
                        FROM Case
                        WHERE AccountId = :accountId
                        AND Status = 'Open'
                        AND Type = 'Account Info Change'
                        AND Sub_Type__c LIKE 'Address Change%'
                        AND Subject = :caseSubject
                        WITH SECURITY_ENFORCED
                        LIMIT 100
                    ];
                    for (Case filteredCase : caseList) {
                        if (filteredCase.Description != null){
                            for(String contractName: contractNames){
                                if (filteredCase.Description.contains(contractName)) {
                                    System.debug('Description:'+filteredCase.Description+' Contains contract:' + contractName);
                                        return true;
                                }
                            }
                        }
                    }
                    
                } catch(Exception e) {
                    System.debug(Logginglevel.ERROR, e.getMessage());
                    System.debug(Logginglevel.INFO, e.getStackTraceString());
                    throw new AuraHandledException(e.getMessage());
                }
            return false;
        }
    }
   //Code Change Ends for 45516
    private static Set<String> getCCANs() {
        Set<String> ccans = new Set<String>();
        List<Account> accounts = [SELECT CCAN__c FROM Account WHERE RecordTypeId != : GP_Utility.getCARecordType() WITH USER_MODE LIMIT 10000];
        for (Account account: accounts) {
        	ccans.add(account.CCAN__c);
        }
        return ccans;
    }
     @AuraEnabled
    public static List < MenuListWrapper1 > getSummarySideBarMenu() {
            List < MenuListWrapper1 > finalMenuList = new List < MenuListWrapper1 > ();
            String currentLocale = String.isNotBlank(GC_Utility.currentUser.Portal_Locale__c) ? GC_Utility.currentUser.Portal_Locale__c : GC_Utility.currentUser.LocaleSidKey;
            String countryCode = GC_Utility.getCountryCode(currentLocale);
            TA_Country__c settings = GC_CA_Utility.getCountrySettings(countryCode);
            MenuListWrapper1 menu_one = new MenuListWrapper1('', 'gc-changeaddresscontract', 'GC_ChangeAddressContract');
            MenuListWrapper1 menu_two = new MenuListWrapper1('', 'gc-changeaddresscca', 'GC_ChangeAddressCCA');
            if(menu_one!=null){
                finalMenuList.add(menu_one);
            }
            if (menu_two!=null && settings.GC_CA_Enable_Cat_Card__c) {
                finalMenuList.add(menu_two);
            }
            return finalMenuList;
        }
    //Wrapper Class to Create menu List
    public class MenuListWrapper1 {
        @AuraEnabled
        public String menuLabel; //menu label name
        @AuraEnabled
        public String pageRedirect; //Page redirect, page name
        @AuraEnabled
        public String menuApiName; //custom Label Api Name
        
        public MenuListWrapper1(String menuLabel, String pageRedirect, String menuApiName) {
            this.menuLabel = menuLabel;
            this.pageRedirect = pageRedirect;
            this.menuApiName = menuApiName;
        }
    }
    // To get Account list display on New Change Address Page
    @AuraEnabled
    public static List<Contract_c__c> getAccounts() {
		/* exclude aftermarket contracts - US 29331 */
		String AFTERMARKET_CONTRACT_RECORD_TYPE = GC_CVA_Utilities.getSetting('Record Type', 'Contract', null);
		Id aftermarketContractRecTypeId = Schema.SObjectType.Contract_c__c.getRecordTypeInfosByDeveloperName().get(AFTERMARKET_CONTRACT_RECORD_TYPE).getRecordTypeId();
		
        List<Contract_c__c> accNameFromContracts = [SELECT Id,Account__c,Account__r.Name from Contract_c__c WHERE RecordTypeId!=:aftermarketContractRecTypeId WITH USER_MODE ORDER BY Account__r.Name LIMIT 10000];
        Map<String, Contract_c__c> mapStrByAcctName = new Map<String, Contract_c__c>();
        // Map unique Account Names
        for (Contract_c__c acctName:accNameFromContracts) {
            mapStrByAcctName.put(acctName.Account__c, acctName);
            
        }
        return mapStrByAcctName.values();
    }
    
    public class DataWrapper {
        @AuraEnabled public List<GC_Utility.PicklistOption> addressType {get; set;}
        @AuraEnabled public List<GC_Utility.PicklistOption> allContractsOptions {get; set;}
        @AuraEnabled public Boolean showAddressChangeForm {get; set;}
        @AuraEnabled public Boolean allContracts {get; set;}
        @AuraEnabled public Boolean enableAddressChangeSelectContract {get; set;}
        
        @AuraEnabled public String changeAddressFormLinkURL {get; set;}
        
        @AuraEnabled public List<Contract_c__c> activeContracts {get; set;}
        @AuraEnabled public List<Contract_c__c> inactiveContracts {get; set;}
        @AuraEnabled public List<Account> activeAccounts {get; set;}
        @AuraEnabled public List < AccountsWrapper > statmentAccountWrapper {get; set;}
        @AuraEnabled public String country {get; set;}
        
        public DataWrapper(){
            addressType = new List<GC_Utility.PicklistOption>();
            allContractsOptions = new List<GC_Utility.PicklistOption>();
            activeContracts = new List<Contract_c__c>();
            inactiveContracts = new List<Contract_c__c>();
            statmentAccountWrapper = new List<AccountsWrapper>();
        }
    }
    public class AccountWrapper{
        
    }
    public class ChangeAddress {
        @AuraEnabled public List<String> addressOption {get; set;}
        @AuraEnabled public String firstName {get; set;}
        @AuraEnabled public String lastName {get; set;}
        @AuraEnabled public String emailAddr {get; set;}
        @AuraEnabled public String emailAddrConfirm {get; set;}
        @AuraEnabled public String phone {get; set;}
        @AuraEnabled public String street1 {get; set;}
        @AuraEnabled public String street2 {get; set;}
        @AuraEnabled public String city {get; set;}
        @AuraEnabled public String state {get; set;}
        @AuraEnabled public String postalCode {get; set;}
        @AuraEnabled public String code;
        
        public ChangeAddress(){}
    }
    public class AccountsWrapper {
        @AuraEnabled
        public String id;
        @AuraEnabled
        public String accNumber;
        @AuraEnabled
        public String name;
        @AuraEnabled
        public Decimal outAmt;
        @AuraEnabled
        public String outAmtStr;
        @AuraEnabled
        public Decimal creditLimit;
        // @AuraEnabled
        // public String creditLimitStr;
        @AuraEnabled
        public Date paymentDate;
        // @AuraEnabled
        // public String paymentDateStr;
        public AccountsWrapper(String id,String accNumber, String name, Decimal outAmt, Decimal creditLimit, Date paymentDate) {
            this.id=id;
            this.accNumber = accNumber;
            this.name = name;
            this.outAmt = outAmt;
            this.creditLimit = creditLimit;
            this.paymentDate = paymentDate;
        }
    }
}