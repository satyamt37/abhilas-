global with sharing class GC_B2C_Mobile_SigninController {
  global String fName {
    get;
    set;
  }
  global String lName {
    get;
    set;
  }
  global String email {
    get;
    set;
  }
  global String company {
    get;
    set;
  }
  global String phoneCode {
    get;
    set;
  }
  global String phoneNum {
    get;
    set;
  }
  public Boolean isLegalChk {
    get;
    set;
  }
  public Boolean isRegrFormValid {
    get;
    set;
  }
  public Boolean isRegrFormValidoca {
    get;
    set;
  }
  public Boolean isGWVisible {
    get;
    set;
  }
  public Boolean isSignUpVisible {
    get;
    set;
  }
    
   public Boolean isapplynowVisible {
    get;
    set;
  }
  public Boolean isBannerVisible {
    get;
    set;
  }
  public Boolean isOCAEnabled {
    get;
    set;
  }
  public Boolean isPhoneEnabled {
    get;
    set;
  }
  public String localeSelect {
    get;
    set;
  }
  public String langSelect {
    get;
    set;
  }
  public String legaltermsURL {
    get;
    set;
  }
  public String privacypolicyurl {
    get;
    set;
  }
  public String websiteppurl {
    get;
    set;
  }
  public String cookienoticeurl {
    get;
    set;
  }
  public String legalstatementurl {
    get;
    set;
  }
  public String promoTargetURL {
    get;
    set;
  }
  public String promoTargetParam {
    get;
    set;
  }
  public List < LocaleRegion > localeRegions {
    get;
    set;
  }
  public  List <PromoSetting> PromoSettings {
    get;
    set;
  }
  public Map < String, String > paramValues;

  global GC_B2C_Mobile_SigninController() {
  
   String signuplanguage;
    if(Test.isRunningTest()) {
         signuplanguage = ApexPages.currentPage().getParameters().get('language').escapeHtml4();
              }
      else{
        system.debug('language param = ' + ApexPages.currentPage().getParameters().get('language'));
        signuplanguage = ApexPages.currentPage().getParameters().get('language').left(5).escapeHtml4();
        signuplanguage = signuplanguage.left(5);
          
      }
  
    system.debug('signuplanguage' + signuplanguage);
      
    if (ApexPages.currentPage().getCookies().get('userLocale') != null) {     
      this.localeSelect = ApexPages.currentPage().getCookies().get('userLocale').getValue().left(5);
      setCountryFeatures();
      } 
      
      else
      {
         this.localeSelect = signuplanguage;    
          setCountryFeatures();
      }
    
    setIsGWVisible();
    this.localeRegions = getLocaleRegions();
    this.PromoSettings = getPromoSettings();

    this.langSelect = GC_Utility.reMapLocale(this.localeSelect, true);
    this.isRegrFormValid = false;
    this.isRegrFormValidoca = false;

    String vis = ApexPages.currentPage().getParameters().get('isSignUpVisible');
    if (vis != null && vis == 'true') {
      // this is how we're handling the oca promo tile. It sets the url param as a hack to pop the signup modal.
      openApplynowModal();
    } else {
      this.isapplynowVisible = false;
    }
  }


  global PageReference login() {
    string b2c = B2C_Login__mdt.getInstance('Login_URL').value__c;
    pageReference p = new PageReference(EncodingUtil.urlDecode(EncodingUtil.urlEncode(b2c, 'UTF-8'), 'UTF-8'));
    p.setRedirect(true);
    return p;
  }

  global PageReference MyCatFinancialInternal() {
    String MyCatFinancialInternal = B2C_Login__mdt.getInstance('MyCatFinancialInternal_URL').value__c;
    MyCatFinancialInternal = MyCatFinancialInternal + '&language=' + this.langSelect.left(2);
    pageReference p = new PageReference(EncodingUtil.urlDecode(EncodingUtil.urlEncode(MyCatFinancialInternal, 'UTF-8'), 'UTF-8'));
    p.setRedirect(true);
    return p;
  }

  // this is needed for the vf page too
  public Map < String, String > getParamValues() {
    Map < String, String > values = new Map < String, String > ();
    string country = this.localeSelect.right(2);
    values.put('email', String.escapeSingleQuotes(this.email));
    values.put('signinname', String.escapeSingleQuotes(this.email));
    values.put('surname', String.escapeSingleQuotes(this.lname));
    values.put('givenname', String.escapeSingleQuotes(this.fname));
    values.put('displayname', ('' + String.escapeSingleQuotes(this.fname) + ' ' + String.escapeSingleQuotes(this.lname)));
    values.put('country', this.localeSelect.right(2));
    values.put('language', String.escapeSingleQuotes(this.langSelect));

    if (this.phoneCode != null && this.phoneCode != '' && this.phoneNum != null && this.phoneNum != '') {
      values.put('telephonenumber', (String.escapeSingleQuotes(this.phoneCode) + String.escapeSingleQuotes(this.phoneNum)));
    } else {
      values.put('telephonenumber', ' ');
    }

    if (this.company != null && this.company != '' && this.company != null && this.company != '') {
      values.put('company', (String.escapeSingleQuotes(this.company)));
    } else {
      values.put('company', ' ');
    }

    return values;
  }
  
    public PageReference submitapplynow() {
    this.isapplynowVisible = false;
    System.debug(getParamValues());
    String url = handleSignUpLogicoca(getParamValues());
    PageReference page = new PageReference(EncodingUtil.urlDecode(EncodingUtil.urlEncode(url, 'UTF-8'), 'UTF-8'));
    page.setRedirect(true);
    return page;
  }
    
    public static String handleSignUpLogicoca(Map < String, String > paramMap) {
    System.debug('the values: ' + paramMap);

    //step 1: 
    HttpRequest req = new HttpRequest();
    string fedloginurl = B2C_Login__mdt.getInstance('fedloginurl').value__c;
    system.debug('fedloginurl =' + fedloginurl);
    /*String ContentType = 'application/x-www-form-urlencoded';
    req.setHeader('Content-Type', ContentType);
    String grant_type = B2C_Login__mdt.getInstance('grant_type').value__c;
    String client_id = B2C_Login__mdt.getInstance('client_id').value__c;
    String client_secret = B2C_Login__mdt.getInstance('client_secret').value__c;

    Blob headerValue = Blob.valueOf(client_id + ':' + client_secret);
    String GRPauthorizationHeaderclient = 'Basic ' + EncodingUtil.base64Encode(headerValue);
    req.setHeader('Authorization', GRPauthorizationHeaderclient);*/
    req.setBody('grant_type=client_credentials');
    req.setMethod('POST');
    req.setEndpoint('callout:B2C_Fed_Login_NC');
    Http http = new Http();
    HTTPResponse resfedlogintoken;
    resfedlogintoken = http.send(req);
    System.debug('resfedlogintoken' + resfedlogintoken.getBody());
    //step 2:
    HttpRequest req2 = new HttpRequest();
    String JWTURL = B2C_Login__mdt.getInstance('JWTURL').value__c;
    system.debug('JWTURL =' + JWTURL);
    String ContentType2 = 'application/json';
    req2.setHeader('Content-Type', ContentType2);
    System.debug('ContentType2: ' + ContentType2);
    string token;
    token = parseTokenResp(resfedlogintoken.getBody());
    System.debug('+++ token is: ' + token);
    String authorizationHeader = 'Bearer ' + token;
    system.debug('cookie authorizationHeader ' + authorizationHeader);
    req2.setHeader('Authorization', authorizationHeader);

    jsonWrapper wrap = new jsonWrapper();

    string teleph = paramMap.get('telephonenumber');
    system.debug('teleph' + teleph);

    string uilang = paramMap.get('language');

    if (uilang != null) {
      if (uilang.contains('zh')) {
        uilang = 'zh-hans';
      } else if (uilang.contains('pt')) {
        uilang = 'pt-br';
      } else if (uilang.contains('_')) {
        string[] locale = uilang.split('_');
        uilang = locale[0];
      }
    }
    system.debug('uilang' + uilang);

    wrap.email = paramMap.get('email');
    wrap.signinname = paramMap.get('email');
    wrap.surname = paramMap.get('surname'); //lastname  
    wrap.givenname = paramMap.get('givenname'); //firstname 
    wrap.company = paramMap.get('company'); //company name  
    wrap.displayname = paramMap.get('displayname');
    wrap.country = paramMap.get('country');
    wrap.language = uilang;
    wrap.preferredLanguage = uilang;
    if (paramMap.get('telephonenumber') != null) {
      wrap.telephonenumber = paramMap.get('telephonenumber');
      system.debug('teleph 2 = ' + teleph);

    }
    wrap.disallowedit = 'true';

    String jsonBody2 = json.serialize(wrap);

    if (paramMap.get('telephonenumber') == null || paramMap.get('telephonenumber') == ' ') {
      jsonBody2 = jsonBody2.replace('"telephonenumber":" ",', '');
    }
    System.debug('jsonBody2 : ' + jsonBody2);
    req2.setBody(jsonBody2);
    req2.setMethod('POST');
    req2.setEndpoint(JWTURL);
    Http http2 = new Http();
    HTTPResponse JWTToken;
    JWTToken = http2.send(req2);
    System.debug('JWTToken' + JWTToken.getBody());
    //step 3:      
    string SignedJWTtoken;
    SignedJWTtoken = parseTokenResp2(JWTToken.getBody());
    System.debug('+++ SignedJWTtoken is: ' + SignedJWTtoken);
    String registerb2curl = B2C_Login__mdt.getInstance('mobileregisterb2curl').value__c + SignedJWTtoken + B2C_Login__mdt.getInstance('mobileregisterb2curl_2').value__c + '&ui_locales=' + uilang + '&noTrack=true' + '&login_uri=' + B2C_Login__mdt.getInstance('login_uri').value__c;

    System.debug('+++ registerb2curl is: ' + registerb2curl);
    return registerb2curl;
  }

    
    
  public PageReference submitSignUp() {
    this.isSignUpVisible = false;
    System.debug(getParamValues());
    String url = handleSignUpLogic(getParamValues());
    PageReference page = new PageReference(EncodingUtil.urlDecode(EncodingUtil.urlEncode(url, 'UTF-8'), 'UTF-8'));
    page.setRedirect(true);
    return page;
  }
    
    public static String handleSignUpLogic(Map < String, String > paramMap) {
    System.debug('the values: ' + paramMap);

    //step 1: 
    HttpRequest req = new HttpRequest();
    string fedloginurl = B2C_Login__mdt.getInstance('fedloginurl').value__c;
    system.debug('fedloginurl =' + fedloginurl);
   /* String ContentType = 'application/x-www-form-urlencoded';
    req.setHeader('Content-Type', ContentType);
    String grant_type = B2C_Login__mdt.getInstance('grant_type').value__c;
    String client_id = B2C_Login__mdt.getInstance('client_id').value__c;
    String client_secret = B2C_Login__mdt.getInstance('client_secret').value__c;

    Blob headerValue = Blob.valueOf(client_id + ':' + client_secret);
    String GRPauthorizationHeaderclient = 'Basic ' + EncodingUtil.base64Encode(headerValue);
    req.setHeader('Authorization', GRPauthorizationHeaderclient);*/
    req.setBody('grant_type=client_credentials');
    req.setMethod('POST');
    req.setEndpoint('callout:B2C_Fed_Login_NC');
    Http http = new Http();
    HTTPResponse resfedlogintoken;
    resfedlogintoken = http.send(req);
    System.debug('resfedlogintoken' + resfedlogintoken.getBody());
    //step 2:
    HttpRequest req2 = new HttpRequest();
    String JWTURL = B2C_Login__mdt.getInstance('JWTURL').value__c;
    system.debug('JWTURL =' + JWTURL);
    String ContentType2 = 'application/json';
    req2.setHeader('Content-Type', ContentType2);
    System.debug('ContentType2: ' + ContentType2);
    string token;
    token = parseTokenResp(resfedlogintoken.getBody());
    System.debug('+++ token is: ' + token);
    String authorizationHeader = 'Bearer ' + token;
    system.debug('cookie authorizationHeader ' + authorizationHeader);
    req2.setHeader('Authorization', authorizationHeader);

    jsonWrapper wrap = new jsonWrapper();

    string teleph = paramMap.get('telephonenumber');
    system.debug('teleph' + teleph);

    string uilang = paramMap.get('language');

    if (uilang != null) {
      if (uilang.contains('zh')) {
        uilang = 'zh-hans';
      } else if (uilang.contains('pt')) {
        uilang = 'pt-br';
      } else if (uilang.contains('_')) {
        string[] locale = uilang.split('_');
        uilang = locale[0];
        if(uilang == 'in'){
          uilang = 'ID';
        }
      }
    }
    string country = paramMap.get('country');
    if (country == 'ja'){
      country = 'JP';
    }
    system.debug('uilang' + uilang);
    system.debug('country = ' + country);
    wrap.email = paramMap.get('email');
    wrap.signinname = paramMap.get('email');
    wrap.surname = paramMap.get('surname'); //lastname  
    wrap.givenname = paramMap.get('givenname'); //firstname 
    wrap.displayname = paramMap.get('displayname');
    wrap.country = country;
    wrap.language = uilang;
    wrap.preferredLanguage = uilang;
    if (paramMap.get('telephonenumber') != null) {
      wrap.telephonenumber = paramMap.get('telephonenumber');
      system.debug('teleph 2 = ' + teleph);

    }
    wrap.disallowedit = 'true';

    String jsonBody2 = json.serialize(wrap);

    if (paramMap.get('telephonenumber') == null || paramMap.get('telephonenumber') == ' ') {

      jsonBody2 = jsonBody2.replace('"telephonenumber":" ",', '');

    }

    System.debug('jsonBody2 : ' + jsonBody2);
    req2.setBody(jsonBody2);
    req2.setMethod('POST');
    req2.setEndpoint(JWTURL);
    Http http2 = new Http();
    HTTPResponse JWTToken;
    JWTToken = http2.send(req2);
    System.debug('JWTToken' + JWTToken.getBody());
    //step 3:      
    string SignedJWTtoken;
    SignedJWTtoken = parseTokenResp2(JWTToken.getBody());
    System.debug('+++ SignedJWTtoken is: ' + SignedJWTtoken);
    String registerb2curl = B2C_Login__mdt.getInstance('mobileregisterb2curl').value__c + SignedJWTtoken + B2C_Login__mdt.getInstance('mobileregisterb2curl_2').value__c + '&ui_locales=' + uilang + '&noTrack=true' + '&login_uri=' + B2C_Login__mdt.getInstance('login_uri').value__c;

    System.debug('+++ registerb2curl is: ' + registerb2curl);
    return registerb2curl;
  }
    
  
  public static String parseTokenResp(String respBody) {
    authCallResponse resp =
      (authCallResponse) JSON.deserialize(respBody, authCallResponse.class);
    return resp.access_token;
  }

  public static String parseTokenResp2(String respBody) {
    authCallResponse resp =
      (authCallResponse) JSON.deserialize(respBody, authCallResponse.class);
    return resp.token;
  }

  public void openSignUpModal() {
    Cookie buttonTypeCookie = new Cookie('buttonType', 'createaccount', null, -1, true);
    ApexPages.currentPage().setCookies(new Cookie[]{buttonTypeCookie});
    this.isSignUpVisible = true;
  }
    
    public void openApplynowModal() {
        Cookie buttonTypeCookie = new Cookie('buttonType', 'applynow', null, -1, true);
        ApexPages.currentPage().setCookies(new Cookie[]{buttonTypeCookie});
        this.isapplynowVisible = true;
    }


  public PageReference closeSignUpModal() {
       
   //final PageReference target = new PageReference(Site.getBaseSecureUrl() + '/GC_Login');
   // target.setRedirect(true);
   // return target;
      return null;
      
  }
    
    public PageReference closeapplynowModal() {
    //final PageReference target = new PageReference(Site.getBaseSecureUrl() + '/GC_Login');
   // target.setRedirect(true);
   // return target;
      return null;
  }

  public void closeSignUpMod() {
    this.isSignUpVisible = false;
  }
    
     public void closeapplyMod() {
    this.isapplynowVisible = false;
  }


  public void openGWModal() {
    this.isGWVisible = true;
  }

  public void closeGWModal() {
    Cookie userLocale = new Cookie('userLocale', this.localeSelect, null, -1, true, 'Secure');
    // Set the new cookie for the page
    ApexPages.currentPage().setCookies(new Cookie[] {
      userLocale
    });
    setIsGWVisible();
    this.langSelect = GC_Utility.reMapLocale(this.localeSelect, true);
    setCountryFeatures();
  }

  public void setIsGWVisible() {
    this.isGWVisible = ApexPages.currentPage().getCookies().get('userLocale') == null ? true : false;
  }

  public void closeIsBannerVisible() {
    this.isBannerVisible = false;
  }

  public void setCountryFeatures() {
    try {
      String country = this.localeSelect.right(2);
      System.debug('country: ' + country);
      //DM 01/2024 - User Mode not added due to new user risk of not having FLS
      List < TA_Country__c > countries = [SELECT id, GC_Credit_Application_Enabled__c, Enable_Mobile_Number__c
        FROM TA_Country__c WHERE Country_Code__c =: country
      ];

      if (countries.size() > 0) {
        this.isOCAEnabled = countries[0].GC_Credit_Application_Enabled__c;
        this.isPhoneEnabled = countries[0].Enable_Mobile_Number__c;
        this.isBannerVisible = false; //TODO: something on country object to control this? 
      } else {
        this.isOCAEnabled = false;
        this.isPhoneEnabled = false;
        this.isBannerVisible = false;
      }
    } catch (Exception e) {
      System.debug('e: ' + e.getStackTraceString());
    }
  }

  public List < LocaleRegion > getLocaleRegions() {
    Map < String, LocaleRegion > regions = new Map < String, LocaleRegion > ();

    List < GC_GlobalGatewaySetting__mdt > localeSettings = [
      SELECT Label, Region__c, Lang1__c, Lang2__c, Loc1__c, Loc2__c
      FROM GC_GlobalGatewaySetting__mdt
      ORDER BY Region__c, Label
    ];

    for (GC_GlobalGatewaySetting__mdt setting: localeSettings) {
      LocaleRegion lr;
      LocaleDefinition ld = new LocaleDefinition();

      if (!regions.containsKey(setting.Region__c)) {
        System.debug('Add region ' + setting.Region__c);
        lr = new LocaleRegion();
        lr.name = setting.Region__c;
        lr.locales = new List < LocaleDefinition > ();
        regions.put(setting.Region__c, lr);
      }

      lr = regions.get(setting.Region__c);
      ld.name = setting.Label;
      ld.lang1 = setting.lang1__c;
      ld.lang2 = setting.lang2__c;
      ld.loc1 = setting.loc1__c;
      ld.loc2 = setting.loc2__c;

      lr.locales.add(ld);
      regions.put(setting.Region__c, lr);
    }

    System.debug(regions);
    return regions.values();
  }

  public List <PromoSetting> getPromoSettings() {
    List <PromoSetting> resultList = new List <PromoSetting>();
   
   String signuplanguage;
    if(Test.isRunningTest()) {
         signuplanguage = ApexPages.currentPage().getParameters().get('language').escapeHtml4();
              }
      else{
          
           signuplanguage = ApexPages.currentPage().getParameters().get('language').left(5).escapeHtml4();
         signuplanguage = signuplanguage.left(5);
          
      }

  system.debug('signuplanguage' + signuplanguage);
      
    if (ApexPages.currentPage().getCookies().get('userLocale') != null) {     
      this.localeSelect = ApexPages.currentPage().getCookies().get('userLocale').getValue().left(5);
      } 
         else
      {
         this.localeSelect = signuplanguage;    
      }
    
      system.debug('this.localeSelect' + this.localeSelect);
      
    if (this.localeSelect == null) {
      System.debug('initial load, or localeSelect is not getting set');
    } else {

      String locale = this.localeSelect.left(5);
              system.debug('locale locale' + locale);

      locale = '%' + String.escapeSingleQuotes(locale) + '%';
      List < GC_LoginTiles__mdt > promoSettings = [SELECT Label, title__c, icon__c, content__c, btnLabel__c, targetURL__c, targetURLLong__c,
        targetParam__c, localeAssignment__c, privacypolicyurl__c, legalstatementurl__c, Cookie_Notice_Url__c, Website_Privacy_Policy__c, sortOrder__c
        FROM GC_LoginTiles__mdt
        WHERE localeAssignment__c LIKE: locale
        ORDER BY sortOrder__c
      ];

      for (GC_LoginTiles__mdt setting: promoSettings) {
        PromoSetting ps;

        try {
          ps = new PromoSetting();
          ps.title = setting.title__c;
          ps.iconURL = setting.icon__c;
          ps.contentText = setting.content__c;
          ps.btnLabel = setting.btnLabel__c;
          ps.targetURL = setting.targetURLLong__c;
          ps.targetParam = setting.targetParam__c;
          ps.privacypolicyurl = setting.privacypolicyurl__c;
          ps.legalstatementurl = setting.legalstatementurl__c;
          ps.websiteppurl = setting.Website_Privacy_Policy__c;
          ps.cookienoticeurl = setting.Cookie_Notice_Url__c;

          switch on ps.title {
            when 'LT_URLONLY' {
              this.legaltermsURL = ps.targetURL;
              this.privacypolicyurl = ps.privacypolicyurl;
              this.legalstatementurl = ps.legalstatementurl;
              this.websiteppurl = ps.websiteppurl;
              this.cookienoticeurl = ps.cookienoticeurl;
            }
            when
            else {
              resultList.add(ps);
            }
          }

        } catch (Exception e) {
          ps.title = 'title';
          ps.iconURL = 'FPDLogo';
          ps.contentText = 'contentText';
          ps.btnLabel = 'btnLabel';
          ps.targetURL = '#';
          resultList.add(ps);
        }
      }
    }
    return resultList;
  }

  public PageReference promoNavigate() {
       String signuplanguage;
    if(Test.isRunningTest()) {
         signuplanguage = ApexPages.currentPage().getParameters().get('language').escapeHtml4();
              }
      else{
          
           signuplanguage = ApexPages.currentPage().getParameters().get('language').left(5).escapeHtml4();
         signuplanguage = signuplanguage.left(5);
          
      }
  

  system.debug('signuplanguage' + signuplanguage);
      
    if (ApexPages.currentPage().getCookies().get('userLocale') != null) {     
      this.localeSelect = ApexPages.currentPage().getCookies().get('userLocale').getValue().left(5);
      } 
         else
      {
         this.localeSelect = signuplanguage;    
      }
    
      system.debug('this.localeSelect' + this.localeSelect);
    System.debug('promoNavigate');
    String target = this.promoTargetURL;
    System.debug('promoTargetURL ' + promoTargetURL);
    System.debug('promoTargetParam ' + promoTargetParam);
    if (this.promoTargetParam != null) {
      if (this.promoTargetParam == 'locale') {
        target = target.replace('{0}', this.localeSelect);
      } else {
        target = target.replace('{0}', this.promoTargetParam);
      }
    }
    System.debug('target ' + target);

    PageReference ref = new PageReference(EncodingUtil.urlDecode(EncodingUtil.urlEncode(target, 'UTF-8'), 'UTF-8'));
    ref.setRedirect(true);
    return ref;
  }

  public String getlegaltermsURL() {
    return this.legaltermsURL;
  }

  public String getprivacypolicyurl() {
    return this.privacypolicyurl;
  }
  public String getwebsiteppurl() {
    return this.websiteppurl;
  }

  public String getlegalstatementurl() {
    return this.legalstatementurl;
  }
  public String getcookienoticeurl() {
    return this.cookienoticeurl;
  }

  public void setIsRegrFormValid() {
    Boolean isValid = (Apexpages.currentPage().getParameters().get('isValidForm') == 'true') ? true : false;
    this.isRegrFormValid = isValid;
  }
  public void setIsRegrFormocaValidoca() {
    Boolean isValidoca = (Apexpages.currentPage().getParameters().get('isValidFormoca') == 'true') ? true : false;
    this.isRegrFormValidoca = isValidoca;
  }

  public Boolean getIsRegrFormValid() {
    return this.isRegrFormValid;
  }
  public Boolean getIsRegrFormValidoca() {
    return this.isRegrFormValidoca;
  }

  public with sharing class authCallResponse {
    String access_token;
    String token;
    String token_type;
    Integer expires_in;
    String scope;
    String soap_instance_url;
    String rest_instance_url;
  }

  public class jsonWrapper {
    public String email {
      get;
      set;
    }
    public String givenname {
      get;
      set;
    }
    public String company {
      get;
      set;
    }
    public String signinname {
      get;
      set;
    }
    public String surname {
      get;
      set;
    }
    public String displayname {
      get;
      set;
    }
    public String country {
      get;
      set;
    }
    public String language {
      get;
      set;
    }
    public String telephonenumber {
      get;
      set;
    }
    public String disallowedit {
      get;
      set;
    }
    public String preferredLanguage {
      get;
      set;
    }
    public jsonWrapper() {}
  }

  public class LocaleRegion {
    public String name {
      get;
      set;
    }
    public List < LocaleDefinition > locales {
      get;
      set;
    }
    public LocaleRegion() {}
  }

  public class LocaleDefinition {
    public String name {
      get;
      set;
    }
    public String lang1 {
      get;
      set;
    }
    public String loc1 {
      get;
      set;
    }
    public String lang2 {
      get;
      set;
    }
    public String loc2 {
      get;
      set;
    }
    public LocaleDefinition() {}
  }

  public class PromoSetting {
    public String title {
      get;
      set;
    }
    public String iconURL {
      get;
      set;
    }
    public String contentText {
      get;
      set;
    }
    public String btnLabel {
      get;
      set;
    }
    public String targetURL {
      get;
      set;
    }

    public String targetURLLong {
      get;
      set;
    }
    public String privacypolicyurl { //BUG 10906
      get;
      set;
    }
    public String legalstatementurl {
      get;
      set;
    }
    public String websiteppurl {
      get;
      set;
    }
    public String cookienoticeurl {
      get;
      set;
    }

    public String targetParam {
      get;
      set;
    }
    public PromoSetting() {}
  }
}