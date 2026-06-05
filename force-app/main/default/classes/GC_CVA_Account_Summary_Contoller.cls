public with sharing class GC_CVA_Account_Summary_Contoller {
    @AuraEnabled
    public static List<accountWrap> getAccountDetails(){
        List<accountWrap> wraplist = new List<accountWrap>();
        try{
            GC_CVA_AssetSharing.createCvaAssetShares();
            String recordTypeName = GC_CVA_Utilities.getSetting('Record Type', 'Contract', null);
            List<Contract_c__c> AllContracts = [
                SELECT Id, Account__c, Account__r.Name
                FROM Contract_c__c
                WHERE RecordType.DeveloperName = :recordTypeName
                WITH USER_MODE
            ];
            Map<Id, accountWrap> wrapMap = new Map<Id, accountWrap>();
            for(Contract_c__c con : AllContracts){
                accountWrap wrap = new accountWrap();
                wrap.accountname = con.Account__r.Name;
                wrap.accountid = con.Account__c;
                wrapMap.put(con.Account__c, wrap);
            }
            
            wraplist = wrapMap.values();
            wraplist.sort();
        } catch(Exception e) {
            System.debug(e.getMessage());
            throw new AuraHandledException(e.getMessage());
        }
        return wraplist;   
    }
        
    public class accountWrap implements Comparable{
        @AuraEnabled
        public String accountname;
        @AuraEnabled
        public String accountid;
        
        public Integer compareTo(Object compareTo) {
            accountWrap compareToDetail = (accountWrap)compareTo;
            Integer returnValue = 0;
            if(accountname > compareToDetail.accountname){
                returnValue = 1;
            } else if(accountname < compareToDetail.accountname){
                returnValue = -1;
            }
            
            
            return returnValue;     
        }
    }
}