public with sharing class GC_FormsController {

    public class languageOptions {
        @AuraEnabled public string label {get;set;}
        @AuraEnabled public string value {get;set;}
        languageOptions(string v, string l) {
            label = l;
            value = v;
        }
    }
    
    @AuraEnabled
    public static string getLocale() {
        return UserInfo.getLocale();
    }
    
    @AuraEnabled
 	public static List<languageOptions> getDocOptions() {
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
	public static List<Attachment> getAttachments(string locale) {
        string usersPortalLocale = locale == null ? UserInfo.getLocale() : locale;
        string localeSelect = GP_Utility.getLanguage(usersPortalLocale);
        //Cookie identifyFormCookie = ApexPages.currentPage().getCookies().get('formLocaleCookie');
        System.debug('User Portal Country ' + GP_Utility.getUsersPortalCountry());
        list <Attachment> forms = [SELECT a.id, a.Name, a.Description 
                                    FROM Attachment a WHERE a.ParentId 
                                        IN (SELECT id FROM TA_Country__c 
                                            WHERE Country_Code__c = : GP_Utility.getUsersPortalCountry()) 
                                                WITH USER_MODE
                                                    ORDER BY a.Name];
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
        return formsToDispaly;
    }
    
    @AuraEnabled
	public static List<Attachment> getCatCardAttachments(string locale) {
        string usersPortalLocale = locale == null ? UserInfo.getLocale() : locale;
        string localeSelect = GP_Utility.getLanguage(usersPortalLocale);
        //Cookie identifyFormCookie = ApexPages.currentPage().getCookies().get('formLocaleCookie');
        System.debug('User Portal Country ' + GP_Utility.getUsersPortalCountry());
        list <Attachment> forms = [SELECT a.id, a.Name, a.Description 
                                    FROM Attachment a WHERE a.ParentId 
                                        IN (SELECT id FROM TA_Country__c 
                                            WHERE Country_Code__c = : GP_Utility.getUsersPortalCountry()) 
                                                WITH USER_MODE 
                                                    ORDER BY a.Name];
        System.debug('forms:' + forms);
        list <Attachment> formsToDispaly = new list <Attachment>();
        if (localeSelect != null) {
            for (Attachment att: forms) {
                if( !att.name.contains('GC_CA_') ){
                    //we dont want to add these
                    continue;
                }
                if ((att.Name).containsIgnoreCase(usersPortalLocale)) {
                    att.name = att.name.substringBeforeLast('-'); // chop off the - en_US
                    att.name = att.name.substring(6); // chop off the GC_CA_
                    System.debug('attachment = ' + att.name + 'attachment description = ' + att.description);
                    //att.name = att.Description;
                    formsToDispaly.add(att);
                }
            }
        }
        return formsToDispaly;
    }
    @AuraEnabled
    public static GC_Utility.GtmAcctInfo getAccountInfo(){
        GC_Utility.GtmAcctInfo result = new GC_Utility.GtmAcctInfo();
        result = GC_Utility.getAccountInfo(GC_Utility.CurrentUser.Contact.AccountId);
        return result;
    }
}