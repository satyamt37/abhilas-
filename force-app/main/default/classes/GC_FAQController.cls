public with sharing class GC_FAQController {
    
    @AuraEnabled
    public static boolean getShowCatCard() {
        Boolean hasCard = false;
        TA_Country__c tac = GC_CA_Utility.getCountrySettings(GC_Utility.getUsersPortalCountry());
        if(tac != null){
            hasCard = tac.GC_CA_Enable_Cat_Card__c;
        }
        return hasCard;
    }
}