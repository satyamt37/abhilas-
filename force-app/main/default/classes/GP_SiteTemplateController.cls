public with sharing class GP_SiteTemplateController {
 public string contractId {
  get;
  set;
 }
 public string language {
  get;
  set;
 }
 public string country {
  get;
  set;
 }
 public boolean displayNeedAssist {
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
 public boolean displayChgLang {
  get;
  set;
 }
 public string localeSelect {
  get;
  set;
 }
 public PageReference addCCANPage {
  get;
  set;
 }
 public string lang {
  get;
  set;
 }
 public TA_Country__c settings {
  get;
  set;
 }
 public string tmpCountry {
  get;
  set;
 }
 public boolean dealerHeader {
  get;
  set;
 }
 public GP_MenuController.menuField[] main_menu_items {
  get;
  set;
 }
 public string telephoneNumber {
  get;
  set;
 }
 public string referrer {
  get;
  set;
 }
 public boolean addAccounts {
  get;
  set;
 }
 public boolean invDeliveryOptions {
  get;
  set;
 }
 public string buttonid {
  get;
  set;
 }

 public boolean isSandbox {
  get {
   return [SELECT Id, IsSandbox FROM Organization LIMIT 1].IsSandbox;
  }
  set {}
 }

 public string getLiveChatDeployment() {
  String livechatDepId = [SELECT id FROM LiveChatDeployment where developername = 'Customer_Portal'].id;
  System.debug(livechatDepId);
  return livechatDepId;
 }

 public boolean isGuestUser {
  get {
   isGuestUser = false;
   if (userinfo.getUserType() == 'Guest') isGuestUser = true;
   return isGuestUser;
  }
  set {}
 }

 public GP_SiteTemplateController(GP_LoginController controller) {
  language = GP_Utility.getLocale();
  localeSelect = language;

  referrer = apexpages.currentPage().getheaders().get('Referer');

 }

 public GP_SiteTemplateController(GP_Global_Gateway_Controller controller) {
  language = GP_Utility.getLocale();
  localeSelect = language;
  referrer = apexpages.currentPage().getheaders().get('Referer');
 }

 public GP_SiteTemplateController() {
  settings = GP_Utility.getCountrySettings();
  country = GP_Utility.getCountryFromCookie();
  telephoneNumber = GP_Utility.getSupportPhone();
  if (!isGuestUser) {
   TA_Country__c countrydetails = GP_Utility.getCountrySettings();
   addAccounts = countrydetails.Add_Accounts__c;
   invDeliveryOptions = countrydetails.GP_InvoiceDelivery__c;
  }

  GP_MenuController cp = new GP_MenuController();
  main_menu_items = cp.main_menu_items;
  buttonid = cp.buttonid;

  if (GP_Utility.isDealerPortalUser()) {
   dealerHeader = true;
  }
  system.debug('Is it Dealer User? = ' + GP_Utility.isDealerPortalUser());      
  system.debug('Dealer Header = ' + dealerHeader);
  if (GP_Utility.isCustomerPortalUser() && (!(UserInfo.getUserType().equalsIgnoreCase('Guest')))) {
   System.debug('I m in');
  }

  language = GP_Utility.getLocale();
  if(!Test.isRunningTest() && GP_Utility.isInternalPortalUser() && !GP_Utility.detectDevice()){
         language = GP_Utility.getInternalUsrLang();          
        }  
  localeSelect = language;
  referrer = apexpages.currentPage().getheaders().get('Referer');

  /*Check Browser Language & Locale Cookie to determine whether or not to display
    Need Assistance Box.*/
  Cookie identifyCookie = ApexPages.currentPage().getCookies().get('localeCookie');
  string sBrowserLanguage = ApexPages.currentPage().getHeaders().get('Accept-Language');
  if (sBrowserLanguage == null) {
   sBrowserLanguage = '';
  }


  string currentPage = ApexPages.CurrentPage().getUrl();
  currentPage = currentPage.toLowerCase();

  displayChgLang = true;
  if (GP_Utility.isInternalPortalUser() || GP_Utility.isDealerPortalUser()) {
   if (ApexPages.CurrentPage().getUrl().contains('GP_Forms')) {
    displayChgLang = false;
   } else if (currentPage.contains('/apex/gp_usermaintenance') || currentPage.contains('/apex/gp_preferences') || currentPage.contains('/apex/gp_invoicedeliveryoptions') || currentPage.contains('/apex/gp_changeaddress')) {
    displayChgLang = false;
   }
  } else if (GP_Utility.isCustomerPortalUser()) {
   if (currentPage.containsIgnoreCase('GP_LoginException'))
    displayChgLang = true;
   else
    displayChgLang = false;
  } else {
   displayChgLang = true;
  }


  displayNeedAssist = true;
  system.debug('Browser Language: ' + sBrowserLanguage);

  string param = ApexPages.CurrentPage().getParameters().get('contractId');


  if (GP_Utility.isLeaseLoanPage()) {
   system.debug('Template: Lease/Loan page detected');
   if (String.isNotBlank(param)) {

    integer contCount = [select count() from Contract_c__c where id = : param];
    if (contCount > 0) {
     contractId = param;
    } else {
     contractId = GP_Utility.getFallBackContract();
    }
   } else {
    contractId = GP_Utility.getFallBackContract();
   }
   system.debug('Template: Contract ID is: ' + contractId);
  }

 }


 public void storeLocaleCookie() {
  displayNeedAssist = false;
  if (localeSelect != null) {
   Cookie localeCookie = new Cookie('localeCookie', localeSelect, null, 1999990000, false);
   ApexPages.currentPage().setCookies(new Cookie[] {
    localeCookie
   });

   language = localeSelect;
   displayNeedAssist = true;

   system.debug('Locale is set ' + localeSelect);

   GP_HeaderController cpHeader = new GP_HeaderController();
   cpHeader.getBanners();


  }
 }

 public pageReference storeGlobalGatewayLocaleCookie() {
  PageReference pageref = page.GP_Login;
  if (referrer != null) {
   pageref = new PageReference(referrer);
  }

  displayNeedAssist = false;
  system.debug('locale select = ' + localeSelect);
  if (localeSelect != null) {
   Cookie localeCookie = new Cookie('localeCookie', localeSelect, null, 1999990000, false);
   ApexPages.currentPage().setCookies(new Cookie[] {
    localeCookie
   });

   language = localeSelect;
   displayNeedAssist = true;

   system.debug('Global Locale is set ' + localeSelect);

   GP_HeaderController cpHeader = new GP_HeaderController();
   cpHeader.getBanners();
   return pageref;

  }

  return pageref;
 }

//kjhb 5/29/2018  ALM2254 added new method
    public pageReference storeNorthAmericaInfoLeaseGatewayLocaleCookie() {
        GP_Properties__c NAurl = GP_Properties__c.getValues('GP_NARedirectionURL');//kjhb need to change in sanboxes to point to North America Portal Sandbox site
        string NARedirectionURL;
        NARedirectionURL = NAurl.Long_Value__c;
        system.debug( 'NARedirectionURL = ' + NARedirectionURL );
        PageReference pageref = new PageReference(NARedirectionURL);     
        pageRef.setRedirect(true);
        

        //kjhb setting cookie to be read by cp_login using to control language displayed after redirect from global gateway
        displayNeedAssist = false;
        system.debug('locale select = ' + localeSelect);
        if (localeSelect != null) {
            Cookie localeCookie = new Cookie('localeCookie', localeSelect, null, 1999990000, false);
            ApexPages.currentPage().setCookies(new Cookie[] {
                localeCookie
                    });
            
            language = localeSelect;
            displayNeedAssist = true;
            
            system.debug('North America Infolease Global Locale is set ' + localeSelect);

            return pageref;
            
        }
        
        return pageref;
    }    
//////////////////////////////////    
    
    
 public string supportPhone {
  get {
   system.debug('#@Lang_LL: ' + language);
   System.debug('***language:' + language);
   tmpCountry = language.substring(3, 5);

   if (tmpCountry.equalsIgnoreCase('mx')) {
    tmpCountry = 'US';
   }

   lang = GP_Utility.getCountry();
   if (lang.equalsIgnoreCase('mx')) {
    lang = 'US';
   }

   if (tmpCountry.equalsIgnoreCase(lang)) {
    if (lang != null) {
     supportPhone = GP_Utility.getCountrySupportPhone(lang);
     return supportPhone;
    } else {
     supportPhone = '1-800-651-0567';
     return supportPhone;
    }
   } else {
    if (tmpCountry != null) {
     supportPhone = GP_Utility.getCountrySupportPhone(tmpCountry);
     return supportPhone;
    } else {
     supportPhone = '1-800-651-0567';
     return supportPhone;
    }
   }
  }
  set {}
 }


}