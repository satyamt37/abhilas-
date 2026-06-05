global with sharing class GC_B2C_SigninController {
    
  public static final String managePersonalInformation = 'Manage_Personal_Information';
  public static final String giveFeedback = 'Give_Feedback';
  public static final String manageMarketingLink = 'Manage_Marketing_Link';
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
  public Boolean isBannerEnabled {
    get;
    set;
  }
  
  public Boolean isPhoneEnabled {
    get;
    set;
  }
  public Boolean isCustomerAccessDisabled {
    get;
    set;
  }
  public Boolean isManagePersonalInfoEnabled {
    get;
    set;
  }
  public Boolean isgiveFeedbackEnabled {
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
  public String selectedLanguage { 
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

/* START : Added for Story 11425 */
    public String supportPhone{
        get;set;
    }
/* END : Added for Story 11425 */
    
  public Map < String, String > paramValues;
  
  // caldwc7 

  /* START: Added for Story 92909 - Ron T*/
  public String errorCode { 
    get; 
    set; 
  }

  public String errorDesc { 
    get; 
    set; 
  }

  public String errorCodeDisplayText {
    get;
    set;
  }

  public String errorDescDisplayText {
    get;
    set;
  }
  /* END: Added for Story 92909 */

  global GC_B2C_SigninController() {

    
    if (ApexPages.currentPage().getCookies().get('userLocale') != null) {     
      this.localeSelect = ApexPages.currentPage().getCookies().get('userLocale').getValue().left(5);
      setCountryFeatures();
      } 
          if (ApexPages.currentPage().getCookies().get('userLang') != null) {     
      this.selectedLanguage = ApexPages.currentPage().getCookies().get('userLang').getValue();
      }
       
    setIsGWVisible();
    this.localeRegions = getLocaleRegions();
    this.langSelect = GC_Utility.reMapLocale(this.localeSelect, true);
    this.isRegrFormValid = false;
    this.isRegrFormValidoca = false;
      
/* START : Added for Story 11425 */
      if(localeSelect != null){
          supportPhone = supportPhoneNumber();
      }
/* END : Added for Story 11425 */
    String vis = ApexPages.currentPage().getParameters().get('isapplynowVisible');
    if (vis != null && vis == 'true') {
      // this is how we're handling the oca promo tile. It sets the url param as a hack to pop the signup modal.
      openApplynowModal();
    } else {
      this.isapplynowVisible = false;
    }
      
    String signupvis = ApexPages.currentPage().getParameters().get('isSignUpVisible');
    if (signupvis != null && signupvis == 'true') {
      // this is how we're handling the oca promo tile. It sets the url param as a hack to pop the signup modal.
      openSignUpModal();
    } else {
      this.isSignUpVisible = false;
    }

    /* START: Added for Story 92909 - read error params from URL for GC_Unexpected_Error page - Ron T */
    errorCode = ApexPages.currentPage().getParameters().get('ErrorCode');
    errorDesc = ApexPages.currentPage().getParameters().get('ErrorDescription');
    errorCodeDisplayText = '';
    errorDescDisplayText = '';

		if (!String.isBlank(errorCode) && !String.isBlank(errorDesc)) {
		  List<GC_Login_Error__mdt> allErrorMeta = [
			  SELECT Error_Code__c, Error_Description__c
			  FROM GC_Login_Error__mdt 
		  ];
		  for (GC_Login_Error__mdt record : allErrorMeta) {
			  if (!String.isBlank(record.Error_Description__c) && errorDesc.containsIgnoreCase(record.Error_Description__c)) {
				  errorCodeDisplayText = record.Error_Code__c;
				  errorDescDisplayText = record.Error_Description__c;
				  break;
			  }
        else {
          // If there is no match in metadata, sanitize the error description and display it
          errorCodeDisplayText = errorCode;
          errorDescDisplayText = errorDesc.replaceAll('[^a-zA-Z]', ' ');
        }
		  }
		}
    else {
      errorCodeDisplayText = 'An error code was not found in the URL parameters';
      errorDescDisplayText = 'An error description was not found in the URL parameters';
    }
    /* END: Added for Story 92909 */
  }


  global PageReference login() {
    string b2c = B2C_Login__mdt.getInstance('Login_URL').value__c;
    pageReference p = new PageReference(b2c);
    p.setRedirect(true);
    return p;
  }

  global PageReference MyCatFinancialInternal() {
    String MyCatFinancialInternal = B2C_Login__mdt.getInstance('MyCatFinancialInternal_URL').value__c;
    //MyCatFinancialInternal = MyCatFinancialInternal + '&language=' + this.langSelect.left(2);
    pageReference p = new PageReference(MyCatFinancialInternal);
    p.setRedirect(true);
    return p;
  }
  global PageReference marketingPreferences() {
    GC_B2C_SigninController.MetadataController mdc = new GC_B2C_SigninController.MetadataController();
    string marketingPreferencesUrl = mdc.getOneTrustURL(manageMarketingLink);
    pageReference p = new PageReference(marketingPreferencesUrl);
    p.setRedirect(true);
    return p;
  }
  global PageReference managePersonalInformation() {
    GC_B2C_SigninController.MetadataController mdc = new GC_B2C_SigninController.MetadataController();
    string managePersonalInfoUrl = mdc.getOneTrustURL(managePersonalInformation);
    pageReference p = new PageReference(managePersonalInfoUrl);
    p.setRedirect(true);
    return p;
  }
  global PageReference giveFeedback() {
    GC_B2C_SigninController.MetadataController mdc = new GC_B2C_SigninController.MetadataController();
    string giveFeedbackUrl = mdc.getOneTrustURL(giveFeedback);
    pageReference p = new PageReference(giveFeedbackUrl);
    p.setRedirect(true);
    return p;
  }

   // this is needed for the vf page too
  public Map < String, String > getParamValues() {
    Map < String, String > values = new Map < String, String > ();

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
    PageReference page = new PageReference(url);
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
        if(uilang == 'in'){
          uilang = 'ID';
        }
      }
    }
    system.debug('uilang' + uilang);

    wrap.email = paramMap.get('email');
    wrap.signinname = paramMap.get('email');
    wrap.surname = paramMap.get('surname'); //lastname  
    wrap.givenname = paramMap.get('givenname'); //firstname 
    wrap.company = paramMap.get('company')+ ' ' +'oca'; // oca company name  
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
    String registerb2curl = B2C_Login__mdt.getInstance('registerb2curl').value__c + SignedJWTtoken + B2C_Login__mdt.getInstance('registerb2curl_2').value__c + '&ui_locales=' + uilang + '&login_uri=' + B2C_Login__mdt.getInstance('login_uri').value__c;

    System.debug('+++ registerb2curl is: ' + registerb2curl);
    return registerb2curl;
  }

    
    
  public PageReference submitSignUp() {
    this.isSignUpVisible = false;
    System.debug(getParamValues());
    String url = handleSignUpLogic(getParamValues());
    PageReference page = new PageReference(url);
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
    system.debug('uilang' + uilang);

    wrap.email = paramMap.get('email');
    wrap.signinname = paramMap.get('email');
    wrap.surname = paramMap.get('surname'); //lastname  
    wrap.givenname = paramMap.get('givenname'); //firstname 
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
    String registerb2curl = B2C_Login__mdt.getInstance('registerb2curl').value__c + SignedJWTtoken + B2C_Login__mdt.getInstance('registerb2curl_2').value__c + '&ui_locales=' + uilang + '&login_uri=' + B2C_Login__mdt.getInstance('login_uri').value__c;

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
    Cookie buttonTypeCookie = new Cookie('buttonType', 'createaccount', null, -1, true, 'Secure');
    // Set the new cookie for the page
    ApexPages.currentPage().setCookies(new Cookie[] {
        buttonTypeCookie
    });
    this.isSignUpVisible = true;
    System.debug('[DB] Cookie Created: ' + ApexPages.currentPage().getCookies().get('Button Type'));
  }
    
    public void openApplynowModal() {
        Cookie buttonTypeCookie = new Cookie('buttonType', 'applynow', null, -1, true, 'Secure');
        // Set the new cookie for the page
        ApexPages.currentPage().setCookies(new Cookie[] {
            buttonTypeCookie
        });
        System.debug('[DB] Cookie Created: ' + ApexPages.currentPage().getCookies().get('Button Type'));
        this.isapplynowVisible = true;
    }


  public PageReference closeSignUpModal() {
    //this.isSignUpVisible = false;
    // this is how we're handling the oca promo tile. It sets the url param as a hack to pop the signup modal.
    // and then we want it to go away if you dismiss the signup modal because the sticky url param is confusing.    
    final PageReference target = new PageReference(Site.getBaseSecureUrl() + '/GC_Login');
    target.setRedirect(true);
    return target;
  }
    
    public PageReference closeapplynowModal() {
    //this.isSignUpVisible = false;
    // this is how we're handling the oca promo tile. It sets the url param as a hack to pop the signup modal.
    // and then we want it to go away if you dismiss the signup modal because the sticky url param is confusing.    
    final PageReference target = new PageReference(Site.getBaseSecureUrl() + '/GC_Login');
    target.setRedirect(true);
    return target;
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
    Cookie userLocale = new Cookie('userLocale', this.localeSelect.left(5), null, -1, true, 'Secure');
    // Set the new cookie for the page
    ApexPages.currentPage().setCookies(new Cookie[] {
      userLocale
    });
      
    Cookie userLang = new Cookie('userLang', this.selectedLanguage, null, -1, true, 'Secure');
    // Set the new cookie for the page
    ApexPages.currentPage().setCookies(new Cookie[] {
      userLang
    });
    setIsGWVisible();
    System.debug('selectedLanguage: ' + this.selectedLanguage);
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
      List < TA_Country__c > countries = [SELECT id, GC_Credit_Application_Enabled__c, Enable_Mobile_Number__c,Enable_Login_Page_Banner__c, GC_Disable_Customer_Access__c, GC_Do_Not_Share_Personal_Info_Footer__c, GC_Give_Feedback_Footer__c
        FROM TA_Country__c WHERE Country_Code__c =: country
      ];

      if (countries.size() > 0) {
        this.isOCAEnabled = countries[0].GC_Credit_Application_Enabled__c;
        this.isPhoneEnabled = countries[0].Enable_Mobile_Number__c;
        this.isCustomerAccessDisabled = countries[0].GC_Disable_Customer_Access__c;
        this.isManagePersonalInfoEnabled = countries[0].GC_Do_Not_Share_Personal_Info_Footer__c;
        this.isgiveFeedbackEnabled = countries[0].GC_Give_Feedback_Footer__c;
        this.isBannerEnabled = countries[0].Enable_Login_Page_Banner__c; 
        system.debug(isCustomerAccessDisabled + 'isCustomerAccessDisabled');
        this.isBannerVisible = false; //TODO: something on country object to control this? 
      } else {
        this.isOCAEnabled = false;
        this.isPhoneEnabled = false;
        this.isCustomerAccessDisabled = false;
        this.isBannerVisible = false;
        this.isManagePersonalInfoEnabled = false;
        this.isgiveFeedbackEnabled = false;
        this.isBannerEnabled = false;
      }
    } catch (Exception e) {
      System.debug('e: ' + e.getStackTraceString());
    }
  }

  public List < LocaleRegion > getLocaleRegions() {
    Map < String, LocaleRegion > regions = new Map < String, LocaleRegion > ();

    List < GC_GlobalGatewaySetting__mdt > localeSettings = [
      SELECT Label, Region__c, Lang1__c, Lang2__c, Lang3__c, Lang4__c, Loc1__c, Loc2__c, Loc3__c, Loc4__c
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
      ld.lang3 = setting.lang3__c;
      ld.lang4 = setting.lang4__c;
      ld.loc1 = setting.loc1__c;
      ld.loc2 = setting.loc2__c;
      ld.loc3 = setting.loc3__c;
      ld.loc4 = setting.loc4__c;

      lr.locales.add(ld);
      regions.put(setting.Region__c, lr);
    }

    System.debug(regions);
    return regions.values();
  }

  public List < PromoSetting > getPromoSettings() {
    List < PromoSetting > resultList = new List < PromoSetting > ();

    if (this.localeSelect == null) {
      System.debug('initial load, or localeSelect is not getting set');
    } else {

      String locale = this.localeSelect.left(5);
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

    PageReference ref = new PageReference(target);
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
/* START : Added for Story 11425 */
    public String supportPhoneNumber() {
        try{
            TA_Country__c currentSettings = GC_Utility.getCountrySettings(GC_Utility.getCountryCode(localeSelect));
            supportPhone = currentSettings.GP_SupportPhone__c; 
        }catch (Exception e){
            System.debug('Error: '+ e);
        }
        return supportPhone;
    }
/* END : Added for Story 11425 */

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

  global class LocaleRegion {
    global String name {
      get;
      set;
    }
    global List < LocaleDefinition > locales {
      get;
      set;
    }
    global LocaleRegion() {}
  }

  global class LocaleDefinition {
    global String name {
      get;
      set;
    }
    global String lang1 {
      get;
      set;
    }
    global String loc1 {
      get;
      set;
    }
    global String lang2 {
      get;
      set;
    }
    global String loc2 {
      get;
      set;
    }
    global String lang3 {
      get;
      set;
    }
    global String loc3 {
      get;
      set;
    }
    global String lang4 {
      get;
      set;
    }
    global String loc4 {
      get;
      set;
    }
    global LocaleDefinition() {}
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
  public class CreateAccountResult {
    @AuraEnabled public Boolean success;
    @AuraEnabled public String redirectUrl;
    @AuraEnabled public Map<String, String> fieldErrors;

    public CreateAccountResult() {
      fieldErrors = new Map<String, String>();
      success = false;
      redirectUrl = null;
    }
  }

  @AuraEnabled(cacheable=true)
  public static String getDefaultPhoneCountryIso2() {
    String locale = UserInfo.getLocale();
    if (!String.isBlank(locale) && locale.contains('_')) {
      List<String> parts = locale.split('_');
      if (parts.size() == 2 && !String.isBlank(parts[1])) {
        return parts[1];
      }
    }
    return 'US';
  }

  @AuraEnabled
  public static CreateAccountResult createAccountFromLwc(
    String firstName,
    String lastName,
    String businessName,
    String email,
    String phoneCode,
    String phoneNumber
  ) {
    CreateAccountResult result = new CreateAccountResult();

    // Map to existing B2C flow payload (keep current mappings)
    Map<String, String> paramMap = new Map<String, String>();
    paramMap.put('email', String.escapeSingleQuotes(email));
    paramMap.put('signinname', String.escapeSingleQuotes(email));
    paramMap.put('surname', String.escapeSingleQuotes(lastName));
    paramMap.put('givenname', String.escapeSingleQuotes(firstName));
    //paramMap.put('displayname', String.escapeSingleQuotes(firstName) + ' ' + String.escapeSingleQuotes(lastName));
    paramMap.put('displayname', String.isBlank(businessName) ? ' ' : String.escapeSingleQuotes(businessName));
    paramMap.put('businessname', String.isBlank(businessName) ? ' ' : String.escapeSingleQuotes(businessName));

    String locale = UserInfo.getLocale();
    String country = 'US';
    if (!String.isBlank(locale) && locale.contains('_')) {
      List<String> parts = locale.split('_');
      if (parts.size() == 2 && !String.isBlank(parts[1])) {
        country = parts[1];
      }
    }
    paramMap.put('country', country);
    paramMap.put('language', String.escapeSingleQuotes(GC_Utility.reMapLocale(locale, true)));

    if (!String.isBlank(phoneCode) && !String.isBlank(phoneNumber)) {
      paramMap.put('telephonenumber', String.escapeSingleQuotes(phoneCode) + String.escapeSingleQuotes(phoneNumber));
    } else {
      paramMap.put('telephonenumber', ' ');
    }

    String url = handleSignUpLogic(paramMap);
    result.success = true;
    result.redirectUrl = url;
    return result;
  }
  

  private without sharing class MetadataController {
    private String getOneTrustURL(String label){
        String urlToReturn;
        try{
            OneTrust_Qualtrics__mdt customMetadataRecord = [SELECT Value__c FROM OneTrust_Qualtrics__mdt WHERE DeveloperName = :String.escapeSingleQuotes(label) LIMIT 1];
            urlToReturn = customMetadataRecord.Value__c;
        } catch(Exception e){
            System.debug('error retrieving onetrust url => [' + e.getLineNumber() + ']' + e.getMessage());
        }
        return urlToReturn;
    }
  }
}