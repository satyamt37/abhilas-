public with sharing class GP_FormsController {
 public string listType {
  get;
  set;
 }
 public boolean isLLUser {
  get;
  set;
 }
 public boolean isCAUser {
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
 public string formLocale {
  get;
  set;
 }
 public String localeSelect {
  get;
  set;
 }
 public TA_Country__c settings;
 public boolean isMobileDetect {
  get;
  set;
 }
 public string baseURL {
  get;
  set;
 }

 public List < Attachment > formsToDispaly {
  get;
  set;
 }

 public List < SelectOption > locDocumentOpts {
  get {
   //string locale = GP_Utility.getLocale();
   locDocumentOpts = new List < SelectOption > ();

   settings = GP_Utility.getCountrySettings();

   if (GP_Utility.isInternalPortalUser()) {

    List < SelectOption > options = new List < SelectOption > ();
    Schema.DescribeFieldResult fieldResult = TA_Country__c.GP_Available_Language_Codes__c.getDescribe();
    List < Schema.PicklistEntry > ple = fieldResult.getPicklistValues();

    for (Schema.PicklistEntry f: ple) {
     System.debug('picklist label ' + GP_Utility.getLanguageStr(f.getLabel()));
     System.debug('picklist value ' + f.getLabel());
     options.add(new SelectOption(f.getLabel(), GP_Utility.getLanguageStr(f.getLabel())));
    }
    return options;
   } else {
    System.debug('settings:' + settings);
    System.debug('settings.GP_Available_Language_Codes__c:' + settings.GP_Available_Language_Codes__c);
    list < String > languages = settings.GP_Available_Language_Codes__c.split(';');
    for (String lang: languages) {
     locDocumentOpts.add(new SelectOption(lang, GP_Utility.getLanguageStr(lang)));
     System.debug('picklist language: ' + GP_Utility.getLanguageStr(lang));
    }
   }
   return locDocumentOpts;
  }
  set {}
 }


 public List < Attachment > attachments {
  get {
   string usersPortalLocale;
   Cookie identifyFormCookie = ApexPages.currentPage().getCookies().get('formLocaleCookie');
   if (identifyFormCookie != null) {
    usersPortalLocale = identifyFormCookie.getValue();
   } else {
    usersPortalLocale = UserInfo.getLocale();
   }
   System.debug('User Portal Country ' + GP_Utility.getUsersPortalCountry());
   list < Attachment > forms = [select a.id, a.Name, a.Description from Attachment a where a.ParentId in (select id from TA_Country__c where Country_Code__c = : GP_Utility.getUsersPortalCountry()) order by a.Name];
   System.debug('forms:' + forms);
   formsToDispaly = new list < Attachment > ();
   if (localeSelect != null) {
    for (Attachment att: forms) {
     if ((att.Name).containsIgnoreCase(usersPortalLocale)) {
      att.name = att.name.split('-')[0];
      System.debug('attachment = ' + att.name + 'attachment description = ' + att.description);
      //att.name = att.Description;
      formsToDispaly.add(att);
     }
    }
   }
   return formsToDispaly;
  }
  set;
 }


 public GP_FormsController() {
  isMobileDetect = GP_Utility.detectDevice();
  System.debug('localeSelect:' + localeSelect);
  localeSelect = UserInfo.getLocale();
  System.debug('localeSelect:' + localeSelect);
  if (System.URL.getSalesforceBaseUrl().getHost().contains('catfinancialna')) {
   baseURL = GP_Properties__c.getInstance('GP_BaseURL').Long_Value__c;
  } else {
   baseURL = '/';
  }
  system.debug('base URL = ' + baseURL);
 }

 public void determineUserType() {
  if (GP_Session_Data__c.getInstance().isLeaseLoanUser__c) {
   isLLUser = true;
   //isDealerUser = true;

  }
  if (localeSelect == null) {
   formLocale = GP_Utility.getLanguage(UserInfo.getLocale());
   localeSelect = GP_Utility.getLanguage(UserInfo.getLocale());
  } else {
   formLocale = localeSelect;
  }
  Cookie formLocaleCookie = new Cookie('formLocaleCookie', formLocale, null, -1, false);
  ApexPages.currentPage().setCookies(new Cookie[] {
   formLocaleCookie
  });
 }

}