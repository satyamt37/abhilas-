/**
 * @description       : 
 * @author            : Karl Houseknecht
 * @group             : 
 * @last modified on  : 09-17-2025
 * @last modified by  : Karl Houseknecht
**/
public with sharing class GC_Utility {
    public static final string DEFAULT_LOCALE = 'en_US';
    public static final string DEFAULT_COUNTRY = 'US';
    public static final string GUEST_USER_TYPE = 'guest';
    public static final string MYCATFINANCIAL_SITE_NAME = 'MyCATFinancial';
    public static final string MYCATFINANCIAL_BASE_URL_KEY = 'GC_MyCATFinancial_Base_Url';
    public static final string RETAIL_INQTYPE = 'Lease/Loan Account Inquiry';
    public static final string CATCARD_INQTYPE = 'Cat Card Inquiry';
    public static final string CVA_INQTYPE = 'Customer Value Agreements';
    public static final string CATVANTAGE_INQTYPE = 'Cat Vantage Rewards Inquiry';
    public static final String CAT_INSINQTYPE = 'Cat Insurance Inquiry';
    public static final String NZ = 'NZ';
    public static final String AU = 'AU';
    public static final Integer FORTYFIVEDAYS = 45;
    
    public static User currentUser {
        get {
            if ((currentUser != null && currentUser.Id != UserInfo.getUserId()) || currentUser == null) { 
                currentUser = new User();
                list<User> prescreenedUser = [ 
                    SELECT Id, Name, Phone, Email, SmallPhotoUrl, UserType,
                    Portal_Country__c, Portal_Locale__c, Portal_Language__c,
                    Country__c, LocaleSidKey, LanguageLocaleKey,Contact.AccountId,
                    AccountId, ContactId, Contact.Email, Contact.Phone
                    FROM User
                    WHERE Id = :UserInfo.getUserId()
                ];
                system.debug('GC_Utility --> '+prescreenedUser[0].ContactId);
                SObjectAccessDecision decision = Security.stripInaccessible(
                                     AccessType.READABLE,
                                     prescreenedUser);
                if (decision.getRecords().size()>0){
                    currentUser = (User) decision.getRecords()[0];
                }
            }
            return currentUser;
        }
        private set;
    }
    
    public static Account currentUserAccount {
        get {
            if (currentUserAccount == null){
                if(GC_Utility.currentUser.AccountId != null) {
                    currentUserAccount = new Account();
                    list<Account> PreScreenedAccounts = [
                        SELECT Id, Name, RecordTypeId, CCAN__c
                        FROM Account
                        WHERE Id = :GC_Utility.currentUser.AccountId
                    ];
                    SObjectAccessDecision decision = Security.stripInaccessible(
                                     AccessType.READABLE,
                                     PreScreenedAccounts);
                    if (decision.getRecords().size()>0){
                        currentUserAccount = (Account) decision.getRecords()[0];
                    }
                }
                else{
                    currentUserAccount = new Account();
                }
            }
            return currentUserAccount;
        }
        private set;
    }
    
     public static String currentUserCountry{
        get{
           // if((currentUser.Id != UserInfo.getUserId()) || currentUserCountry == null){
                currentUserCountry = String.isNotBlank(currentUser.Portal_Country__c) ?
                    currentUser.Portal_Country__c : GC_Utility.getCountryCode(currentUser.LocaleSidKey);
            //}
            return currentUserCountry;
        }
        private set;
    }
    
     public static String currentUserLanguage{
        get{
            //if(currentUserLanguage == null || currentUser.Id != UserInfo.getUserId()){
                currentUserLanguage = String.isNotBlank(currentUser.Portal_Locale__c) ?
                    currentUser.Portal_Locale__c : GC_Utility.getCountryCode(currentUser.LanguageLocaleKey);
            //}
            return currentUserLanguage;
        }
        private set;
    }
    
    public static string getCurrencyCode(string countryCode) {
        //4B's_51649 Changes.
        //return [select GP_Currency_Code__c from TA_Country__c where Country_Code__c = :countryCode].GP_Currency_Code__c;
        TA_Country__c countrySettings = getCountrySettings(countryCode);
        return countrySettings.GP_Currency_Code__c;
    }
    
    public static boolean isBadLegalStatus(string contStatus, TA_Country__c settings) {
        if (settings.GP_Restricted_Legal_Status_Codes__c != null && (new Set < String > ((settings.GP_Restricted_Legal_Status_Codes__c).split(';'))).contains(contStatus)) {
            System.debug('restricted legal code...');
            return true;
        }
        return false;
    }
    
    public static String getOpenItemsVerbage() {
        String countryCode;
        String langCode;
        string OpenItemsVerbage;
        
        string locale = GP_Utility.getUsersPortalLocale();
        langCode = ((locale.contains('_')) ? locale.split('_')[0] : locale);
        
        if (UserInfo.getUserType().equalsIgnoreCase('guest')) {
            countryCode = GP_Utility.getCountryCode(GP_Utility.getLocale());
        } else {
            countryCode = GP_Utility.getUsersPortalCountry();
        }
        
        list < GP_CountrySettings__c > vals = GP_CountrySettings__c.getall().values();
        
        for (GP_CountrySettings__c con: vals) {
            if (con.GP_Country_Code__c.equalsIgnoreCase(countryCode)) {
                
                if (langCode.equalsIgnorecase('en')) {
                    OpenItemsVerbage = con.GP_OpenItemDetailsVerbage__c;
                } else {
                    OpenItemsVerbage = con.GP_OpenItemDetailsVerbage2__c;
                }
                return OpenItemsVerbage;
            }
        }
        return '';
    }
    /*
     * This is the new Method  to dynmaically use the values from CMT and used for user creation for B2C 
     * prod Issue : When user is regsitering through portals and trying to login into mcf , as localesid Key is standard field and supports only SF values, ues the meatdata to map the 
     * incoming value to SF value
     */ 
    public static string reMapLocaleNew(string locale, boolean isLanguage) {
        string validLocale = locale;
        string countryCode = locale.right(2);
        //PortalLocale__mdt localeRecord = PortalLocale__mdt.getInstance(locale);
        //4B's_51649 Added WITH USER_MODE
        list<GC_GlobalGatewaySetting__mdt> localeRecord = [SELECT Id,DeveloperName,MasterLabel, countryCode__c,Lang1__c,Lang2__c,Lang3__c,Lang4__c,Loc1__c,Loc2__c,Loc3__c,Loc4__c,Region__c,SFSupportedLanguage1__c,SFSupportedValue1__c,SFSupportedLanguage2__c,SFSupportedValue2__c,SFSupportedLanguage3__c,SFSupportedValue3__c,SFSupportedLanguage4__c,SFSupportedValue4__c from GC_GlobalGatewaySetting__mdt where countryCode__c =:countryCode  WITH USER_MODE];
        if(!localeRecord.isEmpty()){
            GC_GlobalGatewaySetting__mdt rec = localeRecord[0];
            if(isLanguage){
                if(rec.Loc1__c == validLocale) {
                    validLocale = rec.SFSupportedLanguage1__c;
                } else if(rec.Loc2__c == validLocale) {
                    validLocale = rec.SFSupportedLanguage2__c;
                } else if(rec.Loc3__c != null && rec.Loc3__c == validLocale) {
                    validLocale = rec.SFSupportedLanguage3__c;
                } else if(rec.Loc4__c != null && rec.Loc4__c == validLocale) {
                    validLocale = rec.SFSupportedLanguage4__c;
                } else {
                    validLocale = rec.SFSupportedLanguage1__c;
                }
            }else{
                if(rec.Loc1__c == validLocale) {
                    validLocale = rec.SFSupportedValue1__c;
                } else if(rec.Loc2__c == validLocale) {
                    validLocale = rec.SFSupportedValue2__c;
                } else if(rec.Loc3__c != null && rec.Loc3__c == validLocale) {
                    validLocale = rec.SFSupportedValue3__c;
                } else if(rec.Loc4__c != null && rec.Loc4__c == validLocale) {
                    validLocale = rec.SFSupportedValue4__c;
                } else {
                    validLocale = rec.SFSupportedValue1__c;
                }
            }
        }else{
            system.debug('**New locale found***');
            //4B's_51649 Added WITH USER_MODE
            list<GC_GlobalGatewaySetting__mdt> defaultRecord = [SELECT Id,DeveloperName,MasterLabel,  countryCode__c,Lang1__c,Lang2__c,Loc1__c,Loc2__c,Region__c,SFSupportedLanguage1__c,SFSupportedValue1__c,SFSupportedLanguage2__c,SFSupportedValue2__c from GC_GlobalGatewaySetting__mdt where countryCode__c = 'US' WITH USER_MODE];
            validLocale = !defaultRecord.isEmpty() ? defaultRecord[0].SFSupportedValue1__c : locale;
        }
        return validLocale;
    } 
    
    public static string reMapLocale(string locale, boolean isLanguage) {
        string validLocale = locale;
        string [] englishLocalesToReMap = new String[]{'en_BS','en_BZ','en_BR','en_HT','en_IE','en_JM','en_MY','en_NL','en_OM','en_PH','en_PR','en_SR','en_SG','en_TH','en_TT','en_AE','en_ID'};
        string [] spanishLocalesToReMap = new String[]{'es_AR','es_BS','es_BZ','es_BO','es_CL','es_CO','es_CR','es_DO','es_EC','es_SV','es_GT','es_HT','es_HN','es_JM','es_NI','es_PA','es_PY','es_PE','es_PR','es_SR','es_TT','es_UY','en_MX'};
        string [] chineseLocalesToReMap = new String[]{'zh_SG'};
        string [] CEAEnglishLocalesToReMap = new String[]{'en_DE','en_AT','en_CH'};
        string [] CEAGermanLocalesToReMap = new String[]{'de_DE','de_AT'};
        string [] SwizFrenchLocalesToReMap = new String[]{'fr_CH'};
        string [] SwizItalianLocalesToReMap = new String[]{'it_CH'};
        string [] ItalianLocalesToReMap = new String[]{'it_IT'};
        string [] PortugueseLocalesToReMap = new String[]{'pt_PT'};
        string [] SpainLocalesToReMap = new String[]{'es_ES'}; 
            
        
                   
        if(englishLocalesToReMap.contains(locale)) {
            validLocale = 'en_GB';
        } else if(spanishLocalesToReMap.contains(locale)){
            validLocale = 'es_MX';
        } else if(SpainLocalesToReMap.contains(locale)){
            validLocale = 'es';
        } else if(CEAEnglishLocalesToReMap.contains(locale)){
            validLocale = 'en_GB';
        } else if(CEAGermanLocalesToReMap.contains(locale)){
            validLocale = 'de';
        } else if(SwizFrenchLocalesToReMap.contains(locale)){
            validLocale = 'fr_CH';
        } else if(SwizItalianLocalesToReMap.contains(locale)){
            validLocale = 'it_CH';
        } else if(ItalianLocalesToReMap.contains(locale)){
            validLocale = 'it';
        } else if(PortugueseLocalesToReMap.contains(locale)){
            validLocale = 'pt_PT';
        } else if(chineseLocalesToReMap.contains(locale)){
            validLocale = 'zh_CN';
        } else if(isLanguage && locale== 'fr_FR'){
            validLocale = 'fr';
        } else if(isLanguage && locale== 'ja_JP'){
            validLocale = 'ja';
        } else if(isLanguage && locale== 'th_TH'){
            validLocale = 'th';
        } else if(isLanguage && locale== 'en_NZ'){
            validLocale = 'en_AU';
         } else if(isLanguage && locale== 'in'){  //Change for US 66665
            validLocale = 'in_ID';
        } 
        return validLocale;
    }
    
    public static string getLocale(string browserLanguage, string localeCookie) {
        if (!UserInfo.getUserType().equalsIgnoreCase(GUEST_USER_TYPE)) {
            return UserInfo.getLocale();
        }
        else if (localeCookie != null) {
            return localeCookie;
        }
        else if (browserLanguage != null) {
            return sanitizeBrowserLanguage(browserLanguage);
        }
        else {
            return DEFAULT_LOCALE;
        }
    }
    
    public static string getCountryFromCookie(string localeCookie) {
        if (localeCookie != null) {
            return getCountryCode(localeCookie);
        }
        else {
            return DEFAULT_COUNTRY;
        }
    }
    
    public static string sanitizeBrowserLanguage(string browserLanguage) {
        string sanitizedBrowserLanguage = null;
        if (String.isNotBlank(browserLanguage)) {
            sanitizedBrowserLanguage = browserLanguage.replace('-', '_');
            
            if (sanitizedBrowserLanguage.equalsIgnoreCase('en')) {
                sanitizedBrowserLanguage = 'en_US';
            }
            else if (sanitizedBrowserLanguage.equalsIgnoreCase('es')) {
                sanitizedBrowserLanguage = 'es_MX';
            }
        }
        
        return sanitizedBrowserLanguage;
    }
    
    public static String getLanguageCode(String locale) {
        String languageCode = '';
        if (locale.contains('_')) {
            String[] locale1 = locale.split('_');
            languageCode = locale1[0].toLowerCase();
        }
        else {
            languageCode = locale.toLowerCase();
        }
        return languageCode;
    }
    
    public static String getCountryCode(String locale) {
        String countryCode = '';
        if(locale.contains('_')) {
            String[] locale1 = locale.split('_');
            countryCode = locale1[1].toUpperCase();
        }
        else if(locale.equals('ja')){
            countryCode = 'JP';
        }
        else {
            countryCode = locale.toUpperCase();
        }
        return countryCode;
        
    }
    
    public static string getPortalCountry(string source, string branchCode){
        if (source == 'CN_CCFL_OU'){
            return 'CN';
        }
        
        if (branchCode == null){
            return source;
        }
        
        integer codeEndIndex = branchCode.indexOf(' ');
        branchCode = branchCode.substring(0,codeEndIndex);
        
        //Check and see if contract branch is one of the "variant " countries
        CP_Branches__c branch = CP_Branches__c.getInstance(branchCode);
        if (branch != null){
            return branch.Country_Name__c;
        }
        else{
            return source;
        }
    }
    
    public static String getLanguageStr(String langCode) {
    if (String.isBlank(langCode)) {
        return '';
    }

    String validCode = langCode.trim();
    String countryCode;

    if (validCode.contains('_')) {
        countryCode = validCode.split('_')[1].toUpperCase();
    } else if (validCode.equalsIgnoreCase('in') || validCode.equalsIgnoreCase('id')) {
        countryCode = 'ID';
    } else {
        countryCode = validCode.length() >= 2 ? validCode.right(2).toUpperCase() : validCode.toUpperCase();
    }

    List<GC_GlobalGatewaySetting__mdt> localeRecord = [
        SELECT Lang1__c, Lang2__c, Lang3__c, Lang4__c,
               SFSupportedLanguage1__c, SFSupportedValue1__c,
               SFSupportedLanguage2__c, SFSupportedValue2__c,
               SFSupportedLanguage3__c, SFSupportedLanguage4__c,
               SFSupportedValue3__c, SFSupportedValue4__c
        FROM GC_GlobalGatewaySetting__mdt
        WHERE countryCode__c = :countryCode
        WITH USER_MODE
    ];
    if (!localeRecord.isEmpty()) {
        GC_GlobalGatewaySetting__mdt record = localeRecord[0];

        if (record.SFSupportedLanguage1__c == validCode || record.SFSupportedValue1__c == validCode) {
            return record.Lang1__c;
        } else if (record.SFSupportedLanguage2__c == validCode || record.SFSupportedValue2__c == validCode) {
            return record.Lang2__c;
        } else if (record.SFSupportedLanguage3__c == validCode || record.SFSupportedValue3__c == validCode) {
            return record.Lang3__c;
        } else if (record.SFSupportedLanguage4__c == validCode || record.SFSupportedValue4__c == validCode) {
            return record.Lang4__c;
        }
    }

    // Fallback for language-only or locale-style codes based on metadata mapping.
    List<GC_GlobalGatewaySetting__mdt> languageOnlyRecord = [
        SELECT Lang1__c, Lang2__c, Lang3__c, Lang4__c,
               SFSupportedLanguage1__c, SFSupportedLanguage2__c,
               SFSupportedLanguage3__c, SFSupportedLanguage4__c,
               SFSupportedValue1__c, SFSupportedValue2__c,
               SFSupportedValue3__c, SFSupportedValue4__c
        FROM GC_GlobalGatewaySetting__mdt
        WITH USER_MODE
    ];
    for (GC_GlobalGatewaySetting__mdt record : languageOnlyRecord) {
        if (record.SFSupportedLanguage1__c == validCode || record.SFSupportedValue1__c == validCode) {
            return record.Lang1__c;
        } else if (record.SFSupportedLanguage2__c == validCode || record.SFSupportedValue2__c == validCode) {
            return record.Lang2__c;
        } else if (record.SFSupportedLanguage3__c == validCode || record.SFSupportedValue3__c == validCode) {
            return record.Lang3__c;
        } else if (record.SFSupportedLanguage4__c == validCode || record.SFSupportedValue4__c == validCode) {
            return record.Lang4__c;
        }
    }

    // Final defensive fallback to avoid blank labels for Indonesia language options
    // when incoming values are locale-style or language-style variants.
    if (validCode.equalsIgnoreCase('in') || validCode.equalsIgnoreCase('id') ||
        validCode.equalsIgnoreCase('in_ID') || validCode.equalsIgnoreCase('id_ID')) {
        return System.Label.GC_Bahasa_lang;
    }
    if (validCode.equalsIgnoreCase('en_ID') || validCode.equalsIgnoreCase('en_MY')) {
        return System.Label.GP_English;
    }

    return '';
    }
    
    public static boolean isDealerPortalUser() {
        //System.debug('isDealerPortalUser: Dealer Logged-In Profile ID = ' + GP_Properties__c.getInstance('Dealer Logged-In Profile ID').value__c);
        //System.debug('isDealerPortalUser: Portal Partner ID = ' + GP_Properties__c.getInstance('Portal Partner ID').value__c);
        
        Boolean result = false;
        if (GP_Properties__c.getInstance('Dealer Logged-In Profile ID') != null) {
            result = result || UserInfo.getProfileId() == GP_Properties__c.getInstance('Dealer Logged-In Profile ID').value__c;
        }
        
        if (GP_Properties__c.getInstance('Portal Partner ID') != null) {
            result = result || UserInfo.getProfileId() == GP_Properties__c.getInstance('Portal Partner ID').value__c;
        }
        return result;
    }

    public static boolean isVendorPortalUser(){
        
        String userProfileId = UserInfo.getProfileId();
        Boolean result = false;

        if(GP_Properties__c.getInstance('Vendor Profile ID') != null){
            result = result || UserInfo.getProfileId() == GP_Properties__c.getInstance('Vendor Profile ID').value__c;
        }

        return result;
    }
    
    public static boolean isInternalPortalUser() {
       // System.debug('UserInfo.getProfileId():' + UserInfo.getProfileId());
        //System.debug('UserInfo.getUserType():' + UserInfo.getUserType());
        return (UserInfo.getProfileId() == GP_Properties__c.getInstance('Admin Profile ID').value__c ||
                UserInfo.getUserType() == 'Standard' ||
                UserInfo.getProfileId() == GP_Properties__c.getInstance('NABC Profile ID').value__c 
               ); //|| UserInfo.getProfileId() == GP_Properties__c.getInstance('OEBS Profile ID').value__c); //fusteeb per ca 6153
    }
    
    public static boolean isCustomerPortalUser() {
        Id prospectAccountRecordTypeId =  Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Prospect_Account_Type').getRecordTypeId();
        
        return (UserInfo.getProfileId() == GP_Properties__c.getInstance('Portal Manager Overage ID').value__c || UserInfo.getProfileId() == GP_Properties__c.getInstance('FPD-Customer Community').value__c) &&
            GC_Utility.currentUserAccount.RecordTypeId != prospectAccountRecordTypeId;
    }
    
    public static boolean isProspectivePortalUser() {
        //System.debug('UserInfo.getProfileId():' + GP_Properties__c.getInstance('Portal Manager Overage ID').value__c);
        Id prospectAccountRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Prospect_Account_Type').getRecordTypeId();
        return (UserInfo.getProfileId() == GP_Properties__c.getInstance('Portal Manager Overage ID').value__c || UserInfo.getProfileId() == GP_Properties__c.getInstance('FPD-Customer Community').value__c) &&
            GC_Utility.currentUserAccount.RecordTypeId == prospectAccountRecordTypeId;
    }
    
    
    /* Start PERF 6056 16-Nov-2020  to check the user is a Commercial Customer user or not*/
    public static boolean isCommercialCustomerPortalUser() {
        Id commercialAccountRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Commercial_Account_Type').getRecordTypeId();
        return (UserInfo.getProfileId() == GP_Properties__c.getInstance('Portal Manager Overage ID').value__c || UserInfo.getProfileId() == GP_Properties__c.getInstance('FPD-Customer Community').value__c) &&
            GC_Utility.currentUserAccount.RecordTypeId == commercialAccountRecordTypeId;
    }
    /*End PERF 16-Nov-2020 to check the user is a Commercial Customer user or not*/
    
    
    public static boolean isGuestUser() {
        //System.debug('UserInfo.getUserType()' + UserInfo.getUserType());
        return UserInfo.getUserType() == 'Guest';
    }
    
    public static string getQuickRemitAppName() {
        GP_CountrySettings__c settings = getCountryCustomSettings();
        return settings.QuickRemitAppName__c;
    }
    public static GP_CountrySettings__c getCountryCustomSettings() {
        string country = getCountry();
        string country_name = getCountryName(country);
        return GP_CountrySettings__c.getInstance(country_name);
    }
    
    public static String getCountry() {
        return String.isNotBlank(GC_RegistrationUtil.currentUser.Portal_Country__c) ?
            GC_RegistrationUtil.currentUser.Portal_Country__c : GC_RegistrationUtil.currentUser.Country__c;
    }
    
    public static String getCountryName(String countryCode) {
        return [SELECT Name FROM TA_Country__c WHERE Country_Code__c = :countryCode limit 1].Name;
    }
    
    
    
    
    /**
* @author  salesforce.com
* @date    7/31/18
*
* @description Code migrated from GP_Utility and converted to work with Lightning
*
* @return
*
* @changes
* -----------------------------------------------------------------------------
* Date         Developer           Description
* -----------------------------------------------------------------------------
* 7/31/18      salesforce.com      Migrated from GP_Utility
*/
    public static TA_Country__c getCountrySettings() {
        String currentCountry = currentUserCountry;
        return getCountrySettings(currentCountry);
    }
    
    /**
* @author  salesforce.com
* @date    7/31/18
*
* @description Code migrated from GP_Utility and converted to work with Lightning
*
* @return
*
* @changes
* -----------------------------------------------------------------------------
* Date         Developer           Description
* -----------------------------------------------------------------------------
* 7/31/18      salesforce.com      Migrated from GP_Utility
*/
    //ALM 2666 Omni channel field api name is added GC_Company_Registration_Number__c(11/21/2019)bollit
    //ALM2544. Added Product_Codes_not_allowed_for_AutoPayoff__c to the Query. (11/21/2019)Pudurs1
    // 12/13/2019. Shashi P. Added GC_FAQ_Enabled__c field to SOQL query to enable FAQ menu item in MCF as configurable for country.
    //ALM2799 Shashi P 04/01/2020 Added Hide_Due_Date_Column__c to the Query to hide due date for JAPAN in MCF (making it country configurable)
    //ALM2778 Removed Product_Codes_not_allowed_for_AutoPayoff__c from the Query S.P
    //ALM2778. Removed Product_Codes_not_allowed_for_AutoPayoff__c from the Query.03/18/2020
    // 12/13/2019. Shashi P. Added GC_FAQ_Enabled__c field to SOQL query to enable FAQ menu item in MCF as configurable for country.
    // SP 10_01 Added Message_Box_Documents__c
    // 16-NOV-2020. 6058 PERF. Added GC_CA_Enable_Cat_Card__c field to SOQL query to enable CAT CARD menu item in MCF as configurable for country.
    // 07/15/2022 - Added GC_Disable_Customer_Access__c field to hide certain navigation menus in "Unavailable" pages
    //Updated the query for US-21691
    //Added Enable_Cat_Insurance_Number__c
    //36989 - Added GC_CA_Cat_Card_Apply_Credits_isVisible__c to show Apply Credits on Cat Card Transactions Page.
 public static TA_Country__c getCountrySettings(String countryName) {
        String escapedSingleQuotesCountryName = String.escapeSingleQuotes(countryName);
        TA_Country__c countrySettings = new TA_Country__c();
        list<TA_Country__c> PreScreenedCountrySettings = [
            SELECT Name, Auto_Pay_Indicator_View__c,  Disable_Auto_Pay_Icons__c, Amort_View__c, ABN_Number__c, Add_Accounts__c, Buyout_Bank_1__c, Buyout_Bank_2__c, Buyout_Bank_3__c, Buyout_Bank_4__c,Net_Investment_Check__c,
            Commercial_Account_Enable__c, Country_Code__c, Fax__c, GP_AgencyName__c, GP_Amortization__c, CurrencyIsoCode, New_Cat_Card_Summary_View__c, Disable_Manage_Pay__c,Bank_Id_Number__c,
            GP_Available_Language_Codes__c, GP_Buyout__c, GP_Dealer_Buyout__c, GP_Case_List__c, GP_Chat_Button_ID__c, GP_Chat_Buttons__c,
            GP_ContactUs_EMail__c, GP_ContractView1__c, GP_ContractView2__c, GP_ContractView3__c, GP_ContractView4__c,GP_ContractView7__c,GP_ContractView8__c,
            GP_ContractView5__c, GP_ContractView6__c, GP_ContractView9__c, GC_Enable_Interest_Certificate__c, GP_CorpAddress1__c, GP_CorpAddress2__c, GP_CorpAddress3__c, GP_Currency_Code__c,
            GP_Currency_Format__c, GP_Date_Format__c, GP_Date_Format_2__c, GP_DisableAddressChangeSelectContarct__c, Cookie_Notice_Language__c, 
            Privacy_Notice_Language__c, Privacy_Notice_Primary__c, Privacy_Notice_Secondary__c,TSYS_Transaction_SourceDB__c,
            GP_Exclude_Terminated_Assets__c, GP_Financial_Product_Codes__c, GP_Financial_Product_Codes_Amortization__c,
            GP_financialCorporationName__c, GP_InterestLetter__c,Enable_Documents__c, GP_Invoice__c, GP_InvoiceDelivery__c,
            GP_is_InvoiceDeliveryPhysicalFormRequire__c, GP_is_late_change_group_required__c, Enable_Make_Payment_Cancel_Case__c,
            GP_Is_Receipt_date_required__c, GP_isAddress_Change_Physical_Form_Req__c, GP_Legal_Case_Enabled__c,
            GP_OpenItemDetails__c, GP_Operating_Unit__c, GP_PaymentAdvice__c, GP_Related_Receipts__c,
            GP_Restricted_Branch_Code__c, GP_Restricted_Dealer_Codes__c, GP_Restricted_Legal_Status_Codes__c,
            GC_CA_Commercial_Account_Phone__c, GP_SupportPhone__c, GP_TaxInformation__c, GP_Telephone1__c, GP_Telephone2__c, GP_WU_Payment__c,
            Off_Systems_Invoice_Page__c, Off_Systems_Next_Invoice_Date__c, OpenItemDetailsVerbageBrazil__c, Source_DB__c,
            ToLabel(GP_Contact_US_Purpose__c), ToLabel(GC_CA_ContactUsPurpose__c), ToLabel(GC_InquiryTypes__c), Toll_Free__c, Website__c, 
            OCA_Terms_Conditions__c, OCA_TCS_Language_Code_Secondary__c, OCA_Terms_Conditions_Secondary__c, GC_Make_a_Payment_Enabled__c, ToLabel(OCA_Industry__c),
            Enable_Make_Payment_Case__c, GC_Enroll_Direct_Debit_Pay_Enabled__c, GC_Credit_Application_Enabled__c, Has_States_or_Territories__c,GC_FAQ_Enabled__c,
            PC_paymentAlertCondition1__c, PC_ContractAlertCondition2__c, PC_UsedEqipAlertCondition3__c, PC_AlertCondition4__c,
            PC_AlertCondition5__c, PC_AlertCondition6__c, PC_AlertCondition7__c, PC_AlertCondition8__c, PC_AlertCondition9__c,
            PC_AlertCondition10__c,PC_AlertCondition13__c, PC_DisabledAlertCondition1__c, PC_DisabledAlertCondition2__c, PC_DisabledAlertCondition3__c,
            PC_DisabledAlertCondition4__c, PC_DisabledAlertCondition5__c, PC_DisabledAlertCondition6__c, PC_DisabledAlertCondition7__c,PC_AlertCondition11__c, PC_DisabledAlertCondition11__c, PC_DisabledAlertCondition12__c, PC_AlertCondition12__c,
            GC_Company_Registration_Number__c,Phone_Country_Code__c, Manage_preferences__c, Product_Codes_not_allowed_for_AutoPayoff__c, 
            Hide_Due_Date_Column__c, Enable_Account_Summary__c, Enable_Account_Balance__c,Enable_VAT_Schedule__c,
            Operating_Lease_Product_Codes__c,Message_Box_Documents__c, Enable_Mobile_Number__c,GC_CA_Enable_Cat_Card__c,
            Enable_Make_a_Payment_button__c,GP_Enable_Payoff_button__c, GP_Enable_invoices_button__c,GC_Enable_Amortization_Button__c,GP_Financial_Product_Codes_VAT__c,
            Enable_Manage_Mandate__c,Enable_Profile_View_Indicator__c, GC_Enable_Contract_Documents_Button__c,GC_Enable_Account_Balance_Remaining__c,GC_Enable_Payment_Due_Date__c,
            GC_Enable_Contract_Balance_Remaining__c, GC_Enable_Account_Balance_Tooltip__c, GC_Enable_Contract_Balance_Tooltip__c, GC_Enable_MFA_Icon__c, GC_Enable_MFA_Tooltip__c,
            GC_MFA_Tooltip_Label_Group__c, GC_Enable_Invoice_Date_Filter__c,GC_EnableModificationReqAccountSummary__c,GC_EnableModificationReqContractSummary__c,
            GC_EnableRoleFieldOnManageNotification__c,GC_Enable_Role_Field_On_User_Settings__c,GC_Enable_Payment_Completion_ProgressBar__c,GC_Enable_Direct_Message__c,
            GC_Enabled_Wire_Instruction_s__c, Product_Name__c, GC_Disable_Dealer_Notifications__c, PC_noPreferenceAvailableMessage__c, CatCard_Enable_MakeAPayment__c, CatCard_Enable_PaymentOptions__c,
            GC_Enable_Payment_History_Button__c, GC_Enable_Open_Item_Button__c, GC_Enable_Account_Current_Payment_Due__c, GC_ContractBalance_label_Settings__c, GC_Enable_Contract_Summary_View__c, 
            GC_Enable_CatCard_Wire_Instructions__c, GC_Enable_Contract_Wire_Instructions__c,Enable_Past_Due_By_Default__c,GC_Past_Due_Days__c, PC_EmailDisabledAlertCondition4__c,Enable_Dealer_Account_Model__c, Enable_IDV_ID_Verification__c,
            GC_Enable_Amortization_Error_Page__c,GC_Enable_Payoff_Quote_Details__c,GC_PayOffView__c, GC_PayoffMonthCheck__c, GC_CVA_ContactUsPurpose__c,GC_CVA_Support_Phone__c/*,GC_Insurance_Enable__c*/,GC_Enable_PaymentOptions__c,GC_Enable_Secure_Message_Center__c,Enable_Dealer_Invoice__c,
            GC_Disable_Customer_Access__c, Payoff_Case_Queue__c, GC_Enable_TotalOEBSContractDue__c,GC_Enable_StatementOfAccount__c, GC_Enable_CustomerStatement__c,GC_RR_Disable_Help_Menu__c,GC_RR_Enable_Rewards_Menu__c,GC_RR_Loyalty_Reward_Summary__c,Enable_OCA_Dealer_TNC__c,
            GC_RR_Source_DB__c,Cat_Vantage_Rewards_ContactUsPurpose__c,GC_RR_Cat_Vantage_Support_Phone_Number__c,GC_Invoice_View__c, GC_Enable_CurrentPaymentDueTooltip__c, GC_Enable_CreditLimitIncrease__c,Enable_Cat_Insurance_Number__c, GC_Enable_Disclaimer__c,
            GC_Enable_Payment_in_Full__c, GC_Enable_Payment_in_Full_Button__c,GC_CEA_PayHistoryView__c,GC_CEA_PortfolioBalanceConfirmation__c,GC_CEA_DealerPortfolioBalance__c,GC_InvoiceLink__c,GC_Do_Not_Share_Personal_Info_Footer__c,GC_Give_Feedback_Footer__c,GC_Enable_CVA_Contract_Search__c,GC_Enable_Clearance_Letter_Button__c, GC_Enable_Clearance_Letter__c,Display_File_Upload__c,Enable_Dual_Design__c,Enable_Dodd_Frank__c,IDV_unsupported_business_types__c,//
            GC_Point_Of_Sale_Enabled__c,GC_OCA_Enable_SKYC_Call__c, GC_CVA_AccountSummary__c,Enable_CVA_Contacts_Button__c,Enable_CVA_Fulfillments_Button__c,Enable_CVA_Machine_Button__c,Enable_CVA_View_Button__c,Enable_CVA_Payment_Due_Button__c,Enable_CVA_Payment_History_Button__c,GC_Insurance_Enable__c,GC_Ins_CAT_Insurance_Inquires__c,
            GC_CP_CatCredits_Intl__c,OCA_Pilot_Program__c,OCA_Supported_Record_Types__c,Unsupported_business_type_for_BVC__c,GC_Enable_Structured_Finance_Payoff__c, GC_Structured_Finance_Branch_Code_Payoff__c, GC_Enable_StructuredFinance_Amortization__c,GC_Structured_FinanceBranchCodes_Amort__c,GC_Enable_Structured_Finance_TaxInfo__c,GC_StructuredFinanceBranchCodes_TaxInfo__c,(SELECT Name, Abbreviation__c FROM State_or_Territory__r ORDER BY Name limit 25 ),Preferred_Account_Balance_Field__c, GP_ContractView11__c,  GP_ContractView10__c, Dealer_Transaction_Fee__c, GC_CA_Cat_Card_Apply_Credits_isVisible__c, GP_ContractView12__c,GC_CreditLimitIncrease_Queue__c,Enable_DS_Documents__c, GC_Enable_Brazil_Tax_letter__c,Enable_FSC_Insurance__c
            FROM TA_Country__c
            WHERE country_Code__c = :escapedSingleQuotesCountryName OR Name = :escapedSingleQuotesCountryName
            LIMIT 1
        ]; //  commenting for release Enable_VAT_Schedule__c,
        SObjectAccessDecision decision = Security.stripInaccessible(
                                     AccessType.READABLE,
                                     PreScreenedCountrySettings);
        if (decision.getRecords().size()>0){
            countrySettings = (TA_Country__c) decision.getRecords()[0];
        }
        return countrySettings;
    }
    //Updated the query for US-21691
    /**
* @author  salesforce.com
* @date    7/31/18
*
* @description Code migrated from GP_Utility and converted to work with Lightning
*
* @return
*
* @changes
* -----------------------------------------------------------------------------
* Date         Developer           Description
* -----------------------------------------------------------------------------
* 7/31/18      salesforce.com      Migrated from GP_Utility
*/
    /*public static Contract_c__c locateContract(String unformattedContractNumber, Integer effectiveYear, Integer effectiveMonth ) { // chetts1 ALM 2571
        List<Contract_c__c> contracts;
        try{
            contracts = [
                SELECT Name, Contract_Number_Unformatted__c, Legal_Case_Open__c, Active_Assets__c, Book_Classification__c, Commencement_Date__c,
                UnisonDealer__c, Dealer_Code__c, Contract_AR_Zip_Postal_Code__c, Branch__c, Branch_Code__c, Branch_Code_Short__c,
                Contract_Status_Code__c, Contract_Status__c, Account__c, Blocked_From_Portal__c, Source__c, Legal_Status_Code__c, (
                    SELECT Name, Asset_Status__c, Model__c, SerialNumber__c, SerialNumber_Unformatted__c, Return_Type__c
                    FROM Assets2__r
                )
                FROM Contract_c__c
                WHERE Contract_Number_Unformatted__c = :String.escapeSingleQuotes(unformattedContractNumber) AND CALENDAR_YEAR(Commencement_Date__c) = :effectiveYear AND CALENDAR_MONTH(Commencement_Date__c) = :effectiveMonth
                
                LIMIT 1 ];  // chetts1 ALM 2571 
        }catch(Exception e){system.debug('Generic Catch Exception on Contract Query');}
        if (contracts!= null && contracts.size() > 0) {
            return contracts[0];
        }
        else {
            return null;
        }
    }
    /**
* @author  salesforce.com
* @date    7/31/18
*
* @description Code migrated from GP_Utility and converted to work with Lightning
*
* @return
*
* @changes
* -----------------------------------------------------------------------------
* Date         Developer           Description
* -----------------------------------------------------------------------------
* 7/31/18      salesforce.com      Migrated from GP_Utility
*/
/*    public static DetailedResponse isValidContract(TA_Country__c settings, Contract_c__c con, String contractSerial, Integer commYear, Integer commMonth) {
        Integer contractCommencementDate;
        DetailedResponse response = new DetailedResponse();
        if(UserInfo.getLocale() == 'th_TH')
        {
            contractCommencementDate=con.Commencement_Date__c.year()-543;
        }
        else
        {
            contractCommencementDate =con.Commencement_Date__c.year();
        }
        if (con.Commencement_Date__c.month() != commMonth || contractCommencementDate != commYear) {
            system.debug('No matching contracts!');
            response.isSuccess = false;
            response.message = System.Label.GP_Registration_Validation; //cannot show a different response time csirt #888
            return response;
        }
        
        if (!(Integer.valueOf(con.Active_Assets__c) > 0)) {
            system.debug('Inactive Contract!');
            response.isSuccess = false;
            response.message = System.Label.GP_Registration_Validation; //cannot show a different response time csirt #888
            return response;
        }
        if (contractSerial != null) {
            Asset__c[] assets = [Select id From Asset__c where Contract_Number__c = :con.id and SerialNumber_Unformatted__c = :String.escapeSingleQuotes(contractSerial)];
            system.debug('Serial Number is matched if the above row returns 1!');
            if (!(assets.size() > 0)) {
                Asset__c[] assets1 = [Select id From Asset__c where Contract_Number__c = :con.id and CCAN_Unformatted__c = :String.escapeSingleQuotes(contractSerial)];
                
                if (!(assets1.size() > 0)) {
                    system.debug('Serial Number and CCAN is not matched!');
                    response.isSuccess = false;
                    response.message = System.Label.GP_Registration_Validation; //cannot show a different response time csirt #888
                    return response;
                }
            }
        }
        
        response.isSuccess = true;
        return response;
    }
    
    public static DetailedResponse isValidContractForAllCountry(TA_Country__c settings, Contract_c__c con, String contractSerial, Integer commYear, Integer commMonth,Integer cyear,String locale) {
        DetailedResponse response = new DetailedResponse();
        if (con.Commencement_Date__c.month() != commMonth || cyear != commYear) {
            system.debug('No matching contracts!');
            response.isSuccess = false;
            response.message = getLabelTranslated('GP_Registration_Validation',locale); //cannot show a different response time csirt #888
            return response;
        }
        
        if (!(Integer.valueOf(con.Active_Assets__c) > 0)) {
            system.debug('Inactive Contract!');
            response.isSuccess = false;
            response.message = getLabelTranslated('GP_Registration_Validation',locale); //cannot show a different response time csirt #888
            return response;
        }
        if (contractSerial != null) {
            Asset__c[] assets = [Select id From Asset__c where Contract_Number__c = :con.id and SerialNumber_Unformatted__c = :String.escapeSingleQuotes(contractSerial)];
            system.debug('Serial Number is matched if the above row returns 1!');
            if (!(assets.size() > 0)) {
                Asset__c[] assets1 = [Select id From Asset__c where Contract_Number__c = :con.id and CCAN_Unformatted__c = :String.escapeSingleQuotes(contractSerial)];
                
                if (!(assets1.size() > 0)) {
                    system.debug('Serial Number and CCAN is not matched!');
                    response.isSuccess = false;
                    response.message = getLabelTranslated('GP_Registration_Validation',locale); //cannot show a different response time csirt #888
                    return response;
                }
            }
        }
        
        response.isSuccess = true;
        return response;
    }
    
    /*
* @get Label Translated
*/
    public static String getLabelTranslated(string sfdclabel,string locale) {
        return (LabelTranslator.translate(sfdclabel, locale)).trim();
    }
    
    
    
    /**
* @author  salesforce.com
* @date    7/31/18
*
* @description Code migrated from GP_Utility and converted to work with Lightning
*
* @return
*
* @changes
* -----------------------------------------------------------------------------
* Date         Developer           Description
* -----------------------------------------------------------------------------
* 7/31/18      salesforce.com      Migrated from GP_Utility
*/
/*    public static DetailedResponse isEligibleContractToAdd(TA_Country__c userSettings, Contract_c__c con) {
        DetailedResponse response = new DetailedResponse();
        
        if (con.Blocked_From_Portal__c ) {
            System.debug('Contract Blocked from portal');
            response.isSuccess = false;
            response.message = System.Label.GP_Registration_Validation; //cannot show a different response time csirt #888
            return response;
        }
        
        if (!(con.Source__c != null && userSettings.GP_Operating_Unit__c != null
              && GP_Utility.isListContains(userSettings.GP_Operating_Unit__c, con.Source__c, ';'))) {
                  System.debug('Operating Unit Mismatch');
                  response.isSuccess = false;
                  response.message = System.Label.GP_Registration_Validation; //cannot show a different response time csirt #888
                  return response;
              }
        //System.debug('Valid Operating Unit');
        
        if ((con.Legal_Status_Code__c != null && userSettings.GP_Restricted_Legal_Status_Codes__c != null
             && GP_Utility.isListContains(userSettings.GP_Restricted_Legal_Status_Codes__c, con.Legal_Status_Code__c.trim(), ';')) ||
            ( con.Contract_Status__c != null && userSettings.GP_Restricted_Legal_Status_Codes__c != null
             && GP_Utility.isListContains(userSettings.GP_Restricted_Legal_Status_Codes__c, con.Contract_Status__c.trim(), ';')
            )) {
                System.debug('restricted legal code...');
                response.isSuccess = false;
                response.message = System.Label.GP_Registration_Validation; //cannot show a different response time csirt #888
                return response;
            }
        
        if (userSettings.GP_Legal_Case_Enabled__c && con.Legal_Case_Open__c) {
            System.debug('legal case open...');
            response.isSuccess = false;
            response.message = System.Label.GP_Registration_Validation; //cannot show a different response time csirt #888
            return response;
        }
        //System.debug('Valid legal code...');
        
        if ((con.Branch__c != null || con.Branch_Code__c != null) && userSettings.GP_Restricted_Branch_Code__c != null
            && (GP_Utility.isListContains(userSettings.GP_Restricted_Branch_Code__c, con.Branch_Code__c, ';')
                || GP_Utility.isListContains(userSettings.GP_Restricted_Branch_Code__c, con.Branch__c, ';'))) {
                    
                    System.debug('Restricted branch Codes...');
                    response.isSuccess = false;
                    response.message = System.Label.GP_Registration_Validation; //cannot show a different response time csirt #888
                    return response;
                }
        //System.debug('Valid branch Codes...');
        
        if (con.UnisonDealer__c != null && userSettings.GP_Restricted_Dealer_Codes__c != null
            && GP_Utility.isListContains(userSettings.GP_Restricted_Dealer_Codes__c, con.UnisonDealer__c, ';')) {
                response.isSuccess = false;
                response.message = System.Label.GP_Registration_Validation; //cannot show a different response time csirt #888
                return response;
            }
        //System.debug('Valid Dealer Codes...');
        
        if (userSettings.GP_Exclude_Terminated_Assets__c) {
            List<Asset__c> relatedAssets;
            if (con.Assets2__r != null && con.Assets2__r.size() > 0) {
                relatedAssets = con.Assets2__r;
                for (Asset__c a : relatedAssets) {
                    if ((a.Return_Type__c != null && a.Return_Type__c.equalsIgnoreCase('REPOS_REQUEST'))
                        || (a.Return_Type__c != null && a.Return_Type__c.equalsIgnoreCase('NOTIFY_OF_INTENT_TO_RETURN'))) {
                            //System.debug('Terminated Assets Found...');
                            response.isSuccess = false;
                            response.message = System.Label.GP_Registration_Validation; //cannot show a different response time csirt #888
                            return response;
                        }
                }
            }
        }
        
        response.isSuccess = true;
        return response;
    }
    
    public static DetailedResponse isEligibleContractToAddForAllCountry(TA_Country__c userSettings, Contract_c__c con,String locale) {
        DetailedResponse response = new DetailedResponse();
        
        if (con.Blocked_From_Portal__c ) {
            System.debug('Contract Blocked from portal');
            response.isSuccess = false;
            response.message = getLabelTranslated('GP_Registration_Validation',locale); 
            return response;
        }
        
        if (!(con.Source__c != null && userSettings.GP_Operating_Unit__c != null
              && GP_Utility.isListContains(userSettings.GP_Operating_Unit__c, con.Source__c, ';'))) {
                  System.debug('Operating Unit Mismatch');
                  response.isSuccess = false;
                  response.message = getLabelTranslated('GP_Registration_Validation',locale) + ' ' + userSettings.GP_SupportPhone__c; //cannot show a different response time csirt #888
                  return response;
              }
        //System.debug('Valid Operating Unit');
        
        if ((con.Legal_Status_Code__c != null && userSettings.GP_Restricted_Legal_Status_Codes__c != null
             && GP_Utility.isListContains(userSettings.GP_Restricted_Legal_Status_Codes__c, con.Legal_Status_Code__c.trim(), ';')) ||
            ( con.Contract_Status__c != null && userSettings.GP_Restricted_Legal_Status_Codes__c != null
             && GP_Utility.isListContains(userSettings.GP_Restricted_Legal_Status_Codes__c, con.Contract_Status__c.trim(), ';')
            )) {
                System.debug('restricted legal code...');
                response.isSuccess = false;
                response.message = getLabelTranslated('GP_Registration_Validation',locale) + ' ' + userSettings.GP_SupportPhone__c; //cannot show a different response time csirt #888
                return response;
            }
        
        if (userSettings.GP_Legal_Case_Enabled__c && con.Legal_Case_Open__c) {
            System.debug('legal case open...');
            response.isSuccess = false;
            response.message = getLabelTranslated('GP_Registration_Validation',locale) + ' ' + userSettings.GP_SupportPhone__c; //cannot show a different response time csirt #888
            return response;
        }
        //System.debug('Valid legal code...');
        
        if ((con.Branch__c != null || con.Branch_Code__c != null) && userSettings.GP_Restricted_Branch_Code__c != null
            && (GP_Utility.isListContains(userSettings.GP_Restricted_Branch_Code__c, con.Branch_Code__c, ';')
                || GP_Utility.isListContains(userSettings.GP_Restricted_Branch_Code__c, con.Branch__c, ';'))) {
                    
                    System.debug('Restricted branch Codes...');
                    response.isSuccess = false;
                    response.message = getLabelTranslated('GP_Registration_Validation',locale) + ' ' + userSettings.GP_SupportPhone__c; //cannot show a different response time csirt #888
                    return response;
                }
        //System.debug('Valid branch Codes...');
        
        if (con.UnisonDealer__c != null && userSettings.GP_Restricted_Dealer_Codes__c != null
            && GP_Utility.isListContains(userSettings.GP_Restricted_Dealer_Codes__c, con.UnisonDealer__c, ';')) {
                response.isSuccess = false;
                response.message = getLabelTranslated('GP_Registration_Validation',locale) + ' ' + userSettings.GP_SupportPhone__c; //cannot show a different response time csirt #888
                return response;
            }
        //System.debug('Valid Dealer Codes...');
        
        if (userSettings.GP_Exclude_Terminated_Assets__c) {
            List<Asset__c> relatedAssets;
            if (con.Assets2__r != null && con.Assets2__r.size() > 0) {
                relatedAssets = con.Assets2__r;
                for (Asset__c a : relatedAssets) {
                    if ((a.Return_Type__c != null && a.Return_Type__c.equalsIgnoreCase('REPOS_REQUEST'))
                        || (a.Return_Type__c != null && a.Return_Type__c.equalsIgnoreCase('NOTIFY_OF_INTENT_TO_RETURN'))) {
                            //System.debug('Terminated Assets Found...');
                            response.isSuccess = false;
                            response.message = getLabelTranslated('GP_Registration_Validation',locale) + ' ' + userSettings.GP_SupportPhone__c; //cannot show a different response time csirt #888
                            return response;
                        }
                }
            }
        }
        
        response.isSuccess = true;
        return response;
    }*/
    
    public static Contract_c__c getContract(Id contractId) {
        try {
            Contract_c__c con = new contract_c__c();
            list<contract_c__c> conList = [
                SELECT Id, Account__r.CCAN__c, Account__r.Name, Account_Name__c, Account__r.RecordType.Name, Active_Assets__c, Balance_Remaining__c, Balance_Remaining_Local_gap__c, Blocked_From_Portal__c,
                MCF_Custom_Contract_Title__c, Branch__c, Branch_Code__c, CCAN__c , Commencement_Date__c, Contract_AR_Country__c, Contract_Status__c, Contract_Status_Code__c, Contract_Type__c,
                CurrencyIsoCode, Final_Payment_Date__c, Gross_Equipment_Cost__c, HOV_Invoices__c, Invoice_Date__c, Last_Payment_Date__c, Legal_Case_Open__c, Legal_Status_Code__c,Mod_Flag__c,
                Mask_NetInvestment__c, Name, Net_Investment__c, Next_Due_Date__c, Next_Invoice_Date__c   , Oldest_Reportable_Open_Billable_Date__c, Past_Due_Rental__c,Reportable_Collection_Status__c,
                Past_Due_Total__c, Book_Classification__c, Payment_Amount__c, Principal_Balance__c, Program_Type__c, Source__c, Payment_due_date_Account_Summary__c, Term__c, GC_Payment_Icon__c,
                Termination_Date__c, UnisonDealer__c, Variable_Payment__c, Product_Name__c, Residual__c, Account__c, Days__c, Next_Payment_Amount__c, Customer_Rate__c, Direct_Debit__c,Total_OEBS_Contract_Due__c,
                Contract_Current_Payment_Due__c, Actual_Expired_Termination_Date__c, Advance_or_Arrears__c, Total_Late_Charges_Due__c, Early_Termination_Description__c, Account__r.RR_CCID__c
                FROM Contract_c__c
                WHERE Id = :contractId
            ];
            SObjectAccessDecision decision = Security.stripInaccessible(
                                     AccessType.READABLE,
                                     conList);
            if (decision.getRecords().size()>0){
                con = (contract_c__c) decision.getRecords()[0];
            }
            return con;
        } catch(Exception e) {
            return null;
        }
    }
    
    public static boolean isElgibleContractToView(Contract_c__c con) {
        //4B's_51649 changed from GP_Utility to GC_Utility as it uses security fix of stripInAccessible.
        TA_Country__c settings = GC_Utility.getCountrySettings();
        
        if (con.Blocked_From_Portal__c ) {
            System.debug('Contract Blocked from portal');
            return false;
        }
        
        if ((con.Legal_Status_Code__c != null && settings.GP_Restricted_Legal_Status_Codes__c != null
             && GP_Utility.isListContains(settings.GP_Restricted_Legal_Status_Codes__c, con.Legal_Status_Code__c.trim(), ';')) ||
            ( con.Contract_Status__c != null && settings.GP_Restricted_Legal_Status_Codes__c != null
             && GP_Utility.isListContains(settings.GP_Restricted_Legal_Status_Codes__c, con.Contract_Status__c.trim(), ';')
            )) {
                System.debug('restricted legal code...');
                return false;
            }
        
        if (settings.GP_Legal_Case_Enabled__c && con.Legal_Case_Open__c) {
            System.debug('legal case open...');
            return false;
        }
        
        // if ((con.Branch__c != null || con.Branch_Code__c!= null) && settings.GP_Restricted_Branch_Code__c != null && (isListContains(settings.GP_Restricted_Branch_Code__c, con.Branch_Code__c, ';'))) {
        if ((con.Branch__c != null || con.Branch_Code__c!= null) && settings.GP_Restricted_Branch_Code__c != null
            && ((GP_Utility.isListContains(settings.GP_Restricted_Branch_Code__c, con.Branch_Code__c, ';'))
                || (GP_Utility.isListContains(settings.GP_Restricted_Branch_Code__c, con.Branch__c, ';')))) {
                    
                    System.debug('Restricted branch Codes...');
                    //ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR, system.Label.GP_Unable_to_Add_Contract + ' '+ settings.GP_SupportPhone__c));
                    return false;
                }
        
        if (settings.GP_Exclude_Terminated_Assets__c) {
            
            list < Asset__c > assets = GP_ContractSharing.getAssets(con.Id);
            //list<Asset__c> assets = [select Name, Asset_Status__c, model__c, serialnumber__c,Return_Type__c FROM Asset__c where Contract_Number__c =: con.Id];
            if (assets != null && assets.size() > 0 && con.Active_Assets__c > 0) {
                for (Asset__c a: assets) {
                    if ((a.Return_Type__c != null && a.Return_Type__c.equalsIgnorecase('REPOS_REQUEST')) || (a.Return_Type__c != null && a.Return_Type__c.equalsIgnorecase('NOTIFY_OF_INTENT_TO_RETURN'))) {
                        //ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR, system.Label.Registration_Validation));
                        System.debug('Terminated Assets Found...');
                        return false;
                    }
                }
            }
        }
        return true;
    }
    
    /**
* @author  salesforce.com
* @date    7/31/18
*
* @description Code migrated from GP_Utility and converted to work with Lightning
*
* @return
*
* @changes
* -----------------------------------------------------------------------------
* Date         Developer           Description
* -----------------------------------------------------------------------------
* 7/31/18      salesforce.com      Migrated from GP_Utility
*/
    /*public static Boolean isContractAdded(String conId) {
        if (UserInfo.getFirstName() != 'CustomerPortal' && UserInfo.getFirstName() != 'DealerPortal' && UserInfo.getFirstName() != 'catfinancialna') {
            list < Contract_c__Share > cons = [select id from Contract_c__Share where ParentId = :conId and UserOrGroupId = :UserInfo.getUserId()];
            if (cons.size() > 0) {
                return true;
            }
        }
        return false;
    }*/
    
    /*Method gets a community base url from a custom setting or the network object. Base Url obtained from
the GP Properties custom setting has higer precedense than one obtained from the Network object based on
Community Name.*/
    public static string getSiteBaseUrl(string customSettingKey, string communityName) {
        string siteBaseUrl = null;
        //try to get base url from custom setting
        if (String.isNotBlank(customSettingKey)) {
            GP_Properties__c propInstance = GP_Properties__c.getInstance(customSettingKey);
            if(propInstance != null){
                siteBaseUrl = propInstance.Long_Value__c;
            }
        }
        //try to get the base url from the network name
        if (String.isBlank(siteBaseUrl)  && String.isNotBlank(communityName)) {
            List<Network> networkList = [SELECT Id,Name FROM Network where name = :communityName];
            if (networkList.size() == 1) {
                string loginUrl = Network.getLoginUrl(networkList[0].Id);
                siteBaseUrl = loginUrl.replace('/login', '');
            }
        }
        return siteBaseUrl;
        
    }
    
    public static boolean isSandbox {
        get {
            if (isSandbox == null) {
                isSandbox = [SELECT Id, IsSandbox FROM Organization LIMIT 1].IsSandbox;
            }
            return isSandbox;
        }
        private set;
    }
    
    /* gets the dealer locator url link from custom settings based on country and language locale*/
    public static String getLocatorLink(string countryCode, string languageLocale) {
        String langCode;
        string DealerLocatorURL;
        
        langCode = ((languageLocale.contains('_')) ? languageLocale.split('_')[0] : languageLocale);
        
        list <GP_CountrySettings__c> vals = GP_CountrySettings__c.getall().values();
        
        for (GP_CountrySettings__c con : vals) {
            if (con.GP_Country_Code__c.equalsIgnoreCase(countryCode)) {
                
                if (langCode.equalsIgnorecase('en')) {
                    DealerLocatorURL = con.GP_Dealer_Locator_Link__c;
                }
                else {
                    DealerLocatorURL = con.GP_Dealer_Locator_Link2__c;
                }
            }
        }
        return DealerLocatorURL;
    }
    
    /*gets support phone numbers from TA country settings based on country code*/
    public static String getSupportPhone(string countryCode) {
        TA_Country__c currentSettings = GC_Utility.getCountrySettings(countryCode);
        return currentSettings.GP_SupportPhone__c;
    }
    
    /*This method is used for Encrypting the URL parameters with AES 256 Algoritham standards.*/
    public static string encryptParameters(string parameter) {//rmeda WU chnages.
        //text to encrypt
        String clearText = parameter;
        string[] locale = UserInfo.getLocale().split('_');
        string country = locale[1].toUpperCase();
        string key_str = GC_Utility.getCountryCustomSettings().security_key__c;
        Blob key = EncodingUtil.base64Decode(key_str);
        //AES256 encrypted blob.
        Blob cipherText = Crypto.encryptWithManagedIV('AES256', key, Blob.valueOf(clearText));
        //base64 encrypted string of encrypted blob to stream in URL .
        String encodedCipherText = EncodingUtil.base64Encode(cipherText);
        return encodedCipherText;
    }
    
    /*This method is used for Decrypting the URL parameters with AES 256 Algoritham standards.*/
    public static string decryptParameters(string parameter) {
        //base64 encrypted string.
        String encodedCipherText = parameter;
        //base64 decrypted string gives encrypted blob.
        Blob encodedEncryptedBlob = EncodingUtil.base64Decode(encodedCipherText);
        //decrypted blob.
        
        string[] locale = UserInfo.getLocale().split('_');
        string country = locale[1].toUpperCase();
        
        string key_str = GC_Utility.getCountryCustomSettings().security_key__c;
        
        blob key = EncodingUtil.base64Decode(key_str);
        
        Blob decryptedBlob = Crypto.decryptWithManagedIV('AES256', key, encodedEncryptedBlob);
        //decrypted string
        String decryptedClearText = decryptedBlob.toString();
        return decryptedClearText;
    }

    public static GtmAcctInfo getAccountInfo(Id accountId){
        GtmAcctInfo result  = new GtmAcctInfo();
        list<Account> acctList = [SELECT Name, RR_CCID__c FROM Account WHERE id =: accountId WITH USER_MODE];
        if (acctList.size() > 0){
            result.companyName = acctList[0].Name;
            result.customerID = acctList[0].RR_CCID__c;
        }
        userInfoWrapper dealerInfo = new userInfoWrapper();
        dealerInfo = getUserInfo();
        result.isDealer = dealerInfo.isDealer;
        result.dealerInfo = dealerInfo;
        return result;
    }

    public class GtmAcctInfo {
        @AuraEnabled public string companyName {get;set;}
        @AuraEnabled public string customerID {get;set;}
        @AuraEnabled public userInfoWrapper dealerInfo {get; set;}
        @AuraEnabled public boolean isDealer {get; set;}
    }
    
    /*Data staructure to support passing select options to lighting components*/
    public class PicklistOption implements GC_Aattributeable {
        @AuraEnabled
        public string label { get; set; }
        @AuraEnabled
        public string value { get; set; }
        
        public PicklistOption(){}
        
        public PicklistOption(string value, string label) {
            this.label = label;
            this.value = value;
        }
    }

    public static userInfoWrapper getUserInfo() {
        userInfoWrapper result = new userInfoWrapper();
        boolean isDealer = GC_Utility.isDealerPortalUser();
        if(isDealer){
            user u = [SELECT Contact.Account.Name, Contact.Account.Dealer_Code_del__c, CWS_ID__c FROM User WHERE Id = : UserInfo.getUserId() WITH USER_MODE];
            result.dealerCode = u.Contact.Account.Dealer_Code_del__c;
            result.dealerName = u.Contact.Account.Name;
            result.dealerCustomerId = u.CWS_ID__c;
            result.isDealer = true;
        }
        return result;
    }

    public class userInfoWrapper {
        @AuraEnabled public boolean isDealer { get; set; }
        @AuraEnabled public string dealerCustomerId { get; set; }
        @AuraEnabled public string dealerCode { get; set; }
        @AuraEnabled public string dealerName { get; set; }
        
        public userInfoWrapper() {
            this.isDealer = false;
        }
    }
    
    //Inner class to manage our pagination object
    public class paginationWrapper {
        @AuraEnabled public Integer PerPage { get; set; }
        @AuraEnabled public Integer Page { get; set; }
        @AuraEnabled public Double Pages { get; set; }
        @AuraEnabled public Integer Total { get; set; }
        @AuraEnabled public List<contractWrapper> Data { get; set; }
    }
    
    //Inner class to convert contract object into a displayable object
    public class contractWrapper implements GC_Aattributeable {
        @Auraenabled
        public string Id { get; set; }
        @Auraenabled
        public string Name { get; set; }
        @Auraenabled
        public Decimal Active_Assets { get; set; }
        @Auraenabled
        public Date Next_Invoice_Date { get; set; }
        @Auraenabled
        public Date Commencement_Date { get; set; }
        @Auraenabled
        public Decimal Term { get; set; }
        @Auraenabled
        public String ContractUrl { get; set; }
        public contractWrapper() {
        }
        public contractWrapper(Contract_c__c c, boolean isBadContract, boolean isOffsysNextInvoiceDate) {
            Id = c.Id;
            Name = c.Name;
            ContractUrl = '/mycatfinancial/s/contract-c/' + Id;
            //            Active_Assets = !isBadContract ? c.Active_Assets__c : null;
            Active_Assets = c.Active_Assets__c;
            
            // TODO ORACLE MIGRATION remove the currentUser.Portal_Country__c == 'US' if block
            if (isOffsysNextInvoiceDate) {
                Next_Invoice_Date = c.Next_Invoice_Date__c;
            }
            //----Added for US 11477---//
            else if(c.Payment_due_date_Account_Summary__c !=null){
               
                Next_Invoice_Date =c.Payment_due_date_Account_Summary__c;
            }
           /* else {
                Next_Invoice_Date = c.Oldest_Reportable_Open_Billable_Date__c;
            } */
            //            Commencement_Date = !isBadContract ? c.Commencement_Date__c : null;
            Commencement_Date = c.Commencement_Date__c;
            Term = c.Term__c;
        }
    }
    
    // Added by DP for CA Account summary.
    //Inner class to convert contract object into a displayable object
    //4B's_51649 Added With Sharing
    public with sharing class contractWrapper_CA implements GC_Aattributeable {
        @Auraenabled
        public string Id { get; set; }
        @Auraenabled
        public string Name { get; set; }
        @Auraenabled
        public Decimal Active_Assets { get; set; }
        @Auraenabled
        public String Next_Invoice_Date { get; set; }
        @Auraenabled
        public Date Commencement_Date { get; set; }
        @Auraenabled
        public Decimal Term { get; set; }        
        @Auraenabled
        public Decimal Net_Investment { get; set; }    
        @Auraenabled
        public Decimal Residual_Amount { get; set; }
        @Auraenabled
        public String ContractUrl { get; set; }        
        @Auraenabled
        public String assetName { get; set; }                 
        @Auraenabled
        public String paymentIcon { get; set; }
        @Auraenabled
        public String  CurrencyIsoCode { get; set; }
        @Auraenabled
        public String  SourceDB { get; set; }
        @Auraenabled
        public String contractTitle { get; set; }
        
        @Auraenabled  
        public String payoffLabel { get; set; }  
        
        @Auraenabled  
        public String payoffLink { get; set; }  
        
        @Auraenabled  
        public String invoiceLabel { get; set; }  
        
        @Auraenabled  
        public String invoiceLink { get; set; }
        /*Added By Shankar for 5916*/
        /*Add Payment Link*/
        @Auraenabled  
        public String paymentLabel { get; set; }
        @Auraenabled  
        public String paymentLink { get; set; }
        @Auraenabled  
        public Boolean isMakePaymentTrue { get; set; }
        
        @Auraenabled  
        public Boolean noContractBalance { get; set; }
        
        @Auraenabled  
        public Boolean isLegalContract { get; set; }
        
        @Auraenabled
        public String contractStatus { get; set; }
        
        @Auraenabled  
        public String amortisationLabel { get; set; }  
        
        @Auraenabled  
        public String amortisationLink { get; set; }  
        
        @Auraenabled
        public Decimal Balance_Remaining{ get; set; }  
        
        @Auraenabled  
        public String contractDocumentsLabel { get; set; }  
        
        @Auraenabled  
        public String contractDocumentsLink { get; set; }
        
        @Auraenabled
        public TA_Country__c Current_User_Country{ get; set; }  //Added this parameter by Amit Amol on 25 AUG 2021 for User Story 9245
        
        @Auraenabled
        public Boolean isDaysPassDue { get; set; } // Start added to show the Account Summary Modification request hyperlink Story. 9270 by Amol 30 Sep 2021
       
        @Auraenabled
        public String accountId { get; set; } // Start added to show the Account Summary Modification request hyperlink Story. 9270 by Amol 30 Sep 2021

        @AuraEnabled
        public String paymentHistoryLabel {get; set;} //Added this parameter by Niraj Prajakta on 15 FEB 2022 for User Story 10166

        @AuraEnabled
        public String paymentHistoryLink {get; set;} //Added this parameter by Niraj Prajakta on 15 FEB 2022 for User Story 10166

        @AuraEnabled
        public String openItemLabel {get; set;} //Added this parameter by Niraj Prajakta on 15 FEB 2022 for User Story 10166

        @AuraEnabled
        public String openItemLink {get; set;} //Added this parameter by Niraj Prajakta on 15 FEB 2022 for User Story 10166

        @AuraEnabled
        public String paidInFullDocLabel {get; set;} //US-22312

        @AuraEnabled
        public String paidInFullDocLink {get; set;} //US-22312

        @AuraEnabled
        public String clearanceLetterDocLabel {get; set;} //US-24218

        @AuraEnabled
        public String clearanceLetterDocLink {get; set;} //US-24218
        
        @AuraEnabled
        public Boolean noModelNumber {get; set;} //Added for hide/show Model Number
        
        @AuraEnabled
        public String modelNumber {get; set;} //Added for Displying Model Number
       

        @AuraEnabled
        public String contractBalanceLabel {get; set;} //Added this parameter by Prajakta on 22 FEB 2022 for User Story 10170
        
        public contractWrapper_CA() {
        }
          
        
        // Added extra params for 5916 - Shankar (paymentLabel,paymentLink,isMakePayment)
        public contractWrapper_CA(Contract_c__c c,string assetName, boolean isBadContract, boolean isOffsysNextInvoiceDate, String payoffLabel, String payoffLink, String invoiceLabel, String invoiceLink, Boolean noContractBalance, Boolean isLegalContract,string paymentLabel,string paymentLink,boolean isMakePayment) {
            Id = c.Id;
            Name = c.Name;
            ContractUrl = '/mycatfinancial/s/contract-c/' + Id;
            //            Active_Assets = !isBadContract ? c.Active_Assets__c : null;
            Active_Assets = c.Active_Assets__c;
            contractTitle = c.MCF_Custom_Contract_Title__c;
            
            
            if(currentUser.Portal_Country__c == 'CA' || currentUser.Portal_Country__c == 'US'){
                if(c.Payment_due_date_Account_Summary__c !=null && !(isLegalContract)){
                    Next_Invoice_Date = String.valueof(c.Payment_due_date_Account_Summary__c);
                }
                else if (isLegalContract) {
                    Next_Invoice_Date = 'N/A';
                }
                else{
                    Next_Invoice_Date = 'N/A';
                }                
            }
            //            Commencement_Date = !isBadContract ? c.Commencement_Date__c : null;
            Commencement_Date = c.Commencement_Date__c;
            Term = c.Term__c;
            Net_Investment = c.Net_Investment__c; 
            Residual_Amount = c.Residual__c;
            
            this.assetName = assetName;
            this.paymentIcon = c.GC_Payment_Icon__c;
            CurrencyIsoCode = c.CurrencyIsoCode;
            this.SourceDB = c.SOURCE__c;
            
            this.payoffLabel = payoffLabel;  
            this.payoffLink = payoffLink;  
            this.invoiceLabel = invoiceLabel;  
            this.invoiceLink = invoiceLink;
            //Added for make a payment 5916 
            this.paymentLabel = paymentLabel;  
            this.paymentLink = paymentLink;
            this.isMakePaymentTrue = isMakePayment;
            
            this.noContractBalance = noContractBalance;
            this.isLegalContract = isLegalContract;
            this.contractStatus = c.Contract_Status__c;
            
        }
        
        //added for 8632 user story // it is used in GC_AccountSummaryCardController in getContracts() method //added on 05 AUG 2021
        public contractWrapper_CA(Contract_c__c c,string assetName, boolean isBadContract, boolean isOffsysNextInvoiceDate, String payoffLabel, String payoffLink, String invoiceLabel, String invoiceLink, Boolean noContractBalance, Boolean isLegalContract,string paymentLabel,string paymentLink,boolean isMakePayment, String amortisationLabel, String amortisationLink, String contractDocumentsLabel, String contractDocumentsLink, TA_Country__c Current_User_Country, String paymentHistoryLabel, String paymentHistoryLink, String openItemLabel, String openItemLink, String paidInFullDocLabel, String paidInFullDocLink, String clearanceLetterDocLabel, String clearanceLetterDocLink, boolean noModelNumber, String modelNumber) {
            Id = c.Id;
            Name = c.Name;
            ContractUrl = '/mycatfinancial/s/contract-c/' + Id;
            //            Active_Assets = !isBadContract ? c.Active_Assets__c : null;
            Active_Assets = c.Active_Assets__c;
            contractTitle = c.MCF_Custom_Contract_Title__c;
            //Enable Payment_due_date_Account_Summary__c for NZ and AU by Amit Amol on 19 AUG 2021 for user story 9225 and 8931
             if(Current_User_Country.GC_Enable_Payment_Due_Date__c)//updated condtion for payment due date and make it configurable on country object // added by Amit Amol on 13 SEP 2021
           { 
                if(c.Payment_due_date_Account_Summary__c !=null && !(isLegalContract)){
                    Next_Invoice_Date = String.valueof(c.Payment_due_date_Account_Summary__c);
                }
                else if (isLegalContract) {
                    Next_Invoice_Date = 'N/A';
                }
                else{
                    Next_Invoice_Date = 'N/A';
                }                
            }
            
            /*Added by Prajakta for US 10170 22 FEB 2022 START */
            if(Current_User_Country.GC_ContractBalance_label_Settings__c == 'GC_Remaining_Balance'){
                this.contractBalanceLabel = system.Label.GC_Remaining_Balance;
            } else if(Current_User_Country.GC_ContractBalance_label_Settings__c == 'GC_ModelNumber'){
                this.contractBalanceLabel = system.Label.GC_ModelNumber;
            }
            else{
                this.contractBalanceLabel = system.Label.GP_BalanceRemaining;
            }
            /*Added by Prajakta for US 10170 22 FEB 2022 END */
            
            //            Commencement_Date = !isBadContract ? c.Commencement_Date__c : null;
            Commencement_Date = c.Commencement_Date__c;
            Term = c.Term__c;
            Net_Investment = c.Net_Investment__c; 
            Residual_Amount = c.Residual__c;
            Balance_Remaining = c.Balance_Remaining__c; //newly added 06 AUG 2021
            
            this.assetName = assetName;
            this.paymentIcon = c.GC_Payment_Icon__c;
            CurrencyIsoCode = c.CurrencyIsoCode;
            this.SourceDB = c.SOURCE__c;
            
            this.payoffLabel = payoffLabel;  
            this.payoffLink = payoffLink;  
            this.invoiceLabel = invoiceLabel;  
            this.invoiceLink = invoiceLink;
            //Added for make a payment 5916 
            this.paymentLabel = paymentLabel;  
            this.paymentLink = paymentLink;
            this.isMakePaymentTrue = isMakePayment;
            
            this.noContractBalance = noContractBalance;
            this.isLegalContract = isLegalContract;
            this.contractStatus = c.Contract_Status__c;
            
            this.amortisationLabel = amortisationLabel;  
            this.amortisationLink = amortisationLink;
            this.Current_User_Country = Current_User_Country;
            this.contractDocumentsLabel = contractDocumentsLabel;
            this.contractDocumentsLink = contractDocumentsLink;

            this.paymentHistoryLabel = paymentHistoryLabel;  
            this.paymentHistoryLink = paymentHistoryLink;  
            this.openItemLabel = openItemLabel;  
            this.openItemLink = openItemLink;
            
            this.paidInFullDocLabel = paidInFullDocLabel;
            this.paidInFullDocLink = paidInFullDocLink;

            this.clearanceLetterDocLabel = clearanceLetterDocLabel;
            this.clearanceLetterDocLink = clearanceLetterDocLink;
            this.noModelNumber = noModelNumber;
            this.modelNumber = modelNumber;

            isDaysPassDue = c.Days__c >= FORTYFIVEDAYS ? true : false; // Start added to show the Account Summary Modification request hyperlink Story. 9270 by Amol 30 Sep 2021
            accountId = c.Account__c;
        }
    }
    
    
    //Inner class to return detailed response
    public class DetailedResponse implements GC_Aattributeable {
        @AuraEnabled public Boolean isSuccess { get; set; }
        @AuraEnabled public String message { get; set; }
        @AuraEnabled public String SSOCookie { get; set; }
        
        public DetailedResponse() {
        }
    }
    
    /**
* @author  salesforce.com
* @date    7/31/18
*
* @description Code migrated from GP_RelatedReceiptsNoRRController
*
* @return
*
* @changes
* -----------------------------------------------------------------------------
* Date         Developer           Description
* -----------------------------------------------------------------------------
* 8/15/18      salesforce.com      Migrated from GP_RelatedReceiptsNoRRController
*/
    //4B's_51649 Added With Sharing
    public with sharing class vsDecimalOpenItem {
        @Auraenabled
        public string Id {get;set;}
        
        @Auraenabled
        public String receiptNumberx {
            get;
            set;
        }
        @Auraenabled
        public Long dueDatex {
            get;
            set;
        }
        @Auraenabled
        public Decimal appliedAmountx {
            get;
            set;
        }
        @Auraenabled
        public Long receiptDatex {
            get;
            set;
        }
        @Auraenabled
        public String receiptStatusx {
            get;
            set;
        }
        @Auraenabled
        public String paymentMethodx {
            get;
            set;
        }
        @Auraenabled
        public String invoicelinetypex {
            get;
            set;
        }
        
        @Auraenabled
        public String sortFieldx {
            get;
            set;
        }
        
        @Auraenabled
        public String sortFieldDirx {
            get;
            set;
        }
        
        public vsDecimalOpenItem(String vId, String receiptNumber, String dueDate, String appliedAmount, String receiptDate, String receiptStatus, String paymentMethod, String invoicelinetype, String sortField, String sortFieldDir) {
            Id = vId;
            
            if (receiptNumber != null && receiptNumber != '') {
                receiptNumberx =  String.ValueOf(receiptNumber);
            }
            
            if (dueDate != null && dueDate != '') {
                dueDatex = DateTime.newInstanceGmt(Date.ValueOf(dueDate), Time.newInstance(0, 0, 0, 0)).getTime();
            }
            
            if (appliedAmount != null && appliedAmount != '') {
                appliedAmountx = Decimal.ValueOf(appliedAmount);
            }
            
            if (receiptDate != null && receiptDate != '') {
                receiptDatex = DateTime.newInstanceGmt(Date.ValueOf(receiptDate), Time.newInstance(0, 0, 0, 0)).getTime();
            }
            
            if (sortField != null && sortField != '') {
                sortFieldx = String.ValueOf(sortField);
            }
            else {
                sortFieldx = 'dueDatex';
            }
            
            if (sortFieldDir != null && sortFieldDir != '') {
                sortFieldDirx = String.ValueOf(sortFieldDir);
            }
            else {
                sortFieldDirx = 'asc';
            }
            
            receiptStatusx = receiptStatus;
            paymentMethodx = paymentMethod;
            invoicelinetypex = invoicelinetype;
        }
    }
    
    /**
* @author  salesforce.com
* @date    7/31/18
*
* @description Code migrated from GP_RelatedReceiptscontroller_Offsystems
*
* @return
*
* @changes
* -----------------------------------------------------------------------------
* Date         Developer           Description
* -----------------------------------------------------------------------------
* 8/15/18      salesforce.com      Migrated from GP_RelatedReceiptscontroller_Offsystems
*/
    //4B's_51649 Added With Sharing
    public with sharing class vsDecimalOpenItemOffSystem {
        @Auraenabled
        public string Id {get;set;}
        
        @Auraenabled
        public Long dueDateBR {
            get;
            set;
        }
        
        @Auraenabled
        public String invoicenumberBR {
            get;
            set;
        }
        
        @Auraenabled
        public Long daterecievedBR {
            get;
            set;
        }
        
        @Auraenabled
        public Decimal AmountRecievedBR {
            get;
            set;
        }
        
        @Auraenabled
        public String sortFieldx {
            get;
            set;
        }
        
        @Auraenabled
        public String sortFieldDirx {
            get;
            set;
        }
        
        public vsDecimalOpenItemOffSystem(String vId, String dueDate, String invoiceNumber, String daterecieved, string AmountRecieved, String sortField, String sortFieldDir) {
            Id = vId;
            
            if (dueDate != null && dueDate != '') {
                dueDateBR = DateTime.newInstanceGmt(Date.ValueOf(dueDate), Time.newInstance(0, 0, 0, 0)).getTime();
            }
            invoicenumberBR = invoiceNumber;
            if (daterecieved != null && daterecieved != '') {
                daterecievedBR = DateTime.newInstanceGmt(Date.ValueOf(daterecieved), Time.newInstance(0, 0, 0, 0)).getTime();
            }
            AmountRecievedBR = Decimal.Valueof(AmountRecieved);
            
            if (sortField != null && sortField != '') {
                sortFieldx = String.ValueOf(sortField);
            }
            else {
                sortFieldx = 'dueDatex';
            }
            
            if (sortFieldDir != null && sortFieldDir != '') {
                sortFieldDirx = String.ValueOf(sortFieldDir);
            }
            else {
                sortFieldDirx = 'asc';
            }
        }
    }
    
    public static String getEndonym(String langCode) {
        if (langCode.toLowerCase().contains('es')) {
            return system.Label.GP_Spanish_Endonym;
        }
        
        switch on langCode.toLowerCase() {
            when 'en_us', 'en_gb', 'en_au', 'en_ca', 'en_in' , 'en_de', 'en_at', 'en_ch' {
                return system.label.GP_English;
            }
            when 'fr_ca', 'fr', 'fr_fr', 'fr_ch' {
                return system.Label.GP_French_Endonym;
            }
            when 'ja_jp', 'ja' {
                return system.Label.GP_Japanese_Endonym;
            }
            when 'th', 'th_th' {
                return system.Label.GP_Thai_Endonym;
            }
            when 'nl_nl' {
                return system.Label.GP_Dutch_Endonym;
            }
            when 'zh_sg', 'zh_cn' {
                return system.Label.GP_Chinese_Endonym;
            }
            when 'pt_br' {
                return system.Label.GP_Portuguese_Endonym;
            }
            when 'it_ch' {
                return system.Label.GP_Italiano_Lang;
            }
            when 'de_de', 'de', 'de_at' {
                return system.Label.GP_Deutsch_Lang;
            }
            when else {
                return system.label.GP_English;
            }
        }
    }
    
    public static String mask(String stringToMask) {
        Integer i = stringToMask.Length();
        String mask = '';
        integer j;
        for(j=1;j<=i-4;j++)
        {
            mask = mask+'X';
        }
        return String.Valueof(mask)+String.Valueof(stringToMask).right(4);
    }
    
     //allow email patterns

        public static boolean isValidEmail(string email) {

         Boolean isSandbox = [SELECT IsSandbox FROM Organization LIMIT 1].IsSandbox;

            String pat;

            if (isSandbox) {

                 pat = '[a-zA-Z0-9.\\-\\+_\\%]+@[a-zA-Z0-9.\\-]+\\.(invalid|[a-zA-Z]{2,4})';     

            } else{

                 pat = '([a-zA-Z0-9_\\-\\.\\+]+)@((\\[a-z]{1,3}\\.[a-z]{1,3}\\.[a-z]{1,3}\\.)|(([a-zA-Z0-9\\-]+\\.)+))([a-zA-Z]{2,4}|[0-9]{1,3})';

            }

            return Pattern.matches(pat, email);

        }
    
    public static String getDealerImage() {
        try {
            String usrId = userinfo.getUserId();
            User user = [
                SELECT firstname, lastname, email,UserRoleId,LanguageLocaleKey,MobilePhone,FPD_Division__c,
                Phone,LocaleSidKey,CurrencyISOCode,ContactId, Country__c
                from User
                where Id = :usrId WITH SYSTEM_MODE
                LIMIT 1
            ];
            if (user != null) {
                Contact contact = [
                    select AccountId, Account.Name,Account.Dealer_Code_del__c,
                    Account.Logo_URL__c
                    from Contact
                    where Id = :user.ContactId WITH SYSTEM_MODE LIMIT 1 
                ];
                
                String tmp = null;
                if (contact.Account.Logo_URL__c <> null) {
                    tmp = contact.Account.Logo_URL__c.split('=')[1];
                    Document d = [SELECT Body from Document where Id = :tmp WITH SYSTEM_MODE];
                    return EncodingUtil.base64Encode(d.body);
                }
            }
            return null;
        } catch(Exception e) {
            String message = e.getMessage();
            return null;
        }
    }
    // SP 10_01 ALM2921 Changes Begin  
    public static string CountryCodeVal{ get; set;}  
    public static string getUsersPortalCountry() {  
        //System.debug('CountryCodeVal@@'+CountryCodeVal);  
        
        if(CountryCodeVal == null){  
            String countryCode = 'US';  
            User usercountry = [select Portal_Country__c from User where id = : UserInfo.getUserId()];  
            if (usercountry.Portal_Country__c != null) {  
                countryCode = usercountry.Portal_Country__c;  
            }  
            CountryCodeVal = countryCode;  
        }  
        return CountryCodeVal;  
    }  
    // SP 10_01 ALM2921 Changes Ends
    
    // PERF 6061 3-Dec-2020 added to get Commercial Account Count for Cat card menu redirection.
    public static Integer getCommercialAccountCount() {
        integer commercialAccountCount=0;
        string recordTypeName='Commercial Account Type';
        string custTypeOfBusinesOne='C';
        string custTypeOfBusinesTwo='F';
        try {
            //commercialAccountCount=database.countQuery('Select Count() From Account where Recordtype.Name =\''+String.escapeSingleQuotes(recordTypeName)+'\' and (Cust_Type_of_Business__c = \''+String.escapeSingleQuotes(custTypeOfBusinesOne)+'\' OR Cust_Type_of_Business__c = \''+String.escapeSingleQuotes(custTypeOfBusinesTwo)+'\') and Legal__c != true');
            //commercialAccountCount=database.countQuery('Select Count() From Account where Recordtype.Name =\''+String.escapeSingleQuotes(recordTypeName)+'\' and (Cust_Type_of_Business__c = \''+String.escapeSingleQuotes(custTypeOfBusinesOne)+'\' OR Cust_Type_of_Business__c = \''+String.escapeSingleQuotes(custTypeOfBusinesTwo)+'\') and Legal__c != true limit 5');
            commercialAccountCount = [SELECT Count() FROM Account WHERE Recordtype.Name = :recordTypeName AND (Cust_Type_of_Business__c = :custTypeOfBusinesOne OR Cust_Type_of_Business__c = :custTypeOfBusinesTwo) AND  Legal__c != true LIMIT 5];
            return commercialAccountCount;
        } catch(Exception e) {
            GC_CA_DomainLayer.logError(e, 'CommercialAccountCount', '');
            throw new AuraHandledException(e.getMessage());
        }
    }
    
    
    // CA 6921 LeaseLoan account
    public static Integer getRetailAccountCount() {
        Integer acctCount = 0;
        String recordTypes1 = 'OffSystem Contract Record Type';
        String recordTypes2 = 'Unison Contract Record Type';
        
        try {
            //acctCount = database.countQuery('Select Count() From Contract_c__c where Recordtype.Name =\''+String.escapeSingleQuotes(recordTypes1)+'\'or Recordtype.Name =\''+String.escapeSingleQuotes(recordTypes2)+'\'' );
            /*acctCount = database.countQuery('Select Count() From Contract_c__c where Recordtype.Name =\''+
                                            String.escapeSingleQuotes(recordTypes1)+'\'or Recordtype.Name =\''+String.escapeSingleQuotes(recordTypes2)+'\' limit 5' );*/
            acctCount = [SELECT Count() FROM Contract_c__c WHERE Recordtype.Name = :recordTypes1 OR Recordtype.Name = :recordTypes2 LIMIT 5];
            return acctCount;
            
        } catch(Exception e) {
            GC_CA_DomainLayer.logError(e, 'RetailAccountCount', '');
            throw new AuraHandledException(e.getMessage());
        }
    }

    public static Integer getLoyaltyAccountCount() {
        Integer acctCount = 0;
        String recordTypeName = 'Loyalty Account Type'; 
        
        try {
            /*acctCount = database.countQuery('Select Count() From Account where Recordtype.Name =\''+
                                            String.escapeSingleQuotes(recordTypeName)+'\' limit 5' );*/
            acctCount = [SELECT Count() FROM Account WHERE Recordtype.Name = :recordTypeName LIMIT 5];
            return acctCount;
        } catch(Exception e) {
            GC_CA_DomainLayer.logError(e, 'LoyaltyAccountCount', '');
            throw new AuraHandledException(e.getMessage());
        }
    }
    
    public static String getCountrySupportPhone() {
        String countryCode;
        
        if (UserInfo.getUserType().equalsIgnoreCase('guest')) {
            countryCode = getCountryCode(getLocale());
        } else {
            countryCode = getUsersPortalCountry();
        }
        
        TA_Country__c currentSettings = getCountrySettings(countryCode);
        return currentSettings.GP_SupportPhone__c;
    }
    
    public static string getLocale() {
        string sBrowserLanguage = getBrowserLanguageLocale();
        Cookie identifyCookie = ApexPages.currentPage().getCookies().get('localeCookie');
        if (UserInfo.getFirstName() != 'CustomerPortal' && UserInfo.getFirstName() != 'DealerPortal' && UserInfo.getFirstName() != 'catfinancialna' && UserInfo.getFirstName() != 'catfinancialglobal') {
            return UserInfo.getLocale();
        } else if (identifyCookie != null) {
            return identifyCookie.getValue();
        } else if ((sBrowserLanguage != null) && (identifyCookie == null)) {
            system.debug('why are we here?');
            return sBrowserLanguage;
        } else {
            system.debug('how did we get here?');
            return 'en_US';
        }
    }
    
    public static string getBrowserLanguageLocale() {
        string sBrowserLanguage = ApexPages.currentPage().getHeaders().get('Accept-Language');
     
        if (sBrowserLanguage != null) {
            string[] langs = sBrowserLanguage.split('-');
            
            if (langs[0].equalsIgnoreCase('en')) {
                if (langs[1].containsIgnoreCase('US')) {
                    sBrowserLanguage = 'en_US';
                } 
                if (langs[1].containsIgnoreCase('CA')) {
                    sBrowserLanguage = 'en_CA';
                }
                
                if (langs[1].containsIgnoreCase('AU')) {
                    sBrowserLanguage = 'en_AU';
                }
            } else if (langs[0].equalsIgnoreCase('es')) {
                sBrowserLanguage = 'es_MX';
            } else if (langs[0].equalsIgnoreCase('fr')) {
                sBrowserLanguage = 'fr_FR';
            } else if (langs[0].equalsIgnoreCase('fr_CA')) {
                sBrowserLanguage = 'fr_CA';
            }
        } else {
            sBrowserLanguage = null;
        }
        return sBrowserLanguage;
    }
    
    //  end 
}