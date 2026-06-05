public with sharing class GC_CVA_CheckRenewalParticipants {
    private static String CFSC_SOURCE_DATABASE = 'US_CFSC_OU';
    private static Id unisonDealerRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get(FPD_RecordTypeConstants.UNISON_DEALER_ACCOUNT_TYPE).getRecordTypeId();

    @InvocableMethod(label = 'Check Renewal Participant' description='Check dealer preferences on the dealer account.')
    public static List<Boolean> isRenewalParticipant(List<Id> dealerIds) {
        Map<Id, Boolean> resultMap = new Map<Id, Boolean>();
        List<Boolean> results = new List<Boolean>();
        try{
            GC_CVA_CheckRenewalParticipants.DealerPreferences dp = new GC_CVA_CheckRenewalParticipants.DealerPreferences();
        	resultMap = dp.isRenewalParticipant(dealerIds);
        } catch(Exception e){
            System.debug(e.getLineNumber());
            System.debug(e.getMessage());
        }
        for(Id accId : dealerIds){
            Boolean isParticipant = false;
            if(resultMap.containsKey(accId)){
                isParticipant = resultMap.get(accId);
            }
            results.add(isParticipant);
        }
        return results;
    }
    private without sharing class DealerPreferences{
        public Map<Id, Boolean> isRenewalParticipant(List<Id> dealerIds){
            Set<Id> dealerIdSet = new Set<Id>();
            Set<String> dealerCodes = new Set<String>();
            Map<Id, Boolean> returnMap = new Map<Id, Boolean>();
            Map<Id, String> dealerCodeMap = new Map<Id, String>();
            Map<String, Set<String>> relatedDealerCodeMap = GC_CVA_DealerCodeGroupController.getDealerCodeMap();
            for(Account acc : [SELECT Id, Dealer_Code_del__c FROM Account WHERE RecordTypeId = :unisonDealerRecordTypeId AND Id IN :dealerIds WITH USER_MODE]){
                String dealerCode = acc.Dealer_Code_del__c;
                if (dealerCode!=null) {
                    if (dealerCode.startsWith('00') && dealerCode.length() >= 6) {
                        dealerCode = dealerCode.substring(2, 6); // strip the leading '00' and grab the next 4 characters
                    }
                    returnMap.put(acc.Id, false);
                    dealerCodeMap.put(acc.Id, dealerCode);
                    dealerIdSet.add(acc.Id);
                    dealerCodes.add(dealerCode);
                    Set<String> relatedDealerCodes = relatedDealerCodeMap.get(dealerCode);
                    System.debug('primaryDealerCode => ' + dealerCode);
                    System.debug('relatedDealerCodes =>' + relatedDealerCodes);
                    if(relatedDealerCodes != null && !relatedDealerCodes.isEmpty()){
                        dealerCodes.addAll(relatedDealerCodes);
                    }
                }
            }
            if(! returnMap.isEmpty()){
                List<Dealer_Preference_Profile__c> dealerPreferenceProfiles = [
                    SELECT Id, CVA_Renewal_Participant__c, Dealer__r.Id, Dealer__r.Dealer_Code_del__c FROM Dealer_Preference_Profile__c 
                    WHERE Dealer__r.Dealer_Code_del__c IN :dealerCodes AND Dealer__r.SOURCE__c = :CFSC_SOURCE_DATABASE WITH SYSTEM_MODE
                ];
                for(Dealer_Preference_Profile__c dp : dealerPreferenceProfiles){
                    for(Id dealerId : dealerCodeMap.keySet()){
                        if(dealerCodeMap.get(dealerId) == dp.Dealer__r.Dealer_Code_del__c){
                            returnMap.put(dealerId, dp.CVA_Renewal_Participant__c);
                            dealerIdSet.remove(dealerId);
                        }
                    }
                }
                if(! dealerIdSet.isEmpty()){
                    for(Id dealerId : dealerIdSet){
                        String dealerCode = dealerCodeMap.get(dealerId);
                        if(dealerCode != null){
                            Set<String> relatedDealerCodes = relatedDealerCodeMap.get(dealerCode);
                            if(relatedDealerCodes != null && !relatedDealerCodes.isEmpty()){
                            	Boolean hasDC = false;
                                for(String dc : relatedDealerCodes){
                                    for(Dealer_Preference_Profile__c dp : dealerPreferenceProfiles){
                                        if(dc == dp.Dealer__r.Dealer_Code_del__c){
                                            returnMap.put(dealerId, dp.CVA_Renewal_Participant__c);
                                            hasDC = true;
                                            break;
                                        }
                					}
                                    if(hasDC){
                                        break;
                                    }
                                }
                            }
                        }
                    }
                }
            }
            return returnMap;
        }
    }
}