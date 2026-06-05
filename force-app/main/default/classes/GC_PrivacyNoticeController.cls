public with sharing class GC_PrivacyNoticeController {
    
    public class InitializationWrapper implements GC_Aattributeable{
        @AuraEnabled
        public string privacynotice {get;set;}
        @AuraEnabled
        public string message {get;set;}
        @AuraEnabled
        public boolean isSuccess {get;set;}
    } 
    
    @AuraEnabled 
    public static InitializationWrapper getPrivacyNoticeData(String languageParam){
        System.debug('language param is  '+languageParam);
        String userLanguage;
        String userCountry;
        String[] languageLocale;
        InitializationWrapper initializationData = new InitializationWrapper();
        try{ 
            if(languageParam == NULL){
                
                languageParam = UserInfo.getLocale();
            }
            
            languageParam = GC_Utility.reMapLocale(languageParam, true);
            userCountry = GC_Utility.getCountryCode(languageParam);
            userLanguage = GC_Utility.getLanguageCode(languageParam);
            TA_Country__c countrySetting = GC_Utility.getCountrySettings(userCountry);
            System.debug('User Language '+ userLanguage);
            //if user's language matches secondary privacy notice language, use secondary privacy notice
            if(userLanguage!='en'){
                System.debug('Entered secondary');
                initializationData.privacynotice = countrySetting.Privacy_Notice_Secondary__c;
            }
            
            else{
                System.debug('Entered Primary');
                initializationData.privacynotice = countrySetting.Privacy_Notice_Primary__c;
            }
            
            System.Debug(initializationData.privacynotice);
            initializationData.isSuccess = true;
        }
        catch(Exception ex){
            initializationData.isSuccess = false;
            initializationData.message = ex.getMessage();
        }
        return initializationData;
    }
    
}