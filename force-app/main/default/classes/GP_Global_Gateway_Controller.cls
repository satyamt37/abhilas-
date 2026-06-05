global class GP_Global_Gateway_Controller {



 public boolean isMobileDetect {
  get;
  set;
 }
 public list < vGlobalGateway > asianList {
  get;
  set;
 }
  public list < vGlobalGateway > NAList {
  get;
  set;
 }
    public list < vGlobalGateway > NA1List { 
   get;
  set;
 }
   
   public list < vGlobalGateway > CAList {
  get;
  set;
 }
 public list < vGlobalGateway > australianlist {
  get;
  set;
 }
 public list < vGlobalGateway > europeanList {
  get;
  set;
 }
 public list < vGlobalGateway > northAmericanList {
  get;
  set;
 }
 public list < vGlobalGateway > southAmericanList {
  get;
  set;
 }
 public list < vGlobalGateway > centralAmericanList {
  get;
  set;
 }
 public string pageLocale {
  get;
  set;
 }
 public string region {
  get;
  set;
 }
 
 public string NARedirectionURL {
  get;
  set;
 }

 public GP_Global_Gateway_Controller() {

  string currentPage = ApexPages.currentPage().getUrl();
  currentPage = currentPage.toLowerCase();
  pageLocale = GP_Utility.getLocale();
  isMobileDetect = GP_Utility.detectDevice();
   GP_Properties__c NAurl = GP_Properties__c.getValues('GP_NARedirectionURL');
              NARedirectionURL = NAurl.Long_Value__c;

  system.debug( 'NARedirectionURL = ' + NARedirectionURL );

 }
 
 
   /* public void NARedirectionURL() {
                  GP_Properties__c NAurl = GP_Properties__c.getValues('GP_NARedirectionURL');
              NARedirectionURL = NAurl.Long_Value__c;

  system.debug( 'NARedirectionURL = ' + NARedirectionURL );

    }*/

 public PageReference checkForCookie() {

  Cookie identifyCookie = ApexPages.currentPage().getCookies().get('localeCookie');
  string redirect = ApexPages.currentPage().getParameters().get('redirect');
  system.debug(identifyCookie + 'redirect = ' + redirect);
  if (identifyCookie != null && redirect != 'false') {
   return Page.GP_Login;
  } else {
   system.debug('else##########');
   loadGlobalGatewayInfo();
   return null;
  }
 }

 public void loadGlobalGatewayInfo() {
  if (region == null) {
   region = 'All';
  }
  list < GP_CountrySettings__c > vals = GP_CountrySettings__c.getall().values();
  vals.sort();
  system.debug('GP Country Settings: ' + vals);

  asianList = new list < vGlobalGateway > ();
  NAList = new list < vGlobalGateway > (); //1926
  CAList = new list < vGlobalGateway > (); //1926
    NA1List = new list < vGlobalGateway > ();   
  australianlist = new list < vGlobalGateway > ();
  europeanList = new list < vGlobalGateway > ();
  northAmericanList = new list < vGlobalGateway > ();
  southAmericanList = new list < vGlobalGateway > ();
  centralAmericanList = new list < vGlobalGateway > ();
  for (GP_CountrySettings__c con: vals) {
   //if(region != null && region != 'All')
   //{
   if (con.GP_Region__c.contains('Asia')) {
    asianList.add(new vGlobalGateway(con.Name, con.GP_Available_languages__c, con.GP_Region__c, con.Native_Country_Name__c));
   }
   if (con.GP_Region__c.contains('USA')) {
    NAList.add(new vGlobalGateway(con.Name, con.GP_Available_languages__c, con.GP_Region__c, con.Native_Country_Name__c));
   }
    if (con.GP_Region__c.contains('Canada')) {
    CAList.add(new vGlobalGateway(con.Name, con.GP_Available_languages__c, con.GP_Region__c, con.Native_Country_Name__c));
   }
   if (con.GP_Region__c.contains('Australia')) {
    australianlist .add(new vGlobalGateway(con.Name, con.GP_Available_languages__c, con.GP_Region__c, con.Native_Country_Name__c));
   }
   if (con.GP_Region__c.contains('North America')) {
    NA1List.add(new vGlobalGateway(con.Name, con.GP_Available_languages__c, con.GP_Region__c, con.Native_Country_Name__c));
   }
   
   if (con.GP_Region__c.contains('Europe')) {
    europeanList.add(new vGlobalGateway(con.Name, con.GP_Available_languages__c, con.GP_Region__c, con.Native_Country_Name__c));
   }
   if (con.GP_Region__c.contains('North America')) {
    northAmericanList.add(new vGlobalGateway(con.Name, con.GP_Available_languages__c, con.GP_Region__c, con.Native_Country_Name__c));
   }
   if (con.GP_Region__c.contains('South America')) {
    southAmericanList.add(new vGlobalGateway(con.Name, con.GP_Available_languages__c, con.GP_Region__c, con.Native_Country_Name__c));
   }
   if (con.GP_Region__c.contains('Central America & Caribbean')) {
    centralAmericanList.add(new vGlobalGateway(con.Name, con.GP_Available_languages__c, con.GP_Region__c, con.Native_Country_Name__c));
   }
   
  }

  // globalList.sort();

 }

 
 public class vGlobalGateway implements Comparable {
  public String region {
   get;
   set;
  }
  public String NativeCountryName {
   get;
   set;
  }
  public String countryName {
   get;
   set;
  }
  public String languageName1 {
   get;
   set;
  }
  public String languageName2 {
   get;
   set;
  }
  public String languageCode1 {
   get;
   set;
  }
  public String languageCode2 {
   get;
   set;
  }


  private vGlobalGateway(String cName, String cLanguage, String cRegion, string cNativeCountryName) {
   region = cRegion;
   countryName = cName;
   NativeCountryName = cNativeCountryName;
   languageName1 = (cLanguage != null && cLanguage.contains(';')) ? (GP_Utility.getEndonym(cLanguage.split(';')[0])) : (cLanguage != null ? GP_Utility.getEndonym(cLanguage) : 'NA');
   languageCode1 = (cLanguage != null && cLanguage.contains(';')) ? (cLanguage.split(';')[0]) : (cLanguage != null ? cLanguage : 'NA');

   languageName2 = (cLanguage != null && cLanguage.contains(';')) ? (GP_Utility.getEndonym(cLanguage.split(';')[1])) : 'No';
   languageCode2 = (cLanguage != null && cLanguage.contains(';')) ? (cLanguage.split(';')[1]) : 'No';
  }

  // Implement the compareTo() method

  public Integer compareTo(Object compareTo) {

   vGlobalGateway compareVal = (vGlobalGateway) compareTo;

   if (region == compareVal.region) return 0;

   if (region > compareVal.region) return 1;

   return -1;

  }

 }
}