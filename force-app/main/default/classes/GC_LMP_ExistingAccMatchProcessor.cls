/*
<!--
- @author : CAT FI Perficient
- @File Name : GC_LMP_ExistingAccMatchProcessor.cls
- @date : 25 MAR 2026
- @Last Modified By :  
- @Last Modified On :
- @Modification Log :
-
- @description
- An Apex Class to Match and Identify the existing Cat Credits/CVR Account based on CCID & Business Entity ID.
- @log
- =======================================================================================
- Date            Developer                            Description
- =======================================================================================
- 25 MAR 2026     CAT FI Perficient (Sakshi Sayre)     Initial Creation
-->
*/
public with sharing class GC_LMP_ExistingAccMatchProcessor {
    private static final string LOYALTY_ACC_RT_DEV_NAME = 'Loyalty_Account_Type';

    /**
     * Bulkified method to perform CCID/BusinessEntity matching
     * @param inputMap Map<String, AccountRequest> contains Key - OrderId, AccountRequest(Wrapper) - CCID and Business Entity Id
     * @return Map<String, Account> mapping OrderId to matched Account
     */
    public static Map<String, Account> getMatchingAccounts(Map<String, AccountRequest> inputMap) {
        Map<String, Account> results = new Map<String, Account>();
        
        if(inputMap == null || inputMap.isEmpty()) {
            return results;
        }
        
        // Collect CCIDs and Business Entity Ids for bulk query
        Set<String> ccidSet = new Set<String>();
        Set<String> businessEntitySet = new Set<String>();
        
        for (AccountRequest req : inputMap.values()) {
            if (String.isNotBlank(req.ccid)) {
                ccidSet.add(req.ccid);
            } else if (String.isNotBlank(req.businessEntityId)) {
                businessEntitySet.add(req.businessEntityId);
            } 
        }

        // Build lookup maps
        Map<String, Account> ccidToAccountMap = new Map<String, Account>();
        Map<String, Account> businessEntityToAccountMap = new Map<String, Account>();

        //Separate Query for CCID matches
        Map<String, Account> ccidLookup = new Map<String, Account>();
        if (!ccidSet.isEmpty()) {
            for (Account acc : [SELECT Id, RR_CCID__c, Rewards_Enrollment__c 
                                FROM Account 
                                WHERE RecordType.DeveloperName = :LOYALTY_ACC_RT_DEV_NAME
                                AND RR_CCID__c IN :ccidSet WITH USER_MODE]) {
                ccidToAccountMap.put(acc.RR_CCID__c, acc);
            }
        }

        //Separate Query for Business Entity ID matches
        Map<String, Account> businessLookup = new Map<String, Account>();
        if (!businessEntitySet.isEmpty()) {
            for (Account acc : [SELECT Id, Business_Entity_ID__c, Rewards_Enrollment__c 
                                FROM Account 
                                WHERE RecordType.DeveloperName = :LOYALTY_ACC_RT_DEV_NAME
                                AND Business_Entity_ID__c IN :businessEntitySet WITH USER_MODE]) {
                businessEntityToAccountMap.put(acc.Business_Entity_ID__c, acc);
            }
        }
        
        //Map results back using the same String keys from the inputMap
        for (String key : inputMap.keySet()) {
            // Get AccountRequest - CCID and BE
            AccountRequest req = inputMap.get(key);

            if (String.isNotBlank(req.ccid) && ccidToAccountMap.containsKey(req.ccid)) {
                results.put(key, ccidToAccountMap.get(req.ccid));
            } else if (String.isBlank(req.ccid) && String.isNotBlank(req.businessEntityId) && businessEntityToAccountMap.containsKey(req.businessEntityId)) {
                results.put(key, businessEntityToAccountMap.get(req.businessEntityId));
            } else {
                results.put(key, null);
            }
        }
        return results;
    }

    public class AccountRequest {
        public String ccid;
        public String businessEntityId;
    }
}