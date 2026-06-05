public with sharing class UpdateCustomerSinceDateOnAccount {
    
    @InvocableMethod
    public static void updateContract(List<ID> contractIds) {        
        Map<Id, Account> accountUpdateMap = new Map<Id, Account>();
        List<Contract_c__c> contractList = [Select Id,Commencement_Date__c,Account__r.Customer_Since__c,Account__r.ID from Contract_c__c where id in :contractIds WITH USER_MODE];
        for(Contract_c__c contract: contractList){
            Date custsince = contract.Account__r.Customer_Since__c;
            Date commenceDt  = contract.Commencement_Date__c;
            if(custsince == null || (commenceDt != null &&  custsince  > commenceDt)){
                Account acc = accountUpdateMap.get(contract.Account__r.id);
                if (acc!=null) {
                    if(acc.Customer_Since__c  > commenceDt ) {
                        acc.Customer_Since__c  = commenceDt ;
                        accountUpdateMap.put(contract.Account__r.id,acc);
                    }
                }
                else {                    
                    contract.Account__r.Customer_Since__c = commenceDt  ;
                    accountUpdateMap.put(contract.Account__r.id,contract.Account__r);
                }
            }
        }        
        if(accountUpdateMap.size()>0) {
            update as user accountUpdateMap.Values();
        }
    }    
}