public with sharing class TA_MQA_TemplateController {
    @AuraEnabled
    public static Boolean deleteTemplate(String templateParam) {
        Boolean result = false;
        TA_QuoteTemplate__c qtTemplateToDelete = [SELECT Id FROM TA_QuoteTemplate__c WHERE Id = :templateParam WITH USER_MODE];
        TA_MQA_TemplateController.SavingUtility su = new TA_MQA_TemplateController.SavingUtility();
        Database.DeleteResult sr = su.deleteTemplate(qtTemplateToDelete);     
        if(sr.IsSuccess()){
            result = true;
        }
        return result;
    }
    
    @AuraEnabled
    public static Response getTemplate(String requestType) {
        Response rsp = new Response();
        String userRole = TA_Cls_GenericUtility.getUserRole();
        rsp.userType = userRole;
        List<TA_QuoteTemplate__c> qt = null;
        
        Account userDealer = [SELECT Contact.Account.Name FROM User WHERE id = :UserInfo.getUserId() WITH USER_MODE].Contact.Account;
        List<Contact> cList =[SELECT id FROM contact WHERE accountid = :userDealer.id WITH USER_MODE];
        List<User> lUsers = [SELECT Id, Contact.Id, Name, Email FROM User WHERE Profile.Name = 'FPD-Dealer Partner' AND contactid IN :cList AND isactive = :true];
        List<Id> uid = new List<Id>();
        for(User u: lUsers)
        {
            uid.add(u.Id);
        }
       	qt = [SELECT id, Name, CreatedDate, OwnerName__c, Expiration_Date__c, Total_Price__c, ModelName__c FROM TA_QuoteTemplate__c WHERE CreatedBy.Id IN :uid WITH USER_MODE ORDER BY CreatedDate ASC];
   	    rsp.quoteTemplate = qt;
        return rsp;
    }

    public class Response {
        @AuraEnabled public String userType{ get; set; }
        @AuraEnabled public List<TA_QuoteTemplate__c> quoteTemplate{ get; set; }
    }

    /************************************************************
    * Description: A private utility class to aid with deleting templates
    ************************************************************/ 
    private without sharing class SavingUtility {
        private Database.DeleteResult deleteTemplate(TA_QuoteTemplate__c temp) {
            Database.DeleteResult dqt = Database.delete(temp, false);
            return dqt;
        }
    }
}