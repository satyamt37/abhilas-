public with sharing class GC_DeleteMyAccountController {
  
    @AuraEnabled(cacheable=true) 
    public static string getLogoutUrl(){
        GP_Properties__c gpProperties = GP_Properties__c.getValues('GC_logouturl');
        String logoutURL = gpProperties.Long_Value__c;
        return logoutURL;
    }
}