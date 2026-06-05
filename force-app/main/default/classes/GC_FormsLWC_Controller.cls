public WITH SHARING class GC_FormsLWC_Controller {
    @AuraEnabled
    public static List<String> getTabNames() {
        List<String> categoryOptions = new List<String>();
        system.debug('--------get tabs name------------');
        // Query for the available picklist options on the ContentVersion's Category__c field
        Schema.DescribeFieldResult fieldResult = ContentVersion.Category__c.getDescribe();
        List<Schema.PicklistEntry> picklistValues = fieldResult.getPicklistValues();
        
        // Add the picklist values to the category Options list
        for (Schema.PicklistEntry picklistValue : picklistValues) {
            categoryOptions.add(picklistValue.getLabel());
        }
        system.debug(categoryOptions);

        boolean isCatCard = GC_CA_LinkCatCardController.showHideCatCardMenu();
        String getLocaleCountry = getLocale();
        //Kevin A add cat Card countries in metadata Cat_Cad_Internal_User_Countries
        TA_Country__c settings = GP_Utility.getCountrySettings();
        isCatCard = settings.GC_CA_Enable_Cat_Card__c;
        list<string> finalOptions = new List<String>();
        
        if(!isCatCard)
        {
            for(String c: categoryOptions)
            {
                if(c.contains('CCA'))
                    continue;
                else
                    finalOptions.add(c);
            }
            return finalOptions;
        }
           
        return categoryOptions;
    }
    @AuraEnabled(cacheable=true)
    public static String getFormFactor() {
        try {
            return UserInfo.getUiThemeDisplayed(); // Returns 'Theme4d' for Desktop, 'Theme4t' for Mobile.
        } catch (Exception e) {
        System.debug('Error in getFormFactor: ' + e.getMessage());
        return 'Error: Unable to determine form factor';
        }
    }
    @AuraEnabled
	public static List<Attachment> getAttachments(string locale) {
        system.debug('-----get attachments----------');
        string usersPortalLocale = locale == null ? UserInfo.getLocale() : locale;
        string localeSelect = GP_Utility.getLanguage(usersPortalLocale);
        //Cookie identifyFormCookie = ApexPages.currentPage().getCookies().get('formLocaleCookie');
        System.debug('User Portal Country ' + GP_Utility.getUsersPortalCountry());
        list <Attachment> forms = [select a.id, a.Name, a.Description from Attachment a where a.ParentId in (select id from TA_Country__c where Country_Code__c = : GP_Utility.getUsersPortalCountry()) WITH USER_MODE order by a.Name];
        System.debug('forms:' + forms);
        list <Attachment> formsToDispaly = new list <Attachment>();
        if (localeSelect != null) {
            for (Attachment att: forms) {
                if( att.name.contains('GC_CA_') ){
                    //we dont want to add these
                    continue;
                }
                if ((att.Name).containsIgnoreCase(usersPortalLocale)) {
                    //att.name = att.name.split('-')[0]; // this cant handle a form named like W-9
                    att.name = att.name.substringBeforeLast('-'); // use this instead
                    System.debug('attachment = ' + att.name + 'attachment description = ' + att.description);
                    //att.name = att.Description;
                    formsToDispaly.add(att);
                }
            }
        }
        system.debug(formsToDispaly);
        return formsToDispaly;
    }




    @AuraEnabled
    public static String getB2CToken()
    { 

  
         String authProviderName = '0SO4v000000blMc';  //0SO4v000000XZjM
        
         String authToken = Auth.AuthToken.getAccessToken(
                authProviderName,
                'Open ID Connect'
            );
            system.debug('B2C authToken:::::::'+authToken);
            system.debug('User info:::::::'+UserInfo.getSessionId());
            return authToken;
    }

    @AuraEnabled
    public static List<ContentDocument> getContentDocument(string locale)
    {
        system.debug('-----get attachments----------');
       
        
        string usersPortalLocale = locale == null ? UserInfo.getLocale() : locale;
        string localeSelect = GP_Utility.getLanguage(usersPortalLocale);
        //Cookie identifyFormCookie = ApexPages.currentPage().getCookies().get('formLocaleCookie');
        System.debug('User Portal Country ' + GP_Utility.getUsersPortalCountry());
    
        // Fetch Countries
        Map<String,TA_Country__c> TACon = new Map<String,TA_Country__c>([select id from TA_Country__c where Country_Code__c = : GP_Utility.getUsersPortalCountry() WITH USER_MODE]);
        System.debug('TACon' + TACon);
        //Fetch CDL
        List<ContentDocumentLink> conDocLink = [Select id,ContentDocumentId,LinkedEntityId from ContentDocumentLink where LinkedEntityId in :TACon.keySet() WITH USER_MODE];
        System.debug('ConDocLink ' + conDocLink);

        // Get ContentDocument Ids 
        List<String> attIds = new List<String>();
        for(ContentDocumentLink cdl : conDocLink)
            attIds.add(cdl.ContentDocumentId);

        //Fetch CD
        List<ContentDocument> attachments = [Select Id,Title, Description from ContentDocument where id in :attIds WITH USER_MODE];
        List<ContentDocument> formsToDispaly = new List<ContentDocument>();
        if (localeSelect != null) {
            for (ContentDocument att: attachments) {
                if( att.Title.contains('GC_CA_') ){
                    //we dont want to add these
                    continue;
                }
                if ((att.Title).containsIgnoreCase(usersPortalLocale)) {
                    //att.name = att.name.split('-')[0]; // this cant handle a form named like W-9
                    att.Title = att.Title.substringBeforeLast('-'); // use this instead
                    System.debug('attachment = ' + att.Title + 'attachment description = ' + att.description);
                    //att.name = att.Description;
                    formsToDispaly.add(att);
                }
            }
        }
        System.debug('attachments' + formsToDispaly);
        return formsToDispaly;
    }
    
    @AuraEnabled
	public static List<ContentVersion> getCategoryValues(String input){
        input = string.escapeSingleQuotes(input);
        
        
        
    try{
        
        
         String authProviderName = '0SO4v000000blMc';  //0SO4v000000XZjM
        
         String authToken = Auth.AuthToken.getAccessToken(
                authProviderName,
                'Open ID Connect'
            );
            system.debug('B2C authToken:::::::'+authToken);
            system.debug('User info:::::::'+UserInfo.getSessionId());
        
        
        
        List<String> AttIds = input.split(',');
        for (String AttId : AttIds) {
        	list<sObject> ContentVersionList =AccessControllUtil.AccessCheck(AttId);
        	if(ContentVersionList.size() == 0){
                throw new AuraHandledException(System.Label.GC_Insufficient_access);
            }
        }
        // Get Category Value
        List<ContentVersion> CategoryList = [Select id,Title,Category__c,ContentDocumentId from ContentVersion WHERE ContentDocumentId IN : attIds WITH USER_MODE];
        return CategoryList;
        }catch(Exception e){
            throw new AuraHandledException(e.getMessage());
        }
    }
    @AuraEnabled
 	public static List<languageOptions> getDocOptions() 
    {
        //string locale = GP_Utility.getLocale();
        List <languageOptions> locDocumentOpts = new List <languageOptions> ();
        
        TA_Country__c settings = GP_Utility.getCountrySettings();
        
        if (GP_Utility.isInternalPortalUser()) {
            List<languageOptions> options = new List <languageOptions> ();
            Schema.DescribeFieldResult fieldResult = TA_Country__c.GP_Available_Language_Codes__c.getDescribe();
            List < Schema.PicklistEntry > ple = fieldResult.getPicklistValues();
            
            for (Schema.PicklistEntry f: ple) {
                System.debug('picklist label ' + GP_Utility.getLanguageStr(f.getLabel()));
                System.debug('picklist value ' + f.getLabel());
                options.add(new languageOptions(f.getLabel(), GP_Utility.getLanguageStr(f.getLabel())));
            }
            return options;
        } 
        else {
            System.debug('settings:' + settings);
            System.debug('settings.GP_Available_Language_Codes__c:' + settings.GP_Available_Language_Codes__c);
            list < String > languages = settings.GP_Available_Language_Codes__c.split(';');
            for (String lang: languages) {
                locDocumentOpts.add(new languageOptions(lang, GP_Utility.getLanguageStr(lang)));
                System.debug('picklist language: ' + GP_Utility.getLanguageStr(lang));
            }
        }
        return locDocumentOpts;
	}
    @AuraEnabled
    public static string getLocale() {
        //return UserInfo.getLocale();
        return GP_Utility.getUsersPortalLocale();
    }
    @AuraEnabled
    public static GC_Utility.GtmAcctInfo getGtmInfo(){
        GC_Utility.GtmAcctInfo result = new GC_Utility.GtmAcctInfo();
        result = GC_Utility.getAccountInfo(GC_Utility.CurrentUser.Contact.AccountId);
        return result;
    }
    public class languageOptions {
        @AuraEnabled public string label {get;set;}
        @AuraEnabled public string value {get;set;}
        languageOptions(string v, string l) {
            label = l;
            value = v;
        }
    }
    
}