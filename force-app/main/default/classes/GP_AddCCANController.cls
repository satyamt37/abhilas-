public with sharing class GP_AddCCANController {
 //Validation Fields
 public String contractNumber {
  get;
  set;
 }
 public String contractZip {
  get;
  set;
 }

 public String contractSerial {
  get;
  set;
 }
 public String cardNumber {
  get;
  set;
 }
 public String cardName {
  get;
  set;
 }
 public Boolean authorized {
  get;
  set;
 }
 public Boolean legalStatus {
  get;
  set;
 }
 public String countrySelect {
  get;
  set;
 }
 public Boolean showCtrySelect {
  get;
  set;
 }
 public string cpLocale {
  get;
  set;
 }
 public string userDefaultCurrency {
  get;
  set;
 }
 

  //Registration Fields (used for sitelogin page)
 public static Id FPD_Portal_Manager = GP_Properties__c.getInstance('Portal Manager Overage ID').value__c;
 //public static Id DEALER_RECORD_TYPE = GP_Properties__c.getInstance('Dealer RecordType').value__c;
 //public static Id FPD_Portal_Partner_ID = GP_Properties__c.getInstance('Portal Partner ID').value__c;
 /*public String username {get; set;}
 public Id dealerAccount {get; set;}
 public String dealerCode {get; set;}
 public String languageLocaleKey {get;set;}
 public String email {get; set {email = value == null ? value : value.trim(); } }
 public String confirmEmail {get; set {confirmEmail = value == null ? value : value.trim(); } }
 public String firstName {get; set;}
 public String lastName {get; set;}
 public String password {get; set {password = value == null ? value : value.trim(); } }
 public String confirmPassword {get; set { confirmPassword = value == null ? value : value.trim(); } }
 public String hintQuestion {get; set {hintQuestion = value == null ? value : value.trim(); } }
 public String hintAnswer {get; set { hintAnswer = value == null ? value : value.trim(); } }
 public User user {get; set;}*/
 public User proxyUser {
  get;
  set;
 }
 public boolean skipCWSCreate;
 public Contract_c__c validatedContract;
 public PageReference addCCANPage;
 public String currentpage;
 public boolean isMobileDetect {
  get;
  set;
 }

 public String commYear {
  get {
   if (commYear == null) {
    commYear = '' + System.Today().year();
    return commYear;
   } else
    return commYear;
  }
  set;
 }
 public String commMonth {
  get {
   if (commMonth == null) {
    commMonth = '' + System.Today().Month();
    return commMonth;
   } else
    return commMonth;
  }
  set;
 }

 public List < SelectOption > getCommMonthList() {
  List < SelectOption > options = new List < SelectOption > ();
  System.debug('Year:' + System.Today().year());
  Integer i;
  for (i = 1; i <= 12; i++) {
   options.add(new SelectOption('' + i, '' + i));
  }

  return options;
 }

 public List < SelectOption > getCommYearList() {
  List < SelectOption > options = new List < SelectOption > ();
  Integer i;
  for (i = System.Today().year() - 50; i <= System.Today().year() + 1; i++) {
   options.add(new SelectOption('' + i, '' + i));
  }

  return options;
 }


 public boolean isRegistration {
  get {
   return GP_Properties__c.getInstance('Customer Site Profile').value__c == userinfo.getProfileId();
  }
  set {}
 }

 public GP_AddCCANController() {
  isMobileDetect = GP_Utility.detectDevice();
  proxyUser = new User();
  skipCWSCreate = false;
  system.debug('Enter constructor. CWS Skip = ' + skipCWSCreate);


  cpLocale = GP_Utility.getLocale();
  
  Cookie identifyCookie = ApexPages.currentPage().getCookies().get('localeCookie');

  if (UserInfo.getFirstName() != 'CustomerPortal' && UserInfo.getFirstName() != 'DealerPortal') {
   showCtrySelect = true;
  }


 }

 public PageReference addCCAN() {
  User user = getUser();
  string slocale = GP_Utility.getLocale();

  if (authorized == null || !authorized) {
   ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR, system.Label.GP_Confirm_that_you_are_authorized));
   return null;
  } else if (contractNumber.trim().length() > 1 && contractSerial.trim().length() > 1 && commYear != null && commMonth != null) {
   return addCCAN(user);

  } else {
   //data was missing.  Stay on the page
   ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR, system.Label.Please_enter_in_all_fields));
   return null;
  }
 }

 public PageReference addCCAN(User user) {

  Contract_c__c[] contract = [SELECT name, Legal_Case_Open__c, Active_Assets__c, Commencement_Date__c, UnisonDealer__c, Dealer_Code__c, Contract_AR_Zip_Postal_Code__c, Branch__c,Branch_Code__c, contract_status_code__c, account__c, Branch_Code_Short__c, Blocked_From_Portal__c, source__c, Legal_Status_Code__c, (select Name, Asset_Status__c, model__c, serialnumber__c, Return_Type__c FROM Assets2__r) FROM Contract_c__c WHERE name = : contractNumber.replace(' ', '') LIMIT 1];
  System.debug('contract:' + contract);
  if (contract.size() > 0) {
   TA_Country__c userSettings = GP_Utility.getCountrySettings();

   list < Contract_c__c > contractlist = [SELECT name, Legal_Case_Open__c, Active_Assets__c, Commencement_Date__c, UnisonDealer__c, Dealer_Code__c, Contract_AR_Zip_Postal_Code__c, Branch__c,Branch_Code__c, contract_status_code__c, account__c, Branch_Code_Short__c, Blocked_From_Portal__c, source__c, Legal_Status_Code__c, (select Name, Asset_Status__c, model__c, serialnumber__c, Return_Type__c FROM Assets2__r) FROM Contract_c__c
    WHERE account__c = : contract[0].account__c and source__c IN: userSettings.Source_DB__c.split(';')
   ];

   System.debug('contractlist:' + contractlist);
   if (!(GP_Utility.isValidContract(contract[0], contractNumber, contractZip, contractSerial, commYear, commMonth))) {
    //ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR, system.Label.Registration_Validation));
    return null;
   } else if (GP_Utility.isContractAdded(contract[0].Id)) {
    ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR, system.label.GP_Contract_Already_Added));
    return null;
   } else if (!GP_Utility.isElgibleContractToAdd(contract[0], userSettings, true)) {
    //ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR, system.Label.Registration_Validation));
    return null;
   }


   validatedContract = contract[0];
   if (GP_Utility.isCustomerPortalUser()) {
    new GP_ContractSharing().createAccountAndContractShare(user, validatedContract);
   } else {
    ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.WARNING, system.Label.Note_Internal_users_do_not_add_accounts));
    return null;
   }

  } else {
   ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR, system.Label.Registration_Validation));
   return null;
  }
  return Page.GP_Contracts;
 }





 public User getUser() {
  String userId = UserInfo.getUserId();
  User user = [Select id, Country__c, portal_country__c from User where id = : userId];
  return user;
 }   
 //rmeda ca changes starts. this will be used to add commercial accounts to portal.
     /* public PageReference addCommercialAccount() {
        User user = getUser();
        string slocale = GP_Utility.getLocale();
        
        if(cardNumber!='' && cardNumber != null && (slocale.toLowerCase().contains('us')|| slocale.toLowerCase().contains('mx'))){
                if(!(cardNumber.substring(0,4).equals('6280'))){
                    ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR, system.Label.GP_AccountNumber_Invalid));
                    return null;  
                }
        }
             
        if(cardNumber!='' && cardNumber != null && (slocale.toLowerCase().contains('ca'))){
                if(!(cardNumber.substring(0,4).equals('6051'))){
                    ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR, system.Label.GP_AccountNumber_Invalid));
                    return null;  
                }
         }
        
        if (authorized == null || !authorized){
           ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR, system.Label.GP_Confirm_that_you_are_authorized));
           return null;                    
       }else if (cardNumber.trim().length()>1 &&
                        cardName.trim().length()>1){
                       return addCommercialAccount(user);        
        } else {
                //data was missing.  Stay on the page
                ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR, system.Label.GP_Please_enter_in_all_fields));
                        return null;                    
        }
    }
    
   public PageReference addCommercialAccount(User user){
       String uppercaseName = cardName.toUpperCase();
       uppercaseName = uppercaseName.trim();
       string cardNumberClean = cardNumber.replace('-', '');
       cardNumberClean = cardNumberClean.replace(' ', '');
       Account[] accounts =  [Select Id, name from Account where CCAN__c = :cardNumberClean and name = :uppercaseName];
              
       if (accounts.size() == 1){
           system.debug('account id is medar : ' + accounts[0].Id + 'account name is : ' + accounts[0].name);
               new GP_ContractSharing().createAccountShare(user, accounts[0].Id);
       } else {  
            string sCountry = GP_Utility.getCountry();
            string phoneNumber = null;
            
            if(sCountry.contains('CA')){
                phoneNumber = GP_CountrySettings__c.getInstance('CANADA').CommAcct_SupportPhone__c;
            }
            else{
                phoneNumber = GP_CountrySettings__c.getInstance('US').CommAcct_SupportPhone__c;
            }     
                       
            ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR, system.Label.GP_Comm_Acct_Not_Found+ ' ' + phoneNumber + '.'));
            return null;
       }
       
       //Get full account list including child accounts (this also does a check for indiv acct)
       Account[] allAccounts = [Select id, status__c from Account where (id in :accounts or parentid in :accounts) 
                                and (Cust_Type_of_Business__c = 'C' or Cust_Type_of_Business__c = 'F')];
        
        if (allAccounts.size() == 0){
            ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR, system.Label.GP_Individual_accounts_are_not_eligible));
            return null;
        }
        
        if (!GP_Utility.checkCommAcctStatusCode(allAccounts)){
            ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR, system.Label.GP_Account_is_not_eligible_for_online_registration_or_access)); //kjhb Jan 2017 alm 1682
            return null;
        }
        
//Preventing User from registering or adding a Commercial Account that is not in good legal status.
       Account inputtedAccount =  [Select Legal__c from Account where CCAN__c = :cardNumberClean and name = :uppercaseName];
       if (inputtedAccount.Legal__c) 
       {
            //Legal flag is checked for this commercial account and it cannot be used to add or register account.
            ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR, system.Label.GP_Account_is_not_eligible_for_online_registration_or_access));
 
            return null;
       }

       
      return Page.GP_CA_List;
       
    }
    */
    //rmeda ca changes ends.

 public static GP_CWSDirectoryLib.AttributeValue addCWSAttribs(string attrName, string attrValue) {
  GP_CWSDirectoryLib.AttributeValue attribute = new GP_CWSDirectoryLib.AttributeValue();
  attribute.values = new string[] {
   attrValue
  };
  GP_CWSDirectoryLib.Attribute attrKey = new GP_CWSDirectoryLib.Attribute();
  attrKey.ldapName = attrName;
  attribute.key = attrKey;
  return attribute;
 }

 public void setCtryCookie() {

 }
}