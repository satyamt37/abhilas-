/* @description
 * Summary:      
 * Test Class:   
 *
 * @changes
 * -----------------------------------------------------------------------------
 * Date         Developer           Description
 * -----------------------------------------------------------------------------
 * 22/06/22      perficient     
 */

public with sharing class GC_UnexpectedErrorController {
    @AuraEnabled
    public static string getSupportPhoneNumber(string locale){
        string isSupportPhoneNumber;
        try {
			TA_Country__c currentSettings = GC_Utility.getCountrySettings(GC_Utility.getCountryCode(locale));
            isSupportPhoneNumber = currentSettings.GP_SupportPhone__c;
        } catch (Exception e) {
            System.debug(e.getMessage());
        }
        return isSupportPhoneNumber;
    }
    
    @AuraEnabled
    public static string getLoginUrl(){
        B2C_Login__mdt gpLogin = B2C_Login__mdt.getInstance('Login_URL');
        String loginURL = gpLogin.value__c;
        
        return loginURL;
    }
}