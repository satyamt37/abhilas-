global class GP_LoginController {   
    public boolean isDealerActive { get; set; } 
    public boolean isMobileDetect {
        get;
        set;
    }
    public boolean isCustomer {get;set;}
    //public string pageLocale {get;set;}
    public string pageLocale {
        get {
            return GP_Utility.getLocale();
        }
        set {}
    }

    public string unauthorized {
        get {
            return ApexPages.CurrentPage().getParameters().get('unauthorized');
        }
        set {}
    }


    global GP_LoginController() {
        isMobileDetect = GP_Utility.detectDevice();
        pageLocale = GP_Utility.getLocale();
        isDealerActive =  [select id,Enable_Dealer_Access__c from TA_country__c where Country_Code__c = : GP_Utility.getCountryFromCookie()].Enable_Dealer_Access__c;
        isCustomer = true;
        system.debug('iscustomer = ' + isCustomer);
    }

    public PageReference loginCustomerNew() {
        System.debug('COOKIE:' + GP_utility.getLocale());
        Cookie identifyCookie = ApexPages.currentPage().getCookies().get('localeCookie');
        //String localeCookie = identifyCookie.getValue();
        
        String localeCookie = GP_utility.getLocale();

        System.debug('localeCookie:' + localeCookie);
        
        String langcode = GP_Utility.getLangCode(localeCookie);
        System.debug('langcode:' + langcode);
        
        string[] langcode1 = langcode.split('_');
        String language = langcode1[0];
        
        
        PageReference pageRef = new PageReference(GP_Properties__c.getInstance('Global_CWS_Login_URL').Long_Value__c + '&language=' + language + '');
        System.debug('pageRef Final:' + pageRef);
        
        return pageRef;

    }
    
    public void custSelect(){
        isCustomer = true;
        system.debug('iscustomer = ' + isCustomer);
    }
    
    public void dealSelect(){
        isCustomer = false;
        system.debug('iscustomer = ' + isCustomer);
    }


    public pageReference loggedInRedirect() {
    
    system.debug('---------------->'+GP_Utility.isCustomerPortalUser() +'$$'+GP_Utility.isInternalPortalUser() + '||'+ GP_Utility.isDealerPortalUser());
        if (GP_Utility.isCustomerPortalUser()) {
            if (!GP_Utility.isCustomerPortalAllowed()) {
                return Page.GP_LoginException;
            } else {
                Id userId = UserInfo.getUserId();
                system.debug('current user id = ' + userId);
                TA_Country__c userSettings = GP_Utility.getCountrySettings();
                list<contract_c__c> sharedConList = [select id  from contract_c__c where id IN (select parentid from Contract_c__Share where UserOrGroupId =:userId)];
                list<account> acctList = [select id from account where id IN (select accountid from accountshare where UserOrGroupId =:userId)];                
                list<contract_c__c> conList = [select id, name, Legal_Case_Open__c, Active_Assets__c, Commencement_Date__c, UnisonDealer__c, 
                                                Dealer_Code__c, Contract_AR_Zip_Postal_Code__c, Branch__c, Branch_Code__c, contract_status_code__c, account__c, 
                                                Branch_Code_Short__c, Blocked_From_Portal__c, source__c, Legal_Status_Code__c, 
                                                (select Name, Asset_Status__c, model__c, serialnumber__c, Return_Type__c FROM Assets2__r) 
                                                from contract_c__c where id not IN: sharedConList and account__c IN: acctList and source__c IN: userSettings.Source_DB__c.split(';')];
                system.debug('list of contracts that has not been shared = ' + conList);
                list<Contract_c__Share> newShareList = new list<Contract_c__Share>();
                
                if (conList.size()>0){
                    for (contract_c__c c: conList){
     if (GP_Utility.isElgibleContractToAdd(c, userSettings, false)){               
                        Contract_c__Share contractShare = new Contract_c__Share();
                        contractShare.ParentId = c.id;
                        contractShare.UserOrGroupId = userId;
                        contractShare.AccessLevel = 'Read';
                        newShareList.add(contractShare);
                    }
                   }
                    insert newShareList;
                    
                }
                
                return Page.GP_Home;
            }
        } else if (GP_Utility.isInternalPortalUser() || GP_Utility.isDealerPortalUser()) {
            return Page.GP_Search;
        }
        return null;
    }
}