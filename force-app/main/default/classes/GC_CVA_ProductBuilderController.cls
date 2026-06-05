public with sharing class GC_CVA_ProductBuilderController {
    @AuraEnabled
    public static Id checkAccount(Id dppId){
        try {
            String accName = [SELECT Dealer__r.Name FROM Dealer_Preference_Profile__c WHERE Id = :dppId WITH USER_MODE].Dealer__r.Name;
            if(accName == 'CVA PRODUCT BUILD REQUEST MASTER') {
                return Schema.SObjectType.gc_CVA_Dealer_Default_Offer__c.getRecordTypeInfosByDeveloperName().get('CVA_Product_Build').getRecordTypeId();
            } else {
                return Schema.SObjectType.gc_CVA_Dealer_Default_Offer__c.getRecordTypeInfosByDeveloperName().get('CVA_Dealer_Offer').getRecordTypeId();
            }
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }
}