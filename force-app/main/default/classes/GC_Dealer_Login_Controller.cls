public with sharing class GC_Dealer_Login_Controller {
    @AuraEnabled (cacheable=true)
    public static String retrieveLoginUrl(){
        // Get B2C login URL from B2C_Login custom metadata
        String b2cLoginUrl = B2C_Login__mdt.getInstance('Login_URL').value__c;
        return b2cLoginUrl;
    }
}