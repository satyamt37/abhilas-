public with sharing class GP_UserMaintController {
        
    Public User user {get; set;}
    Public User userReset {get; set;}
    Public String confirmEmail {get; set;}
    Public string primaryLocSelect {get;set;}
    public boolean isInternalUser{get;set;}
    public string localeSelect {get;set;} 
    
    Public String hintAnswer {get;set;}
    Public String shortUsername {get; set;}
    Contact cont = new Contact();
    public boolean isMobileDetect{get;set;}
        public string passwordChangeLink {get;set;} 
    
    public List<SelectOption> primaryLocObject{
        get{
            TA_Country__c settings = GP_Utility.getCountrySettings();
            primaryLocObject = new List<SelectOption>();
            //primaryLocObject.add(new SelectOption('None','--None--'));
            system.debug('you made it here');
            String ple = settings.GP_Available_Language_Codes__c;
            System.debug('ple:'+ple);
                for(String p : ple.split(';')){
                    //p = GP_Utility.getLanguage(p);
                    System.debug('p:'+p);
                    System.debug('p:'+GP_Utility.getLanguageStr(p));
                primaryLocObject.add(new SelectOption(p, GP_Utility.getLanguageStr(p)));
                }        
            return primaryLocObject;
        }
        set{}
    }

    public GP_UserMaintController(){
        isMobileDetect=GP_Utility.detectDevice();
        primaryLocSelect = UserInfo.getLocale();
        System.debug('primaryLocSelect:'+primaryLocSelect);
         
         
         System.debug('COOKIE:' + GP_utility.getLocale());
        Cookie identifyCookie = ApexPages.currentPage().getCookies().get('localeCookie');
        String localeCookie = GP_utility.getLocale();
        System.debug('localeCookie:' + localeCookie);
        
        String langcode = GP_Utility.getLangCode(localeCookie);
        System.debug('langcode:' + langcode);
        
        string[] langcode1 = langcode.split('_');
        String language = langcode1[0];
        //This is set up to activate the confirmation message if the page has been updated and redirected to itself to view the new information. link to line 165
        String message = '' + ApexPages.CurrentPage().GetParameters().Get('chnge');
        String pageHeaderReferer = ApexPages.currentPage().getHeaders().get('Referer'); 
                 if(pageHeaderReferer != null && pageHeaderReferer.containsIgnoreCase('GP_UserMaintenance') && message != 'null')
        {
       ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.CONFIRM, system.Label.GP_Information_successfully_changed));
        }
        user = [select id, firstname, lastname, username, email, Portal_Challenge_Question__c, contactId, Portal_Locale__c, LocaleSidKey  from User where id = :UserInfo.getUserId()];
        shortUsername = GP_Utility.removePortalSuffix(user.username);
        confirmEmail = user.email;
        if(Label.Org_ID_Prod.equals(UserInfo.getOrganizationId()))
            passwordChangeLink=Label.Change_Password_URL_Prod + '&language=' + language + '';
        else
            passwordChangeLink= Label.Change_Password_URL_Sandbox + '&language=' + language + '';
        user.Portal_Challenge_Question__c = null;
        if (GP_Utility.isCustomerPortalUser()){
            cont = [select id from Contact where id = :user.ContactId];
        }
        //san change to update user loclae for internal users only

         if(GP_Utility.isInternalPortalUser() && !isMobileDetect){
            isInternalUser = true; 
            localeSelect=GP_Utility.getInternalUsrLang();
         }   
         else
           isInternalUser = false; 
    }
        
    Public void resetInfoForm(){
        userReset = [select id, firstname, lastname, username, email, Portal_Challenge_Question__c, contactId, Portal_Locale__c  from User where id = :UserInfo.getUserId()];
        User.firstName=userReset.firstName;
        User.lastName=userReset.lastName;
        User.email=userReset.email;
        confirmEmail=userReset.email;
        User.Portal_Challenge_Question__c=null;
        hintAnswer=null;
    }
        
    Public pageReference updateInfo(){
        
        System.debug('user.lastName:'+user.lastName);
        if(user.email == null || confirmEmail == null || user.lastName == null || user.firstname== null || primaryLocSelect == null || user.lastName=='' || user.firstname=='' ||  user.email == '' || confirmEmail == ''){
            ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR, system.Label.GP_Required_Information_missing));
            return null;
        }

        if (user.email == null || user.email != confirmEmail){
            ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR, system.Label.GP_Email_does_not_match_or_is_invalid));
            return null;
        }
        
        
        if(!GP_Utility.isValidEmail(user.email)){
            ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR, system.Label.GP_Email_does_not_match_or_is_invalid));
            return null;
        }
        
        if(!GP_Utility.isValidEmail(confirmEmail)){
            ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR, system.Label.GP_Email_does_not_match_or_is_invalid));
            return null;
        }
        
        try{
             String setLocale = null;
            system.debug('#@Primary Location: ' + primaryLocSelect);   
            
            if(primaryLocSelect != null && primaryLocSelect.trim().length() > 0){
                
                setLocale = primaryLocSelect;
                if(!(setLocale.equals(user.LocaleSidKey))){
                    user.LocaleSidKey = setLocale;
                    user.LanguageLocaleKey = setLocale;
                    //cont.Portal_Locale__c = setLocale;
                }  
            }
            
 
            GP_CWSDirectory.cws cwsService = new GP_CWSDirectory.cws();
            cwsService.inputHttpHeaders_x = new Map<String, String>();
            cwsService.inputHttpHeaders_x.put('Authorization', CP_Properties__c.getInstance('CWS Basic Auth Key').value__c);
            cwsService.clientCertName_x = CP_Properties__c.getInstance('CWS Client Cert').value__c;
            cwsService.timeout_x = 60000;
            
            list<GP_CWSDirectoryLib.AttributeValue> attrs = new list<GP_CWSDirectoryLib.AttributeValue>();
            attrs.add(GP_AddCCANController.addCWSAttribs('mail', user.email));
            attrs.add(GP_AddCCANController.addCWSAttribs('givenname', user.firstName));
            attrs.add(GP_AddCCANController.addCWSAttribs('sn', user.lastName));
            attrs.add(GP_AddCCANController.addCWSAttribs('cn', user.firstName + ' ' + user.lastName));
            
           
            system.debug('#Attributes are: ' + attrs);
            
            GP_CWSDirectoryLib.Response cwsResp = new GP_CWSDirectoryLib.Response();
            
            ///////kjhb removing to test contact update without call to cws 10/16/2017//cwsResp = cwsService.modifyUnjoinedAccount(shortUsername, 'AccountExpress', 'x45rDJSrqx', attrs);
            system.debug('Success: ' + cwsResp.success);
            system.debug('Message: ' + cwsResp.message);

            hintAnswer = null;
            update user;
            
            
            //Keep Contact record sync'd
            
            //cont.firstName = user.firstName;
            //cont.lastName = user.lastName;
            //cont.Email = user.email;
            //upsert cont;

            //userReset = user;
       }
        catch (Exception e){
            system.debug('exception is: ' + e);
            string errMessage = e.getMessage();
            
                        //ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR, errMessage));
                        ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR, system.Label.GP_Unable_to_process));
            return null;
        }
        //Updating Currency code for user. Based on locale being updated at the 'update user' statment after 'hintAnswer = null' KJHB 4/7/2014
        user.DefaultCurrencyIsoCode = GP_Utility.getUserDefaultCurrency();
        // Last upate made in this page to Saleforce.
        update user;
      // san edit to refresh change the language from english to local language in NA flow eliminating sucess message and changes in a single page  

       PageReference pg = new PageReference('/apex/GP_UserMaintenance'); 
       pg.getParameters().put('chnge', 'Y');
       pg.setRedirect(true);

       return pg;
       // ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.CONFIRM, system.Label.GP_Information_successfully_changed));
        //return null;
    }
    //san change to update user loclae for internal users only
    public PageReference storeLocaleCookie(){
        if(localeSelect != null){
           Cookie localeCookie = new Cookie('usrMaintPageCookie', localeSelect, null, -1, false);
         
    
            system.debug('identifyCookie '+localeCookie );

            ApexPages.currentPage().setCookies(new Cookie[]{localeCookie });            
             PageReference pageRef = new PageReference('/apex/GP_UserMaintenance');
             pageRef.setRedirect(true);
            return pageRef;
        }
        return null;
    } 
    
}