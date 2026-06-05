public with sharing class GC_PaymentOptionsController {
	
    @AuraEnabled
    public static TA_Country__c getCountrySettings(){
        return GC_Utility.getCountrySettings(); 
    }
    
    @AuraEnabled
    static public Contract_c__c getContract(Id contractId) {
        Contract_c__c contract = GC_Utility.getContract(contractId);
        system.debug('Contract is: ' + contract);
        return contract;
    }
    @AuraEnabled
    public static GC_Utility.userInfoWrapper getUserInfo() {
        GC_Utility.userInfoWrapper result = new  GC_Utility.userInfoWrapper();
        boolean isDealer = GC_Utility.isDealerPortalUser();
        if(isDealer){
            result = GC_Utility.getUserInfo();
        }
        return result;
    }
}