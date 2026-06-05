public with sharing class GC_DealerLocatorController {
    @AuraEnabled 
    //public static InitializationWrapper getInitializationData(string browserLanguage, string localeCookie, string purpose){
    public static InitializationWrapper getInitializationData(string browserLanguage, string localeCookie){
System.debug('Inside GC_DealerLocatorController');        
        InitializationWrapper wrapper = new InitializationWrapper();
        try{
            string locale = GC_Utility.getLocale(browserLanguage, localeCookie);        
            string country = GC_Utility.getCountryFromCookie(localeCookie);
			TA_Country__c settings = GC_Utility.getCountrySettings();
            Profile userProfile = [SELECT Name FROM Profile WHERE ID = :UserInfo.getProfileId()];
            

            /*//if it is not guest user, pull country from user record
            if (!UserInfo.getUserType().equalsIgnoreCase(GC_Utility.GUEST_USER_TYPE)) {
                if(GC_Utility.currentUser.Portal_country__c != null){
                    country = GC_Utility.currentUser.Portal_country__c;
                    wrapper.country = country;
                }
            }*/      
			wrapper.dealerLocatorURL = GC_Utility.getLocatorLink(country, locale);
            wrapper.retailSupportPhone = settings.GP_SupportPhone__c;
            wrapper.cardSupportPhone = settings.GC_CA_Commercial_Account_Phone__c;
            wrapper.cvaSupportPhone = settings.GC_CVA_Support_Phone__c;
            wrapper.GC_RR_Cat_Vantage = settings.GC_CVA_Support_Phone__c;
            wrapper.CatVantageSupportPhone = settings.GC_RR_Cat_Vantage_Support_Phone_Number__c;
            wrapper.hascatvantageenabled = settings.GC_RR_Enable_Rewards_Menu__c;
            wrapper.catInsuranceInquiresPhone = settings.GC_Ins_CAT_Insurance_Inquires__c;
            wrapper.hasCatInsuranceEnabled = settings.Enable_Cat_Insurance_Number__c;//fieldfor enabling insurance number


            
            Integer commAcctCount = GC_Utility.getCommercialAccountCount();
            //Integer retailAcctCount = GC_Utility.getRetailAccountCount();
            wrapper.hasCatCard = commAcctCount > 0 ? true : false;
            //wrapper.hasContract = retailAcctCount > 0 ? true : false;
            wrapper.isInternalUser = GC_Utility.isInternalPortalUser();
            wrapper.isCvaUser = GC_CVA_Utilities.isCvaUser();
            wrapper.isSuccess = true;
            wrapper.isDealerPortalUser = GC_Utility.isDealerPortalUser();
        }
        catch(Exception ex){
            wrapper.isSuccess = false;
            wrapper.message = system.Label.GP_Unable_to_process;  
        }
System.debug('wrapper');
System.debug(wrapper);
        return wrapper;
    }
    
    
    
    public class InitializationWrapper implements GC_Aattributeable{
        @AuraEnabled public string dealerLocatorURL {get;set;}
        @AuraEnabled public string retailSupportPhone {get;set;}
        @AuraEnabled public string cvaSupportPhone {get;set;}
        @AuraEnabled public string cardSupportPhone {get;set;}
        @AuraEnabled public boolean hasCatCard {get;set;}
        @AuraEnabled public boolean isInternalUser {get;set;}
        @AuraEnabled public boolean isCvaUser {get;set;}
        @AuraEnabled public boolean isDealerPortalUser {get;set;}
        @AuraEnabled public boolean isSuccess {get;set;}
        @AuraEnabled public string message {get;set;}
        @AuraEnabled public string country {get;set;}
        @AuraEnabled public string CatVantageSupportPhone {get;set;}
        @AuraEnabled public string GC_RR_Cat_Vantage {get;set;}
        @AuraEnabled public boolean hascatvantageenabled {get;set;}
        @AuraEnabled public string catInsuranceInquiresPhone {get;set;}
        @AuraEnabled public boolean hasCatInsuranceEnabled {get;set;}
        
        public InitializationWrapper(){}
    }
}