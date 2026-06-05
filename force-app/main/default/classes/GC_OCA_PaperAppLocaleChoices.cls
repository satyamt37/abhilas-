/*
*********************************************************
Apex Class Name    : GC_OCA_PaperAppLocaleChoices
Created Date       : May 27, 2025
@description       : Used in the Paper App flow to get valid picklist values for OCA locale based on enabled countries.
@author            : Karl Houseknecht
Modification Log:
Ver   Date         Author                               Modification
1.0   05-27-2025   Karl Houseknecht                     Initial Version
*********************************************************
*/
public without sharing class GC_OCA_PaperAppLocaleChoices {
    
    /*
    *********************************************************
    @Method Name    : getChoices
    @author         : Karl Houseknecht
    @description    : Creates picklist choices based on the supported locales for Paper App enabled countries
    @return         : List<LocaleOutput> - contains the list of locale choices
    ********************************************************
    */
    @InvocableMethod(label='Get Paper App Locale Picklist Choices')
    public static List<LocaleOutput> getChoices(){
        List<LocaleOutput> outputs = new List<LocaleOutput>();
        List<TA_Country__c> countries = [SELECT Id, Country_Code__c, GP_Available_Language_Codes__c from TA_Country__c where Enable_Paper_App__c = true WITH USER_MODE];
        
        Map<string, string> userLocales = getUserLocalePicklistValues();
        Map<string, GC_OCA_GenericChoice> localeChoices = new Map<string, GC_OCA_GenericChoice>();
        
        for(TA_Country__c country : countries){
            if(string.isNotBlank(country.GP_Available_Language_Codes__c)){
                
                //available language codes is a multi-select picklist
                //so iterate over any of the picklist values that are in that field
                //duplicates are eliminated by using a Map with the locale sid as the key
                for(string locale : country.GP_Available_Language_Codes__c.split(';')){
                    GC_OCA_GenericChoice choice = new GC_OCA_GenericChoice(replaceCountryName(userLocales.get(locale), country.Country_Code__c), locale);
                    localeChoices.put(locale,choice);
                }
            }
        }
        
        LocaleOutput output = new LocaleOutput();
        output.localeChoices = localeChoices.values();
        outputs.add(output);
        return outputs;
    }
    
    /*
    *********************************************************
    @Method Name    : replaceCountryName
    @author         : Karl Houseknecht
    @description    : replaces the parenthetical country name in the locale label with a parenthetical country code
    @param          : string localLabel - the label of the locale with a parenthetical country name
	@param          : string countryCode - the country code to replace the country name
    @return         : string - the label with country name replaced by country code
    ********************************************************
    */
    private static string replaceCountryName(string localeLabel, string countryCode){
        string label = localeLabel;
        
        //replace everything after the first open paren
        //'English (United States)' becomes 'English (US)'
        if(label.contains('(')){
            label = label.replace(label.substringafter('('), countryCode + ')');
        }
        
        return label;
    }
    
    /*
    *********************************************************
    @Method Name    : getUserLocalePicklistValues
    @author         : Karl Houseknecht
    @description    : gets the picklist values from the User.LocaleSidKey picklist
    @return         : Map<string,string> - a map of locale code to locale label
    ********************************************************
    */
    private static Map<string, string> getUserLocalePicklistValues(){
        Map<string, string> values = new Map<string, string>();
        
        for(PicklistEntry entry : User.LocaleSidKey.getDescribe().getPicklistValues()){
            values.put(entry.getValue(), entry.getLabel());
        }
        
        return values;
    }
    
    public class LocaleOutput{
        @InvocableVariable
        public List<GC_OCA_GenericChoice> localeChoices;
    }
}