public with sharing class GC_CVA_ProductCardController {
    @AuraEnabled(cacheable=true)
    public static List<CVA_Quote_Catalog__c> getCvaOffers(String model){
        List<CVA_Quote_Catalog__c> cvaOffers = new List<CVA_Quote_Catalog__c> ();
        String cvaOffersRecordType = GC_CVA_Utilities.getSetting('Record Type', 'CVA Quote Catalog Offers', null);
        try {
            cvaOffers = [
                SELECT Id, Name, Model__c, Description__c, Total_Price__c
                FROM CVA_Quote_Catalog__c
                WHERE Model__c LIKE :model
                AND RecordType.DeveloperName = :cvaOffersRecordType
            ];
        } catch(System.Exception e) { 
                System.debug('ERROR: '+ e); 
                throw e; 
        }
        return cvaOffers;
    }
}