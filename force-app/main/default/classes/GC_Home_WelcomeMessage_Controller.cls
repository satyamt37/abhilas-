public with sharing class GC_Home_WelcomeMessage_Controller {

    @AuraEnabled
    public static String uservalue(){
        User usr = [SELECT Id,Name,MCF_Home__c From User WHERE Id= :UserInfo.getUserId()];
        system.debug('MCF_Home__c####'+usr.MCF_Home__c);
        return usr.MCF_Home__c;
    } 
    
	 @AuraEnabled
     public static Date getReactivateusrDate(){    	   	
        User ReactivateusrDate = [SELECT Id,Name,GC_Requested_Delete_MyAccount_Date__c From User WHERE Id= :UserInfo.getUserId() AND GC_Requested_Delete_MyAccount_Date__c != null];
        system.debug('usr ####'+ ReactivateusrDate.GC_Requested_Delete_MyAccount_Date__c);
        return ReactivateusrDate.GC_Requested_Delete_MyAccount_Date__c;
    }
}