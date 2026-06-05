public with sharing class GP_InvoiceDeliveryOptionsController {

 public string selectedAccount {
  get;
  set;
 }
 public string email {
  get;
  set;
 }
 public string emailConfirm {
  get;
  set;
 }
 public string choice {
  get;
  set;
 }
 public string sameOrDifferent {
  get;
  set;
 }
 public Boolean showInvoiceDeliveryForm {
  get;
  set;
 }
 public Boolean showInvoice {
  get;
  set;
 }

 public TA_Country__c settings {
  get;
  set;
 }
 public String user_locale {
  get;
  set;
 }



 public boolean confirmed {
  get;
  set;
 }
 list < string > accountList = new list < string > ();
 List < SelectOption > options = new List < SelectOption > ();

 public list < Account > accts {
  get;
  set;
 }
 public List < GP_InvoiceDeliveryOptionsController.InvoiceDeliveryOption > originalOptions {
  get;
  set;
 }

 public boolean isMobileDetect {
  get;
  set;
 }

	public GP_InvoiceDeliveryOptionsController() {

		isMobileDetect = GP_Utility.detectDevice();
		system.debug('mobile detect = ' + isMobileDetect);
		loadAccounts();
		//  loadOriginalOptions();
		setInitialValues();
		settings = GP_Utility.getCountrySettings();
		system.debug('show invoice delivery form = ' + settings.GP_is_InvoiceDeliveryPhysicalFormRequire__c);
		if (settings.GP_is_InvoiceDeliveryPhysicalFormRequire__c) {
			showInvoiceDeliveryForm = true;
			user_locale = GP_Utility.getLocale();
		} else {
			showInvoice = true;
			user_locale = GP_Utility.getLocale();
		}
	}

 public void setInitialValues() {
  if (originalOptions != null && originalOptions.size() > 0) {
   System.debug('I am in setInitialValues');
   GP_InvoiceDeliveryOptionsController.InvoiceDeliveryOption firstOption = originalOptions.get(0);
   email = firstOption.emailAddress;
   choice = firstOption.deliveryFlag;
  }
 }

 
 public List < SelectOption > getAccounts() {
  if (options.size() == 0) {
   options = new List < SelectOption > ();
   for (Account acct: accts) {
    string siebelCcan = acct.ccan__c;
    if (acct.source__c == 'FCC') {
     siebelCcan = 'CS' + siebelCcan;
    }
    system.debug('Add account: ' + siebelCcan + ' ' + acct.Name);
    accountList.add(siebelCcan + ' ' + acct.Name.left(40));
    options.add(new SelectOption(siebelCcan, acct.Name + ' (' + acct.ccan__c + ')'));
   }
  }
  return options;
 }

 public string InvoiceDeliveryFormLinkURL {
  get {
   return GP_Utility.getInvoiceDeliveryFormLink(GP_Utility.getUsersPortalCountry());
  }
  set {}
 }
 public void loadAccounts() {
  //For Internal users, just grab the currently searched Account
  if (GP_Utility.isInternalPortalUser() && GP_Session_Data__c.getInstance().text_value__c != null) {
   accts = [select name, ccan__c, source__c from account where id = : GP_Session_Data__c.getInstance().text_value__c];
  } else {
   accts = [select name, ccan__c, source__c from account where recordtypeid != : AdminUtility.getAccountRecordTypeId('Commercial_Account_Type')
    and ccan__c != null limit 5
   ];
  }
 }

 private List < String > getListOfCCANS() {
   list < string > keys = new list < string > ();
   for (Account a: accts) {
    keys.add(a.ccan__c);
   }
   return keys;
  }
  
 public String getLongNameForOption(String shortName) {
  if (shortName == null) {
   return null;
  } else if (shortName == 'B') {
   return 'Both';
  } else if (shortName == 'P') {
   return 'Paper';
  } else if (shortName == 'E') {
   return 'Email';
  } else if (shortName == 'N') {
   return 'None';
  }
  return null;
 }

 public void resetForm() {
  setInitialValues();
  emailConfirm = null;
  email = null;
  selectedAccount = null;
  sameOrDifferent = null;
  choice = null;
 }

 public PageReference saveInvoiceDeliveryOptions() {
  if ((email != emailConfirm && choice != 'Paper') || ((choice != 'Paper') && (!(GP_Utility.validateEmail(email) && GP_Utility.validateEmail(emailConfirm))))) {
   if (email != emailConfirm) {
    ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR, system.Label.Email_addresses_do_not_match));
   }
   if (!(GP_Utility.validateEmail(email) && GP_Utility.validateEmail(emailConfirm))) {
    ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR, system.Label.GP_Enter_Valid_Email_ID));
   }
  } else {
   list < string > accountNumbers = new list < string > ();

   if (sameOrDifferent == 'Same') {
    accountNumbers = accountList;
   } else {
    accountNumbers.add(selectedAccount);
   }
   GP_SiebelServiceRequest siebelService = new GP_SiebelServiceRequest();
   siebelService.invoiceDeliverySR(accountNumbers, '', choice, email, GP_Utility.getCountryBySource(accts[0].source__c, null));
   ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.CONFIRM, system.Label.GP_Invoice_delivery_option_saved));
   confirmed = true;
  }

  return null;
 }

 public class InvoiceDeliveryOption {
  public String CCAN {
   get;
   set;
  }
  public String deliveryFlag {
   get;
   set;
  }
  public String emailAddress {
   get;
   set;
  }
 }
}