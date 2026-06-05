/* this class contains the breadcrumbs that will be displayed for the GLOBAL PORTAL */
/* IMPROVEMENTS - long-term this data could be moves into objects in the org and queried */
public with sharing class GP_Breadcrumb {
 public string contractId {
  get;
  set;
 }
 public string lang {
  get;
  set;
 }
 public string language {
  get;
  set;
 }
 
 public String cardNumber {  //rmeda added card number for commercial accounts.
        get {
            return ApexPages.CurrentPage().getParameters().get('cardNumber');
        }
        set{}
    }


 public String subMenu {
  get {
   return ApexPages.CurrentPage().getParameters().get('subMenu');
  }
  set {}
 }

 public static Map < String, String > nameMap {
  get {
   if (nameMap == null) {
    Map < String, String > newNameMap = new Map < String, String > ();
    newNameMap.put('gp_home', system.Label.GP_HomeLink);
    newNameMap.put('gp_login', system.Label.GP_Login);
    newNameMap.put('gp_help', system.Label.GP_HelpLink);
    newNameMap.put('gp_contactus', system.Label.GP_Contact_Us_Lease_Loan_Contracts);
    newNameMap.put('gp_reports', system.Label.GP_Reports);

    newNameMap.put('gp_contactus_guest', system.Label.GP_ContactUS);
    newNameMap.put('gp_globalcontact', system.Label.GP_GlobalContact);
    newNameMap.put('gp_contracts', system.Label.GP_Lease_Loan_Contracts);
    newNameMap.put('gp_forms', system.Label.GP_Forms);
    newNameMap.put('gp_preferences', system.Label.GP_Preferences);
    newNameMap.put('gp_changeaddress', system.Label.GP_Change_Address);
    newNameMap.put('gp_invoicedeliveryoptions', system.Label.GP_Invoice_Delivery_Options);
    newNameMap.put('gp_contractsummary', system.Label.GP_Contract_Summary);
    newNameMap.put('gp_contractsummaryv1', system.Label.GP_Contract_Summary);
    newNameMap.put('gp_contractsummaryv2', system.Label.GP_Contract_Summary);
    
    
    newNameMap.put('gp_openitemdetails', system.Label.GP_Open_Item_Details);
    newNameMap.put('gp_livechat', system.Label.GP_LiveChat);
    newNameMap.put('gp_search', system.Label.GP_Search);
    newNameMap.put('gp_buyout', system.Label.GP_Buyout);
    newNameMap.put('gp_amortization', system.Label.GP_Amortization);
    newNameMap.put('gp_openitemdetailslc', system.Label.GP_Open_Item_Details);
    newNameMap.put('gp_relatedreceipts', system.Label.GP_Payment_History);
    newNameMap.put('gp_relatedreceiptsnorr', system.Label.GP_Payment_History);
    newNameMap.put('gp_addccan', system.Label.GP_Account_Verification_Lease_Loan);
    newNameMap.put('gp_accountverification', system.Label.GP_Account_Registration_Verification);
    newNameMap.put('gp_newprivacy', system.Label.GP_PrivacyPolicy1);
    newNameMap.put('gp_taxinformation', system.Label.GP_TaxInformation);//rmeda added tax information page's label to LL breadcrumbs.
    newNameMap.put('gp_makeapayment', system.Label.GP_Make_a_Payment);//rmeda added Make a payment page's label to LL breadcrumbs.
    
    newNameMap.put('gp_privacy', system.Label.GP_Privacy_Policy);
    newNameMap.put('gp_usermaintenance', system.Label.GP_Account_Maintenance);
    newNameMap.put('gp_useraccountlookup', system.Label.GP_User_Account_Lookup);
    newNameMap.put('gp_exception', system.Label.GP_Error);
    newNameMap.put('filenotfound', system.Label.GP_Page_Not_Found);
    newNameMap.put('gp_loginexception', system.Label.GP_Login_Exception_Bread);
    //Added by DP
    newNameMap.put('gp_relatedreceipts_offsystm', system.Label.GP_Payment_History);
    newNameMap.put('gp_offsystminvoicepage', system.Label.GP_Invoices);
    newNameMap.put('gp_openitemdetails_offsystm', system.Label.GP_Open_Item_Details);
    
    
 /*   //rmeda ca changes starts. adding CA page's labels to CA breadcrumbs. 
    newNameMap.put('gp_ca_addca', system.Label.GP_Commercial_Account_Verification);//rmeda added commercial account verfication label to CA breadcrumbs.
    newNameMap.put('gp_ca_list', system.Label.GP_CommercialAccount);//rmeda ca changes. added commercial account label for ca list page.
    newNameMap.put('gp_ca_summary', system.Label.Account_Summary);
    newNameMap.put('gp_ca_summaryib', system.Label.Account_Summary);
    newNameMap.put('gp_ca_makepayment', system.Label.Make_a_Payment);
    newNameMap.put('gp_ca_payhistory', system.Label.Electronic_Payment_History);
    newNameMap.put('gp_ca_authorizations', system.Label.Authorizations_and_Declines);
    newNameMap.put('gp_ca_statements', system.Label.Statements);
    newNameMap.put('gp_ca_bankinfo', system.Label.My_Bank_Info);
    newNameMap.put('gp_ca_addbankinfo', system.Label.Add_New_Bank_Account);
    newNameMap.put('gp_ca_editbankinfo', system.Label.Edit_Account);                                                
    newNameMap.put('gp_ca_bankinfodelete', system.Label.Delete_Bank_Account);                                               
    newNameMap.put('gp_ca_invoicenotify', system.Label.Invoice_Notification);
    newNameMap.put('gp_ca_changeaddress', system.Label.Change_Address);
    newNameMap.put('gp_ca_contactus', system.Label.Contact_Us_Commercial_Account);
                
    //rmeda ca changes ends.*/
    
        newNameMap.put('gp_invoices', system.Label.GP_Invoice);

    nameMap = newNameMap;
    
   }
   return nameMap;
  }
  set;
 }


 public List < breadcrumbFields > breadcrumbs {
  get {
   breadcrumbs = new List < breadcrumbFields > ();
   String strurl = ApexPages.currentPage().getUrl();
   String page = strurl.split('apex/')[1];
   String temp = page;
   page = temp.split('\\?')[0];

   if (page == 'GP_Home') {
    breadcrumbs.add(new breadcrumbFields(system.Label.GP_HomeLink, null));
    return breadcrumbs;
   } else if (page.equalsIgnorecase('GP_LoginException')) {
    breadcrumbs.add(new breadcrumbFields(system.Label.GP_Login_Exception_Bread, null));
    return breadcrumbs;
   } else {

    //Set Home to GP_Search for internal users
    if (GP_Utility.isInternalPortalUser() || GP_Utility.isDealerPortalUser()) {
     breadcrumbs.add(new breadcrumbFields(system.Label.GP_Search, 'GP_Search'));
    } else {
     breadcrumbs.add(new breadcrumbFields(system.Label.GP_HomeLink, 'GP_Home'));
    }

    if (contractId != null) {
     breadcrumbs.add(new breadcrumbFields(system.Label.GP_Lease_Loan_Contracts, 'GP_Contracts', true));
    }
    
    /*else if (cardNumber != null) {//rmeda ca changes starts. for adding commercial accounts to bread crumb fields.
                    breadcrumbs.add(new breadcrumbFields(system.Label.CP_CommercialAccount, 'GP_CA_List', true));
                    //when user clicks on Commercial accounts label in bread crumb gp_ca_list page will open and hasparent of breadcrumbfields class will set to true.
     }//rmeda ca changes ends.*/
     
     else if (subMenu != null && subMenu != '1') {
     breadcrumbs.add(new breadcrumbFields(system.Label.GP_Preferences, 'GP_Preferences?subMenu=1', true));
     
   /*  //rmeda ca changes. adding settings breadcrumb for CA accounts preferences.
     if(page=='GP_CA_AddBankInfo'||page=='GP_CA_EditBankInfo'){
                        breadcrumbs.add(new breadcrumbFields(system.Label.My_Bank_Info, 'GP_CA_BankInfo?subMenu=5', true));                             
        }
     //rmeda ca changes ends.*/
     
    } 
    /*//rmeda ca changes starts. added for commercial account verification bread crumb.
    else if ((page == 'GP_AddCCAN' || page == 'GP_CA_AddCA') && (GP_Properties__c.getInstance('Customer Site Profile').value__c != userinfo.getProfileId())) {
                    breadcrumbs.add(new breadcrumbFields(system.Label.Account_Registration, 'GP_AccountVerification', true));
        } //rmeda ca changes ends.*/
   
   }
   //Add remaining breadcrumbs
   page = page.toLowerCase();
   
   System.debug(nameMap+'page:' + page);
   String label = nameMap.get(page);
   System.debug('label:' + label);
   if (label == null) {
    label = page;
   }
   
   if (label.equalsIgnoreCase('Login')) {
    label = system.Label.GP_Login;
   }
   if (label.equalsIgnoreCase('Search')) {
    label = system.Label.GP_Search;
   }
   if (label.equalsIgnoreCase('Contact Us: Lease/Loan Contracts')) {
    label = system.Label.GP_Contact_Us_Lease_Loan_Contracts;
   }
   if (label.equalsIgnoreCase('Lease/Loan Contracts')) {
    label = system.Label.GP_Lease_Loan_Contracts;
   }
   if (label.equalsIgnoreCase('Forms')) {
    label = system.Label.GP_Forms;
   }
   if (label.equalsIgnoreCase('Preferences')) {
    label = system.Label.GP_Preferences;
   }
   if (label.equalsIgnoreCase('Change Address')) {
    label = system.Label.GP_Change_Address;
   }
   if (label.equalsIgnoreCase('Invoice Delivery Options')) {
    label = system.Label.GP_Invoice_Delivery_Options;
   }
   if (label.equalsIgnoreCase('My Bank Info')) {
    label = system.Label.My_Bank_Info;
   }
   if (label.equalsIgnoreCase('Add New Bank Account')) {
    label = system.Label.Add_New_Bank_Account;
   }
   if (label.equalsIgnoreCase('Contract Summary')) {
    label = system.Label.GP_Contract_Summary;
   }
   if (label.equalsIgnoreCase('Open Item Details')) {
    label = system.Label.GP_Open_Item_Details;
   } 
   if (label.equalsIgnoreCase('Make a Payment')) {
    label = system.Label.Make_A_Payment;
   }
   if (label.equalsIgnoreCase('Payment History')) {
    label = system.Label.GP_Payment_History;
   }
   if (label.equalsIgnoreCase('Lease/Loan Contract Verification')) {
    label = system.Label.GP_Account_Verification_Lease_Loan;
   }
   if (label.equalsIgnoreCase('Privacy Policy')) {
    label = system.Label.GP_PrivacyPolicy1;
   }
   if (label.equalsIgnoreCase('Account Maintenance')) {
    label = system.Label.GP_Account_Maintenance;
   }
   if (label.equalsIgnoreCase('User Account Lookup')) {
    label = system.Label.GP_User_Account_Lookup;
   }
   
    if(label.equalsIgnoreCase('Tax Information')){ // rmeda.
        label = system.Label.GP_TaxInformation;           
    }  //rmeda
         
      /*   if (label.equalsIgnoreCase('Invoices')) {
          label = system.Label.GP_Invoice;
        }
   
   if (label == null) {
    label = page;
   } */

   //For settings
   if (page.equalsIgnoreCase('GP_UserMaintenance') || page.equalsIgnoreCase('GP_InvoiceDeliveryOptions') || page.equalsIgnoreCase('GP_ChangeAddress')) 
   
    breadcrumbs.add(new breadcrumbFields(SYSTEM.Label.GP_Settings_and_Preferences, 'Settings', true));

   breadcrumbs.add(new breadcrumbFields(label, null, true));
   return breadcrumbs;
  }
  set {}
 }

 public class breadcrumbFields {
  public String label {
   get;
   set;
  }
  public String link {
   get;
   set;
  }
  public Boolean hasParent {
   get;
   set;
  }
  breadcrumbFields(String newLabel, String newLink) {
   label = newLabel;
   link = newLink;
   hasParent = false;
  }
  breadcrumbFields(String newLabel, String newLink, Boolean newHasParent) {
   label = newLabel;
   link = newLink;
   hasParent = newHasParent;
  }
 }


}