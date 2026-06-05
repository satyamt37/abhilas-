public with sharing class GP_OffSystemInvoicecontroller extends GP_ContractController  {

    public PageReference loadContactInfo() {
        return null;
    }
  public boolean isMobileDetect {
    get;
    set;
 }
 //Aded by DP
 public String renderAs { 
   get; 
   set; 
 }
  public contract_c__c contDetails {
    get;
    set;
  }
 
 public String ContractNum{
  get;
  set;
 }   
 public SB_Utility toolkit = new SB_Utility();  //DP
 public String linkToDoc {get;set;}
 Public boolean displayInvoiceImage{get;set;} 
     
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

 public GP_OffSystemInvoicecontroller (GP_LoginController controller) {
  language = GP_Utility.getLocale();
  localeSelect = language;

  referrer = apexpages.currentPage().getheaders().get('Referer');

 }

 public GP_OffSystemInvoicecontroller (GP_Global_Gateway_Controller controller) {
  language = GP_Utility.getLocale();
  localeSelect = language;
  referrer = apexpages.currentPage().getheaders().get('Referer');
 }

 public GP_OffSystemInvoicecontroller () {
  //Added by DP
  renderAs = ApexPages.currentPage().getParameters().get('renderAs');
  displayInvoiceImage = false;
  isMobileDetect = GP_Utility.detectDevice();
  
     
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
  if (GP_Utility.isCustomerPortalUser() && (!(UserInfo.getUserType().equalsIgnoreCase('Guest')))) {
   System.debug('I m in');
  }

  language = GP_Utility.getLocale();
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
  //Added by DP
  if(param != null){
       Contract_c__c vContract = [select id,Name from Contract_c__c  where id=:param ];
       ContractNum = vContract.Name;
   }system.debug('param@@@ ' + param);
   
   if (param != null) {
      //contDetails = Database.query('select id,Account__r.Name,source__c, Branch_Code__c, branch__c, name,Country_Code__c, currencyisocode, Active_Assets__c from contract_c__c where id = \'' + param + '\'');
      contDetails = [select id,Account__r.Name,source__c, Branch_Code__c, branch__c, name,Country_Code__c, currencyisocode, Active_Assets__c from contract_c__c where id = :param]; // SOQL Injection - SM
       System.debug('contract :' + contract);
   }
  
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
  //printPDF();
  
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
  PageReference pageref ;//= page.GP_Login;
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
 //Added by DP
    public Blob printPDF() {
        renderAs = 'PDF';
       // PageReference result = ApexPages.currentPage();
        //result.getParameters().put('renderAs', 'PDF');
        
          GP_AccountexpressCatCom.getInvoiceImageSOAP  request = new GP_AccountexpressCatCom.getInvoiceImageSOAP();
        //request.contractNumber = new list<string> {'FPS33267'};
       string endpoint_x = 'callout:GISDataPower_FPDMiddleware_Brazil_Invoice';
        //GP_AccountexpressCatCom.getInvoiceImageSOAP response = request.getInvoiceImage('FPS33267','pt_BR','BRL');
        system.debug('ContractNum@@@'+ ContractNum);
        string response = request.getInvoiceImage(ContractNum ,'pt_BR','BRL');                   
        
        system.debug('getInvoiceImageSOAP@@@'+response);
             
        if(response!=null)
        saveAttachment(response);
        return null;
    }
    
    public PageReference saveAttachment(string doc)
    {
        //system.debug ('the respond string length is: ' + doc.length());
        Blob data = EncodingUtil.base64Decode(doc);
        //system.debug ('the respond blob size is: ' + data.size());
        string fileName = 'Invoice' + date.today()+'.pdf'; 
        
        Document fileDoc = null;
        fileDoc = new Document();
        fileDoc.name = fileName;
        fileDoc.body = data;
        fileDoc.folderId = UserInfo.getUserId();
        fileDoc.ContentType = 'application/pdf';         
        upsert fileDoc;
        
         //If a file was successfully created , can be used to redirect to the URL
        PageReference docURL = null;
        if (fileDoc != null){
            docURL =  new PageReference('/servlet/servlet.FileDownload?file=' + fileDoc.id);
            system.debug('fileDoc.id: '+fileDoc.id);
            system.debug('fileDoc.name: '+filename);
            system.debug('fileDoc.id: '+docURL);
            system.debug('fileDoc.folderId: '+UserInfo.getUserId());

            linkToDoc='/servlet/servlet.FileDownload?file=' + fileDoc.id;
            displayInvoiceImage =true;
            system.debug('linkToDoc---------------------------------------------'+linkToDoc);
        }
        else
          displayInvoiceImage =false;
        
        return docUrl;        
        
    }
         
    public PageReference redirectPage(){
         PageReference pageRef = new PageReference('/CP_Home');
         pageRef.setRedirect(true);
         return pageRef;
    }
    
    public String supportEmail {
        get {
          String countryCode;
        
          if (UserInfo.getUserType().equalsIgnoreCase('guest')) {
           countryCode = GP_Utility.getCountryCode(GP_Utility.getLocale());
          } else {
           countryCode = GP_Utility.getUsersPortalCountry();
          }
          
          system.debug('countryCode@@@'+ countryCode);
          list < GP_CountrySettings__c > vals = GP_CountrySettings__c.getall().values();
          
          system.debug('vals@@@'+ vals);
          
          for (GP_CountrySettings__c con: vals) {
           if (con.GP_Country_Code__c.equalsIgnoreCase(countryCode)) {
            return con.GP_EmailID__c;
           }
          }
          return '';
         } 
         set{}
     }     

}