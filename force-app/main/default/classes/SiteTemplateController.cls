public with sharing class SiteTemplateController {
    /*public string contractId {get; set;}    
    public string language {get; set;}
    public string country {get; set;}
    public boolean displayNeedAssist{get; set;}
    public boolean displayChgLang{get;set;}
    public string localeSelect {get;set;}
    public PageReference addCCANPage {get; set;}
    public string lang {get;set;}
    public string tmpCountry {get;set;}
    public boolean dealerHeader{get;set;}
    
    //rmeda added code to display enroll/manage direct pay sub menu under gear icon only for us users changes begins.
    public boolean directdebit{
        get{
          if (CP_Utility.isCustomerPortalUser() && CP_Properties__c.getInstance('Direct Debit').Checkbox_value__c)
            {              
              directdebit = true;
            } else{
               directdebit = false;
            }
            return directdebit;
        }
        set{}
    }
    
    public boolean us_spanish_ext_user{
        get{
                string userlocale = userinfo.getLocale();
                system.debug('user locale:'+userlocale);
                string usercountry = userlocale.substringAfter('_');
                if(usercountry.equalsIgnoreCase('US') || usercountry.equalsIgnoreCase('MX') && cp_utility.isCustomerPortalUser()){
                    us_spanish_ext_user = true;
                }else{
                    us_spanish_ext_user = false;
                }
            return us_spanish_ext_user;
        }
        set{}
    }
    
    //rmeda added code to display enroll/manage direct pay sub menu under gear icon only for us users changes ends.
   
    public boolean isGuestUser{get{
        isGuestUser = false;
        if(userinfo.getUserType() == 'Guest') isGuestUser= true;
        return isGuestUser;
    } set{}}
    
    public boolean isSandbox{get{
       return [SELECT Id, IsSandbox FROM Organization LIMIT 1].IsSandbox;
    } set{}}
      
    public SiteTemplateController(CP_PrivacyController controller) {
        language = CP_Utility.getLocale();
        localeSelect = language;
    }
    public SiteTemplateController(CP_LoginController controller) {
        language = CP_Utility.getLocale();
        localeSelect = language;
    }
  public CP_MenuController.menuField[] main_menu_items{get; set;}
    public SiteTemplateController(){
          CP_MenuController cp = new CP_MenuController();
      main_menu_items = cp.main_menu_items;
        //Added for mobile header            
        //if (CP_Utility.isInternalPortalUser() || CP_Utility.isDealerPortalUser()){
        if (CP_Utility.isDealerPortalUser()){
         dealerHeader=true;
        }
        language = CP_Utility.getLocale();
        // rmeda 09/2016 ALM_1222 code change starts. 
        // If the user is Internal user and not the mobile application get the corresponding locale.
      if(!Test.isRunningTest() && CP_Utility.isInternalPortalUser() && !CP_Utility.detectDevice()){
         language = CP_Utility.getInternalUsrLang();          
        }        
        // rmeda 09/2016 ALM_1222 code change ends.
        
        localeSelect = language;
        
        System.debug('Language:::::::::::::::::::::'+localeSelect);
        /*Check Browser Language & Locale Cookie to determine whether or not to display
          Need Assistance Box.               
        Cookie identifyCookie = ApexPages.currentPage().getCookies().get('localeCookie');   
        string sBrowserLanguage = ApexPages.currentPage().getHeaders().get('Accept-Language');
        if (sBrowserLanguage==null){sBrowserLanguage = '';}

        
        string currentPage =  ApexPages.CurrentPage().getUrl();
        currentPage = currentPage.toLowerCase();
        
        //if(CP_Utility.isCustomerPortalUser()){
        //  displayChgLang = false;
        //}
        displayChgLang = true;
        if(CP_Utility.isInternalPortalUser() || CP_Utility.isDealerPortalUser()){
            if(ApexPages.CurrentPage().getUrl().contains('CP_Forms')){displayChgLang = false;}
            else if (currentPage.contains('/apex/cp_usermaintenance')|| currentPage.contains('/apex/cp_preferences')
            ||currentPage.contains('/apex/cp_invoicedeliveryoptions') || currentPage.contains('/apex/cp_changeaddress')){displayChgLang = false;} //|| currentPage.contains('/apex/cp_ca_changeaddress') ||currentPage.contains('/apex/cp_ca_invoicenotify')|| currentPage.contains('/apex/cp_ca_bankinfo')
        }else if(CP_Utility.isCustomerPortalUser()){
            displayChgLang = false;
        }
        else{displayChgLang = true;}
        
        
        displayNeedAssist = true;
        //displayNeedAssist = false;
        system.debug('Browser Language: '+ sBrowserLanguage);
        
        
/*      
        if(identifyCookie != null){displayNeedAssist = true;}
        else if(sBrowserLanguage.contains('en-US') || sBrowserLanguage.contains('en-us') ||
                sBrowserLanguage.contains('EN-us') || sBrowserLanguage.contains('es-MX'))
                {displayNeedAssist = true;}
                 
        string param = ApexPages.CurrentPage().getParameters().get('contractId');

        
        if (CP_Utility.isLeaseLoanPage()){
            system.debug('Template: Lease/Loan page detected');
            if (String.isNotBlank(param)){
                
                //Verify that the param is a valid ID
                integer contCount = [select count() from Contract_c__c where id = :param];
                if (contCount > 0){
                    contractId = param; 
                }
                else{
                    contractId = CP_Utility.getFallBackContract();
                }
            }
            else{
                contractId = CP_Utility.getFallBackContract();
            }
            system.debug('Template: Contract ID is: ' + contractId);
        }
    }

    public void storeLocaleCookie(){
        displayNeedAssist = false;
        if(localeSelect != null){
            Cookie localeCookie = new Cookie('localeCookie', localeSelect, null, 1999990000, false);
            ApexPages.currentPage().setCookies(new Cookie[]{localeCookie});
            
            language = localeSelect;
            displayNeedAssist = true;
            
            CP_HeaderController cpHeader = new CP_HeaderController();
            cpHeader.getBanners();
            
            
        }
    }
    
    public string getLiveChatDeployment(){
        String livechatDepId = [SELECT id FROM LiveChatDeployment where developername = 'Customer_Portal'].id;
        System.debug(livechatDepId); 
        return livechatDepId;
    }

    
    public string supportPhone{
        get{
            system.debug('#@Lang_LL: ' + language);
            //String tmpCountry = lang.substring(3,5); 
          System.debug('***language:'+language);
            tmpCountry = language.substring(3,5);
            
            if(tmpCountry.equalsIgnoreCase('mx')){tmpCountry = 'US';}
            
            lang = CP_Utility.getCountry();
            if(lang.equalsIgnoreCase('mx')){lang = 'US';}

            if(tmpCountry.equalsIgnoreCase(lang)){
                if(lang!= null){
                    supportPhone = CP_CountrySettings__c.getInstance(lang).Support_Phone__c;
                    return supportPhone;
                }
                else{
                    supportPhone = '1-800-651-0567'; 
                    return supportPhone;
                }
            }
            else{
                if(tmpCountry != null){
                    supportPhone = CP_CountrySettings__c.getInstance(tmpCountry).Support_Phone__c;
                    return supportPhone;
                }
                else{
                    supportPhone = '1-800-651-0567'; 
                    return supportPhone;
                }
            }
        }
        set{}
    }*/
}