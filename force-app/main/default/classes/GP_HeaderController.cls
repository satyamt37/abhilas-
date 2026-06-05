public with sharing class GP_HeaderController {

 public String getClass() {
  return null;
 }


 public String label {
  get;
  set;
 }

 public String language {
  get;
  set;
 }
 private string baseURL = '/servlet/servlet.FileDownload?file=';
 public string localeStartURL = 'https://www.catfinancial.com/';
 public string localeEndURL = '/legal-notices.html#dataprivacy';
 public string pageLocale {
  get;
  set;
 }
 public string url {
  get;
  set;
 }
  public string localeSelect {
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
 public string bannerURLlink {
  get;
  set;
 }
 public class banner {
  public String image {
   get;
   set;
  }
  public string style {
   get;
   set;
  }
  public string domId {
   get;
   set;
  }
  public string name {
   get;
   set;
  }


 }

 public GP_HeaderController() {
  pageLocale = GP_Utility.getLocale();

  //Added since Dutch Language Code for Netherlands in Cat Financial Site is de_DE
  if (pageLocale == 'nl_NL')
   pageLocale = 'en_GB';
  if (pageLocale == 'en_NL')
   pageLocale = 'en_GB';
  if (pageLocale == 'en_OM')
   pageLocale = 'en_AE';
  if (pageLocale == 'en_IE')
   pageLocale = 'en_GB';

  settings = GP_Utility.getCountrySettings();

  country = GP_Utility.getCountryFromCookie();

  url = localeStartURL + pageLocale + localeEndURL;
 language = GP_Utility.getLocale();
  localeSelect = language;
  
  if(!Test.isRunningTest() && GP_Utility.isInternalPortalUser() && !GP_Utility.detectDevice()){
         language = GP_Utility.getInternalUsrLang();          
        } 
 }


 public list < banner > getBanners() {

  System.debug('Locale:' + GP_Utility.getLocale());
  String countryCode;
  String langCode;

  langCode = ((GP_Utility.getLocale().contains('_')) ? GP_Utility.getLocale().split('_')[0] : GP_Utility.getLocale());

  System.debug('langCode :' + langCode);

  if (UserInfo.getUserType().equalsIgnoreCase('guest')) {
   countryCode = GP_Utility.getCountryCode(GP_Utility.getLocale());
  } else {
   countryCode = GP_Utility.getUsersPortalCountry();
  }
  System.debug('countryCode:' + countryCode);
  String bannerImageLinks = '';
  list < GP_CountrySettings__c > vals = GP_CountrySettings__c.getall().values();

  for (GP_CountrySettings__c con: vals) {
   if (con.GP_Country_Code__c.equalsIgnoreCase(countryCode)) {
    if (langCode.equalsIgnorecase('en')) {
     bannerImageLinks = con.GP_Banners1__c;
     bannerURLlink = con.GP_BannersLink1__c;
    } else {
     bannerImageLinks = con.GP_Banners2__c;
     bannerURLlink = con.GP_BannersLink2__c;

    }
   }
  }
  if (bannerImageLinks != null) {
   list < String > imageLinks = bannerImageLinks.split(';');

   System.debug('bannerImages:' + imageLinks);
   list < banner > banners = new list < banner > ();
   if (imageLinks.size() > 0) {
    banner firstBanner = new banner();
    firstBanner.image = imageLinks[0];
    firstBanner.style = '';
    firstBanner.domId = 'firstBanner';
    firstBanner.name = '1';
    banners.add(firstBanner);
    imageLinks.remove(0);
    system.debug('#Banners ' + banners);


    integer i = 2;
    for (String image: imageLinks) {
     banner bann = new banner();
     bann.image = image;
     bann.name = String.valueOf(i);
     bann.style = 'display: none;';
     bann.domId = 'hiddenBanner' + i;
     banners.add(bann);

     i++;
    }
    system.debug('#Banners ' + banners);
   }
   return banners;
  }
  return new list < banner > ();
 }


 public string PrivacyLinkURL {
  get {
   return GP_Utility.getprivacyPolicyLink(GP_Utility.getUsersPortalCountry());
  }
  set {}
 }
}