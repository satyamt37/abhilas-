public with sharing class GC_CPC_ProgramSelectionController {//Query may need additional filters based upon Program visibility work being completed. Currently, with sharing should limit program records returned for current user

    @AuraEnabled(cacheable=true)
    public static List<sObject> getProgramNames() {
        Id currentUserId = UserInfo.getUserId();
        User userDetails = [SELECT Portal_Country__c from User Where Id =: currentUserId WITH USER_MODE LIMIT 1];
        
        Boolean isInternational = isInternationalCountry(userDetails.Portal_Country__c);
        
        if(isInternational){
            List<CPC_Prepaid_Program__c> availablePrograms = [select Id,Name ,Source__c, CurrencyIsoCode from CPC_Prepaid_Program__c WHERE Allow_Cat_Credits_Upload__c = true AND Status__c = 'Active' WITH USER_MODE];
            for (CPC_Prepaid_Program__c a : availablePrograms) {
                String tempSource = a.SOURCE__c;
                if ( tempSource != null && tempSource.endsWith('_CPC') ) {
                    List<String> parts = tempSource.split('_');
                    a.SOURCE__c = parts[parts.size()-parts.size()];
                }
            }
            return  availablePrograms;
        }else{
            List<Id> programIds = new List<Id>();
            List<CPC_Program_Access__c> programAccessRecords = new List<CPC_Program_Access__c>([Select Id, Program__c from CPC_Program_Access__c Where User__c = :currentUserId WITH SECURITY_ENFORCED]);
            for(CPC_Program_Access__c baseRecord : programAccessRecords){
                programIds.add(baseRecord.Program__c);
            }
            GC_CPC_Program_RecordType__mdt progMetadata = [SELECT MasterLabel, Record_Name__c,Product_Type__c FROM GC_CPC_Program_RecordType__mdt WITH USER_MODE LIMIT 1];
            String programType = progMetadata.Record_Name__c;
            String prodType =  progMetadata.Product_Type__c;
            String tempSource = '';
            List<Account> availablePrograms = [SELECT Id, Name, SOURCE__c, CurrencyIsoCode, Language_Preference_TSYS__c, CPC_Split_Billing_Type__c FROM Account WHERE recordtype.developername=:programType AND Product_Type_TSYS__c =: prodType AND Id IN :programIds WITH SECURITY_ENFORCED];
            if (availablePrograms.isEmpty()) {
                System.debug('The program list is empty');
            } else {
                for (Account a : availablePrograms) {
                    tempSource = a.SOURCE__c;
                    if ( tempSource != null && tempSource.startsWith('TSYS') ) {
                        List<String> parts = tempSource.split('_');
                        a.SOURCE__c = parts[parts.size()-1];
                    }
                }
                return availablePrograms;
            }
            return new List<sObject>();
        }
    }
    
    @AuraEnabled(cacheable=true)
    public static List<TA_Country__c> getCountryInfo(String token) {
        Map<String, Object> paramMap = (Map<String, Object>) JSON.deserializeUntyped(MCF_EncryptionUtility.decryptAndValidateToken(token));
        String currentCountry = String.valueOf(paramMap.get('currentCountry'));
        List<TA_Country__c> countryInfo = [SELECT Id, Name, Country_Code__c, GP_Available_Language_Codes__c, CurrencyIsoCode, Phone_Country_Code__c FROM TA_Country__c WHERE Country_Code__c=:currentCountry WITH SECURITY_ENFORCED LIMIT 1];
        return countryInfo;
    }

    @AuraEnabled(cacheable=true)
    public static String getLanguageStr(String token) {
        Map<String, Object> paramMap = (Map<String, Object>) JSON.deserializeUntyped(MCF_EncryptionUtility.decryptAndValidateToken(token));
        String langCode = String.valueOf(paramMap.get('langCode'));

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
            return system.Label.gc_CPC_FrenchLang;

        // else if(langCode.equalsIgnoreCase('es'))
        // return system.Label.GP_Spanish_Lang;

        else if (langCode.equalsIgnoreCase('fr'))
            return system.Label.gc_CPC_FrenchLang;
        else if (langCode.equalsIgnoreCase('fr_FR'))
            return system.Label.gc_CPC_FrenchLang;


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

    @AuraEnabled(cacheable=true)
    public static Map<String,String> getLanguageMap() {
        Map<String,String> langMap = new Map<String,String>{
            'en_US' => 'English',
            'en_GB' => system.Label.GP_English,
            'en_AU' => 'English',
            'en_NZ' => 'English',
            'zh_CN' => system.Label.GP_Chinese_Lang,
            'ja_JP' => system.Label.GP_Japanese_Lang,
            'ja' => system.Label.GP_Japanese_Lang,
            'es_mx' => system.Label.GP_Spanish_Lang,
            'es_US' => system.Label.GP_Spanish_Lang,
            'en_CA' => 'English',
            'fr_CA' => system.Label.gc_CPC_FrenchLang,
            'fr' => system.Label.gc_CPC_FrenchLang,
            'fr_FR' => system.Label.gc_CPC_FrenchLang,
            'th' => system.Label.GP_Thai_Lang,
            'th_TH' => system.Label.GP_Thai_Lang,
            'nl_NL' => system.Label.GP_Dutch_Lang,
            'zh_SG' => system.Label.GP_Chinese_Lang,
            'pt_BR' => system.Label.GP_Portuguese_Lang
        };
        return langMap;
     }

    private static Boolean isInternationalCountry(String country){
        if(String.isBlank(country)){
            return false;
        }
        GC_CPC_Countries_Config__mdt userCountryRecord = [SELECT Id, DeveloperName, Source__c, Is_International__c 
                                                          FROM GC_CPC_Countries_Config__mdt 
                                                          WHERE DeveloperName =: country 
                                                          WITH USER_MODE LIMIT 1];
        return userCountryRecord.Is_International__c;
    }
    
    @AuraEnabled(cacheable=true)
    public static Boolean isUserFromIntCountry(){
          User userDetails = [SELECT Portal_Country__c from User Where Id =: UserInfo.getUserId() WITH USER_MODE LIMIT 1];
         return isInternationalCountry(userDetails.Portal_Country__c);
    }

}