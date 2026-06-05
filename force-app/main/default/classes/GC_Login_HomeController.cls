public with sharing class GC_Login_HomeController {

@AuraEnabled
    public static Boolean shouldDisplayLoginBanner(String country) {
        if (String.isBlank(country)) {
            return false;
        }

        try {
            TA_Country__c countryRecord = [
                SELECT GC_Display_Login_Banner__c 
                FROM TA_Country__c 
                WHERE Country_Code__c = :country 
                WITH USER_MODE
                LIMIT 1
            ];

            return countryRecord != null && countryRecord.GC_Display_Login_Banner__c;
        } catch(Exception e) {
            // If there's any error (like no access to TA_Country__c), default to false
            return false;
        }
    }
@AuraEnabled
    public static String getB2CLoginUrl() {
        // Get B2C login URL from B2C_Login custom metadata
        String b2cLoginUrl = B2C_Login__mdt.getInstance('Login_URL').value__c;
        return b2cLoginUrl;
    }
}