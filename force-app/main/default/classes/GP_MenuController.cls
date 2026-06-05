public with sharing class GP_MenuController
{
 public string currentPage {
  get;
  set;
 }
 public string telephoneNumber {
  get;
  set;
 }
 public string country {
  get;
  set;
 }
 public string localeSelect {
  get;
  set;
 }
public string language{
  get;
  set;
 }
 public TA_Country__c settings {
  get;
  set;
 }
 public boolean invoiceDeliveryOptions {
  get;
  set;
 }
 public boolean addAccounts {
  get;
  set;
 }
 public string buttonid {
  get;
  set;
 }
 
 public boolean isDealerUser {
  get
  {
        return GP_Utility.isDealerPortalUser();
  }
  set;
 }


 public boolean showhome {
  get {
   if (GP_Utility.isInternalPortalUser() || GP_Utility.isDealerPortalUser()) {
    showhome = false;
   } else {
    showhome = true;
   }
   return showhome;
  }
  set {}
 }

 public menuField getContractsMenu() {
  String strurl = ApexPages.currentPage().getUrl();
  String page = strurl.split('apex/')[1];
  currentPage = page;
  System.debug('contractId:' + contractId);
  if (contractId != null) {
   Contract_c__c con = Database.query('select ' + 'Legal_Status_Code__c,Product_Name__c, CCAN__c, source__c, branch__c, Branch_Code__c, name, HOV_Invoices__c, currencyIsoCode, Active_Assets__c from contract_c__c where id = \'' + contractId + '\'');
   this.contract.Legal_Status_Code__c = con.Legal_Status_Code__c;
   this.contract.Product_Name__c = con.Product_Name__c;
   this.contract.Active_Assets__c = con.Active_Assets__c;
  }
  TA_Country__c userCountryDetails = GP_Utility.getCountrySettings();
  menuField tempMI = getContractsMenuItem(page, userCountryDetails);
  return tempMI;
 }

 public boolean showpreference {
  get {
   showpreference = true;
  // if (GP_Utility.isDealerPortalUser() || isGuestUser) {
     if (isGuestUser) { 
    showpreference = false;
   }
   return showpreference;
  }
  set {}
 }

 public boolean isGuestUser {
  get {
   isGuestUser = false;
   if (userinfo.getUserType() == 'Guest') isGuestUser = true;
   return isGuestUser;
  }
  set {}
 }
 public boolean isInternalPortalUser {
  get {
  System.debug('userinfo.getProfileId():' + userinfo.getProfileId());
  System.debug('userinfo.getUserType():' + userinfo.getUserType());
     isInternalPortalUser = false;
  if (userinfo.getProfileId() == GP_Properties__c.getInstance('Admin Profile ID').value__c ||
   userinfo.getUserType() == 'Standard' ||
   userinfo.getProfileId() == GP_Properties__c.getInstance('NABC Profile ID').value__c) isInternalPortalUser = true;
   return isInternalPortalUser;
  }
  set {}
 }

 public string getLiveChatDeployment() {
  list < LiveChatDeployment > chatDeployments = new list < LiveChatDeployment > ();
  String livechatDepId;
  chatDeployments = [SELECT id FROM LiveChatDeployment where developername = 'Global_Portal'
   LIMIT 1
  ];
  if (chatDeployments != null && chatDeployments.size() > 0) {
   livechatDepId = chatDeployments[0].id;
  }
  System.debug(livechatDepId);
  return livechatDepId;
 }

 public boolean isSandbox {
  get {
   return [SELECT Id, IsSandbox FROM Organization LIMIT 1].IsSandbox;
  }
  set {}
 }

 public String subMenu {
  get {
   return ApexPages.CurrentPage().getParameters().get('subMenu');
  }
  set {}
 }


 private static final String subClass = 'subSelected';
 private static final String otherClass = 'otherSelected';

 public String superClass {
  get {
   superClass = 'selected';
   return superClass;
  }
  set;
 }

 public String otherSubClass {
  get {
   otherSubClass = 'otherSubSelected';
   return otherSubClass;
  }
  set;
 }
 private static String headerClass = 'subHeader';
 public Contract_c__c contract {
  get;
  set;
 } //Passed through component attrib

 public ID contractId {
  get {
   system.debug('Menu: contract is: ' + contract);
   
   if (contract != null) {
    return contract.Id;
   } else {
    
    return null;
   }
  }
  set {}
 }
 public String badStatus {
  get {
   System.debug('badStatus:' + badStatus);
   return ApexPages.CurrentPage().getParameters().get('badStatus');
  }
  set {}
 }
 public String cardNumber {
  get {
   return ApexPages.CurrentPage().getParameters().get('cardNumber');
  }
  set {}
 }

 public GP_MenuController() {
  settings = GP_Utility.getCountrySettings();
  country =  GP_Utility.getCountryFromCookie();
    system.debug('country is' + country);
  if (!isGuestUser) {

   TA_Country__c settings = GP_Utility.getCountrySettings();
   invoiceDeliveryOptions = settings.GP_InvoiceDelivery__c;
   addAccounts = settings.Add_Accounts__c;

   if (settings.GP_Chat_Buttons__c != null) {
    buttonid = GP_Utility.getChatButtonID(settings.GP_Chat_Buttons__c, UserInfo.getLocale(), ';');
    System.debug('buttonid:' + buttonid);

   } else {
    buttonid = '';
   }
  } else {
   buttonid = '';
   invoiceDeliveryOptions = false;
   addAccounts = false;
  }

  if (contractId != null) {
   contract = Database.query('select ' + 'Legal_Status_Code__c, source__c, branch__c, CCAN__c, Branch_Code__c, name, HOV_Invoices__c, currencyIsoCode from contract_c__c where id = \'' + contractId + '\'');
  }
  telephoneNumber = GP_Utility.getSupportPhone();
   language = GP_Utility.getLocale();

    if(!Test.isRunningTest() && GP_Utility.isInternalPortalUser() && !GP_Utility.detectDevice()){
         language = GP_Utility.getInternalUsrLang();          
        }  
  localeSelect = language;
 }


 public menuField[] main_menu_items {
  get {
   system.debug('Menu contract: ' + contract);
   String strurl = ApexPages.currentPage().getUrl();
   String page = strurl.split('apex/')[1];
   String tempPage = page;
   tempPage = tempPage.split('\\?')[0];
   system.debug('the page' + ' ' + tempPage);

   List < menuField > main_menu_items = new List < menuField > ();

   if (GP_Utility.isInternalPortalUser() || GP_Utility.isDealerPortalUser()) {
    main_menu_items.add(new menuField(system.Label.GP_New_Search, 'GP_Search', page, superClass));
   } else{    
    main_menu_items.add(new menuField(system.Label.GP_HomeLink, 'GP_Home', page, superClass));
   }

   string currentPage = ApexPages.currentPage().getUrl();
   currentPage = currentPage.toLowerCase();

   system.debug('Has Access is: ' + hasAccessToAtLeastOneContract(currentPage));
   system.debug('Current Page is: ' + currentPage);

   if (hasAccessToAtLeastOneContract(currentPage)) {
    TA_Country__c userCountryDetails = GP_Utility.getCountrySettings();
    main_menu_items.add(getContractsMenuItem(page, userCountryDetails));
   }

  /* // rmeda ca cnages starts. enables commercial accounts in header.
   system.debug('entering ca hasAccessToAtLeastOneCommercialAccount(currentPage) :::::::::'+currentPage);
   if (hasAccessToAtLeastOneCommercialAccount(currentPage)){              
              if(settings.Commercial_Account_Enable__c){  
              system.debug('entering get commercial accounts menu items:'+settings.country_code__C+settings.Commercial_Account_Enable__c);
                main_menu_items.add(getCommercialAccountsMenuItem(page));  
                system.debug('mainitemmmmmm'+main_menu_items);
                }          
            } 
   
        
   // rmeda ca changes ends*/
   
   
   
   
   main_menu_items.add(new menuField(system.Label.GP_Forms, 'GP_Forms', page, superClass));
   system.debug('After Adding Form');

   if (submenu != null) {

    if (isLeaseLoanUser()) {}
   }


   if (GP_Utility.isInternalPortalUser()) {
    main_menu_items.add(new menuField(system.Label.GP_User_Account_Lookup, 'GP_UserAccountLookup', page, superClass));
   }
   
   string urlReport = URL.getSalesforceBaseUrl().toExternalForm() + '/dealer/apex/GP_Reports';
if (GP_Utility.isDealerPortalUser()){
                main_menu_items.add(new menuField('Reports', 'GP_Reports', page, superClass));
   } 

system.debug('final main_menu_items'+main_menu_items);
   return main_menu_items;
  }
  set {}
 }

 @TestVisible private boolean isLeaseLoanUser() {
  return GP_Session_Data__c.getInstance().isLeaseLoanUser__c;
 }

 @TestVisible private boolean isCommercialAccountUser() {
  return GP_Session_Data__c.getInstance().isCommAcctUser__c;
 }

 private boolean hasAccessToAtleastOneContract(string currentPage) {
  system.debug('Customer Portal User is :' + GP_Utility.isCustomerPortalUser());
  system.debug('CP Session Data is :' + GP_Session_Data__c.getInstance().isLeaseLoanUser__c);

  return (GP_Utility.isCustomerPortalUser() & GP_Session_Data__c.getInstance().isLeaseLoanUser__c) ||
   (!GP_Utility.isCustomerPortalUser() && (contractId != null || currentPage.contains('gp_contracts')));
 }
 
 
 //rmeda ca changes starts
  /*private boolean hasAccessToAtLeastOneCommercialAccount(string currentPage){
  system.debug('is commercial acct user'+(GP_Session_Data__c.getInstance().isCommAcctUser__c ));// this will be true when logged in user account type is 'commercial account type'.
  system.debug('is cust portal user and for this two'+GP_Utility.isCustomerPortalUser());
  system.debug('card number is'+cardNumber);              
  
        return (GP_Session_Data__c.getInstance().isCommAcctUser__c && GP_Utility.isCustomerPortalUser()) ||             //Logged in user must be customer portal user and must have at least one account with record type 'commercial account type'
                (!GP_Utility.isCustomerPortalUser() && (cardNumber != null || currentPage.contains('gp_ca_list')));        //guest users hould not be portal users and card number should be null or page can not contain 'gp_ca_list'.
    }*/
    
 //rmeda ca changes ends



 private menuField getContractsMenuItem(String page, TA_Country__c userCountryDetails) {
  string userlocale = UserInfo.getLocale();

  menuField tempMI = null;

  if (userlocale != null && !(userlocale.toLowerCase().contains('mx'))) {
   tempMI = new menuField(system.Label.GP_Lease_Loan_Contracts, 'GP_Contracts', page, superClass);
  } else {
   tempMI = new menuField(system.Label.GP_Contracts, 'GP_Contracts', page, superClass);
  }

  if (contractId != null) {
   tempMI.addSubMenuItem(system.Label.GP_Contract_Summary, 'GP_ContractSummary?contractId=' + contractId, page, subClass);

   if (userCountryDetails.GP_WU_Payment__c && !isDealerUser ) { 
       if (contract.Active_Assets__c > 0 || contract.Contract_status_code__c == '21' || contract.Contract_status_code__c == '27') {
     tempMI.addSubMenuItem(system.Label.Make_a_Payment, 'GP_MakeAPayment?contractId=' + contractId, page, subClass);
    }
   }

   if (userCountryDetails.GP_OpenItemDetails__c && GP_Utility.isElgibleContractToView(contract) && !isDealerUser) {
   
    //Added by DP
        if (userCountryDetails.GP_ContractView5__c) {
            tempMI.addSubMenuItem(system.Label.GP_Open_Item_Details, 'GP_OpenItemDetails_Offsystm?contractId=' + contractId, page, subClass);
        }
        else{
            if (userCountryDetails.GP_is_late_change_group_required__c) {
                tempMI.addSubMenuItem(system.Label.GP_Open_Item_Details, 'GP_OpenItemDetailsLC?contractId=' + contractId, page, subClass);
            } else {
                tempMI.addSubMenuItem(system.Label.GP_Open_Item_Details, 'GP_OpenItemDetails?contractId=' + contractId, page, subClass);
            }
        }
   } 
   
      /* if (userCountryDetails.GP_is_late_change_group_required__c) {
     tempMI.addSubMenuItem(system.Label.GP_Open_Item_Details, 'GP_OpenItemDetailsLC?contractId=' + contractId, page, subClass);
    } else {
     tempMI.addSubMenuItem(system.Label.GP_Open_Item_Details, 'GP_OpenItemDetails?contractId=' + contractId, page, subClass);
    }
   }  */
   
   if (userCountryDetails.GP_Buyout__c || isDealerUser) {
    set < String > ouset = new Set < String > ((userCountryDetails.GP_Financial_Product_Codes__c).split(';'));
    if (ouset.contains(contract.Product_Name__c) && contract.Active_Assets__c > 0) {
     tempMI.addSubMenuItem(system.Label.GP_Buyout, 'GP_Buyout?contractId=' + contractId, page, subClass);
   } else {
     //returns the menu without the buyout option disables it   
   }

   } 

   if (userCountryDetails.GP_Amortization__c && !isDealerUser) {
    set < String > ouset = new Set < String > ((userCountryDetails.GP_Financial_Product_Codes_Amortization__c).split(';'));
    system.debug('ouset' + ouset);
    if (ouset.contains(contract.Product_Name__c) && contract.Active_Assets__c > 0) {
     tempMI.addSubMenuItem(system.Label.GP_Amortization, 'GP_Amortization?contractId=' + contractId, page, subClass);
    } else {
     //returns the menu without the buyout option disables it
    }

   } 
   system.debug ('user country details invoice = ' + userCountryDetails.GP_Invoice__c);
   if (userCountryDetails.GP_Invoice__c && !isDealerUser) {
    //set < String > ouset = new Set < String > ((userCountryDetails.GP_Financial_Product_Codes_Amort__c).split(';'));
    //Added by DP
        if (userCountryDetails.GP_ContractView5__c) {
            tempMI.addSubMenuItem(system.Label.GP_Invoice, 'GP_OffSystmInvoicePage?contractId=' + contractId, page, subClass);
        }
        else{
            if (userCountryDetails.GP_Invoice__c) {
             tempMI.addSubMenuItem(system.Label.GP_Invoice, 'GP_Invoices?contractId=' + contractId, page, subClass);
            } else {
             //returns the menu without the invoice option disables it
            }
      }
    } 
   
   
   if (userCountryDetails.GP_Related_Receipts__c && !isDealerUser) {
   
   //Added by DP
   
   if (userCountryDetails.GP_ContractView5__c) {
            tempMI.addSubMenuItem(system.Label.GP_Payment_History, 'GP_RelatedReceipts_Offsystm?contractId=' + contractId, page, subClass);
        }
        else{
            if (userCountryDetails.GP_Is_Receipt_date_required__c) {
                 tempMI.addSubMenuItem(system.Label.GP_Payment_History, 'GP_RelatedReceipts?contractId=' + contractId, page, subClass);
            } else {
             tempMI.addSubMenuItem(system.Label.GP_Payment_History, 'GP_RelatedReceiptsNoRR?contractId=' + contractId, page, subClass);
            }
        }
   } 
   
   /* if (userCountryDetails.GP_Is_Receipt_date_required__c) {
     tempMI.addSubMenuItem(system.Label.GP_Payment_History, 'GP_RelatedReceipts?contractId=' + contractId, page, subClass);
    } else {
     tempMI.addSubMenuItem(system.Label.GP_Payment_History, 'GP_RelatedReceiptsNoRR?contractId=' + contractId, page, subClass);
    }
   } */
   if (userCountryDetails.GP_InterestLetter__c && !isDealerUser) {
    tempMI.addSubMenuItem(system.Label.Interest_Letter, 'GP_InterestLetter?contractId=' + contractId, page, subClass);
   }
   
   // Added by DP
   if(userCountryDetails.Off_Systems_Invoice_Page__c) {
        tempMI.addSubMenuItem(system.Label.GP_Invoices, 'GP_OffSystmInvoicePage?contractId=' + contractId, page, subClass); 
    }  
   
    //tax information will be available in menu when tax information check box is checked .
      if (userCountryDetails.GP_TaxInformation__c && !isDealerUser){       
         tempMI.addSubMenuItem(system.Label.GP_TaxInformation, 'GP_TaxInformation?contractId='+contractId, page,subClass);
                  
    }  
    
  }
  return tempMI;
 }
 
 /*//rmeda ca changes starts. adding commercial accounts menu items. 
 public menuField getCommercialMenu(){//added for commercial account menu
        String strurl = ApexPages.currentPage().getUrl();
        String page = strurl.split('apex/')[1];
        currentPage = page;
        menuField tempMI = getCommercialAccountsMenuItem(page);
        return tempMI;   
    }
 
 private menuField getCommercialAccountsMenuItem(String page){
 system.debug('entered into get commercial accounts menu items');
system.debug('acct ' +acct);
                menuField tempMI = new menuField(system.Label.GP_CommercialAccount, 'GP_CA_List', page, superClass);
                system.debug('checking if card num is null or not'+cardNumber );
                if (cardNumber != null) {
                
                    if(acct.SIC_Code__c != null && acct.SIC_Code__c.equalsIgnoreCase('IBU')){
                        tempMI.addSubMenuItem(system.Label.Account_Summary, 'GP_CA_SummaryIB?cardNumber='+cardNumber, page, subClass);
                    }
                    else{
                        tempMI.addSubMenuItem(system.Label.Account_Summary, 'GP_CA_Summary?cardNumber='+cardNumber, page, subClass);
                    }
                    
                    tempMI.addSubMenuItem(system.Label.Make_a_Payment, 'GP_CA_MakePayment?cardNumber='+cardNumber, page, subClass);
                    tempMI.addSubMenuItem(system.Label.Electronic_Payment_History, 'GP_CA_PayHistory?cardNumber='+cardNumber, page, subClass);
                    
                    if(!GP_Utility.isDealerPortalUser()){
                        if(acct.SIC_Code__c != null && acct.SIC_Code__c.equalsIgnoreCase('IBU')){
                            tempMI.addSubMenuItem(system.Label.Invoice_Bill_Copies, 'GP_CA_Statements?cardNumber='+cardNumber, page, subClass);
                        } else {
                            tempMI.addSubMenuItem(system.Label.Statements, 'GP_CA_Statements?cardNumber='+cardNumber, page, subClass);
                        }
                    }
                    if (!GP_Utility.isDealerPortalUser()){
                        tempMI.addSubMenuItem(system.Label.Authorizations_and_Declines, 'GP_CA_Authorizations?cardNumber='+cardNumber, page, subClass);
                    }
                }
                
                return tempMI; 
              
               //return null;
        
    }*/
    
//rmeda ca changes ends


 public class menuField {
  public String label {
   get;
   set;
  }
  public String link {
   get;
   set;
  }
  public String sClass {
   get;
   set;
  }
  public String page {
   get;
   set;
  }
  public String pageValue {
   get;
   set;
  }
  public List < menuField > subMenu {
   get;
   set;
  }
  menuField(String newLabel, String newLink, String pv, String classVal) {
   label = newLabel;
   link = newLink;
   pageValue = pv;
   page = newLink;
   if (isSelected(pageValue, newLink)) {
    sClass = classVal;
   }
  }
  public menuField(String newLabel, String newLink, String pv) {
   label = newLabel;
   link = newLink;
   pageValue = pv;
   page = newLink;
   sClass = 'selected';
  }
  public boolean isSelected(String currentPage, String newPage) {
   return currentPage.split('\\?')[0].equals(newPage.split('\\?')[0]);
  }
  public void addSubMenuItem(String newLabel, String newLink, String page, String classVal) {
   if (subMenu == null) {
    subMenu = new List < menuField > ();
   }
   subMenu.add(new menuField(newLabel, newLink, page, classVal));
  }


 }
}