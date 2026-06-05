/* This is a controller class for the Lightning component GC_CC_Footer. The component is displayed in the footer section 
of the MyCATFinancial community.*/
/*ALM 3341 - Keith Baker 01/22 Release
 * Making the WeChat Icon only show for Users whose Portal Country is China */

 public with sharing class GC_CC_FooterController {
    public static final String privacyStatementStartURL = 'https://www.caterpillar.com/';
    public static final String privacyStatementEndURL = '/legal-notices/terms.html';
    
    public static final String dataprivacyStartURL = 'https://www.caterpillar.com/';
    public static final String dataprivacyEndURL = '/legal-notices/dataprivacy.html';
    public static final String managePersonalInformation ='Manage Personal Information';
    public static final String manageMarketingLink ='Manage Marketing Link';
    public static final String giveFeedbackLink ='Give Feedback';
    public static final String privacyLink ='Privacy Link';
    
     
    
    /* Method returns country and a link for privacy statement. The country is used to control what social media links
    show in the footer and the privacy Statement link is based on the users locale. Cookie settings for the user locale
    and the user browser's language setting are passed from the lighting component to the method.*/
    @AuraEnabled
    public static GC_Footer_Data getFooterInfo(String pageLocale) {
        if (!UserInfo.getUserType().equalsIgnoreCase(GC_Utility.GUEST_USER_TYPE)) {
            pageLocale = UserInfo.getLocale();
        }
        
        string pageLocalNew;
        
        if( pageLocale.contains('_')){
            pageLocalNew = pageLocale.split('_')[0];
        }
        //Added for Thailand Thai
        
        if (pageLocale == 'th_Th')  {
            pageLocalNew = 'en';
        }
        
        if (pageLocale == 'es_US')  {
            pageLocale = 'en_US';
        }
        if (pageLocale == 'nl_NL' || pageLocale == 'en_NL'  || pageLocale == 'en_IE') {
            pageLocale = 'en_GB';
        }
        if (pageLocale == 'en_OM') {
            pageLocale = 'en_AE';
        }

        String portalCountry = GC_Utility.getCountry(); /*ALM 3341 - Keith Baker 01/22 Release*/
        System.debug('Portal Country: ' + portalCountry);
        String country = GC_Utility.getCountryFromCookie(pageLocale);
        //String privacyStatementURL = privacyStatementStartURL + pageLocalNew + privacyStatementEndURL;
        //String dataPrivacyURL = dataprivacyStartURL + pageLocalNew + dataprivacyEndURL;
        // Change for US 66665 starts
        String privacyStatementURL;
        String dataPrivacyURL;
         try{
             User user = [SELECT Id,Portal_Language__c,Portal_Country__c,LanguageLocaleKey  FROM User WHERE Id = :UserInfo.getUserId() ];
             String filterLocale = '%' + user.Portal_Language__c + '%';
             System.debug('filterLocale: ' + filterLocale);
             String countryLocale= user.Portal_Country__c + '_'+ user.LanguageLocaleKey;
            List<GC_LoginTiles__mdt> privacySettingsList = [SELECT targetURL__c, title__c, privacypolicyurl__c, countryLocale__c 
                                                                FROM GC_LoginTiles__mdt 
                                                                    WHERE countryLocale__c =: countryLocale AND title__c= 'LT_URLONLY' 
                                                                            WITH USER_MODE
                                                                                ORDER BY sortOrder__c LIMIT 1];
             System.debug('privacySettingsList: ' + privacySettingsList);
             if (!privacySettingsList.isEmpty()) {
                GC_LoginTiles__mdt privacySettings = privacySettingsList[0];
          
             if (privacySettings.targetURL__c != null) {
               privacyStatementURL = privacySettings.targetURL__c;
            }
            if (privacySettings.privacypolicyurl__c != null) {
             dataPrivacyURL = privacySettings.privacypolicyurl__c;
            }}}
        catch (Exception e) {
            System.debug('Exception: ' + e.getMessage());
            throw new AuraHandledException(e.getMessage());
        }
          // Change for US 66665 ends
        Boolean isGuestUser = GC_Utility.isGuestUser();
        Boolean showCookieBanner = true;
         Boolean isMobile = false;
        // Added condition to skip banner for mobile users by Shankar : 4B US#28091 
        // Checking if the logged in application is mobile APP from login history and setting the banner to false
        list<LoginHistory> lstLH = [SELECT UserId, LoginTime, Application from LoginHistory where userid =: userinfo.getUserId() WITH SYSTEM_MODE ORDER BY LoginTime DESC LIMIT 1];
        system.debug('**lstLH***'+lstLH);
        User u = [SELECT id, email, cws_Id__c, GC_CookieConsent1__c ,GC_ConsentTime1__c, FederationIdentifier, Cat_Affiliation_Class__c, Cat_Affiliation_Code__c, Cat_Affiliation_Org_Code__c, Company_Associated_in_B2C__c,
                        ContactId
                         FROM User Where id =: userInfo.getUserId() WITH SYSTEM_MODE];
        if(!lstLH.isEmpty() && lstLH[0].Application == 'MyCatfinancial Mobile App'){
            showCookieBanner = false;
            isMobile = true;
        }else{
           
            if(u.GC_ConsentTime1__c != NULL && (u.GC_ConsentTime1__c > System.now() - 365) )
            {
                showCookieBanner = false;
            }
        }
        system.debug('**showCookieBanner***'+showCookieBanner);
        Boolean isSandBox = [SELECT IsSandbox FROM Organization LIMIT 1].isSandbox;
        string fedId = u.FederationIdentifier;
        GC_Footer_Data footerData = new GC_Footer_Data(country, privacyStatementURL,dataPrivacyURL,isGuestUser,isSandBox,showCookieBanner, 
                                                            portalCountry,isMobile, fedId, u.Cat_Affiliation_Class__c, u.Cat_Affiliation_Code__c, u.Cat_Affiliation_Org_Code__c,
                                                            u.Cat_Affiliation_Org_Code__c, u.email, u.cws_Id__c, u.ContactId);
        return footerData;
    }

    /* This is a data wrapper class to pass footer Information to the lightning component. It implements the GC_Aattributeable
    class as inner classes can't be used in Aura responses without a stand alone super type.*/
    public class GC_Footer_Data {
        @AuraEnabled
        public String country {get;set;}
        /*ALM 3341 - Keith Baker 01/22 Release*/
        @AuraEnabled
        public String portalCountry {get;set;}
        @AuraEnabled
        public String privacyStatementLink {get;set;}
        @AuraEnabled
        public String dataPrivacyURL {get;set;}
        @AuraEnabled
        public Boolean isGuestUser {get;set;}
        @AuraEnabled
        public Boolean showCookieBanner {get;set;}
        @AuraEnabled
        public Boolean isSandbox {get;set;}
         @AuraEnabled
        public Boolean isMobile {get;set;}
        @AuraEnabled
        public String fedId {get;set;}
        @AuraEnabled
        public String affiliationOrgName {get;set;}
        @AuraEnabled
        public String affiliationOrgCode {get;set;}
        @AuraEnabled
        public String affClass {get;set;}
        @AuraEnabled
        public String affCode {get;set;}
        @AuraEnabled
        public String HEM {get;set;}
        @AuraEnabled
        public String loginId {get;set;}
        @AuraEnabled
        public String contactId {get;set;}

        /*public GC_Footer_Data(String country, String privacyStatementLink, String dataPrivacyURL, Boolean isGuestUser, String portalCountry,boolean isMobile, string fedId,
                                string affiliationOrgName, string affiliationOrgCode, string affClass, string affCode){
            this.country = country;
            this.privacyStatementLink = privacyStatementLink;
            this.dataPrivacyURL = dataPrivacyURL;
            this.isGuestUser = isGuestUser;
            this.portalCountry = portalCountry; //ALM 3341 - Keith Baker 01/22 Release
            this.isMobile = isMobile; //Added by Shankar for US#28091
            this.fedId = fedId;
        }*/
        public GC_Footer_Data(String country, String privacyStatementLink,String dataPrivacyURL, Boolean isGuestUser, Boolean isSandbox, Boolean showCookieBanner, String portalCountry,boolean isMobile, string fedId,
                                string affiliationOrgName, string affiliationOrgCode, string affClass, string affCode, string HEM, string loginId, string contactId){
            this.country = country;
            this.privacyStatementLink = privacyStatementLink;
            this.dataPrivacyURL = dataPrivacyURL;
            this.isGuestUser = isGuestUser;
            this.showCookieBanner = showCookieBanner;
            this.isSandbox = isSandbox;
            this.portalCountry = portalCountry; //ALM 3341 - Keith Baker 01/22 Release
            this.isMobile = isMobile; //Added by Shankar for US#28091
            this.fedId = fedId;
            this.affiliationOrgName = affiliationOrgName;
            this.affiliationOrgCode = affCode;
            this.affClass = affClass;
            this.affCode = affiliationOrgCode;
            this.HEM = getSha256(HEM);
            this.loginId = getSha256(loginId);
            this.contactId = contactId;
            //this.contactId = getSha256(contactId);
        }
    }
    
    public static String getSha256(String input)
    {
        String result = '';
        if (input != ''){
            Blob inputBlob = Blob.valueOf(input);
            Blob hash = Crypto.generateDigest('SHA-256', inputBlob);
            result = EncodingUtil.convertToHex(hash);
        }        
        return result;
    }

    @AuraEnabled
    public static GC_getWebchatData getWebchatData() {
        User userInfo = [SELECT ContactId,Contact.AccountID, Email, Id, Name, Portal_Country__c, Portal_Locale__c, Portal_Language__c FROM User WHERE ID = :UserInfo.getUserId() WITH USER_MODE]; //WITH SECURITY_ENFORCED
        String userCountry = GC_Utility.getCountry();
        Boolean isCustomerPortalUser = GC_Utility.isCustomerPortalUser();
        TW_MetaConfig metaConfig = GC_CC_FooterController.getTwilioConfig();
        TA_Country__c[] webchatEnabledCountries = [SELECT Name, GC_TW_IsWebChatEnabled__c FROM TA_Country__c WHERE GC_TW_IsWebChatEnabled__c = true WITH USER_MODE]; //WITH SECURITY_ENFORCED
        GC_getWebchatData webchatData = new GC_getWebchatData(userInfo, userCountry, isCustomerPortalUser, metaConfig, webchatEnabledCountries);
        system.debug('I made here' +webchatData );

        return webchatData;
    }

    public class GC_getWebchatData {
        @AuraEnabled
        public User userInfo {get;set;}
         @AuraEnabled
        public String userCountry {get;set;}
         @AuraEnabled
        public Boolean isCustomerPortalUser {get;set;}
         @AuraEnabled
        public TW_MetaConfig metaConfig {get;set;}
         @AuraEnabled
        public TA_Country__c[] webchatEnabledCountries {get;set;}
         

         public GC_getWebchatData(User userInfo, String userCountry, Boolean isCustomerPortalUser, TW_MetaConfig metaConfig, TA_Country__c[] webchatEnabledCountries){
            this.userInfo = userInfo;
            this.userCountry = userCountry;
            this.isCustomerPortalUser = isCustomerPortalUser;
            this.metaConfig = metaConfig;
            this.webchatEnabledCountries = webchatEnabledCountries;
            
        }
    }

    public class TW_MetaConfig {
        @AuraEnabled
        public String GC_TW_AccountSid {get;set;}
      	@AuraEnabled
		public String GC_TW_FlexFlowSid {get;set;}
      	@AuraEnabled
		public String GC_TW_WebchatAllowedCountries {get;set;}
      	@AuraEnabled
		public String GC_TW_WebchatAllowedLanguages {get;set;}
      	@AuraEnabled
		public String GC_TW_WebchatAllowedSites {get;set;}
      	@AuraEnabled
		public String GC_TW_PreEngagement_FormTitle {get;set;}
      	@AuraEnabled
		public String GC_TW_PreEngagement_NameCheckText {get;set;}
      	@AuraEnabled
		public String GC_TW_PreEngagement_FormSubmit {get;set;}
      	@AuraEnabled
		public String GC_TW_PreEngagement_FormSubmitInProgress {get;set;}
      	@AuraEnabled
		public String GC_TW_PreEngagement_NameCheckRadioYes {get;set;}
      	@AuraEnabled
		public String GC_TW_PreEngagement_NameCheckRadioNo {get;set;}
      	@AuraEnabled
		public String GC_TW_PreEngagement_FieldRequired {get;set;}
      	@AuraEnabled
		public String GC_TW_PreEngagement_DepartmentTitle {get;set;}
      	@AuraEnabled
		public String GC_TW_PreEngagement_DepartmentDDSelect {get;set;}
      	@AuraEnabled
		public String GC_TW_PreEngagement_DepartmentDDCatCard {get;set;}
      	@AuraEnabled
		public String GC_TW_PreEngagement_DepartmentDDLoanLease {get;set;}
      	@AuraEnabled
		public String GC_TW_PreEngagement_ProblemStatementText {get;set;}
      	@AuraEnabled
		public String GC_TW_PreEngagement_ProblemStatementPlaceholder {get;set;}
      	@AuraEnabled
		public String GC_TW_AfterHoursMainTitle {get;set;}
      	@AuraEnabled
		public String GC_TW_AfterHoursText {get;set;}
      	@AuraEnabled
		public String GC_TW_AfterHoursButtonText {get;set;}
      	@AuraEnabled
		public String GC_TW_AgentsUnavailableMainTitle {get;set;}
      	@AuraEnabled
		public String GC_TW_AgentsUnavailableText {get;set;}
      	@AuraEnabled
		public String GC_TW_AgentsUnavailableButtonText {get;set;}
      	@AuraEnabled
		public String GC_TW_PreEngagementHeaderTitle {get;set;}
      	@AuraEnabled
		public String GC_TW_PredefinedChatMessageAuthorName {get;set;}
      	@AuraEnabled
		public String GC_TW_PredefinedChatMessageBody1 {get;set;}
      	@AuraEnabled
		public String GC_TW_EntryPointTagline {get;set;}
      	@AuraEnabled
		public String GC_TW_ChatWelcomeMessage {get;set;}
      	@AuraEnabled
		public String GC_TW_PredefinedChatMessageBody2 {get;set;}
      	@AuraEnabled
		public String GC_TW_MessageCanvasTrayContentHeader {get;set;}
      	@AuraEnabled
		public String GC_TW_MessageCanvasTrayContentBody {get;set;}
      	@AuraEnabled
		public String GC_TW_BrandColor1 {get;set;}
      	@AuraEnabled
		public String GC_TW_BrandTextColor {get;set;}
      	@AuraEnabled
		public String GC_TW_BrandBackgroundColor {get;set;}
      	@AuraEnabled
		public String GC_TW_MessageCanvasTrayContentText {get;set;}
      	@AuraEnabled
		public String GC_TW_FaqLink {get;set;}
      	@AuraEnabled
		public String GC_TW_FaqLinkText {get;set;}
      	@AuraEnabled
		public String GC_TW_AfterHoursText2 {get;set;}
      	@AuraEnabled
		public String GC_TW_AgentsUnavailableText2 {get;set;}
      	@AuraEnabled
		public String GC_TW_LoadingMessage {get;set;}
        @AuraEnabled
        public String GC_TW_PreEngagement_Name_Place_Holder {get;set;}
        @AuraEnabled
        public String GC_TW_PreEngagement_Name_Text {get;set;}
        @AuraEnabled
        public String GC_TW_Deployment_Key {get;set;}
        @AuraEnabled 
        public String GC_TW_AfterHoursURL {get;set;}
        @AuraEnabled
        public String GC_TW_AgentsAvailabilityURL {get;set;}
        @AuraEnabled
        public String GC_TW_BaseURL {get;set;}
           
        public TW_MetaConfig(GC_TW_TwilioConfiguration__mdt twConfig){
            this.GC_TW_AccountSid = twConfig.GC_TW_AccountSid__c;
            this.GC_TW_AfterHoursButtonText = twConfig.GC_TW_AfterHoursButtonText__c;
            this.GC_TW_AfterHoursMainTitle = twConfig.GC_TW_AfterHoursMainTitle__c;
            this.GC_TW_AfterHoursText = twConfig.GC_TW_AfterHoursText__c;
            this.GC_TW_AfterHoursText2 = twConfig.GC_TW_AfterHoursText2__c;
            this.GC_TW_AgentsUnavailableButtonText = twConfig.GC_TW_AgentsUnavailableButtonText__c;
            this.GC_TW_AgentsUnavailableMainTitle = twConfig.GC_TW_AgentsUnavailableMainTitle__c;
            this.GC_TW_AgentsUnavailableText = twConfig.GC_TW_AgentsUnavailableText__c;
            this.GC_TW_AgentsUnavailableText2 = twConfig.GC_TW_AgentsUnavailableText2__c;
            this.GC_TW_BrandBackgroundColor = twConfig.GC_TW_BrandBackgroundColor__c;
            this.GC_TW_BrandColor1 = twConfig.GC_TW_BrandColor1__c;
            this.GC_TW_BrandTextColor = twConfig.GC_TW_BrandTextColor__c;
            this.GC_TW_ChatWelcomeMessage = twConfig.GC_TW_ChatWelcomeMessage__c;
            this.GC_TW_EntryPointTagline = twConfig.GC_TW_EntryPointTagline__c;
            this.GC_TW_FaqLink = twConfig.GC_TW_FaqLink__c;
            this.GC_TW_FaqLinkText = twConfig.GC_TW_FaqLinkText__c;
            this.GC_TW_FlexFlowSid = twConfig.GC_TW_FlexFlowSid__c;
            this.GC_TW_LoadingMessage = twConfig.GC_TW_LoadingMessage__c;
            this.GC_TW_MessageCanvasTrayContentBody = twConfig.GC_TW_MessageCanvasTrayContentBody__c;
            this.GC_TW_MessageCanvasTrayContentHeader = twConfig.GC_TW_MessageCanvasTrayContentHeader__c;
            this.GC_TW_MessageCanvasTrayContentText = twConfig.GC_TW_MessageCanvasTrayContentText__c;
            this.GC_TW_PreEngagementHeaderTitle = twConfig.GC_TW_PreEngagementHeaderTitle__c;
            this.GC_TW_PredefinedChatMessageAuthorName = twConfig.GC_TW_PredefinedChatMessageAuthorName__c;
            this.GC_TW_PredefinedChatMessageBody1 = twConfig.GC_TW_PredefinedChatMessageBody1__c;
            this.GC_TW_PredefinedChatMessageBody2 = twConfig.GC_TW_PredefinedChatMessageBody2__c;
            this.GC_TW_PreEngagement_DepartmentDDCatCard = twConfig.GC_TW_PreEngagement_DepartmentDDCatCard__c;
            this.GC_TW_PreEngagement_DepartmentDDLoanLease = twConfig.GC_TW_PreEngagement_DepartmentDDLoanLeas__c;
            this.GC_TW_PreEngagement_DepartmentDDSelect = twConfig.GC_TW_PreEngagement_DepartmentDDSelect__c;
            this.GC_TW_PreEngagement_DepartmentTitle = twConfig.GC_TW_PreEngagement_DepartmentTitle__c;
            this.GC_TW_PreEngagement_FieldRequired = twConfig.GC_TW_PreEngagement_FieldRequired__c;
            this.GC_TW_PreEngagement_FormSubmit = twConfig.GC_TW_PreEngagement_FormSubmit__c;
            this.GC_TW_PreEngagement_FormSubmitInProgress = twConfig.GC_TW_PreEngagement_FormSubmitInProgress__c;
            this.GC_TW_PreEngagement_FormTitle = twConfig.GC_TW_PreEngagement_FormTitle__c;
            this.GC_TW_PreEngagement_NameCheckRadioNo = twConfig.GC_TW_PreEngagement_NameCheckRadioNo__c;
            this.GC_TW_PreEngagement_NameCheckRadioYes = twConfig.GC_TW_PreEngagement_NameCheckRadioYes__c;
            this.GC_TW_PreEngagement_NameCheckText = twConfig.GC_TW_PreEngagement_NameCheckText__c;
            this.GC_TW_PreEngagement_ProblemStatementPlaceholder = twConfig.GC_TW_PreEngagement_ProblemStatementPlac__c;
            this.GC_TW_PreEngagement_ProblemStatementText = twConfig.GC_TW_PreEngagement_ProblemStatementText__c;
            this.GC_TW_WebchatAllowedCountries = twConfig.GC_TW_WebchatAllowedCountries__c;
            this.GC_TW_WebchatAllowedLanguages = twConfig.GC_TW_WebchatAllowedLanguages__c;
            this.GC_TW_WebchatAllowedSites = twConfig.GC_TW_WebchatAllowedSites__c;
            this.GC_TW_PreEngagement_Name_Place_Holder = twConfig.GC_TW_PreEngagement_Name_Place_Holder__c;
            this.GC_TW_PreEngagement_Name_Text = twConfig.GC_TW_PreEngagement_Name_Text__c;
            this.GC_TW_Deployment_Key = twConfig.GC_TW_Deployment_Key__c;
            this.GC_TW_AfterHoursURL = twConfig.GC_TW_AfterHoursURL__c;
            this.GC_TW_AgentsAvailabilityURL = twConfig.GC_TW_AgentsAvailabilityURL__c;
            this.GC_TW_BaseURL = twConfig.GC_TW_BaseURL__c;
            
        }
    }

    @AuraEnabled
    public static String getBusinessHours() {
        return GC_Twilio_Callout.makeTwilioCall('Business Hours', null);
    }

    @AuraEnabled
    public static String getActiveAgents(String queueName) {
        return GC_Twilio_Callout.makeTwilioCall('Active Agents', queueName);
    }
    
    @AuraEnabled
    public static TW_MetaConfig getTwilioConfig() {
        GC_CC_FooterController.MetadataController mdc = new GC_CC_FooterController.MetadataController();
        return mdc.getTwilioConfig();
    }

    @AuraEnabled
    public static Boolean checkConsoleLogStatus() {
        JS_Setting__mdt jsSetting = JS_Setting__mdt.getInstance('ConsoleLog');
        if (jsSetting != null) {
            return jsSetting.Disabled__c;
        }
        return false;      
    }
    @AuraEnabled
    public static String getMarketingPreferencesLink(){
        GC_CC_FooterController.MetadataController mdc = new GC_CC_FooterController.MetadataController();
        return mdc.getOneTrustURL(manageMarketingLink);
    }
    @AuraEnabled
     public static TA_Country__c getCountrySettings(){
         return GC_Utility.getCountrySettings(); 
     }
     
    @AuraEnabled
    public static String getManagePersonalInformationLink(){
        GC_CC_FooterController.MetadataController mdc = new GC_CC_FooterController.MetadataController();
        return mdc.getOneTrustURL(managePersonalInformation);
    }

    @AuraEnabled
    public static String getPrivacyLink(){
        GC_CC_FooterController.MetadataController mdc = new GC_CC_FooterController.MetadataController();
        return mdc.getOneTrustURL(privacyLink);
    }
     
    @AuraEnabled
    public static FeedbackWrapper getFeedbackLink() {
        FeedbackWrapper result = new FeedbackWrapper();
        Boolean isInternalUser = GC_Utility.isInternalPortalUser();
        TA_Country__c country = getCountrySettings();
        if (country != null && country.GC_Give_Feedback_Footer__c && !isInternalUser) {
            result.isfeedbackEnabled = country.GC_Give_Feedback_Footer__c;
        } else {
            result.isfeedbackEnabled = false;
        }
        GC_CC_FooterController.MetadataController mdc = new GC_CC_FooterController.MetadataController();
        result.giveFeedbackURL = mdc.getOneTrustURL(giveFeedbackLink);
        return result;
    }

    private without sharing class MetadataController {
        private String getOneTrustURL(String label){
            String urlToReturn;
            try{
                OneTrust_Qualtrics__mdt customMetadataRecord = [SELECT Value__c FROM OneTrust_Qualtrics__mdt WHERE Label = :String.escapeSingleQuotes(label) WITH USER_MODE LIMIT 1];
                urlToReturn = customMetadataRecord.Value__c;
            } catch(Exception e){
                System.debug('error retrieving onetrust url => [' + e.getLineNumber() + ']' + e.getMessage());
            }
            return urlToReturn;
        }
        private TW_MetaConfig getTwilioConfig(){
            TW_MetaConfig twMetadata;
            try {
                GC_TW_TwilioConfiguration__mdt twilioMetaConfig = [
                    SELECT Label, GC_TW_AccountSid__c,GC_TW_FlexFlowSid__c,GC_TW_WebchatAllowedCountries__c,GC_TW_WebchatAllowedLanguages__c,GC_TW_WebchatAllowedSites__c,
                            GC_TW_PreEngagement_FormTitle__c,GC_TW_PreEngagement_NameCheckText__c,GC_TW_PreEngagement_FormSubmit__c,GC_TW_PreEngagement_FormSubmitInProgress__c,
                            GC_TW_PreEngagement_NameCheckRadioYes__c,GC_TW_PreEngagement_NameCheckRadioNo__c,GC_TW_PreEngagement_FieldRequired__c,
                            GC_TW_PreEngagement_DepartmentTitle__c,GC_TW_PreEngagement_DepartmentDDSelect__c,GC_TW_PreEngagement_DepartmentDDCatCard__c,
                            GC_TW_PreEngagement_DepartmentDDLoanLeas__c,GC_TW_PreEngagement_ProblemStatementText__c,GC_TW_PreEngagement_ProblemStatementPlac__c,
                            GC_TW_AfterHoursMainTitle__c,GC_TW_AfterHoursText__c,GC_TW_AfterHoursButtonText__c,GC_TW_AgentsUnavailableMainTitle__c,
                            GC_TW_AgentsUnavailableText__c,GC_TW_AgentsUnavailableButtonText__c,GC_TW_PreEngagementHeaderTitle__c,GC_TW_PredefinedChatMessageAuthorName__c,
                            GC_TW_PredefinedChatMessageBody1__c,GC_TW_EntryPointTagline__c,GC_TW_ChatWelcomeMessage__c,GC_TW_PredefinedChatMessageBody2__c,
                            GC_TW_MessageCanvasTrayContentHeader__c,GC_TW_MessageCanvasTrayContentBody__c,GC_TW_BrandColor1__c,GC_TW_BrandTextColor__c,
                            GC_TW_BrandBackgroundColor__c,GC_TW_MessageCanvasTrayContentText__c,GC_TW_FaqLink__c,GC_TW_FaqLinkText__c,GC_TW_AfterHoursText2__c,
                            GC_TW_AgentsUnavailableText2__c,GC_TW_LoadingMessage__c, GC_TW_PreEngagement_Name_Place_Holder__c,GC_TW_PreEngagement_Name_Text__c, GC_TW_Deployment_Key__c,
                            GC_TW_AfterHoursURL__c, GC_TW_AgentsAvailabilityURL__c, GC_TW_BaseURL__c
                    FROM GC_TW_TwilioConfiguration__mdt WHERE Label ='Twilio Configuration' WITH USER_MODE
                ]; //WITH SECURITY_ENFORCED
                twMetadata = new TW_MetaConfig(twilioMetaConfig);
            } catch(Exception e){
                System.debug('error retrieving twilio metadata => [' + e.getLineNumber() + ']' + e.getMessage());
            }
            return twMetadata;
        }
    }
    
    public class FeedbackWrapper {
        @AuraEnabled public Boolean isfeedbackEnabled { get; set; }
        @AuraEnabled public String giveFeedbackURL { get; set; }
        
    }

   
}