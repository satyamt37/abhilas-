public with sharing class GP_PrivacyController {
 public boolean bPrivacyUS {
  get;
  set;
 }
 public boolean bPrivacyCA_en {
  get;
  set;
 }
 public boolean bPrivacyCA_fr {
  get;
  set;
 }
 public boolean isMobileDetect {
  get;
  set;
 }
 public string localeSelect {
  get;
  set;
 }
 public string pageLocale {
  get;
  set;
 }
 public string language {
  get;
  set;
 }
 public string url {
  get;
  set;
 }
 public string localeStartURL = 'https://www.catfinancial.com/';
 public string localeEndURL = '/legal-notices.html#dataprivacy';
 public string country {
  get;
  set;
 }

 public GP_PrivacyController() {
  isMobileDetect = GP_Utility.detectDevice();
  language = GP_Utility.getLocale();
  url = localeStartURL + GP_Utility.getLocale() + localeEndURL;
  country = GP_Utility.getCountryFromCookie();
 }

 public PageReference loginCustomerNew() {

  PageReference pageRef;
  System.debug('COOKIE:' + GP_utility.getLocale());
  Cookie identifyCookie = ApexPages.currentPage().getCookies().get('localeCookie');
  if (identifyCookie != null) {
   String localeCookie = identifyCookie.getValue();
   System.debug('localeCookie:' + localeCookie);

   String langcode = GP_Utility.getLangCode(localeCookie);
   System.debug('langcode:' + langcode);
   String countrycode = GP_Utility.getCountryCode(localeCookie);
   // String countrycode1 = GP_Utility.getCountryCode1();

   System.debug('countrycode:' + countrycode);

   if (langcode.equalsIgnoreCase('en_US')) {
    pageRef = new PageReference(GP_Properties__c.getInstance('Global_Registeration_URL').Long_Value__c + '&lan=en_US&country=' + countrycode);
   } else {
    
    pageRef = new PageReference(GP_Properties__c.getInstance('Global_Registeration_URL').Long_Value__c + '&lan=' + langcode + '&country=' + countrycode);
   }
   System.debug('pageRef1:' + pageRef);
  }
  System.debug('pageRef Final:' + pageRef);
  return pageRef;
 }

 public PageReference storeLocaleCookie() {
  PageReference pageRef = ApexPages.currentPage();
  if (localeSelect != null) {
   Cookie localeCookie = new Cookie('localeCookie', localeSelect, null, 1999990000, false);
   ApexPages.currentPage().setCookies(new Cookie[] {
    localeCookie
   });
   system.debug('#@#The Current Page: ' + ApexPages.currentPage());

   language = localeSelect;
   //displayNeedAssist = true;

   GP_HeaderController cpHeader = new GP_HeaderController();
   cpHeader.getBanners();

  }
  return pageRef;
 }
}