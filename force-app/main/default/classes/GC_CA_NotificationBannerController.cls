/***
 * Developer : Anupam Shrivastava (Perficient)
 * User Stort:
 * Description: This is a controller class for Notification Banner component.
 */
public with sharing class GC_CA_NotificationBannerController {
    @AuraEnabled
    public static NotificationBannerWrapper getBannerActivationInfo(String bannerName) {
        if(String.isBlank(bannerName)) 
            return null;
        MetadataretRiveal objMetadataRetrieval = new MetadataRetriveal();
        GC_CA_Notification_Banner_Config__mdt config = objMetadataRetrieval.getNotificationSettings(bannerName);
        if(config == null) 
            return null;
        return new NotificationBannerWrapper (config, GC_Utility.getCountry());
    }

    public static Boolean checkSupportedCountry(String supportedCountries, String userCountry) {
        List<String> supportedCountriesList = supportedCountries.split(';');
        if(supportedCountriesList.contains(userCountry)) {
            return true;
        }
        return false;
    }

    //Its a wrapper class to hold data values for banner component.
    @testVisible
    private class NotificationBannerWrapper {
        @AuraEnabled public String bannerName { get; set; }
        @AuraEnabled public Boolean active { get; set; }
        @AuraEnabled public String headerText {get;set;}
        @AuraEnabled public String bodyText {get;set;}
        @AuraEnabled public String bodyText2 {get;set;}
        @AuraEnabled public String country {get;set;}
        @AuraEnabled public String headerBottomLine {get;set;}
        @AuraEnabled public String userLocale {get;set;}

        private NotificationBannerWrapper(GC_CA_Notification_Banner_Config__mdt config, String country) {
            this.bannerName = config.DeveloperName;
            this.active = calculateBannerVisibility(config, country);
            this.headerText = String.isNotBlank(config.Header_Text__c) ? getLabelTranslation(config.Header_Text__c) : config.Header_Text__c;
            this.bodyText = String.isNotBlank(config.Body_Text__c) ? getLabelTranslation(config.Body_Text__c) : config.Body_Text__c;
            this.bodyText2 = String.isNotBlank(config.Body_Text_Line_2__c) ? getLabelTranslation(config.Body_Text_Line_2__c) : config.Body_Text_Line_2__c;
            this.country = country;
            this.headerBottomLine = config.Header_Bottom_Line__c;
            this.userLocale = fetchUserDetails();
        }

        public Boolean calculateBannerVisibility(GC_CA_Notification_Banner_Config__mdt config, String userCountry) {
            if(!config.Active__c) return false;
                return config.Countrywise_Rendering__c && String.isNotBlank(config.Supported_Countries__c) && config.Supported_Countries__c.split(';').contains(userCountry);
            
        }

        public String fetchUserDetails() {
            MetadataretRiveal objMetadataRetrieval = new MetadataRetriveal();
            return objMetadataRetrieval.getUserDetails();
        }

        public String getLabelTranslation(String labelName) {
            try {
                return System.label.get('',labelName);
            } catch (Exception e) {
                return labelName;
            }
        }
    }

    //This class uses without sharing as the Dealer/Customer user may not have access to Custom Metadata and its records.
    private without sharing class Metadataretriveal {
        private GC_CA_Notification_Banner_Config__mdt  getNotificationSettings(String bannerName) {
            GC_CA_Notification_Banner_Config__mdt config = GC_CA_Notification_Banner_Config__mdt.getInstance(bannerName);
            return config;
        }

        private String getUserDetails() {
            return UserInfo.getLocale();
        }
    }
}