public with sharing class GP_ContactUs_Controller {

 public Case SR = new Case();
 public Case getSR() {
  return SR;
 }
 public boolean confirmed {
  get;
  set;
 }
 string ccan;
 public String language {
  get;
  set;
 }
 public Contract_c__c contract {
  get;
  set;
 }
 public string lang {
  get;
  set;
 }
 public string pageLocale {
  get;
  set;
 }
 public boolean isEmailForm;
 public string tmpCountry {
  get;
  set;
 }
 public string country {
  get;
  set;
 }
 public TA_Country__c settings {
  get;
  set;
 }
 public boolean isMobileDetect {
  get;
  set;
 }
 public string telephoneNumber {
  get;
  set;
 }

 public GP_ContactUs_Controller() {
  telephoneNumber = GP_Utility.getSupportPhone();
  isMobileDetect = GP_Utility.detectDevice();
  settings = GP_Utility.getCountrySettings();

  country = GP_Utility.getCountryFromCookie();


  string currentPage = ApexPages.currentPage().getUrl();
  currentPage = currentPage.toLowerCase();

  pageLocale = GP_Utility.getLocale();
  string paraPurpose = ApexPages.currentPage().getParameters().get('purpose');
  system.debug ('purpose = ' + paraPurpose);
  if (paraPurpose != null && paraPurpose != ''){
    SR.Subject = paraPurpose;
  }

  if (UserInfo.getFirstName() != 'CustomerPortal' && (currentPage.contains('/apex/gp_contactus') || currentPage.contains('/apex/gp_cpf_contactus') || currentPage.contains('/gp_ca_contactus'))) {
   SR.SuppliedName = UserInfo.getFirstName() + ' ' + UserInfo.getLastName();
   if (GP_Utility.isCustomerPortalUser() || GP_Utility.isDealerPortalUser()) {
    Contact cont = [select email, phone, accountid from contact where id = : ([select contactId from User where id = : UserInfo.getUserId()].contactId)];
    Account acct = [select ccan__c, source__c, Customer_Classification__c from account where id = : cont.accountid];
    ccan = acct.ccan__c;
    country = GP_Utility.getUsersPortalCountry();
    SR.SuppliedEmail = cont.email;
    system.debug('AAAAAA: ' + cont.Phone);
    SR.SuppliedPhone = cont.Phone;
    system.debug('AAAAAA: ' + country);
   }
  }
 }

  public List < SelectOption > getPurpose() {
      
    List < SelectOption > options = new List < SelectOption > ();
    //String purposeList = [select GP_Contact_US_Purpose__c from TA_Country__c where country_Code__c = : GP_Utility.getUsersPortalCountry()].GP_Contact_US_Purpose__c;
    //TA_Country__c purposeCountry = [select Id from TA_Country__c where country_Code__c = : GP_Utility.getUsersPortalCountry()];
    String[] ple = settings.GP_Contact_US_Purpose__c.split(';');
    //String[] ple1 = purposeList.split(';');
    system.debug('country settings = ' + settings.id);
    system.debug('country settings = ' + settings);
    //system.debug('purposeList ID = ' + purposeCountry.Id);
    //system.debug('label list = ' + ple);
    system.debug('value list = ' + ple);
    Integer i = 0;
    for (i = 0; i < ple.size(); i++)
      options.add(new SelectOption(ple[i], ple[i]));
    return options;
  }

 public Pagereference contactUs() {
  isEmailForm = true;
  string cont;

  System.debug('QQQQQQQQQQ: ' + !GP_Utility.isCustomerPortalUser());
  System.debug('FFFFFFFFF: ' + !GP_Utility.isDealerPortalUser());
  if (!GP_Utility.isCustomerPortalUser() && !GP_Utility.isDealerPortalUser()) {
   ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.WARNING, System.Label.GP_Internal_user_Error));
   return null;
  }

  if (GP_Session_Data__c.getInstance().Last_Contract__c != null) {
   system.debug('last contract' + GP_Session_Data__c.getInstance().Last_Contract__c);
   cont = GP_Session_Data__c.getInstance().Last_Contract__c;
  }

  if (SR.Description == null || SR.Description.trim().length() == 0) {
   system.debug('#@In here: SR.Description');
   ApexPages.Message msg = new ApexPages.Message(ApexPages.Severity.ERROR, system.Label.GP_Description_Required);
   ApexPages.addMessage(msg);
   isEmailForm = false;
  }
  if (SR.SuppliedName == null || SR.SuppliedName.trim().length() == 0) {
   ApexPages.Message msg = new ApexPages.Message(ApexPages.Severity.ERROR, system.Label.GP_Name_Required);
   ApexPages.addMessage(msg);
   isEmailForm = false;
  }

  if (SR.SuppliedEmail == null || SR.SuppliedEmail.trim().length() == 0) {
   ApexPages.Message msg = new ApexPages.Message(ApexPages.Severity.ERROR, system.Label.GP_Email_is_required);
   ApexPages.addMessage(msg);
   isEmailForm = false;
  }


  if (!GP_Utility.validateEmail(SR.SuppliedEmail)) {
   ApexPages.Message msg = new ApexPages.Message(ApexPages.Severity.ERROR, system.Label.GP_Enter_Valid_Email_ID);
   ApexPages.addMessage(msg);
   isEmailForm = false;
  }
  if (SR.SuppliedPhone == null || SR.SuppliedPhone.trim().length() == 0) {
   ApexPages.Message msg = new ApexPages.Message(ApexPages.Severity.ERROR, system.Label.GP_Phone_Number_Required);
   ApexPages.addMessage(msg);
   isEmailForm = false;
  }

  if (isEmailForm == true) {
   GP_SiebelServiceRequest sSR = new GP_SiebelServiceRequest();

   sSR.contactSR(SR.SuppliedName, SR.SuppliedEmail, SR.SuppliedPhone, SR.Subject, SR.Description, country, ccan, cont);

   confirmed = true;
   //return Page.GP_CaseList;
   ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.CONFIRM, system.Label.GP_Request_sent_to_Customer_Service));
  }
  return ApexPages.currentpage();
 }

 public string supportPhone {
  get {
   return GP_Utility.getCountrySupportPhone(GP_Utility.getUsersPortalCountry());
  }
  set {}
 }
 public string DealerLocatorURL {
  get {
   return GP_Utility.getDealerLocatorLink(GP_Utility.getUsersPortalCountry());
  }
  set {}
 }
 public string getLiveChatDeployment() {
  return '572F0000000CaRW123';
  //return [SELECT id FROM LiveChatDeployment where developername = 'Customer_Portal'].id;
 }

 public string getBaseDomain() {
  return System.URL.getSalesforceBaseUrl().getHost();
 }

 public string buttonid {
  get {

   //System.debug('SOMES:'+GP_Utility.getChatButtonID(GP_Utility.getCountrySettings().GP_Chat_Buttons__c,UserInfo.getLocale(),';'));
   if (GP_Utility.getCountrySettings().GP_Chat_Buttons__c != null)
    return GP_Utility.getChatButtonID(GP_Utility.getCountrySettings().GP_Chat_Buttons__c, UserInfo.getLocale(), ';');
   else
    return '';
  }
  set {}
 }




}