/**
 * @description Service class to check if Loyalty Cloud (GACCA) is enabled for a country
 * 
 * @date 2026
 */
public with sharing class GACCA_POS_LoyaltyCloudToggleService {
    
    /**
     * @description Checks if Loyalty Cloud is enabled for the current user's country
     * @return Boolean - true if Loyalty Cloud is enabled, false otherwise
     */
    @AuraEnabled(cacheable=true)
    public static Boolean isLoyaltyCloudEnabled() {
        try {
            // Get current user's country
            Id userId = UserInfo.getUserId();
            User currentUser = [
                SELECT Portal_Country__c 
                FROM User 
                WHERE Id = :userId 
                WITH USER_MODE 
                LIMIT 1
            ];
            
            if (currentUser.Portal_Country__c == null) {
                System.debug('User has no Portal_Country__c set, defaulting to legacy system');
                return false; // Default to legacy if no country set
            }
            
            // Query country toggle setting
            List<TA_Country__c> countries = [
                SELECT Enable_Loyalty_Cloud__c 
                FROM TA_Country__c 
                WHERE Country_Code__c = :currentUser.Portal_Country__c 
                WITH USER_MODE 
                LIMIT 1
            ];
            
            if (countries.isEmpty()) {
                System.debug('No TA_Country__c record found for: ' + currentUser.Portal_Country__c);
                return false; // Default to legacy if country not found
            }
            
            Boolean isEnabled = countries[0].Enable_Loyalty_Cloud__c == true;
            System.debug('Loyalty Cloud enabled for ' + currentUser.Portal_Country__c + ': ' + isEnabled);
            
            return isEnabled;
            
        } catch (Exception e) {
            System.debug(LoggingLevel.ERROR, 'Error in isLoyaltyCloudEnabled: ' + e.getMessage());
            System.debug(LoggingLevel.ERROR, 'Stack trace: ' + e.getStackTraceString());
            return false; // Default to legacy on any error
        }
    }
    
    /**
     * @description Legacy method - kept for backward compatibility
     * @deprecated Use isLoyaltyCloudEnabled() instead
     */
    public static Boolean isNewDataModelEnabled() {
        return isLoyaltyCloudEnabled();
    }
}