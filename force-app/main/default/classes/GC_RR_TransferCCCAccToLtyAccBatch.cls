public with sharing class GC_RR_TransferCCCAccToLtyAccBatch implements Database.Batchable<sObject>,Schedulable {
    public Database.QueryLocator start(Database.BatchableContext BC){
        String query ='SELECT Id,Name,RR_CCID__c, SOURCE__c, '+
                      'Cat_Credit_Account_ID__c, Cat_Credit_Account_ID__r.RR_CCID__c, Cat_Credit_Account_ID__r.SOURCE__c '+
                      'FROM Account WHERE Cat_Credit_Account_ID__c <> null ' +
                      'AND RecordType.DeveloperName=\'Virtual_Account_Type\' AND Cat_Credit_Account_ID__r.RR_CCID__c <> null order by Cat_Credit_Account_ID__c';
        			  
        return Database.getQueryLocator(query);
    }
    
    public void execute(Database.BatchableContext BC, List<Account> virtualAccounts){
        Set<String> ccidSet = new Set<String>();
        Set<String> accIds = new Set<String>();
        Set<String> sources = new Set<String>();
        
        for(Account virtualAcc : virtualAccounts){
            ccidSet.add(virtualAcc.Cat_Credit_Account_ID__r.RR_CCID__c);
            accIds.add(virtualAcc.Cat_Credit_Account_ID__c);
            sources.add(virtualAcc.Cat_Credit_Account_ID__r.SOURCE__c.substring(0,2)+'_LTY');
        }
        Map<String,Boolean> sourceToEmailEnableMap = new Map<String,Boolean>();
        for(GC_RR_Countries_Config__mdt mtd : [SELECT Id,Loyalty_Source_Value__c, Enable_Email_consolodation_match__c FROM GC_RR_Countries_Config__mdt WITH USER_MODE]){
            sourceToEmailEnableMap.put(mtd.Loyalty_Source_Value__c,mtd.Enable_Email_consolodation_match__c);   
        }
       
        Boolean isEnableMatchingLogic = false;
        
        Map<String,Account>  ccidToLTYAccMap = new Map<String,Account>();
        List<Account> ltyAccounts =[SELECT Id,RR_CCID__c,SOURCE__c,RR_Loyalty_Account_Status__c FROM Account 
                                    WHERE RR_CCID__c IN :ccidSet AND RecordType.DeveloperName ='Loyalty_Account_Type' AND RR_Loyalty_Account_Status__c = 'Active' WITH USER_MODE];
        for(Account ltyAcc: ltyAccounts){
            ccidToLTYAccMap.put(ltyAcc.RR_CCID__c,ltyAcc);
            accIds.add(ltyAcc.Id);
        }
        Map<String,Set<String>> ccidEmailMapLty = new Map<String,Set<String>>();
        Map<String,Set<String>> ccidEmailMapvirtual = new Map<String,Set<String>>();
        for(AccountContactRelation acr:[SELECT Id,Contact.Email,AccountId,Account.RecordType.DeveloperName,Account.RR_CCID__c, ContactId 
                                        FROM AccountContactRelation WHERE AccountId IN:accIds AND IsActive =True WITH USER_MODE]){
                                            
                                            if(acr.Account.RecordType.DeveloperName =='Loyalty_Account_Type'){
                                                if(!ccidEmailMapLty.containsKey(acr.Account.RR_CCID__c)){
                                                    ccidEmailMapLty.put(acr.Account.RR_CCID__c,new Set<String>());
                                                }
                                                ccidEmailMapLty.get(acr.Account.RR_CCID__c).add(acr.Contact.Email);
                                            }if(acr.Account.RecordType.DeveloperName == 'Prepaid_Credit_Account_Type'){
                                                if(!ccidEmailMapvirtual.containsKey(acr.Account.RR_CCID__c)){
                                                    ccidEmailMapvirtual.put(acr.Account.RR_CCID__c,new Set<String>());
                                                }
                                                ccidEmailMapvirtual.get(acr.Account.RR_CCID__c).add(acr.Contact.Email);
                                            }
        }
            
        List<Account> accountToUpdates = new List<Account>();
        Set<Id> removedCCCAccountIds  = new Set<Id>();
        Map<String,Set<Id>> ccidToShareltyAccountIdsMap = new Map<String,Set<Id>>();
        Map<String,Set<Id>> ccidToRemovedCCCAccountIds = new Map<String,Set<Id>>();
        Map<String,String> cccAccIdToltyAccIdMap = new Map<String,String>();
        
        for(Account virtualacc:virtualAccounts){
            String cccAccountCCID =virtualacc.Cat_Credit_Account_ID__r.RR_CCID__c;
            if(ccidToLTYAccMap.containsKey(cccAccountCCID)){
                Account ltyAcc = ccidToLTYAccMap.get(cccAccountCCID);
                

                isEnableMatchingLogic = sourceToEmailEnableMap.containsKey(virtualacc.Cat_Credit_Account_ID__r.SOURCE__c.substring(0,2)+'_LTY') ?  
                                        sourceToEmailEnableMap.get(virtualacc.Cat_Credit_Account_ID__r.SOURCE__c.substring(0,2)+'_LTY') : false;
                
                if(ltyAcc.SOURCE__c.substring(0,2).toLowerCase() == virtualacc.Cat_Credit_Account_ID__r.SOURCE__c.substring(0,2).toLowerCase()){
                    if(!isEnableMatchingLogic || (isEnableMatchingLogic && checkForEmailMatching(cccAccountCCID,ccidEmailMapLty,ccidEmailMapvirtual))){
                        cccAccIdToltyAccIdMap.put(virtualacc.Cat_Credit_Account_ID__c,ltyAcc.Id);
                        Account acc= new Account(Id= virtualacc.Id);
                        acc.RR_Loyalty_Account_ID__c = ltyAcc.Id;
                        acc.Cat_Credit_Account_ID__c = null;
                        accountToUpdates.add(acc);
                    }
                }
            }
        }
        
        handleSharingForRecords(cccAccIdToltyAccIdMap);
        update accountToUpdates;
    }
    
    public Boolean  checkForEmailMatching(String ccId, Map<String,Set<String>> ccidEmailMapLty,Map<String,Set<String>> ccidEmailMapvirtual){
        Boolean isMatch = false;
        if(!ccidEmailMapLty.containsKey(ccId) || !ccidEmailMapvirtual.containsKey(ccId)){
            return isMatch;
        }
        Set<String> ltyAccConsEmails = ccidEmailMapLty.get(ccId);
        for(String virtualAccConEmail : ccidEmailMapvirtual.get(ccid)){
            if(ltyAccConsEmails.contains(virtualAccConEmail)){
                isMatch = true;
            }
        }
        return isMatch;
    }
    
    public void handleSharingForRecords(Map<String,String>cccAccIdToltyAccIdMap){
        List<AccountShare> accshareList=[SELECT Id,AccountId,Account.RR_CCID__c,UserOrGroupId,UserOrGroup.Type,AccountAccessLevel,CaseAccessLevel,OpportunityAccessLevel from AccountShare where UserOrGroup.Type ='User' AND AccountId IN :cccAccIdToltyAccIdMap.KeySet() WITH USER_MODE];
        Set<Id> usrids= new Set<Id>();
        for(AccountShare accShare:accshareList){
            usrids.add(accShare.UserOrGroupId);
        }
         Set<String> keyForSharedLoyaltyAcc= new Set<String>();
       
       	for(AccountContactRelation acr : [SELECT Id,Contact.Email,AccountId,Account.RecordType.DeveloperName,Account.RR_CCID__c, ContactId 
                                          FROM AccountContactRelation WHERE AccountId IN:cccAccIdToltyAccIdMap.values() AND IsActive =True WITH USER_MODE]){
                                          keyForSharedLoyaltyAcc.add(acr.ContactId+''+acr.AccountId);
                                          }
        
        Map<Id,User> userMap = new Map<Id,User>([SELECT ID,ContactId FROM User WHERE Id IN :usrids AND ContactId <> null WITH USER_MODE]);
        List<AccountContactRelation> acrList = new List<AccountContactRelation>();
       
        for(AccountShare accShare:accshareList){
            if(userMap.containsKey(accShare.UserOrGroupId)){
                String contactId =userMap.get(accShare.UserOrGroupId).ContactId;
                String accountId =cccAccIdToltyAccIdMap.get(accShare.AccountId);
                if(keyForSharedLoyaltyAcc.contains(contactId+accountId)){
                    continue;
                }
                AccountContactRelation acr = new AccountContactRelation();
                acr.AccountId = accountId;
                acr.ContactId = contactId;
                acrList.add(acr);
            }
        }
        insert acrList;
    }
    
    public void finish(Database.BatchableContext BC){
        
    }
    
    
    public void execute(SchedulableContext ctx){
        GC_RR_TransferCCCAccToLtyAccBatch batch = new GC_RR_TransferCCCAccToLtyAccBatch();
        database.executeBatch(batch);
    }
    
}