public with sharing class GP_Utility {
    
    public static final string PORTAL_USER_TYPE = 'PowerCustomerSuccess';
    
    //Added by DP to fix  101  SOQL Queries.
    public static string CountryCodeVal{ get; set;}
    
    public static string addPortalSuffix(string userName) {
        //Don't add the suffix if username is already a valid email
        if (isValidEmail(userName)) {
            return userName;
        }
        
        //For sandboxes, add the sandbox name to the end
        string env = AdminUtility.getEnvironmentByCustomSetting();
        if (env == 'PROD') {
            return userName + '@portal.catfinancial.com';
        } else {
            return userName + '@portal.catfinancial.com.' + env.tolowercase();
        }
    }
     
    public static String getUsersPortalLocale() {
        String portalLocale = [SELECT Portal_Locale__c FROM User WHERE id = : UserInfo.getUserId()].Portal_Locale__c;
        return portalLocale;
        
    }
    public static string getLocale() {
        string sBrowserLanguage = getBrowserLanguageLocale();
        Cookie identifyCookie = ApexPages.currentPage().getCookies().get('localeCookie');
        
        if (UserInfo.getFirstName() != 'CustomerPortal' && UserInfo.getFirstName() != 'DealerPortal' && UserInfo.getFirstName() != 'catfinancialna' && UserInfo.getFirstName() != 'catfinancialglobal') {
            return UserInfo.getLocale();
        } else if (identifyCookie != null) {
            return identifyCookie.getValue();
        } else if ((sBrowserLanguage != null) && (identifyCookie == null)) {
       
            return sBrowserLanguage;
        } else {
           
            return 'en_US';
        }
    }
    
    public static string getCountryFromCookie() {
        Cookie identifyCookie = ApexPages.currentPage().getCookies().get('localeCookie');
        
        
        if (identifyCookie != null) {
            return getCountryCode(identifyCookie.getValue());
        } else {
           
            return 'US';
        }
    }
    
    public static boolean isCustomerPortalUser() {
       
        return userinfo.getProfileId() == GP_Properties__c.getInstance('Portal Manager Overage ID').value__c;
    }
    
    public static boolean isDealerPortalUser() {
        //return userinfo.getProfileId() == GP_Properties__c.getInstance('Portal Partner ID').value__c;  
        return((userinfo.getProfileId() == GP_Properties__c.getInstance('Dealer Logged-In Profile ID').value__c) || (userinfo.getProfileId() == GP_Properties__c.getInstance('Portal Partner ID').value__c));
        
    }

    public static boolean isVendorPortalUser() {
        //return userinfo.getProfileId() == GP_Properties__c.getInstance('Portal Partner ID').value__c;  
        return((userinfo.getProfileId() == GP_Properties__c.getInstance('Vendor Profile ID').value__c) || (userinfo.getProfileId() == GP_Properties__c.getInstance('Vendor Profile ID').value__c));
        
    }
    
    public static boolean isInternalPortalUser() {
       
        return (userinfo.getProfileId() == GP_Properties__c.getInstance('Admin Profile ID').value__c ||
                userinfo.getUserType() == 'Standard' ||
                userinfo.getProfileId() == GP_Properties__c.getInstance('NABC Profile ID').value__c);
    }
    
    public static boolean isBadLegalStatus(string contStatus, TA_Country__c settings) {
        if (settings.GP_Restricted_Legal_Status_Codes__c != null && (new Set < String > ((settings.GP_Restricted_Legal_Status_Codes__c).split(';'))).contains(contStatus)) {
            
            ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR, system.Label.Registration_Validation));
            return true;
        }
        return false;
    }
    
    public static string getCountry() {
        string sBrowserCountry = getBrowserLanguageCountry();
        Cookie identifyCookie = ApexPages.currentPage().getCookies().get('localeCookie');
        
        if (UserInfo.getFirstName() != 'CustomerPortal' && UserInfo.getFirstName() != 'DealerPortal') {
           
            string country;
            if (UserInfo.getLocale().contains('_')) {
                string[] locale = UserInfo.getLocale().split('_');
                country = locale[1].toUpperCase();
            } else if (UserInfo.getLocale().equalsIgnoreCase('ja')) {
                country = 'JP';
            } else if (UserInfo.getLocale().equalsIgnoreCase('th')) {
                country = 'TH';
            } else if (UserInfo.getLocale().equalsIgnoreCase('fr')) {
                country = 'FR';
            }
            
            return country;
        } else if (identifyCookie != null) {
            string cookieVal = identifyCookie.getValue();
            string country;
            if (cookieVal.contains('_')) {
                string[] locale = cookieVal.split('_');
                country = locale[1].toUpperCase();
            } else if (UserInfo.getLocale().equalsIgnoreCase('ja')) {
                country = 'JP';
            } else if (UserInfo.getLocale().equalsIgnoreCase('th')) {
                country = 'TH';
            } else if (UserInfo.getLocale().equalsIgnoreCase('fr')) {
                country = 'FR';
            }
            return country;
        } else if (sBrowserCountry != null && identifyCookie == null) {
            
            return sBrowserCountry;
        } else {
            return 'US';
        }
    }
    //allow email patterns
    public static boolean isValidEmail(string email) {
         String pat = '([a-zA-Z0-9_\\-\\.\\+]+)@((\\[a-z]{1,3}\\.[a-z]{1,3}\\.[a-z]{1,3}\\.)|(([a-zA-Z0-9\\-]+\\.)+))([a-zA-Z]{2,4}|[0-9]{1,3})';
        //String pat = '([^\u0000-\u007F])';
        ///String pat = '[a-zA-Z0-9.+_-]+@[a-zA-Z]+.[a-zA-Z]{2,4}';
        
        return Pattern.matches(pat, email);
    }
    
    
    public static string getUserDefaultCurrency() {
        
        return getUserDefaultCurrency(GP_Utility.getUsersPortalCountry());
    }
    
    public static string getUserDefaultCurrency(String Country) {
        
        
        return [SELECT GP_Currency_Code__c FROM TA_Country__c WHERE Country_Code__c = : Country].GP_Currency_Code__c;
    }
    
    public static string getPortalCountry(string source) {
        
        String queryString = 'SELECT GP_Operating_Unit__c,Country_Code__c, Off_Systems_Invoice_Page__c,OpenItemDetailsVerbageBrazil__c ';
        queryString = queryString + 'FROM TA_Country__c  WHERE GP_Operating_Unit__c INCLUDES (\'' + String.escapeSingleQuotes(source) + '\')';
        
      
        
        list < TA_Country__c > countries = (list < TA_Country__c > ) Database.query(queryString);
        
        if (countries.size() > 0) {
            for (TA_Country__c c: countries) {
                set < String > ouset = new Set < String > ((c.GP_Operating_Unit__c).split(';'));
                if (ouset.contains(source)) {
                    return c.Country_Code__c;
                }
                
            }
        }
        return 'SOMES';
    }
    
    
    public static string getPortalCountry1(string source, string branchCode) {
        if (source == 'US_CFSC_OU') {
            return 'US';
        }
        if (source == 'CA_CFSL_OU') {
            return 'CA';
        }
        
        if (branchCode == null) {
            return source;
        }
        
        integer codeEndIndex = branchCode.indexOf(' ');
        branchCode = branchCode.substring(0, codeEndIndex);
        
        
        //Check and see if contract branch is one of the "variant" countries
        CP_Branches__c branch = CP_Branches__c.getInstance(branchCode);
        if (branch != null) {
           
            return branch.Country_Name__c;
        } else {
           
            return source;
        }
    }
    
    public static void sendEmail(string err) {
        try {
            string referer = 'None';
            if (ApexPages.currentPage().getHeaders().get('Referer') != null) {
                referer = ApexPages.currentPage().getHeaders().get('Referer');
            }
            
            string currentPage = ApexPages.CurrentPage().getUrl();
            currentPage = currentPage.toLowerCase();
            
            
            
            
            string env = AdminUtility.getEnvironmentByCustomSetting();
            Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
            String[] toAddresses = new String[] {
                'FPDCPT@cat.com' //rmeda changed portal exception emails recipient to box email.
                    };
                        mail.setToAddresses(toAddresses);
            mail.setSenderDisplayName('Cat Financial Portal - ' + env);
            mail.setSubject('Portal Exception Caught!');
            string body = 'There was a problem: <br/>' +
                'Username: ' + userinfo.getUserName() + ' <br/>' +
                'Name: ' + userinfo.getFirstName() + ' ' + userinfo.getLastName() + ' <br/>' +
                'Referred page: ' + referer + '<br/>' +
                'Current page: ' + currentPage + '<br/>' +
                'Error: ' + err;
            mail.setHtmlBody(body);
            
            //Only send e-mail if setting is toggled
            if (GP_Properties__c.getInstance('Send Exception Emails').checkbox_value__c == true) {
              
                Messaging.sendEmail(new Messaging.SingleEmailMessage[] {
                    mail
                        });
            }
        } catch (Exception e) {
            string error = 'Send mail error: ' + e.getMessage() + ' Trace: ' + e.getStackTraceString();
          
        }
    }
    
    public static list < string > getAllowedLegalStatus() {
        string codeString = GP_Properties__c.getInstance('Allowed Legal Status').Long_Value__c;
        codeString = codeString.replace(' ', '');
        return codeString.split(',');
    }
    
    public static list < string > getAllowedBranchCodes() {
        string codeString = GP_Properties__c.getInstance('Allowed Branch Codes').Long_Value__c;
        codeString = codeString.replace(' ', '');
        return codeString.split(',');
    }
    
    public static string getCARecordType() {
        return AdminUtility.getAccountRecordTypeId('Commercial_Account_Type');
    }
    
    public static Id getFallbackContract() {
        //Used whenever someone knocks off the URL, pick the last contract viewed
        string contractId;
        if (GP_Session_Data__c.getInstance().Last_Contract_ID__c != null) {
            contractId = GP_Session_Data__c.getInstance().Last_Contract_ID__c;
            contractId = contractID.replace('CS', '');
        } else {
            contractId = [SELECT id FROM contract_c__c WITH USER_MODE LIMIT 1].Id; //Worst case - just grab 1 randomly 
        }
        
        return contractId;
    }
    
    public static string getDealerRecordType() {
        
            string testString = AdminUtility.getAccountRecordTypeId('Unison_Dealer_Account_Type');
            
            return AdminUtility.getAccountRecordTypeId('Unison_Dealer_Account_Type');
        
    }
    
    public static void updateCAUserSharing() {
        //Get # of Comm Accts user should see. Compare to existing permissions.
        //If they don't match, go and reprocess them
        User user = [SELECT id FROM user WHERE id = : UserInfo.getUserId()];
        list < Account > userAccounts = [SELECT id FROM Account
                                         WHERE recordTypeId = : AdminUtility.getAccountRecordTypeId('Commercial_Account_Type')
                                         and(Cust_Type_of_Business__c = 'C'
                                             or Cust_Type_of_Business__c = 'F')
                                        ];
        list < Account > correctAccounts = GP_ContractSharing.checkCommAcctCount(userAccounts);
        
        
        if (userAccounts.size() < correctAccounts.size()) {
           
            GP_ContractSharing cpShare = new GP_ContractSharing();
            cpShare.addCommercialAccountChildren(correctAccounts, user);
        }
        
    }
    
    /*public static void updateLLUserSharing() {
        //Get # of contracts user should see. Compare to existing permissions.
        //If they don't match, go and reprocess them
        
        User user = [SELECT id FROM user WHERE id = : UserInfo.getUserId()];
        list < Account > accounts = new list < Account > ();
        accounts = [SELECT id FROM Account WHERE recordtypeid !=
                    : GP_Utility.getCARecordType() limit 200
                   ];
        list < Contract_c__c > userContracts = [SELECT Id, Name FROM Contract_c__c LIMIT 200];  //Added LIMIT to avoid ERROR: Too many query rows: 50001 - Suprotim.
        
        integer userCount = [SELECT count() FROM Contract_c__c];
        integer correctCount = GP_ContractSharing.checkContractCount(accounts);
        
        if (userCount < correctCount) {
          
            GP_ContractSharing cpShare = new GP_ContractSharing();
            cpShare.createContractShares(user, accounts);
        }
    }*/
    
    public static string getDateFormat(string sDate, string date_format) {
        
        string result;
        
        string sMonth = '';
        string sDay = '';
        string sYear = '';
        
        if (sDate.indexof('-') > 3) {
            sYear = sDate.substring(0, sDate.indexOf('-'));
           
            sDate = sDate.substring(sDate.indexOf('-') + 1, sDate.length());
           
            sMonth = sDate.substring(0, sDate.indexOf('-'));
           
            sDay = sDate.substring(sDate.indexOf('-') + 1, sDate.length());
           
        } else {
            sMonth = sDate.substring(0, sDate.indexOf('-'));
           
            sDate = sDate.substring(sDate.indexOf('-') + 1, sDate.length());
           
            sDay = sDate.substring(0, sDate.indexOf('-'));
            
            sYear = sDate.substring(sDate.indexOf('-') + 1, sDate.length());
            
        }
        
        
        
        //DateTime myDateTime = DateTime.newInstance(1993, 6, 6, 3, 3, 3);      
        Integer year = integer.valueof(sYear);
        Integer month = integer.valueof(sMonth);
        Integer day = integer.valueof(sDay);
        DateTime dTime = DateTime.newInstance(year, month, day);
        result = dTime.format(date_format);
       
        return result;
    }
    
    public static string getDateFormat_HOV(string sDate, string date_format) {
        
        string delimiter = sDate.contains('/') ? '/' : '-';
        string result;
        
        string sMonth = '';
        string sDay = '';
        string sYear = '';
        
        if (sDate.indexof(delimiter) > 3) {
            sYear = sDate.substring(0, sDate.indexOf(delimiter));
            
            sDate = sDate.substring(sDate.indexOf(delimiter) + 1, sDate.length());
            
            sMonth = sDate.substring(0, sDate.indexOf(delimiter));
           
            sDay = sDate.substring(sDate.indexOf(delimiter) + 1, sDate.length());
            
        } else {
            sMonth = sDate.substring(0, sDate.indexOf(delimiter));
         
            sDate = sDate.substring(sDate.indexOf(delimiter) + 1, sDate.length());
           
            sDay = sDate.substring(0, sDate.indexOf(delimiter));
           
            sYear = sDate.substring(sDate.indexOf(delimiter) + 1, sDate.length());
            
        }

        //DateTime myDateTime = DateTime.newInstance(1993, 6, 6, 3, 3, 3);      
        Integer year = integer.valueof(sYear);
        Integer month = integer.valueof(sMonth);
        Integer day = integer.valueof(sDay);
    
        Date dTime = Date.newInstance(year, month, day);
        result = dTime.format();
        
        return result;
    }
    
    public static string getLanguage() {
        //For logged-in users, use their setting
        if (UserInfo.getFirstName() != 'CustomerPortal' && UserInfo.getFirstName() != 'DealerPortal') {
            string language = Userinfo.getLanguage().toLowerCase();
            if (language == 'en_us') {
                return 'en';
            }
            return Userinfo.getLanguage().toLowerCase();
        }
        
        //For unauthenticated pages, detect browser settings 
        else {
            string langString = ApexPages.currentPage().getHeaders().get('Accept-Language');
            string[] langs = langString.split('-');
            return langs[0];
        }
    }
    
    public static boolean isLeaseLoanPage() {
        if (ApexPages.currentPage() == null) { 
            system.debug('ApexPages.currentPage() is null');
            return false;
        }
        string currentURL = ApexPages.currentPage().getUrl();
       
        currentURL = currentURL.replace('/apex/', '');
        integer lastIndex = currentURL.indexOf('?');
        string currentPage = currentURL;
        if (lastIndex != -1) { //Strip off any parameters if they exist
            currentPage = currentURL.substring(0, lastIndex);
        }
        
        
        currentPage = currentPage.toLowerCase();
       
        string llPages = GP_Properties__c.getInstance('Contract Pages').Long_Value__c;
        string[] pageList = llPages.split(',');
        //Added by DP
        string llPages2 = GP_Properties__c.getInstance('Contract Pages2').Long_Value__c;
        string[] pageList1 = llPages2.split(',');
        Set < string > pageSet = new Set < string > ();
        pageSet.addAll(pageList);
        pageSet.addAll(pageList1);
        
        /*Set < string > pageSet = new Set < string > ();
pageSet.addAll(pageList);*/
        
        
        if (pageSet.contains(currentPage)) {
            
            return true;
        } else {
           
            return false;
        }
    }
    
    /****  ALM 2545 - Chetts1
* Internal Users to Find contract by Asset.SerialNumber
* public static boolean isContract(string searchStr) {
return true;
}*/    
    public static boolean isContract(string searchStr) {
    /*ALM 3318 - Keith Baker 11/2/2021 - Added OR Contract_Number_Unformatted__c =:searchStr.replace(' ', '') 
     * Will Allow To Search without Dashes. Also added in GC_SearchController.
     */
        List<contract_c__c> cRecordsList = [SELECT id, Name, SOURCE__c, Account__c FROM Contract_c__c WHERE name =:searchStr.replace(' ', '') OR Contract_Number_Unformatted__c =:searchStr.replace(' ', '')];
       
        if(!cRecordsList.isEmpty() && cRecordsList.size() > 0){
            return true;
        }
      return false;
    } 
    //end of Chetts1 changes ALM 2545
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
    
    public static string getBrowserLanguageCountry() {
        string sBrowserLanguage = ApexPages.currentPage().getHeaders().get('Accept-Language');
        
        if (sBrowserLanguage != null) {
            return sBrowserLanguage.split('-')[1].toUpperCase();
        }
        return 'US';
    }
    
    public static String getUserCountry() {
        //return [SELECT Country__c FROM User WHERE id=:userinfo.getuserid()].Country__c;
      
        return UserInfo.getLocale().split('_')[1];
    }
    
    public static String getSupportPhone() {
        String countryCode;
        
        if (UserInfo.getUserType().equalsIgnoreCase('guest')) {
            countryCode = GP_Utility.getCountryCode(GP_Utility.getLocale());
        } else {
            countryCode = GP_Utility.getUsersPortalCountry();
        }
        
        list < GP_CountrySettings__c > vals = GP_CountrySettings__c.getall().values();
        
        for (GP_CountrySettings__c con: vals) {
            if (con.GP_Country_Code__c.equalsIgnoreCase(countryCode)) {
                return con.GP_Contact_Info__c;
            }
        }
        return '';
    }
    
    public static String getCountrySupportPhone(String countryName) {
        return getSupportPhone();
    }
    
    
    
    public static String getLocatorLink() {
        String countryCode;
        String langCode;
        string DealerLocatorURL;
        
        langCode = ((GP_Utility.getLocale().contains('_')) ? GP_Utility.getLocale().split('_')[0] : GP_Utility.getLocale());
        
        
        if (UserInfo.getUserType().equalsIgnoreCase('guest')) {
            countryCode = GP_Utility.getCountryCode(GP_Utility.getLocale());
        } else {
            countryCode = GP_Utility.getUsersPortalCountry();
        }
        
        list < GP_CountrySettings__c > vals = GP_CountrySettings__c.getall().values();
        
        for (GP_CountrySettings__c con: vals) {
            if (con.GP_Country_Code__c.equalsIgnoreCase(countryCode)) {
                
                if (langCode.equalsIgnorecase('en')) {
                    
                    DealerLocatorURL = con.GP_Dealer_Locator_Link__c;
                } else {
                    DealerLocatorURL = con.GP_Dealer_Locator_Link2__c;
                }
                return DealerLocatorURL;
            }
        }
        return '';
    }
    
    
    
    public static String getDealerLocatorLink(String countryName) {
        return getLocatorLink();
    }
    
    
    public static String getOpenItemsVerbage() {
        String countryCode;
        String langCode;
        string OpenItemsVerbage;
        
        langCode = ((GP_Utility.getLocale().contains('_')) ? GP_Utility.getLocale().split('_')[0] : GP_Utility.getLocale());
        
        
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
    
    
    
    
    public static String getOpenItemsVerbiage(String countryName) {
        return getOpenItemsVerbage();
    }
    
    
    public static String getprivacyLink() {
        String countryCode;
        String langCode;
        string PrivacyLinkURL;
        
        langCode = ((GP_Utility.getLocale().contains('_')) ? GP_Utility.getLocale().split('_')[0] : GP_Utility.getLocale());
        
        
        if (UserInfo.getUserType().equalsIgnoreCase('guest')) {
            countryCode = GP_Utility.getCountryCode(GP_Utility.getLocale());
        } else {
            countryCode = GP_Utility.getUsersPortalCountry();
        }
        
        list < GP_CountrySettings__c > vals = GP_CountrySettings__c.getall().values();
        
        for (GP_CountrySettings__c con: vals) {
            if (con.GP_Country_Code__c.equalsIgnoreCase(countryCode)) {
                
                if (langCode.equalsIgnorecase('en')) {
                    
                    PrivacyLinkURL = con.GP_PrivacyLinkURL__c;
                } else {
                    PrivacyLinkURL = con.GP_PrivacyLinkURL2__c;
                }
                return PrivacyLinkURL;
            }
        }
        return '';
    }
    
    
    public static String getprivacyPolicyLink(String countryName) {
        return getprivacyLink();
    }
    
    
    public static String getInvoiceFormLink() {
        String countryCode;
        
        if (UserInfo.getUserType().equalsIgnoreCase('guest')) {
            countryCode = GP_Utility.getCountryCode(GP_Utility.getLocale());
        } else {
            countryCode = GP_Utility.getUsersPortalCountry();
        }
        
        list < GP_CountrySettings__c > vals = GP_CountrySettings__c.getall().values();
        
        for (GP_CountrySettings__c con: vals) {
            if (con.GP_Country_Code__c.equalsIgnoreCase(countryCode)) {
                return con.GP_InvoiceDeliveryFormLink__c;
            }
        }
        return '';
    }
    
    
    
    public static String getInvoiceDeliveryFormLink(String countryName) {
        return getInvoiceFormLink();
    }
    
    
    
    
    public static String getChangeAddressLink() {
        String countryCode;
        
        if (UserInfo.getUserType().equalsIgnoreCase('guest')) {
            countryCode = GP_Utility.getCountryCode(GP_Utility.getLocale());
        } else {
            countryCode = GP_Utility.getUsersPortalCountry();
        }
        
        list < GP_CountrySettings__c > vals = GP_CountrySettings__c.getall().values();
        
        for (GP_CountrySettings__c con: vals) {
            if (con.GP_Country_Code__c.equalsIgnoreCase(countryCode)) {
                return con.GP_ChangeAddressFormLink__c;
            }
        }
        return '';
    }
    
    
    
    public static String getChangeAddressFormLink(String countryName) {
        return getChangeAddressLink();
    }
    
    
    
    public static TA_Country__c getCountrySettings(String countryName) {
        String escapedSingleQuotesCountryName = String.escapeSingleQuotes(countryName);
        TA_Country__c countrySettings = new TA_Country__c();
        list<TA_Country__c> PreScreenedCountrySettings = [SELECT Name, Country_Code__c, GP_Telephone1__c,Welcome_Email_Alerts__c,GP_Telephone2__c,GP_ContactUs_EMail__c,GP_Invoice__c,Off_Systems_Invoice_Page__c, 
                                            OpenItemDetailsVerbageBrazil__c, GP_Financial_Product_Codes__c,Off_Systems_Next_Invoice_Date__c, GP_is_InvoiceDeliveryPhysicalFormRequire__c, 
                                            GP_DisableAddressChangeSelectContarct__c, GP_Legal_Case_Enabled__c,GP_ContractView1__c,GP_ContractView4__c,GP_ContractView2__c,GP_ContractView3__c, 
                                            GP_Is_Receipt_date_required__c, GP_is_late_change_group_required__c,GP_Financial_Product_Codes_Amortization__c, GP_PaymentAdvice__c, GP_Buyout__c, 
                                            GP_Amortization__c, GP_isAddress_Change_Physical_Form_Req__c,GP_AgencyName__c, Add_Accounts__c, GP_Chat_Buttons__c, GP_Chat_Button_ID__c, GP_Currency_Format__c, 
                                            GP_Date_Format__c, GP_Date_Format_2__c, GP_Currency_Code__c, GP_Available_Language_Codes__c, GP_Related_Receipts__c, ToLabel(GP_Contact_US_Purpose__c), 
                                            GP_Case_List__c, GP_Restricted_Dealer_Codes__c, GP_Exclude_Terminated_Assets__c, GP_Restricted_Branch_Code__c, GP_Operating_Unit__c, GP_Restricted_Legal_Status_Codes__c, 
                                            GP_CorpAddress1__c, GP_CorpAddress2__c, GP_CorpAddress3__c, GP_financialCorporationName__c, GP_InterestLetter__c, GP_InvoiceDelivery__c, GP_OpenItemDetails__c, 
                                            GP_SupportPhone__c, GP_WU_Payment__c, Source_DB__c, Buyout_Bank_1__c, Buyout_Bank_2__c, Buyout_Bank_3__c, Buyout_Bank_4__c, Toll_Free__c, Website__c, Fax__c, ABN_Number__c 
                                            FROM TA_Country__c WHERE country_Code__c = : escapedSingleQuotesCountryName];//rmeda Added name field to query for using the country name as reference to get data related to tax letter type FROM specified country custom settings  
        
        SObjectAccessDecision decision = Security.stripInaccessible(
                                            AccessType.READABLE,
                                            PreScreenedCountrySettings);
        if (decision.getRecords().size()>0){
            countrySettings = (TA_Country__c) decision.getRecords()[0];
        }
        return countrySettings;
    }
    
    public static List < TA_Country__c > getOUSettings(String CountryCode, String OperatingUnit) {

        String escapedSingleQuotesCountryCode = String.escapeSingleQuotes(CountryCode);
        String escapedSingleQuotesOperatingUnit = String.escapeSingleQuotes(OperatingUnit);
        list<TA_Country__c> countrySettings = new list<TA_Country__c>();
        List < TA_Country__c > PreScreenedCountrySettings = [SELECT Country_Code__c, GP_Invoice__c, Off_Systems_Invoice_Page__c, Off_Systems_Next_Invoice_Date__c, OpenItemDetailsVerbageBrazil__c, 
                                                    GP_Financial_Product_Codes__c, GP_is_InvoiceDeliveryPhysicalFormRequire__c, GP_DisableAddressChangeSelectContarct__c, GP_Legal_Case_Enabled__c,GP_ContractView1__c,
                                                    GP_ContractView2__c,GP_ContractView3__c,GP_ContractView4__c, GP_Is_Receipt_date_required__c, GP_is_late_change_group_required__c,GP_Financial_Product_Codes_Amortization__c, 
                                                    GP_PaymentAdvice__c, GP_Buyout__c, GP_Amortization__c, GP_isAddress_Change_Physical_Form_Req__c,GP_AgencyName__c, Add_Accounts__c, GP_Chat_Buttons__c, GP_Chat_Button_ID__c, GP_Currency_Format__c, 
                                                    GP_Date_Format__c, GP_Date_Format_2__c, GP_Currency_Code__c, GP_Available_Language_Codes__c, GP_Related_Receipts__c, ToLabel(GP_Contact_US_Purpose__c), GP_Case_List__c, 
                                                    GP_Restricted_Dealer_Codes__c, GP_Exclude_Terminated_Assets__c, GP_Restricted_Branch_Code__c, GP_Operating_Unit__c, GP_Restricted_Legal_Status_Codes__c, GP_CorpAddress1__c, 
                                                    GP_CorpAddress2__c, GP_CorpAddress3__c, GP_financialCorporationName__c, GP_InterestLetter__c, GP_InvoiceDelivery__c, GP_OpenItemDetails__c, GP_SupportPhone__c, GP_WU_Payment__c, Source_DB__c 
                                                    FROM TA_Country__c WHERE GP_Operating_Unit__c INCLUDES(: escapedSingleQuotesOperatingUnit) AND Country_Code__c = : escapedSingleQuotesCountryCode WITH USER_MODE];
        
        SObjectAccessDecision decision = Security.stripInaccessible(
                                            AccessType.READABLE,
                                            PreScreenedCountrySettings);
        for (SObject s: decision.getRecords()){
            countrySettings.add((TA_Country__c)s);
        }
        return countrySettings;
    }
    
    
    
    public static string getUsersPortalCountry() {
        
        
        if(CountryCodeVal == null){
            String countryCode = 'US';
            User usercountry = [SELECT Portal_Country__c FROM User WHERE id = : UserInfo.getUserId()];
        
            if (usercountry.Portal_Country__c != null) {
                countryCode = usercountry.Portal_Country__c;
                if(countryCode == 'UK'){
                    countryCode = 'GB';
                }
            }
            CountryCodeVal = countryCode;
            
        }
        return CountryCodeVal;
    }
    
    public static TA_Country__c getCountrySettings() {
        TA_Country__c countrySettings = new TA_Country__c();
        list<TA_Country__c> PreScreenedCountrySettings = [SELECT Country_Code__c,GP_Invoice__c,Off_Systems_Invoice_Page__c,
                                         Off_Systems_Next_Invoice_Date__c,
                                         GP_is_InvoiceDeliveryPhysicalFormRequire__c,OpenItemDetailsVerbageBrazil__c, 
                                         GP_Financial_Product_Codes__c,GP_DisableAddressChangeSelectContarct__c,
                                         GP_Legal_Case_Enabled__c,GP_ContractView1__c,GP_ContractView2__c,
                                         GP_ContractView3__c,Welcome_Email_Alerts__c,GP_ContractView4__c,GP_ContractView5__c,
                                         GP_Is_Receipt_date_required__c, GP_is_late_change_group_required__c,
                                         GP_Financial_Product_Codes_Amortization__c,  
                                         GP_Buyout__c, GP_Amortization__c, 
                                         GP_isAddress_Change_Physical_Form_Req__c, 
                                         Add_Accounts__c,GP_AgencyName__c,
                                         GP_Chat_Buttons__c, GP_Chat_Button_ID__c, 
                                         GP_Currency_Format__c, GP_Date_Format__c, 
                                         GP_Date_Format_2__c, GP_Currency_Code__c, GP_TaxInformation__c, 
                                         GP_Available_Language_Codes__c, GP_Related_Receipts__c, 
                                         ToLabel(GP_Contact_US_Purpose__c), GP_Case_List__c, GP_Restricted_Dealer_Codes__c, 
                                         GP_Exclude_Terminated_Assets__c, GP_Restricted_Branch_Code__c, GP_Operating_Unit__c, 
                                         GP_Restricted_Legal_Status_Codes__c, GP_CorpAddress1__c, GP_CorpAddress2__c, 
                                         GP_CorpAddress3__c, GP_financialCorporationName__c, GP_InterestLetter__c, GC_CEA_PayHistoryView__c,  
                                         GP_InvoiceDelivery__c, GP_OpenItemDetails__c, GP_SupportPhone__c,
                                         GP_WU_Payment__c, Source_DB__c, Buyout_Bank_1__c, Buyout_Bank_2__c, 
                                         Buyout_Bank_3__c, Buyout_Bank_4__c, Toll_Free__c, ABN_Number__c, Website__c, Fax__c,GC_CA_Enable_Cat_Card__c                                   
                                         FROM TA_Country__c WHERE country_Code__c = : GP_Utility.getUsersPortalCountry()];    
        
        SObjectAccessDecision decision = Security.stripInaccessible(
                                            AccessType.READABLE,
                                            PreScreenedCountrySettings);
        if (decision.getRecords().size()>0){
            countrySettings = (TA_Country__c) decision.getRecords()[0];
        }
        return countrySettings;
    }
    
    
    public static string removePortalSuffix(string userName) {
        return username.substring(0, username.lastindexof('@'));
    }
    public static string getLongDealercode(string shortDealerCode) {
        if ((shortDealerCode.length() == 5) && (shortDealerCode.substring(4, 5).equalsIgnoreCase('R') || shortDealerCode.substring(4, 5).equalsIgnoreCase('N')) &&
            getCountry() == 'CA') {
                return '0' + shortDealerCode + '0000';
            } else if ((shortDealerCode.length() > 5) && (getCountry() == 'CA')) {
                if (shortDealerCode.contains('.')) {
                    String dealerCode = '00' + shortDealerCode.replace('.', '');
                    return dealerCode;
                } else {
                    return '00' + shortDealerCode;
                }
                
            } else {
                return '00' + shortDealerCode + '0000';
            }
    }
    
    
    public static String getCustomerRelationsQueue(String countryCode) {      
        return [SELECT GP_Customer_Relations_Queue__c FROM TA_Country__c WHERE Country_Code__c = : countryCode].GP_Customer_Relations_Queue__c;
    }
    
    public static TA_Country__c getGPCustomerRelationsQueue(String countryCode) {
        return [SELECT GP_Customer_Relations_Queue__c, GP_Insurance_Queue__c, GP_Payoff_or_Disposed_Contract_Queue__c,GC_CA_CustRelationsQueue__c, GC_CA_AddressChangeQueue__c FROM TA_Country__c WHERE Country_Code__c = : countryCode WITH USER_MODE limit 1];
    }
    public static boolean isElgibleContractToAdd(Contract_c__c con, TA_Country__c userSettings, boolean isErrorMessage) {
        
        //TA_Country__c settings = GP_Utility.getCountrySettings();
        
      
        if (!(con.Source__c != null && userSettings.GP_Operating_Unit__c != null && (isListContains(userSettings.GP_Operating_Unit__c, con.Source__c, ';')))) {
          
            if (isErrorMessage){
                ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR, system.Label.GP_Unable_to_Add_Contract + ' ' + userSettings.GP_SupportPhone__c));
            }
            return false;
        }
       
        if (con.Legal_Status_Code__c != null && userSettings.GP_Restricted_Legal_Status_Codes__c != null && (isListContains(userSettings.GP_Restricted_Legal_Status_Codes__c, con.Legal_Status_Code__c.trim(), ';'))) {
            
            if (isErrorMessage){
                ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR, system.Label.GP_Unable_to_Add_Contract + ' ' + userSettings.GP_SupportPhone__c));
            }
            return false;
        }
        
        if (userSettings.GP_Legal_Case_Enabled__c && con.Legal_Case_Open__c) {
           
            if (isErrorMessage){
                ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR, system.Label.GP_Unable_to_Add_Contract + ' ' + userSettings.GP_SupportPhone__c));
            }
            return false;
        }
     
        
        //if ((con.Branch__c != null || con.Branch_Code__c!= null) && userSettings.GP_Restricted_Branch_Code__c != null && (isListContains(userSettings.GP_Restricted_Branch_Code__c, con.Branch_Code__c, ';'))) {
        
        if ((con.Branch__c != null || con.Branch_Code__c!= null) && userSettings.GP_Restricted_Branch_Code__c != null
            && ((isListContains(userSettings.GP_Restricted_Branch_Code__c, con.Branch_Code__c, ';')) 
                || (isListContains(userSettings.GP_Restricted_Branch_Code__c, con.Branch__c, ';')))) {
                    
                
                    if (isErrorMessage){
                        ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR, system.Label.GP_Unable_to_Add_Contract + ' ' + userSettings.GP_SupportPhone__c));
                    }
                    return false;
                }
        
        
        if (con.UnisonDealer__c != null && userSettings.GP_Restricted_Dealer_Codes__c != null && (isListContains(userSettings.GP_Restricted_Dealer_Codes__c, con.UnisonDealer__c, ';'))) {
            ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR, system.Label.GP_Unable_to_Add_Contract + ' ' + userSettings.GP_SupportPhone__c));
            if (isErrorMessage){
                
            }
            return false;
        }
        
       
        
        if (userSettings.GP_Exclude_Terminated_Assets__c) {
            list < Asset__C > relatedassets;
            if (con.Assets2__r != null && con.Assets2__r.size() > 0) {
                relatedassets = con.Assets2__r;
                for (Asset__c a: relatedassets) {
                    if ((a.Return_Type__c != null && a.Return_Type__c.equalsIgnorecase('REPOS_REQUEST')) || (a.Return_Type__c != null && a.Return_Type__c.equalsIgnorecase('NOTIFY_OF_INTENT_TO_RETURN'))) {
                        if (isErrorMessage){
                            ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR, system.Label.GP_Unable_to_Add_Contract + ' ' + userSettings.GP_SupportPhone__c));
                        }
                      
                        return false;
                    }
                }
            }
        }
        return true;
    }
    
    
    public static boolean isElgibleContractToView(Contract_c__c con) {
        
        TA_Country__c settings = GP_Utility.getCountrySettings();
        
        
        if (con.Legal_Status_Code__c != null && settings.GP_Restricted_Legal_Status_Codes__c != null && (isListContains(settings.GP_Restricted_Legal_Status_Codes__c, con.Legal_Status_Code__c, ';'))) {
            
            //ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR, system.Label.Registration_Validation));
            return false;
        }
        
        // if ((con.Branch__c != null || con.Branch_Code__c!= null) && settings.GP_Restricted_Branch_Code__c != null && (isListContains(settings.GP_Restricted_Branch_Code__c, con.Branch_Code__c, ';'))) {
        if ((con.Branch__c != null || con.Branch_Code__c!= null) && settings.GP_Restricted_Branch_Code__c != null
            && ((isListContains(settings.GP_Restricted_Branch_Code__c, con.Branch_Code__c, ';')) 
                || (isListContains(settings.GP_Restricted_Branch_Code__c, con.Branch__c, ';')))) {
                    
               
                    //ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR, system.Label.GP_Unable_to_Add_Contract + ' '+ settings.GP_SupportPhone__c));
                    return false;
                }
        
        if (settings.GP_Exclude_Terminated_Assets__c) {
            
            list < Asset__c > assets = GP_ContractSharing.getAssets(con.Id);
            //list<Asset__c> assets = [SELECT Name, Asset_Status__c, model__c, serialnumber__c,Return_Type__c FROM Asset__c WHERE Contract_Number__c =: con.Id];  
            if (assets != null && assets.size() > 0 && con.Active_Assets__c > 0) {
                for (Asset__c a: assets) {
                    if ((a.Return_Type__c != null && a.Return_Type__c.equalsIgnorecase('REPOS_REQUEST')) || (a.Return_Type__c != null && a.Return_Type__c.equalsIgnorecase('NOTIFY_OF_INTENT_TO_RETURN'))) {
                        //ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR, system.Label.Registration_Validation));
                      
                        return false;
                    }
                }
            }
        }
        return true;
    }
    
    public static boolean isValidContract(Contract_c__c con, String contractNumber, String contractZip, String contractSerial, String commYear, String commMonth) {
        {
            
            TA_Country__c settings = GP_Utility.getCountrySettings();
            
            if (con.Commencement_Date__c.month() != Integer.valueOf(commMonth) || con.Commencement_Date__c.year() != Integer.valueOf(commYear)) {
               
                ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR, system.Label.Registration_Validation));
                return false;
            }
            
            if (!(Integer.valueOf(con.Active_Assets__c) > 0)) {
               
                ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR, system.Label.GP_Inactice_contract_is_not_allowed));
                return false;
            }
            if (contractSerial != null) {
                Asset__c[] assets = [SELECT id FROM Asset__c WHERE Contract_Number__c = : con.id and SerialNumber__c = : contractSerial];
               
                if (!(assets.size() > 0)) {
                    Asset__c[] assets1 = [SELECT id FROM Asset__c WHERE Contract_Number__c = : con.id and CCAN__c = : contractSerial];
                    
                    if (!(assets1.size() > 0)) {
                        ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR, system.Label.Registration_Validation));
                       
                        return false;
                        
                    }
                    
                }
            }
            return true;
        }
    }
    
    public static String getLanguage(String langCode) {
      
        if (langCode.equalsIgnorecase('en_US'))
            return LabelTranslator.translate('GP_English', langCode);
        else if (langCode.equalsIgnorecase('en_GB'))
            return LabelTranslator.translate('GP_English', langCode);
        else if (langCode.equalsIgnorecase('en_AU'))
            return LabelTranslator.translate('GP_English', langCode);
        else if (langCode.equalsIgnorecase('es_MX'))
            return LabelTranslator.translate('GP_Spanish_Mexican', langCode);
        else if (langCode.equalsIgnorecase('es_US'))
            return LabelTranslator.translate('GP_Spanish_Mexican', langCode);
        
        else if (langCode.equalsIgnorecase('en_CA'))
            return LabelTranslator.translate('GP_English', langCode);
        
        else if (langCode.equalsIgnorecase('fr_CA'))
            return LabelTranslator.translate('GP_French_France', langCode);
        
        // else if(langCode.equalsIgnorecase('es'))
        //return LabelTranslator.translate('GP_Spanish',langCode);
        
        else if (langCode.equalsIgnorecase('zh_CN'))
            return LabelTranslator.translate('GP_Chinese_Simplified', langCode);
        
        else if (langCode.equalsIgnorecase('fr'))
            return LabelTranslator.translate('GP_French_France', langCode);
        else if (langCode.equalsIgnorecase('fr_FR'))
            return LabelTranslator.translate('GP_French_France', langCode);
        
        
        else if (langCode.equalsIgnorecase('th'))
            return LabelTranslator.translate('GP_Thai', langCode);
        
        else if (langCode.equalsIgnorecase('th_TH'))
            return LabelTranslator.translate('GP_Thai', langCode);
        
        else if (langCode.equalsIgnorecase('ja_JP'))
            return LabelTranslator.translate('GP_Japanese', langCode);
        else if (langCode.equalsIgnorecase('ja'))
            return LabelTranslator.translate('GP_Japanese', langCode);
        else if (langCode.equalsIgnorecase('nl_NL'))
            return LabelTranslator.translate('GP_Dutch', langCode);
        
        
        else if (langCode.equalsIgnorecase('zh_SG'))
            return LabelTranslator.translate('GP_Chinese_Simplified', langCode);
        
        //Added by DP
        else if (langCode.equalsIgnorecase('pt_BR'))
            return LabelTranslator.translate('GP_Portuguese', langCode);
        
        
        else
            return LabelTranslator.translate('GP_English', 'en_US');
    }
    
    
    public static String getLanguageStr(String langCode) {
        
        if (langCode.equalsIgnoreCase('en_US'))
            return 'English';
        else if (langCode.equalsIgnoreCase('en_GB'))
            return system.Label.GP_English;
        else if (langCode.equalsIgnoreCase('en_AU'))
            return 'English';
         else if (langCode.equalsIgnoreCase('en_NZ'))
             return 'English';
        else if (langCode.equalsIgnoreCase('zh_CN'))
            return system.Label.GP_Chinese_Lang;
        else if (langCode.equalsIgnoreCase('ja_JP'))
            return system.Label.GP_Japanese_Lang;
        else if (langCode.equalsIgnoreCase('ja'))
            return system.Label.GP_Japanese_Lang;
        else if (langCode.equalsIgnoreCase('es_mx'))
            return system.Label.GP_Spanish_Lang;
        else if (langCode.equalsIgnoreCase('es_US'))
            return system.Label.GP_Spanish_Lang;
        
        else if (langCode.equalsIgnoreCase('en_CA'))
            return 'English';
        else if (langCode.equalsIgnoreCase('fr_CA'))
            return system.Label.GP_French_Lang;
        
        // else if(langCode.equalsIgnoreCase('es'))
        // return system.Label.GP_Spanish_Lang;
        
        else if (langCode.equalsIgnoreCase('fr'))
            return system.Label.GP_French_Lang;
        else if (langCode.equalsIgnoreCase('fr_FR'))
            return system.Label.GP_French_Lang;
        
        
        else if (langCode.equalsIgnoreCase('th'))
            return system.Label.GP_Thai_Lang;
        
        else if (langCode.equalsIgnoreCase('th_TH'))
            return system.Label.GP_Thai_Lang;
        
        else if (langCode.equalsIgnoreCase('nl_NL'))
            return system.Label.GP_Dutch_Lang;
        else if (langCode.equalsIgnoreCase('zh_SG'))
            return system.Label.GP_Chinese_Lang;
        
        //Added by DP
        else if (langCode.equalsIgnoreCase('pt_BR'))
            return system.Label.GP_Portuguese_Lang;
        
        
        else
            return '';
    }
    
    public static String getEndonym(String langCode) {
        
        if (langCode.equalsIgnoreCase('en_US'))
            return 'English';
        else if (langCode.equalsIgnoreCase('en_GB'))
            return 'English';
        else if (langCode.equalsIgnoreCase('en_AU'))
            return 'English';
        else if (langCode.equalsIgnoreCase('zh_CN'))
            return system.Label.GP_Chinese_Endonym;
        else if (langCode.equalsIgnoreCase('fr_CA'))
            return system.Label.GP_French_Endonym;
        else if (langCode.equalsIgnoreCase('en_CA'))
            return 'English';
        
        else if (langCode.equalsIgnoreCase('ja_JP'))
            return system.Label.GP_Japanese_Endonym;
        else if (langCode.equalsIgnoreCase('ja'))
            return system.Label.GP_Japanese_Endonym;
        else if (langCode.equalsIgnoreCase('es_mx'))
            return system.Label.GP_Spanish_Endonym;
        else if (langCode.contains('es'))
            return system.Label.GP_Spanish_Endonym;
        
        else if (langCode.equalsIgnoreCase('fr'))
            return system.Label.GP_French_Endonym;
        
        else if (langCode.equalsIgnoreCase('fr_FR'))
            return system.Label.GP_French_Endonym;
        
        
        else if (langCode.equalsIgnoreCase('th'))
            return system.Label.GP_Thai_Endonym;
        
        else if (langCode.equalsIgnoreCase('th_TH'))
            return system.Label.GP_Thai_Endonym;
        else if (langCode.equalsIgnoreCase('nl_NL'))
            return system.Label.GP_Dutch_Endonym;
        else if (langCode.equalsIgnoreCase('zh_SG'))
            return system.Label.GP_Chinese_Endonym;
        
        //Added by DP for Portuguese
        else if (langCode.equalsIgnoreCase('pt_BR'))
            return system.Label.GP_Portuguese_Endonym;
        
        else
            return 'English';
    }
    
    public static boolean isCustomerPortalAllowed() {
        String Country = GP_Utility.getCountry();
        
        return Boolean.valueOf([SELECT GP_is_Portal_Allowed_to_View__c FROM TA_Country__c WHERE Country_Code__c = : country].GP_is_Portal_Allowed_to_View__c);
    }
    
    public static string formatCurrency(list < string > format, string amount) {
        string result;
      
        decimal amt = Decimal.valueOf(amount);
        amt = amt.setScale(2);
        result = amt.format();
       
        string decimalPlaces = result.substringAfterLast('.');
        result = String.format(amt.format(), format);
        
        if (decimalPlaces.length() == 0) {
            result = result + '.00';
        } else if (decimalPlaces.length() == 1) {
            result = result + '0';
        }
        
        return result;
    }
    
    public static String getCurrencyFormat(String curCode, String formatList) {
        
        list < String > l1 = formatList.split(';');
        map < String, String > ccodes = new map < String, String > ();
        for (String lineItem: l1) {
            ccodes.put(lineItem.split(':')[0].trim(), lineItem.split(':')[1].trim());
        }
        return ccodes.get(curCode.trim());
    }
    
    public static String getCaseType(String reason) {
     
        
        if (reason.equalsIgnoreCase(system.Label.GP_AccountInformation)) {
            return 'Account Info change';
        } else if (reason.equalsIgnoreCase('Buyout or Disposed Contract') || reason.equalsIgnoreCase(system.Label.GP_PayofforDisposedContract)) {
            return 'Buyout';
        } else if (reason.equalsIgnoreCase(system.Label.GP_EarlyTermination)) {
            return 'Early Termination';
        } else if (reason.equalsIgnoreCase(system.Label.GP_ChargesPenaltiesorFees)) {
            return 'Late Charge Issue';
        } else if (reason.equalsIgnoreCase(system.Label.GP_Tax_Information)) {
            return 'Tax Information';
        } else if (reason.equalsIgnoreCase(system.Label.GP_FormsorDocuments)) {
            return 'Documents';
        } else if (reason.equalsIgnoreCase(system.Label.GP_Insurance)) {
            return 'Insurance';
        } else if (reason.equalsIgnoreCase(system.Label.GP_Alerts)) {
            return 'Alerts';
        } else if (reason.equalsIgnoreCase(system.Label.GC_CA_ChargePenaltyFee)) {
            return 'Charges, Penalties, or Fees';
        } else if (reason.equalsIgnoreCase(system.Label.GC_CA_IntrLetterFormOrDoc)) {
            return 'Interest Letter, Forms, or Documents';
        } else if (reason.equalsIgnoreCase(system.Label.GC_CA_DisputeCharge)) {
            return 'Dispute a Charge';
        } else if (reason.equalsIgnoreCase(system.Label.GC_CA_ReqCreditIncrease)) {
            return 'Request for Credit Increase';
        } else if (reason.equalsIgnoreCase(system.Label.GC_CA_Rewards)) {
            return 'Rewards Inquiry';
        }
        else if(reason.equalsIgnoreCase(system.label.GC_Rewards_Information)){
            return 'Rewards Information';
        } else if(reason.equalsIgnoreCase(system.label.GC_Resend_Certification)){
            return 'Resend Certificate';
        } else if(reason.equalsIgnoreCase(system.label.GC_Contact_Update)){
            return 'Account Info Change';
        } else if(reason.equalsIgnoreCase(system.label.GC_UseCatCard)){
            return 'Cat Credit Inquire';
        }else if(reason.equalsIgnoreCase(system.label.GC_Dispute)){
            return 'Dispute a Charge';
        }
        else {
            return 'Customer Inquiry';
        }
        
    }
    
    
    public static String getCountryBySource(String source, string country) {
        
        String sourceCode;
        String countryCode;
        string contractCountry;
        
        if (source != null) {
            sourceCode = source.substring(0, 2);
            
        }
        
        countryCode = [SELECT Country_Code__c FROM TA_Country__c WHERE GP_Primary_OU_Code__c = : sourceCode].Country_Code__c;
       
        
        if (country != null) {
            
            
            
            contractCountry = [SELECT id, Country_Code__c FROM TA_Country__c WHERE Country_Code__c = : country].Country_Code__c;
            //contractCountry =country;
           
            
            if (contractCountry != null && contractCountry != countryCode) {
                countryCode = contractCountry;
            }
        }
        return countryCode;
    }
    
    
    
    
    
    public static String getCountryName(String countryCode) {
        return [SELECT name FROM TA_Country__c WHERE Country_Code__c = : countryCode limit 1].name;
    }
    
    public static Boolean validateEmail(String email) {
        Boolean res = true;
        
        
        //String emailRegex = '^[a-zA-Z0-9._|\\\\%#~`=?&/$^*!}{+-]+@[a-zA-Z0-9.-]+\\.[a-zA-Z]{2,4}$';
        //String emailRegex = '[a-zA-Z0-9.+_-]+@[a-zA-Z]+.[a-zA-Z]{2,4}';
        String emailRegex = '([a-zA-Z0-9_\\-\\.\\+]+)@((\\[a-z]{1,3}\\.[a-z]{1,3}\\.[a-z]{1,3}\\.)|(([a-zA-Z0-9\\-]+\\.)+))([a-zA-Z]{2,4}|[0-9]{1,3})';
		
            
        Pattern MyPattern = Pattern.compile(emailRegex);
        Matcher MyMatcher = MyPattern.matcher(email);
        
        if (!MyMatcher.matches())
            res = false;
        return res;
    }
    
    public static String getChatButtonID(String listOfButtonIds, String langCode, String splitItem) {
        
        String chatButtonId;
        list < String > listOfItems = listOfButtonIds.split(splitItem);
       
        for (String str: listOfItems) {
          
            if (str.trim().contains(langCode.trim())) {
               
                chatButtonId = str;
                integer strIndex = chatButtonId.indexOf('.');
                if (strIndex > 1)
                    return chatButtonId.substring(0, strIndex);
                else
                    return chatButtonId;
                
            }
            
        }
        return '';
    }
    
    
    public static Boolean isListContains(String listOfItemsString, String compareItem, String splitItem) {
        
        
        if ( String.isEmpty(compareItem)) {
            return false;
        }
        
        list < String > listOfItems = listOfItemsString.split(splitItem);
        
        for (String str: listOfItems) {
            if (compareItem.contains(str.trim())) {
                return true;
            }
        }
        return false;
    }
    
    public static String getCountryBySource(String source) {
        
        String sourceCode;
        String countryCode;
        
        if (source != null) {
            sourceCode = source.substring(0, 2);
            
        }
        countryCode = [SELECT Country_Code__c FROM TA_Country__c WHERE GP_Primary_OU_Code__c = : sourceCode].Country_Code__c;
        return countryCode;
    }
    
    
    public static Boolean isContractAdded(String conId) {
        
        if (UserInfo.getFirstName() != 'CustomerPortal' && UserInfo.getFirstName() != 'DealerPortal' && UserInfo.getFirstName() != 'catfinancialna') {
            
            list < Contract_c__Share > cons = [SELECT id FROM Contract_c__Share WHERE ParentId = : conId and UserOrGroupId = : UserInfo.getUserId()];
            
            if (cons.size() > 0)
                return true;
            else
                return false;
        } else
            return false;
    }
    
    
    public static boolean detectDevice() {
        //For detecting the devices
        String userAgent = ApexPages.currentPage().getHeaders().get('USER-AGENT');
        Set < String > mobileSet = new Set < String > ();
        String mobileuserAgent = 'iPhone|iPod|Android|IEMobile'; // Removing iPad as per Issue#837 Nishant14012016
        Pattern regexPattern = Pattern.compile('/iPhone|iPod|Android|IEMobile/i'); // Removing iPad as per Issue#837 Nishant14012016
        mobileSet.addAll(mobileuserAgent.split('\\|'));
        boolean isMobile = false;
        
        For(String mAgent: mobileSet) {
            if (userAgent != null && userAgent.containsignorecase(mAgent)) {
                if (mAgent == 'Android' && !(userAgent.containsignorecase('Mobile'))) {
                    isMobile = false;
                    break;
                } else {
                    isMobile = true;
                    break;
                }
                
            }
        }
        
        return isMobile;
    }
    
    public static String getCountryCode(String locale) {
        
        String countryCode = '';
        if (locale.contains('_')) {
            string[] locale1 = locale.split('_');
            countryCode = locale1[1].toUpperCase();
        } else {
            countryCode = locale.toUpperCase();
        }
        return countryCode;
    }
    
    public static String getLangCode(String locale) {
        String languageCode = 'en_US';
        
        if (locale.equalsIgnoreCase('en_GB')) {
            return 'en_GB';
        }
        if (locale.equalsIgnoreCase('en_IE')) {
            return 'en_GB';
        }
        if (locale.equalsIgnoreCase('en_NL')) {
            return 'en_GB';
        }
        if (locale.equalsIgnoreCase('en_OM')) {
            return 'en_GB';
        }
        if (locale.equalsIgnoreCase('en_BR')) {
            return 'en_GB';
        }
        if (locale.equalsIgnoreCase('en_AE')) {
            return 'en_GB';
        }
        
        if (locale.equalsIgnoreCase('en_BZ')) {
            return 'en_GB';
        }
        if (locale.equalsIgnoreCase('en_CA')) {
            return 'en_CA';
        }
        if (locale.equalsIgnoreCase('en_SR')) {
            return 'en_GB';
        }
        
        if (locale.equalsIgnoreCase('en_PR')) {
            return 'en_GB';
        }
        if (locale.equalsIgnoreCase('en_PH')) {
            return 'en_GB';
        }
        
        if (locale.equalsIgnoreCase('en_TH')) {
            return 'en_GB';
        }
        if (locale.equalsIgnoreCase('en_BS')) {
            return 'en_GB';
        }
        
        if (locale.equalsIgnoreCase('en_HT')) {
            return 'en_GB';
        }
        if (locale.equalsIgnoreCase('en_JM')) {
            return 'en_GB';
        }
        if (locale.equalsIgnoreCase('en_TT')) {
            return 'en_GB';
        }
        if (locale.equalsIgnoreCase('en_SG')) {
            return 'en_GB';
        }
        if (locale.equalsIgnoreCase('en_MY')) {
            return 'en_GB';
        }
        
        if (locale.equalsIgnoreCase('fr')) {
            return 'fr';
        }
        if (locale.equalsIgnoreCase('fr_FR')) {
            return 'fr_FR';
        }
        if (locale.equalsIgnoreCase('fr_CA')) {
            return 'fr_CA';
        }
        
        if (locale.equalsIgnoreCase('th')) {
            return 'th';
        }
        if (locale.equalsIgnoreCase('ja')) {
            return 'ja';
        }
        if (locale.equalsIgnoreCase('th_TH')) {
            return 'th_TH';
        }
        
        if (locale.equalsIgnoreCase('zh_SG')) {
            return 'zh_CN';
        }
        
        if (locale.equalsIgnoreCase('ja_JP')) {
            return 'ja_JP';
        }
        if (locale.equalsIgnoreCase('nl_NL')) {
            return 'nl_NL';
        }
        if (locale.equalsIgnoreCase('en_AU')) {
            return 'en_AU';
        }
        
        //Added by DP
        if (locale.equalsIgnoreCase('pt_BR')) {
            return 'pt_BR';
        }
        
        
        if (locale.contains('_')) {
            string[] locale1 = locale.split('_');
            String langCode = locale1[0].toUpperCase();
            
            
            
            if (langCode.equalsIgnoreCase('zh'))
                return 'zh_CN';
            
        }
        
        if (locale.contains('_')) {
            string[] locale1 = locale.split('_');
            String langCode = locale1[0].toUpperCase();
            
            if (langCode.equalsIgnoreCase('en')){
                System.debug('GP-Utility langCode--->Line 1510');
                return 'en_GB';
            }
            
            if (langCode.equalsIgnoreCase('th'))
                return 'th';
            
        }
        
        if (locale.contains('_')) {
            string[] locale1 = locale.split('_');
            String langCode = locale1[0].toUpperCase();
            
            if (langCode.equalsIgnoreCase('en')){
                 System.debug('GP-Utility langCode--->Line 1524');
                return 'en_GB'; }
            
            if (langCode.equalsIgnoreCase('fr'))
                return 'fr';
            
        }
        if (locale.contains('_')) {
            string[] locale1 = locale.split('_');
            String langCode = locale1[0].toUpperCase();
            
            if (langCode.equalsIgnoreCase('en')){
                 System.debug('GP-Utility langCode--->Line 1536');
                return 'en_GB';}
            
            if (langCode.equalsIgnoreCase('es'))
                return 'es_MX';
            
        }
        if (locale.contains('_')) {
            string[] locale1 = locale.split('_');
            String langCode = locale1[0].toUpperCase();
            
            if (langCode.equalsIgnoreCase('en_CA'))
                return 'en_CA';
            
            if (langCode.equalsIgnoreCase('fr_CA'))
                return 'fr_CA';
            
        }
        
        return languageCode;
    }
    
    public static boolean isElgibleToAddAccounts() {
        TA_Country__c settings = GP_Utility.getCountrySettings();
        return settings.Add_Accounts__c;
    }
    //rmeda ca changes starts
    //rmeda added for bad legal status contracts for commercial accounts.
    public static boolean isBadLegalStatus(string contStatus){
        string allowedStatus = GP_Properties__c.getInstance('Allowed Legal Status').Long_Value__c;
        if (contStatus != null && !allowedStatus.contains(contStatus)){
            return true;
        }
        else{
            return false;
        }
    }
    
    

    public static GP_CountrySettings__c getCountryCustomSettings(){
        string country = getCountry();
        string country_name = getCountryName(country);
        return GP_CountrySettings__c.getInstance(country_name);
    } 
    
    
    //rmeda ca changes ends.
    
    
    //san change to update user loclae for internal users only
    
    public static string getInternalUsrLang(){                               
        Cookie usrMaintCookie = ApexPages.currentPage().getCookies().get('usrMaintPageCookie');   
        //Cookie identifyCookie = ApexPages.currentPage().getCookies().get('localeCookie');
        
        if(usrMaintCookie!=null)
            return usrMaintCookie.getValue();
        else
            return getLocale();         
        
    }  
    
    public static string getDualDateFormat(){                               
        String pageLocale;
        string date_format;
        TA_Country__c settings = GP_Utility.getCountrySettings();
       
        
        if(GP_Utility.isInternalPortalUser()){
            pageLocale = GP_Utility.getInternalUsrLang();
        }   
        else
        {
            pageLocale = GP_Utility.getLocale();
        }  
        
      
        
        List<String> langCode = new list<string>();
        if (settings.GP_Available_Language_Codes__c != null){
            langCode = settings.GP_Available_Language_Codes__c.split(';');
        }
        
        if(langCode.size()> 0 && langCode[0] == pageLocale)
        {
            date_format = settings.GP_Date_Format__c;
        }
        else if(langCode.size()> 1 && langCode[1] == pageLocale)
        {
            date_format = settings.GP_Date_Format_2__c;
        }
        
       
        
        return date_format ;
    }
}