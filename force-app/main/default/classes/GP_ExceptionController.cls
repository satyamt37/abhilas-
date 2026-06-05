public with sharing class GP_ExceptionController {

 public boolean isDealerActive { get; set; } 

 public string emailUs {
  get;
  set;
 }
 public string referer {
  get;
  set;
 }
 public boolean noEmail {
  get;
  set;
 }
 public string currentPage;
 public string user_locale {
  get;
  set;
 }
 public string reg_url {
  get;
  set;
 }
 
 public string regdealer_url {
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

 public GP_ExceptionController() {
   isMobileDetect = GP_Utility.detectDevice();
   user_locale = GP_Utility.getLocale();
   boolean isContract;
   boolean isComAcct;
   isDealerActive =  [select id,Enable_Dealer_Access__c from TA_Country__c where Country_Code__c = : GP_Utility.getCountryFromCookie()].Enable_Dealer_Access__c;

   Cookie identifyCookie = ApexPages.currentPage().getCookies().get('localeCookie');
   if (identifyCookie != null) {
    String localeCookie = identifyCookie.getValue();
    System.debug('localeCookie:' + localeCookie);

    String langcode = GP_Utility.getLangCode(localeCookie);
    System.debug('langcode:' + langcode);
    String countrycode = GP_Utility.getCountryCode(localeCookie);
    System.debug('countrycode:' + countrycode);

    GP_Properties__c NAurl = GP_Properties__c.getValues('Global_Registeration_URL');
    regdealer_url = NAurl.Long_Value__c + '&lan=' + langcode + '&country=' + countrycode +'&dealerFlow=true';
    
  system.debug( 'regdealer_url = ' + regdealer_url );
  
   if (langcode.equalsIgnoreCase('en_US')) {
     reg_url = GP_Properties__c.getInstance('Global_Registeration_URL').Long_Value__c + '&lan=' + langcode + '&country=' + countrycode +'&dealerFlow=true';
    } else {
     reg_url = GP_Properties__c.getInstance('Global_Registeration_URL').Long_Value__c + '&lan=' + langcode + '&country=' + countrycode;
    }

   } else {

    reg_url = Admin_Setting__c.getInstance('Global_Registeration_URL').text_value__c + '&dealerFlow=true';
   }
   
   System.debug('reg_url:' + reg_url);
   
   
    
   
   
   
   
   if (ApexPages.currentPage().getHeaders().get('Referer') != null) {
    referer = ApexPages.currentPage().getHeaders().get('Referer');
   } else {
    referer = 'GP_ContactUs';
   }

   currentPage = ApexPages.CurrentPage().getUrl();
   currentPage = currentPage.toLowerCase();


   system.debug('Current page is: ' + currentPage);
   system.debug('Refer is: ' + referer);


   if (ApexPages.CurrentPage().getParameters().get('contractId') != null) {
    isContract = true;
   }

   if (ApexPages.CurrentPage().getParameters().get('cardNumber') != null) {
    isComAcct = true;
   }

   if (isComAcct == true || referer.contains('BankInfo') || referer.contains('CA_Invoice')) {
    emailUs = 'CA';
   } else {
    emailUs = 'CP';
   } {

    telephoneNumber = GP_Utility.getCountrySupportPhone(GP_Utility.getUsersPortalCountry());
   }
  }
  /*
  public string supportPhone{
      get{
          return GP_Utility.getCountrySupportPhone(GP_Utility.getUsersPortalCountry());
      }
      set{}
  }
  */
 public pageReference sendBack() {
  sendEmail();
  system.debug('Refer to: ' + referer);
  PageReference pageRef = new PageReference(referer);
  return pageRef;
 }

 public pageReference sendContactLL() {
  sendEmail();
  system.debug('Send to LL Contact');
  return Page.GP_ContactUs;
 }

 public void sendEmail() {
  string env = AdminUtility.getEnvironmentByCustomSetting();
  system.debug('Refer to: ' + referer);
  Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
  String[] toAddresses = new String[] {
   'brbeaird@gmail.com'
  };
  mail.setToAddresses(toAddresses);
  mail.setSenderDisplayName('Cat Financial Portal - ' + env);
  mail.setSubject('Oh no! Portal Exception!');
  string body = 'There was a problem: <br/>' +
   'Username: ' + userinfo.getUserName() + ' <br/>' +
   'Name: ' + userinfo.getFirstName() + ' ' + userinfo.getLastName() + ' <br/>' +
   'Referred page: ' + referer + '<br/>' +
   'Current page: ' + ApexPages.CurrentPage().getUrl();
  mail.setHtmlBody(body);

  //Only send e-mail if switch is toggled
  if (GP_Properties__c.getInstance('Send Exception Emails').checkbox_value__c == true) {
   Messaging.sendEmail(new Messaging.SingleEmailMessage[] {
    mail
   });
  }

 }



}