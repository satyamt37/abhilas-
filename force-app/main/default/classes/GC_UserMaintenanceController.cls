/* THis is the controller class for GC_UserMaintenance Lighting component that is used to allow users to update their name,
email and primary language.*/
public with sharing class GC_UserMaintenanceController {
    @AuraEnabled
    public static InitDataWrapper getInitializationData() {
        InitDataWrapper wrapper = new InitDataWrapper();
        wrapper.countrySetting = getSettings();

        return wrapper;
    }


    /* Method returns the list of available languages for the user country.*/
    @AuraEnabled
    public static List<GC_Utility.PicklistOption> getLanguageList() {
        TA_Country__c settings = GC_Utility.getCountrySettings();
        List<GC_Utility.PicklistOption> languageList = new List<GC_Utility.PicklistOption>();
        String ple = settings.GP_Available_Language_Codes__c;
        for (String p : ple.split(';')) {
            String langCode = p != null ? p.trim() : '';
            if (String.isBlank(langCode)) {
                continue;
            }
            languageList.add(new GC_Utility.PicklistOption(langCode, getLanguageDisplayLabel(langCode)));
        }
        return languageList;
    }

    private static String getLanguageDisplayLabel(String langCode) {
        return GC_Utility.getLanguageStr(langCode);
    }

    /*Method called when the lighting component is initialized. It gets the current user information and the link to rest password.*/
    @AuraEnabled
    public static ResponseWrapper getUserInfo() {
        ResponseWrapper response = new ResponseWrapper();
        try {
            User u = [
                    select id, firstname, lastname, username, email, Portal_Challenge_Question__c,
                            contactId, Portal_Locale__c, LocaleSidKey, LanguageLocaleKey, Contact.MobilePhone, Portal_Country__c, Contact.Mobile_Country_Code__c,
                            Contact.Contact_Type__c, Contact.Role__c
                
                    from User
                    where id = :UserInfo.getUserId() WITH USER_MODE
            ];
           
            response.user = u;
            response.confirmEmail = u.email;
            response.mobilePhone = u.Contact.MobilePhone;
            response.portalCountry = u.Portal_Country__c;
            response.mobileCountryCode = u.Contact.Mobile_Country_Code__c;
            response.primaryLocSelect = UserInfo.getLocale();
            
            if (response.primaryLocSelect == 'en_ID'){
                response.primaryLocSelect = 'en_MY';
            }
            // added for company role field value for user story 9148 by amol amit on 29 oct 2021
            response.role = u.Contact.Role__c;
            //get language code
            String langcode = GP_Utility.getLangCode(u.LanguageLocaleKey);
            string[] langcode1 = langcode.split('_');
            String language = langcode1[0];
			
            if (!GC_Utility.isSandbox){
                response.passwordChangeLink = Label.Change_Password_URL_Prod + '&language=' + language + '';
            }
            else {
                response.passwordChangeLink = Label.Change_Password_URL_Sandbox + '&language=' + language + '';
            }
            response.isSuccess = true;
        }
        catch (Exception ex) {
            throw new AuraHandledException(Label.GP_Unable_to_process);
        }

        return response;
    }

    /*Method called when user clicks the 'Reset' button on the form. It queries the user object and
    passes the latest information to the component.*/
    @AuraEnabled
    public static ResponseWrapper resetForm() {
        ResponseWrapper response = new ResponseWrapper();
        try {
            User u = [
                    select id, firstname, lastname, username, email, Portal_Challenge_Question__c,
                            contactId, Portal_Locale__c, LocaleSidKey, Contact.MobilePhone, Portal_Country__c, Contact.Mobile_Country_Code__c
                    from User
                    where id = :UserInfo.getUserId() WITH USER_MODE
            ];
            response.user = u;
            response.confirmEmail = u.email;
            response.mobilePhone = u.Contact.MobilePhone;
            response.portalCountry = u.Portal_Country__c;
            response.mobileCountryCode = u.Contact.Mobile_Country_Code__c;
            response.primaryLocSelect = UserInfo.getLocale();
            response.isSuccess = true;
        }
        catch (Exception ex) {
            throw new AuraHandledException(Label.GP_Unable_to_process);
        }

        return response;
    }

    /*Method called when user clicks the 'Submit' button on the form. IT saves the updated user information and responds with
    appropriate status.*/
    @AuraEnabled
    public static GC_Utility.DetailedResponse updateUserInfo(string confirmEmail, User user, string primaryLocSelect, string mobilePhone,string countryCode,String role) {
        
        user u;
        GC_Utility.DetailedResponse response = new GC_Utility.DetailedResponse();
        try {
            if (user.Id != UserInfo.getUserId()){
                throw new AuraHandledException('Error updating User');
            }else{
                u = [
                    select id, firstname, lastname, username, email, Portal_Challenge_Question__c,
                            contactId, Portal_Locale__c, LocaleSidKey, LanguageLocaleKey, Contact.MobilePhone, Portal_Country__c, Contact.Mobile_Country_Code__c,
                            Contact.Contact_Type__c, Contact.Role__c
                
                    from User
                    where id = :user.Id WITH USER_MODE
            ];
                
            }
            if (!GC_Utility.isValidEmail(u.email)) {
                throw new AuraHandledException(Label.GP_Email_does_not_match_or_is_invalid);
            }

            String setLocale = null;

            if (primaryLocSelect != null && primaryLocSelect.trim().length() > 0) {
                setLocale = primaryLocSelect;
                if (!(setLocale.equals(u.LocaleSidKey))) {
                    if (u.localesidkey.contains('_ID')){
                        if (setLocale == 'en_MY'){
                            u.LocaleSidKey = 'en_ID';
                            u.LanguageLocaleKey = setLocale;
                        } 
                        if (setLocale == 'NL'){
                            u.LocaleSidKey = 'en_NL';
                            u.LanguageLocaleKey = setLocale;
                        }
                        if (setLocale == 'in_ID' || setLocale == 'in'){
                            u.LocaleSidKey = 'in_ID';
                            u.LanguageLocaleKey = 'in';
                        }
                    }else{
                        if (setLocale == 'in') {
                            u.LocaleSidKey = 'in_ID';
                            u.LanguageLocaleKey = 'in';
                        } else {
                            u.LocaleSidKey = setLocale;
                            u.LanguageLocaleKey = setLocale;
                        }
                    }                    
                }
            }
            
           // update user; //Commented for ALM3300
            
            // MCF UI: *princmr* - Set required Contact fields to ensure Mobile Phone fields get updated
            if (String.isEmpty(u.Contact.Contact_Type__c) && String.isEmpty(u.Contact.Role__c)) {
                //SP ALM3022 added user.contact != null
                if(u.contact != null){
                    u.Contact.Contact_Type__c = 'Customer';
                    u.Contact.Role__c = 'Other';
                }
            }
          //  update user;//Commented for ALM3300
            
            /* Added by DP for country code mapping MCF*/
            system.debug('this is the countryCode ' + countryCode);
            u.Mobile_Country_Code__c = countryCode;  
            
          //  update user; //Commented for ALM3300
            
            system.debug('this is the phone ' + mobilePhone);
            u.MobilePhone = mobilePhone;   

           // update user;  //Commented for ALM3300
            
            //Updating Currency code for user. Based on locale being updated at the 'update user' above
            u.DefaultCurrencyIsoCode = GP_Utility.getUserDefaultCurrency();
           
            userUpdate uu = new userUpdate();
            uu.updateUser(u);
            //update as user user;
            
            
            // Start to update contact role piclist value US- 9148 on 11 Nov 2021
            uu.updateContactRoleUserSetting(role);
            // End to update contact role piclist value US- 9148 on 11 Nov 2021
          
            response.isSuccess = true;
            response.message = Label.GP_Information_successfully_changed;
        }
        catch (Exception e) {
            throw new AuraHandledException(Label.GP_Unable_to_process);
        }

        return response;
    }

    // Start to get dependent piclist value US- 9148
    @AuraEnabled
    public static Map<String, List<String>> getDependentPicklist() {
        return GC_CA_Utility.getDependentPicklistValues(Contact.Role__c); 
    }
    
    @AuraEnabled
    public static Map<String, List<GC_CA_Utility.RolePick>> getDependentPicklistValues() {
        return GC_CA_Utility.getDependentPicklistLabelandValues(Contact.Role__c); 
    }
    // End to get dependent piclist value US- 9148

    public class ResponseWrapper implements GC_Aattributeable {
        @AuraEnabled public Boolean isSuccess { get; set; }
        @AuraEnabled public User user { get; set; }
        @AuraEnabled public string confirmEmail { get; set; }
        @AuraEnabled public string mobilePhone { get; set; }
        @AuraEnabled public string portalCountry { get; set; }
        @AuraEnabled public string mobileCountryCode { get; set; }
        @AuraEnabled public string primaryLocSelect { get; set; }
        @AuraEnabled public string passwordChangeLink { get; set; }
        @AuraEnabled public string errorMessage { get; set; }
        // added for company role field value for user story 9148 by amol amit on 29 oct 2021
        @AuraEnabled public string role { get; set; } 
    }

    @AuraEnabled
    public static TA_Country__c getSettings() {
        return GC_Utility.getCountrySettings();
    }

    @AuraEnabled
    public static String getSecuritySettingsURL() {
        List<B2C_Login__mdt> securityURL = [SELECT value__c FROM B2C_Login__mdt WHERE DeveloperName = 'Profile_Edit_URL' LIMIT 1];
        return securityURL[0].value__c;
    }
    
    public class InitDataWrapper implements GC_Aattributeable{
        @AuraEnabled
        public TA_Country__c countrySetting {get;set;}
    }

    @AuraEnabled
    public static Boolean getCustomerPortalUser() {
        return GC_Utility.isCustomerPortalUser();
    }

    @AuraEnabled
    public static Boolean getDealerPortalUser() {
        return GC_Utility.isDealerPortalUser();
    }

    @AuraEnabled
    public static Boolean getInternalPortalUser() {
        return GC_Utility.isInternalPortalUser();
    }
    
    private without sharing class userUpdate{
        private void updateUser (User usr){
            update usr;
        }
        private void updateContactRoleUserSetting(String role) {
            try {
                if(!String.isBlank(role)){
                    User loginUserObj=GC_Utility.currentUser;
                    Contact contactObj = [SELECT Id, Role__c FROM Contact WHERE Id =: loginUserObj.ContactId WITH USER_MODE];//new Contact();
                    //contactObj.Id = loginUserObj.ContactId;
                    contactObj.Role__c = role;
                    update contactObj;    
                }
            } catch (Exception e) {
                System.debug('In  catch');
                System.debug(Logginglevel.ERROR, e.getMessage());
                System.debug(Logginglevel.ERROR, e.getStackTraceString());
                GC_CA_Utility.logError(e, 'updateContactRole', '');
                throw new AuraHandledException(e.getMessage());
            }
        }
    }
}