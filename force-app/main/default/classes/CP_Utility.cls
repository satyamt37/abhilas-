public with sharing class CP_Utility {
    //RMeda changes start
    public static boolean backupSharingFirstRun = true;
    public static boolean restoreSharingFirstRun = true;
    
    //RMeda Changes End. 
    
    public static final string PORTAL_USER_TYPE = 'PowerCustomerSuccess';
    
    public static string addPortalSuffix(string userName){
        //Don't add the suffix if username is already a valid email
        //SN20160101
        //system.debug('sanjay'+username);
        if(username!= null && username!='')
        {
            if (isValidEmail(userName)){
                return userName;   
            }
        }
        else
        {
            ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.FATAL,System.Label.URL_Redirection_Error+' username')); // ALM 1901 07/2017 
        }
        //For sandboxes, add the sandbox name to the end
        string env = AdminUtility.getEnvironmentByCustomSetting();
        system.debug('AAAA'+env);
        if (env == 'PROD'){
            return userName + '@portal.catfinancial.com';
        }
        else{
            return userName + '@portal.catfinancial.com.' + env.tolowercase();
        }
        
        return userName + '@portal.catfinancial.com';
    }
    
    public static string removePortalSuffix(string userName){
        return username.substring(0, username.lastindexof('@'));
    }
    
    public static string removePortalSuffixIfExists(string userName){
        if(username.contains('@portal.catfinancial.com')){
            return username.substring(0, username.lastindexof('@portal.catfinancial.com'));             
        }
        else 
            return userName;
    }
    
    public static boolean isInternalPortalUser(){
        return (userinfo.getProfileId() == Admin_Setting__c.getInstance('Admin Profile ID').text_value__c || 
                userinfo.getUserType() == 'Standard' ||
                userinfo.getProfileId() == CP_Properties__c.getInstance('NABC Profile ID').value__c);
    }
    
    
    public static boolean isCustomerPortalUser(){
        
        return userinfo.getProfileId() == CP_Properties__c.getInstance('Portal Manager Overage ID').value__c;
    }
    
    public static boolean isDealerPortalUser(){
        //system.debug('*****Dealer Logged-In Profile ID' + CP_Properties__c.getInstance('Dealer Logged-In Profile ID').value__c);
        //kjhb ALM 667- If User is associated with either profile (old profile or new) then the person is a dealer. returning true. - Dealer Migration Project
        return((userinfo.getProfileId() == CP_Properties__c.getInstance('Dealer Logged-In Profile ID').value__c) || (userinfo.getProfileId() == CP_Properties__c.getInstance('Portal Partner ID').value__c));
        //return userinfo.getProfileId() == CP_Properties__c.getInstance('Dealer Logged-In Profile ID').value__c;   
        // return true; 
    }
    
    
    public static string getLongDealercode(string shortDealerCode){
        if((shortDealerCode.length() == 5) && (shortDealerCode.substring(4,5).equalsIgnoreCase('R') || shortDealerCode.substring(4,5).equalsIgnoreCase('N')) && 
           getCountry() == 'CA'){
               system.debug('here in utility class');
               system.debug('0' + shortDealerCode + '0000');
               return '0' + shortDealerCode + '0000';
           }
        else if((shortDealerCode.length() > 5) && (getCountry() == 'CA')){
            if(shortDealerCode.contains('.')){
                String dealerCode = '00' + shortDealerCode.replace('.', '');
                system.debug('here in utility class');
                system.debug(dealerCode);
                return dealerCode;
            }
            else{
                system.debug('here in utility class');
                system.debug('00' + shortDealerCode);
                return  '00' + shortDealerCode;
            }
            
        }else{
            system.debug('here in utility class');
            system.debug('00' + shortDealerCode + '0000');
            return '00' + shortDealerCode + '0000';
        }
    }
    
    public static string getShortDealerCode(string longDealerCode){
        system.debug('dealer code1: ' + longDealerCode);
        integer startIndex = 1;
        integer endIndex = 5;
        //Override codes that start with 00
        if (longDealerCode.startsWith('00') && getCountry() != 'CA'){
            startIndex = 2;
            endIndex = 6;
        }
        else if(longDealerCode.startsWith('0') && (longDealerCode.substring(5,6).equalsIgnoreCase('R') || longDealerCode.substring(5,6).equalsIgnoreCase('N')) && 
                getCountry() == 'CA'){
                    startIndex = 1;
                    endIndex = 6;
                }
        else if(longDealerCode.startsWith('00') && getCountry() == 'CA' && longDealerCode.endsWith('0000')){
            startIndex = 2;
            endIndex = 6;           
        }
        else if(longDealerCode.startsWith('00') && getCountry() == 'CA' && !(longDealerCode.endsWith('0000'))){
            startIndex = 2;
            endIndex = 6; 
            //endIndex = longDealerCode.length(); 
        }
        
        return longDealerCode.substring(startIndex,endIndex);
    }
    
    public static map<string, string> getRelatedDealers(){
        
        //Get dealer parent account
        Account userDealer = [select Contact.Account.Id from User where id = :UserInfo.getUserId() WITH USER_MODE].Contact.Account;
        userDealer = [select Dealer_Code_del__c, ParentId from Account where id = :userDealer.Id WITH USER_MODE];
        
        //Get other dealer codes
        list<Account> dealerAccts = new list<Account>();
        dealerAccts.add(userDealer);    //Default to just the user's dealer
        
        system.debug('Checking on related dealers for: ' + userDealer);
        if (userDealer.parentId != null){
            dealerAccts = [select Dealer_Code_del__c  from Account 
                           where parentId = :userDealer.parentId or id = :userDealer.parentId WITH USER_MODE];    //Extend to siblings if they exist
        }
        
        //Build list of dealer codes
        system.debug('Building list of codes' + userDealer);
        map<string, string> codeList = new map<string, string>();
        for (Account dealer : dealerAccts){
            codeList.put(getShortDealerCode(dealer.Dealer_Code_del__c), getShortDealerCode(dealer.Dealer_Code_del__c));
        }
        return codeList;
    }
    
    public static CP_CountrySettings__c getCountrySettings(Contract_c__c contract){
        string country = getPortalCountry(contract.source__c , contract.branch__c);
        return CP_CountrySettings__c.getInstance(country);
    }
    
    public static CP_CountrySettings__c getCountrySettings(){
        string country = getCountry();
        if(country.contains('MX') || country.contains('mx')){
            country = 'US';
        }
        
        return CP_CountrySettings__c.getInstance(country);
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
        system.debug('branch code is: ' + branchCode);
        
        //Check and see if contract branch is one of the "variant" countries
        CP_Branches__c branch = CP_Branches__c.getInstance(branchCode);
        if (branch != null){
            system.debug('Variant detected: ' + branch.Country_Name__c);
            system.debug('Returning country: ' + branch.Country_Name__c);
            return branch.Country_Name__c;
        }
        else{
            system.debug('Returning country: ' + source);
            return source;
        }
    }
    
    public static list<string> getAllowedBranchCodes(){
        string codeString = CP_Properties__c.getInstance('Allowed Branch Codes').Long_Value__c;
        codeString = codeString.replace(' ','');
        return codeString.split(',');
    }
    
    public static list<string> getAllowedLegalStatus(){
        string codeString = CP_Properties__c.getInstance('Allowed Legal Status').Long_Value__c;
        codeString = codeString.replace(' ','');
        return codeString.split(',');
    }
    /*
    public static CP_CWSDirectoryLib.Person getCWSPerson(string username){
        CP_CWSDirectory.cws dirService = new CP_CWSDirectory.cws();
        dirService.inputHttpHeaders_x = new Map<String, String>();
        dirService.inputHttpHeaders_x.put('Authorization', CP_Properties__c.getInstance('CWS Basic Auth Key').value__c);
        dirService.clientCertName_x = CP_Properties__c.getInstance('CWS Client Cert').value__c; 
        dirService.timeout_x = 60000;
        return dirService.getPersonByLogonId(username);
    }
    
    public static CP_CWSPasswordLib.Response getChallengeQuestion(string username){
        CP_CWSPassword.passwordManagement pwdService = new CP_CWSPassword.passwordManagement();
        CP_CWSPasswordLib.Response pwdResponse = new CP_CWSPasswordLib.Response();
        pwdService.inputHttpHeaders_x = new Map<String, String>();
        pwdService.inputHttpHeaders_x.put('Authorization', CP_Properties__c.getInstance('CWS Basic Auth Key').value__c);
        pwdService.clientCertName_x = CP_Properties__c.getInstance('CWS Client Cert').value__c;
        pwdResponse = pwdService.doChallengeResponse('GetChalTop1', username, null, null);
        return pwdResponse;
    }
    
    public static CP_CWSPasswordLib.Response changeCWSPassword(string username, string oldPassword, string newPassword, 
                                                               string confirmPassword){
                                                                   CP_CWSPassword.passwordManagement pwdService = new CP_CWSPassword.passwordManagement();
                                                                   pwdService.inputHttpHeaders_x = new Map<String, String>();
                                                                   pwdService.inputHttpHeaders_x.put('Authorization', CP_Properties__c.getInstance('CWS Basic Auth Key').value__c);
                                                                   pwdService.clientCertName_x = CP_Properties__c.getInstance('CWS Client Cert').value__c;
                                                                   pwdService.timeout_x = 60000;            
                                                                   CP_CWSPasswordLib.Response resp = new CP_CWSPasswordLib.Response();
                                                                   return resp = pwdService.changePassword(username, oldPassword, newPassword, confirmPassword);
                                                          }
        */ 
    public static boolean checkCommAcctStatusCode (list<Account> accts){
        for (Account acct : accts){
            system.debug(LoggingLevel.INFO, 'Checking account: ' + acct.id + 'with codes: ' + acct.status__c);
            if (acct.status__c != null){
                list<string> blockedCodes = new list<string>();
                list<string> statusCodes = new list<string>();
                string codeString = CP_Properties__c.getInstance('Blocked Comm Acct Statuses').value__c;
                blockedCodes = codeString.split(',');
                
                string statusString = acct.status__c;
                system.debug('###@The Status String is: ' + statusString);
                statusCodes = statusString.split('\\|');
                system.debug('###@Status Codes size: ' + statusCodes.size());
                Integer i = 0;
                for (string statusCode: statusCodes)
                {
                    
                    //system.debug(LoggingLevel.INFO, 'Status Code at Integer' + i + ': ' + statusCodes.get(i));
                    
                    //system.debug(LoggingLevel.INFO, '#@Status Code: ' + statusCode);
                    for (string badCode : blockedCodes){
                        system.debug('Checking acct: ' + 'against code: ' + badCode);
                        if (statusCode.startsWith(badCode)){
                            system.debug('Bad code matched. Block this account!');
                            return false;
                        }
                    }
                    i = i + 1;
                }               
            }   
        }
        return true;
    }
    /*ASG - Adding Method for Checking Bad Status Code on Individual Accounts prior to displaying accounts list to 
customers 05.19.2014 */  
    public static boolean checkCommAcctStatusCode (Account acct){
        system.debug(LoggingLevel.INFO, 'Checking account: ' + acct.id + 'with codes: ' + acct.status__c);
        
        if (acct.status__c != null){
            list<string> blockedCodes = new list<string>();
            list<string> statusCodes = new list<string>();
            string codeString = CP_Properties__c.getInstance('Blocked Comm Acct Statuses').value__c;
            blockedCodes = codeString.split(',');
            
            string statusString = acct.status__c;
            statusCodes = statusString.split('\\|');
            
            Integer i = 0;
            for (string statusCode: statusCodes)
            {
                
                system.debug(LoggingLevel.INFO, 'Status Code at Integer' + i + ': ' + statusCodes.get(i));
                
                system.debug(LoggingLevel.INFO, '#@Status Code: ' + statusCode);
                for (string badCode : blockedCodes){
                    system.debug('Checking acct: ' + 'against code: ' + badCode);
                    if (statusCode.startsWith(badCode)){
                        system.debug('Bad code matched. Block this account!');
                        return false;
                    }
                }
                i = i + 1;
            }               
        }   
        
        return true;
    }
    
    /*public static void updateLLUserSharing(){
        //Get # of contracts user should see. Compare to existing permissions.
        //If they don't match, go and reprocess them
        
        User user = [select id from user where id = :UserInfo.getUserId()];
        list<Account> accounts = new list<Account>();
        accounts = [select id from Account  where recordtypeid != 
                    :CP_Utility.getCARecordType() limit 200];       
        list<Contract_c__c> userContracts = [select Id, Name from Contract_c__c];
        system.debug ('list of contracts users can see: ' + userContracts);
        integer userCount = [select count() from Contract_c__c];
        integer correctCount = CP_ContractSharing.checkContractCount(accounts);
        system.debug('# of contracts user can see: ' + userCount);
        system.debug('# of contracts user should see: ' + correctCount);
        if (userCount < correctCount){
            system.debug('Numbers do not match. Re-do permissions');
            CP_ContractSharing cpShare = new CP_ContractSharing();CP_ContractSharing
            cpShare.createContractShares(user, accounts);   
        }
    }
    
    public static void updateCAUserSharing(){
        //Get # of Comm Accts user should see. Compare to existing permissions.
        //If they don't match, go and reprocess them
        User user = [select id from user where id = :UserInfo.getUserId()];
        list<Account> userAccounts = [select id from Account 
                                      where recordTypeId = :AdminUtility.getAccountRecordTypeId('Commercial_Account_Type')
                                      and (Cust_Type_of_Business__c = 'C' or Cust_Type_of_Business__c = 'F')];
        list<Account> correctAccounts =  CP_ContractSharing.checkCommAcctCount(userAccounts);
        system.debug('# of Comm Accts user can see: ' + userAccounts.size());
        system.debug('# of Comm Accts user should see: ' + correctAccounts.size());
        
        if (userAccounts.size() < correctAccounts.size()){
            system.debug('Comm Acct numbers do not match. Re-do permissions');
            CP_ContractSharing cpShare = new CP_ContractSharing();
            cpShare.addCommercialAccountChildren(correctAccounts, user);
        }
        
    }*/
    
    public static string getQuickRemitAppName(Contract_c__c contract){
        CP_CountrySettings__c settings = getCountrySettings(contract);
        system.debug (Logginglevel.INFO, 'what we got: ' + settings);
        return settings.QuickRemitAppName__c;
    }
    
    public static string getQuickRemitAppName(){
        CP_CountrySettings__c settings = getCountrySettings();
        return settings.QuickRemitAppName__c;
    }
    
    
    public static string getCARecordType(){
        return AdminUtility.getAccountRecordTypeId('Commercial_Account_Type');
    }
    
    public static string getDealerRecordType(){
        string testString = AdminUtility.getAccountRecordTypeId('Dealer_Account_Type');
        system.debug('#@Record Type is: ' + testString);
        //system.debug(AdminUtility.getAccountRecordTypeId('Dealer_Account_Type'));
        return AdminUtility.getAccountRecordTypeId('Dealer_Account_Type');
    }
    
    public static boolean isValidEmail(string email){
        String pat = '([a-zA-Z0-9_\\-\\.]+)@((\\[a-z]{1,3}\\.[a-z]{1,3}\\.[a-z]{1,3}\\.)|(([a-zA-Z0-9\\-]+\\.)+))([a-zA-Z]{2,4}|[0-9]{1,3})';
        return Pattern.matches(pat, email);
    }
    
    public static void sendEmail(string err){
        try{
            string referer = 'None';
            if (ApexPages.currentPage().getHeaders().get('Referer') != null){
                referer = ApexPages.currentPage().getHeaders().get('Referer');  
            }
            
            string currentPage =  ApexPages.CurrentPage().getUrl();
            currentPage = currentPage.toLowerCase();
            
            system.debug('Current page is: ' + currentPage);
            system.debug('Refer is: ' + referer);
            
            
            string env = AdminUtility.getEnvironmentByCustomSetting();
            Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
            String[] toAddresses = new String[] {'brbeaird@gmail.com'};
                mail.setToAddresses(toAddresses);
            mail.setSenderDisplayName('Cat Financial Portal - ' + env);
            mail.setSubject('Portal Exception Caught!');
            string body = 'There was a problem: <br/>' + 
                'Username: ' + userinfo.getUserName() + ' <br/>' +
                'Name: ' + userinfo.getFirstName() + ' ' + userinfo.getLastName() + ' <br/>' +
                'Referred page: ' + referer + '<br/>' + 
                'Current page: ' +  currentPage  + '<br/>' +
                'Error: ' + err;
            mail.setHtmlBody(body);
            
            //Only send e-mail if setting is toggled
            if (CP_Properties__c.getInstance('Send Exception Emails').checkbox_value__c == true){
                system.debug('Sending e-mail!');
                Messaging.sendEmail(new Messaging.SingleEmailMessage[] { mail });   
            }
        }
        catch (Exception e){
            string error = 'Send mail error: '+ e.getMessage() + ' Trace: ' + e.getStackTraceString();
            system.debug('Error: ' + error);
        }
    }
    
    
    public static boolean isBadLegalStatus(string contStatus){
        string allowedStatus = CP_Properties__c.getInstance('Allowed Legal Status').Long_Value__c;
        if (contStatus != null && !allowedStatus.contains(contStatus)){
            return true;
        }
        else{
            return false;
        }
    }
    
    public static Id getFallbackContract(){
        //Used whenever someone knocks off the URL, pick the last contract viewed
        string contractId;
       /* if (CP_SessionData__c.getInstance().Last_Contract_ID__c != null){
            contractId =  CP_SessionData__c.getInstance().Last_Contract_ID__c;
            contractId = contractID.replace('CS','');
        }
        else{ */
            contractId = [select id from contract_c__c WITH USER_MODE limit 1].Id; //Worst case - just grab 1 randomly 
      //  }
        system.debug('Got fallback contract: ' + contractId);
        return contractId;
    }
    
    public static boolean isLeaseLoanPage(){
        //return true;
        string currentURL = ApexPages.currentPage().getUrl();
        system.debug('Current URL' + currentURL);
        currentURL = currentURL.replace('/apex/','');
        integer lastIndex = currentURL.indexOf('?');
        string currentPage = currentURL;
        if (lastIndex != -1){   //Strip off any parameters if they exist
            currentPage = currentURL.substring(0,lastIndex);    
        }
        
        
        currentPage = currentPage.toLowerCase();
        system.debug('Current page: ' + currentPage);
        /*string llPages = CP_Properties__c.getInstance('Contract Pages').Long_Value__c;
        string[] pageList = llPages.split(',');*/
        string llPages = CP_Properties__c.getInstance('Contract Pages').Long_Value__c;
        string[] pageList = llPages.split(',');
        string llPages1 = CP_Properties__c.getInstance('Contract Pages').value__c;
        string [] pagelist1 = llpages1.split(',');
        pagelist.addall(pagelist1);//rmeda wu changes.merging the list of pages from value field in contract pages record with list of page names in long_value__c field of contract page record.
        Set<string> pageSet = new Set<string>();
        pageSet.addAll(pageList); 
        
        
        if (pageSet.contains(currentPage)){
            system.debug('Lease Loan page = true');
            return true;
        }
        else{
            system.debug('Lease Loan page = false');
            return false;
        }
    }
    
    public static CP_Properties__c getMarketingBannerLink(string bannerNumber, string language, string country){
        return CP_Properties__c.getInstance('MktHeader' + bannerNumber + 'URL');
    }
    
    public static Document getMarketingImage(string imageNumber, string language, string country){
        system.debug('Getting marketing image: ' + imageNumber + ' ' + language + ' ' + country);
        return [select id, name, description, isPublic from Document where Name like :'Header Banner ' + imageNumber + '%'
                and keywords like :language + '_' + country];
    }
    
    
    
    public static string getLocale(){
        string sBrowserLanguage = getBrowserLanguageLocale();
        Cookie identifyCookie = ApexPages.currentPage().getCookies().get('localeCookie');
        system.debug('utility cookie is' + identifyCookie);
        
        if (UserInfo.getFirstName() != 'CustomerPortal' && UserInfo.getFirstName() != 'DealerPortal' && UserInfo.getFirstName() != 'catfinancialna'){
            return UserInfo.getLocale();
        }else if(identifyCookie != null){
            return identifyCookie.getValue();
        } else if ((sBrowserLanguage != null) && (identifyCookie == null)){
            return sBrowserLanguage;
        } else {
            return 'en_US';
        }   
    }    
    
    //kjhb 4/2/2014
    public static string getUserDefaultCurrency()
    {
        //Setting User Default Currency in SalesForce, based on the user's locale.
        //Currency codes can be found in SalesForce at Company Profile -> Manage Currencies
        string users_locale = getLocale();
        string userDefaultCurrency;
        
        if(users_locale.contains('CA'))
        {
            userDefaultCurrency = 'CAD';
        }
        else if(users_locale.contains('US'))
        {
            userDefaultCurrency = 'USD';    
        }
        else if(users_locale.contains('MX'))
        {
            userDefaultCurrency = 'USD';    
        }
        else
        {
            userDefaultCurrency = 'USD';
        }
        
        return userDefaultCurrency;
    }
    //kjhb
    
    
    public static boolean isContract(string searchStr){
        return (searchStr.length() == 15 && searchStr.countMatches('-') == 2);
    }
    
    
    public static string getCountry(){  
        string sBrowserCountry = getBrowserLanguageCountry();
        Cookie identifyCookie = ApexPages.currentPage().getCookies().get('localeCookie');
        
        if (UserInfo.getFirstName() != 'CustomerPortal' && UserInfo.getFirstName() != 'DealerPortal'){
            string[] locale = UserInfo.getLocale().split('_');
            string country =  locale[1].toUpperCase();
            return country;
        }       
        else if(identifyCookie != null){
            string cookieVal = identifyCookie.getValue();   
            string[] locale = cookieVal.split('_');
            string country = locale[1].toUpperCase();
            return country;
        }
        else if(sBrowserCountry != null && identifyCookie == null){
            
            return sBrowserCountry;
        }else{
            return 'US';
        }
    }
    
    public static string getBrowserLanguageLocale(){
        string sBrowserLanguage = ApexPages.currentPage().getHeaders().get('Accept-Language');
        
        system.debug('sBrowser Language: ' + sBrowserLanguage);
        
        if(sBrowserLanguage != null){
            string[] langs = sBrowserLanguage.split('-');
            
            if(langs[0].equalsIgnoreCase('en')){
                if(langs[1].contains('US') || langs[1].contains('us') || 
                   langs[1].contains('US')){sBrowserLanguage = 'en_US';}
                if(langs[1].contains('CA') || langs[1].contains('ca') || 
                   langs[1].contains('Ca')){sBrowserLanguage = 'en_CA';}               
                if(langs[1].contains('AU') || langs[1].contains('au') || 
                   langs[1].contains('Au')){sBrowserLanguage = 'en_AU';}               
            } else if(langs[0].equalsIgnoreCase('es')){
                sBrowserLanguage = 'es_MX';
            } else if(langs[0].equalsIgnoreCase('fr')){
                sBrowserLanguage = 'fr_CA';
            }
        }
        else{
            sBrowserLanguage = null;
        }
        return sBrowserLanguage;
    }
    
    public static string getBrowserLanguageCountry(){
        string sBrowserLanguage = ApexPages.currentPage().getHeaders().get('Accept-Language');
        string country = null;
        
        if(sBrowserLanguage != null){
            string[] langs = sBrowserLanguage.split('-');
            
            if(langs[1].toLowerCase().contains('us')){country = 'US';}
            else if(langs[1].toLowerCase().contains('mx')){country = 'US';}
            else if(langs[1].toLowerCase().contains('ca')){country = 'CA';}
            else if(langs[1].toLowerCase().contains('au')){country = 'AU';}
            else{country = 'US';}
        }
        return country;
    }   
    
    public static string addCADashes(string acctNumber){
        pattern acctNbrPattern = pattern.compile('(\\d{4})(\\d{4})');
        matcher acctNbrMatcher = acctNbrPattern.matcher(acctNumber);
        while (acctNbrMatcher.find()){
            acctNumber = acctNumber.replace(acctNbrMatcher.group(0),acctNbrMatcher.group(1) + '-' + acctNbrMatcher.group(2));
            acctNbrMatcher = acctNbrPattern.matcher(acctNumber);
        }
        return acctNumber;
    }
    
    //ASG: 08.28.2013 - Adding logic to test retrieving phone numbers
    public static string getPhoneNumber(){
        if(userinfo.getLocale() == 'en_US'){
            string sPhoneNumber = 'aPhoneNumber';
            system.debug('### Phone Number is: ' + sPhoneNumber);
        }
        return 'sPhoneNumber';
    }
    
    public static boolean isTSYSProdSet(){
        CP_Properties__c cpProp = CP_Properties__c.getInstance('WPS Environment-TSYS');
        if (cpProp.value__c != null && cpProp.value__c.contains('prd')){return true;}
        else{return false;}
    }
    
    public static string getTSYSEnvironment(){
        string env;
        CP_Properties__c cpProp = CP_Properties__c.getInstance('WPS Environment-TSYS');
        if (cpProp.value__c != null){env = cpProp.value__c;}
        return env;
    }
    
    public static string[] getAdminEmails(){
        string[] emailList;
        CP_Properties__c cpProp = CP_Properties__c.getInstance('Admin Emails');
        if (cpProp.Long_Value__c != null){
            string emails = cpProp.Long_Value__c;
            emailList = emails.split(',');
        }
        return emailList;
    }
    
    
    public static string returnLocaleDate(string sDate, string user_locale){
        integer stringLength = sDate.length();
        if(user_locale.equalsIgnoreCase('fr_ca')){
            
            if(sDate.contains('January')){
                sDate = 'janvier' + sDate.substring(7, sDate.length());
            }
            else if(sDate.contains('February')){
                sDate = 'février' + sDate.substring(8, sDate.length()); 
            }
            else if(sDate.contains('March')){
                sDate = 'mars' + sDate.substring(5, sDate.length());    
            }
            else if(sDate.contains('April')){
                sDate = 'avril' + sDate.substring(5, sDate.length());
            }
            else if(sDate.contains('May')){
                sDate = 'mai' + sDate.substring(3, sDate.length());                             
            }
            else if(sDate.contains('June')){
                sDate = 'juin' + sDate.substring(4, sDate.length());                                
            }
            else if(sDate.contains('July')){ 
                sDate = 'juillet' + sDate.substring(4, sDate.length());                     
            }
            else if(sDate.contains('August')){
                sDate = 'août' + sDate.substring(6, sDate.length());                            
            }           
            else if(sDate.contains('September')){
                sDate = 'septembre' + sDate.substring(9, sDate.length());                           
            }    
            else if(sDate.contains('October')){  
                sDate = 'octobre' + sDate.substring(7, sDate.length());                         
            }    
            else if(sDate.contains('November')){ 
                sDate = 'novembre' + sDate.substring(8, sDate.length());                        
            }
            else{sDate = 'décembre' + sDate.substring(8, sDate.length()); }          
        }
        
        if(user_locale.equalsIgnoreCase('es_mx')){
            if(sDate.contains('January')){
                sDate = 'enero' + sDate.substring(7, sDate.length());
            }
            else if(sDate.contains('February')){
                sDate = 'febrero' + sDate.substring(8, sDate.length()); 
            }
            else if(sDate.contains('March')){
                sDate = 'marzo' + sDate.substring(5, sDate.length());   
            }
            else if(sDate.contains('April')){
                sDate = 'abril' + sDate.substring(5, sDate.length());
            }
            else if(sDate.contains('May')){
                sDate = 'mayo' + sDate.substring(3, sDate.length());                                
            }
            else if(sDate.contains('June')){
                sDate = 'junio' + sDate.substring(4, sDate.length());                               
            }
            else if(sDate.contains('July')){ 
                sDate = 'julio' + sDate.substring(4, sDate.length());                       
            }
            else if(sDate.contains('August')){
                sDate = 'agosto' + sDate.substring(6, sDate.length());                          
            }           
            else if(sDate.contains('September')){
                sDate = 'septiembre' + sDate.substring(9, sDate.length());                          
            }    
            else if(sDate.contains('October')){  
                sDate = 'octubre' + sDate.substring(7, sDate.length());                         
            }    
            else if(sDate.contains('November')){ 
                sDate = 'noviembre' + sDate.substring(8, sDate.length());                       
            }
            else{sDate = 'diciembre' + sDate.substring(8, sDate.length()); } 
        }
        
        return sDate;
    }
    
    public static string getDateFormat(string user_locale)
    {
        string date_format;
        if (user_locale.equalsIgnoreCase('en_us'))
        {
            date_format = 'MM/dd/yyyy';     
        }
        else if (user_locale.equalsIgnoreCase('en_ca') || user_locale.equalsIgnoreCase('es_mx')) 
        {
            date_format = 'dd/MM/yyyy';     
        }
        else if (user_locale.equalsIgnoreCase('fr_ca'))
        {
            date_format = 'yyyy-MM-dd';     
        }
        return date_format;
    }
    
    public static string getDateFormat(string sDate, string user_locale)
    {
        //Date format comming back from InfoLease for US and CA is in the form of month/day/year.
        //MX is in the US database as well.
        string date_format;
        string sMonth = sDate.substring(0, sDate.indexOf('/'));                  
        sDate = sDate.substring(sDate.indexOf('/') + 1, sDate.length()); 
        string sDay = sDate.substring(0, sDate.indexOf('/'));
        
        string sYear = sDate.substring(sDate.indexOf('/') + 1, sDate.length());
        if (user_locale.equalsIgnoreCase('en_us'))
        {               
            date_format = sMonth + '/' + sDay  + '/' + sYear;   
        }
        
        else if (user_locale.equalsIgnoreCase('en_ca') || user_locale.equalsIgnoreCase('es_mx'))
        {
            date_format = sDay + '/' + sMonth + '/' + sYear;    
        }
        else if (user_locale.equalsIgnoreCase('fr_ca'))
        {
            date_format = sYear + '-' + sMonth + '-' + sDay;
        }
        
        return date_format;
    }
    
    public static string getLanguage(){
        //For logged-in users, use their setting
        if (UserInfo.getFirstName() != 'CustomerPortal' && UserInfo.getFirstName() != 'DealerPortal'){
            string language = Userinfo.getLanguage().toLowerCase();
            if (language == 'en_us'){
                return 'en';
            }
            return Userinfo.getLanguage().toLowerCase();
        }
        
        //For unauthenticated pages, detect browser settings 
        else{           
            string langString = ApexPages.currentPage().getHeaders().get('Accept-Language'); 
            string[] langs = langString.split('-');
            return langs[0];
        }
    }
    
    public static boolean detectDevice(){
        //For detecting the devices
        String userAgent =ApexPages.currentPage().getHeaders().get('USER-AGENT');      
        Set<String> mobileSet = new Set<String>();
        String mobileuserAgent= 'iPhone|iPod|Android|IEMobile'; // Removing iPad as per Issue#837 Nishant14012016
        Pattern regexPattern = Pattern.compile('/iPhone|iPod|Android|IEMobile/i'); // Removing iPad as per Issue#837 Nishant14012016
        mobileSet.addAll(mobileuserAgent.split('\\|'));
        boolean isMobile = false;
        
        For(String mAgent : mobileSet){
            if (userAgent != null && userAgent.containsignorecase(mAgent)){   
                if(mAgent=='Android' && !(userAgent.containsignorecase('Mobile')))  {           
                    isMobile = false; 
                    break;
                }
                else{
                    isMobile = true;
                    break;
                }              
                
            }
        }
        
        return isMobile;
    }
    
    
    //rmeda ALM_1222 09/2016 Compare that its a desktop user 
    /* if the language is set through user settings page 
get the correpsonding language set in cookie.
else
get the correpsonding language set from getLocale method.
*/     
    public static string getInternalUsrLang(){                               
        Cookie usrMaintCookie = ApexPages.currentPage().getCookies().get('usrMaintPageCookie');            
        if(usrMaintCookie!=null)
            return usrMaintCookie.getValue();
        else
            return getLocale();         
        
    }  
    //rmeda ALM_1222 09/2016 changes ends. 
    
    // rmeda ALM 1585 12/2016 added a methosd for changing month formatt for buyout quote date in french pdf only changes starts.
    public static string getDateFormatBuyOut(string sDate, string user_locale)
    {
        string date_format;
        string sMonth = sDate.substring(0, sDate.indexOf('/'));   
        
        sDate = sDate.substring(sDate.indexOf('/') + 1, sDate.length());
        
        string sDay = sDate.substring(0, sDate.indexOf('/')); 
        
        string sYear = sDate.substring(sDate.indexOf('/') + 1, sDate.length());            
        
        date_format = sDay + '-' + sMonth + '-' +sYear; 
        
        
        Map<Integer, String> frenchDates = new Map<Integer, String>();
        frenchDates.put(01, ' janvier ');
        frenchDates.put(02, ' février ');
        frenchDates.put(03, ' mars ');
        frenchDates.put(04, ' avril ');
        frenchDates.put(05, ' mai ');
        frenchDates.put(06, ' juin ');
        frenchDates.put(07, ' juillet ');
        frenchDates.put(08, ' aout ');
        frenchDates.put(09, ' septembre ');
        frenchDates.put(10, ' octobre ');
        frenchDates.put(11, ' novembre ');
        frenchDates.put(12, ' décembre ');
        
        if(sMonth!=null && frenchDates.get(integer.valueof(sMonth))!=null)          
            date_format = sDay + frenchDates.get(integer.valueof(sMonth)) + sYear;
        
        return date_format;
        
        
        
    }
    // rmeda ALM 1585 changes ends.    
    public static string getDateFormatInFullMonth(string sDate, string user_locale)
    {
        string date_format;
        
        string sMonth = sDate.substring(0, sDate.indexOf('/'));              
        sDate = sDate.substring(sDate.indexOf('/') + 1, sDate.length());
        string sDay = sDate.substring(0, sDate.indexOf('/'));                                       
        string sYear = sDate.substring(sDate.indexOf('/') + 1, sDate.length());       
        
        DateTime dt = DateTime.newinstance( Integer.valueof(sYear), Integer.valueof(sMonth), Integer.valueof(sDay));             
        date_format = dt.format('MMMMMMMMMMMMM dd, yyyy');
        
        Map<Integer, String> frenchDates = new Map<Integer, String>();
        frenchDates.put(01, ' janvier ');
        frenchDates.put(02, ' février ');
        frenchDates.put(03, ' mars ');
        frenchDates.put(04, ' avril ');
        frenchDates.put(05, ' mai ');
        frenchDates.put(06, ' juin ');
        frenchDates.put(07, ' juillet ');
        frenchDates.put(08, ' aout ');
        frenchDates.put(09, ' septembre ');
        frenchDates.put(10, ' octobre ');
        frenchDates.put(11, ' novembre ');
        frenchDates.put(12, ' décembre ');
        
        Map<Integer, String> spanishMonths = new Map<Integer,String> { 01 => ' de enero del ', 02 => ' de febrero del ', 03 => ' de marzo del ', 04 => ' de abril del ', 05 => ' de mayo del ', 06 => ' de junio de ', 07 => ' de julio del ', 08 => ' de agosto del ', 09 => ' de septiembre del ', 10 => ' de October del ', 11 => ' de noviembre del ', 12 => ' de diciembre del '};
            
            if(sMonth!=null && frenchDates.get(integer.valueof(sMonth))!=null && user_locale.equalsIgnoreCase('fr_ca'))          
            date_format = sDay + ' ' +frenchDates.get(integer.valueof(sMonth)) + ' ' + sYear; // ALM 1803 changed date format for canadian french from month dd, yyyy to dd month yyyy by rajesh 05/02/2017.
        else if(sMonth!=null && spanishMonths.get(integer.valueof(sMonth))!=null && user_locale.equalsIgnoreCase('es_mx'))          
            date_format =  sDay + spanishMonths.get(integer.valueof(sMonth)) + sYear;
        else
            date_format = dt.format('MMMMMMMMMMMMM dd, yyyy');  
        
        return date_format;
        
    }
    
/*This method is used for Encrypting the URL parameters with AES 256 Algoritham standards.*/
	public static string encryptParameters(string parameter){//rmeda WU chnages.
        //text to encrypt
        String clearText = parameter;
        string[] locale = UserInfo.getLocale().split('_');
        string country =  locale[1].toUpperCase();
        string key_str = CP_CountrySettings__c.getInstance(country).security_key__c;
        Blob key = EncodingUtil.base64Decode(key_str);
        //AES256 encrypted blob.
        Blob cipherText = Crypto.encryptWithManagedIV('AES256', key, Blob.valueOf(clearText));
        //base64 encrypted string of encrypted blob to stream in URL . 
        String encodedCipherText = EncodingUtil.base64Encode(cipherText); 
        System.debug('encoded parameter:'+encodedCipherText);
        return encodedCipherText;
    }
/*This method is used for Decrypting the URL parameters with AES 256 Algoritham standards.*/
    public static string decryptParameters(string parameter){
        //base64 encrypted string.
        String encodedCipherText = parameter;
        //base64 decrypted string gives encrypted blob.
        Blob encodedEncryptedBlob = EncodingUtil.base64Decode(encodedCipherText);
        //decrypted blob.
        
        string[] locale = UserInfo.getLocale().split('_');
        string country =  locale[1].toUpperCase();
        
        string key_str = CP_CountrySettings__c.getInstance(country).security_key__c;
        
        blob key = EncodingUtil.base64Decode(key_str);
         
        Blob decryptedBlob = Crypto.decryptWithManagedIV('AES256', key, encodedEncryptedBlob);
        //decrypted string
        String decryptedClearText = decryptedBlob.toString();
        System.debug('encoded parameter:'+decryptedClearText);
        return decryptedClearText;
    }//rmeda WU changes ends.
    
    
    
}