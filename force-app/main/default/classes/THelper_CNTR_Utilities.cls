/*
    Class added during Contract trigger modernization. 
    Is used as a util for the new classes.
    Replaces methods orignially stored in the contract handler. 
    -Thomas McCoy
*/

public inherited sharing class THelper_CNTR_Utilities {
    public static RecordType getCVARecordTypeId(){
        return UtilityCRMService.getRecordTypeBySobjAndDevName(
            'Contract_c__c',
            'Aftermarket_Contract_Record_Type'
        );
    }
    // Takes a list of contracts  
    public static List<Contract_c__c> ignoreNewCvaContracts(List<Contract_c__c> contracts) {
        RecordType cvaRecordType = getCVARecordTypeId();
        ID cvaRecordTypeId = cvaRecordType == null ? null : cvaRecordType.ID;
        List<Contract_c__c> filtered = new List<Contract_c__c>();
        for (Contract_c__c contract : contracts) {
            if (contract.RecordTypeId == cvaRecordTypeId) {
                continue;
            }
            filtered.add(contract);
        }
        return filtered;
    }
    // Takes a map of contracts 
    public static Map<ID, Contract_c__c> ignoreOldCvaContracts(Map<ID, Contract_c__c> contracts) {
        RecordType cvaRecordType = getCVARecordTypeId();
        ID cvaRecordTypeId = cvaRecordType == null ? null : cvaRecordType.ID;
        Map<ID, Contract_c__c> filtered = new Map<ID, Contract_c__c>();
        for (ID contractId : contracts.keySet()) {
            Contract_c__c contract = contracts.get(contractId);
            if (contract.RecordTypeId == cvaRecordTypeId) {
                continue;
            }
            filtered.put(contractId, contract);
        }
        return filtered;
    }
}