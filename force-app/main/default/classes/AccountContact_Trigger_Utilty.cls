public without sharing class AccountContact_Trigger_Utilty {
    
    public static void AccountShare(list<AccountContactRelation> triggerNew){
        if(userinfo.getUserType() != 'Standard' ){
            return;
        }
        set<Id> setContactId = new set<Id>();
        for(AccountContactRelation accR : triggerNew){
            setContactId.add(accR.ContactId);
        }
        Map<Id,Id> mapConIdUid = new Map<Id,Id>();
        for(user usr: [select Id,contactId from user where isActive = true AND contactId =: setContactId]){
            if(usr.contactId != null){
                mapConIdUid.put(usr.contactId,usr.Id); 
            }
        }
        list<AccountShare> newLstAccountShare = new list<AccountShare>();
        if(!mapConIdUid.isEmpty()){
            for(AccountContactRelation accR : triggerNew){
                if(mapConIdUid.containsKey(accR.ContactId)){
                    AccountShare accS = new AccountShare();
                    accS.AccountId = accR.AccountId;
                    accS.AccountAccessLevel = 'Read';
                    accS.RowCause = 'Manual';
                    accS.UserOrGroupId = mapConIdUid.get(accR.ContactId);
                    accS.OpportunityAccessLevel = 'Read';
                    newLstAccountShare.add(accS);
                }
            }
        }
        
        if(!newLstAccountShare.isEmpty()){
            insert newLstAccountShare;
        }
    }
    public static void RevokeAccountShare(list<AccountContactRelation> triggerOld){
        if(userinfo.getUserType() != 'Standard' ){
            return;
        }
        
        set<Id> setAccountId = new set<Id>();
        Map<Id,AccountContactRelation> mapAccCon = new Map<Id,AccountContactRelation>();
        for(AccountContactRelation accR : triggerOld){
            setAccountId.add(accR.AccountId);
            mapAccCon.put(accR.ContactId,accR);
        }
        Map<Id,Id> mapConIdUid = new Map<Id,Id>();
        Map<String,String> mapUsrAcc = new Map<String,String>();
        for(user usr: [select Id,contactId from user where contactId =: mapAccCon.keySet()]){
            mapConIdUid.put(usr.contactId,usr.Id); 
            mapUsrAcc.put(usr.Id+''+mapAccCon.get(usr.contactId).AccountId, mapAccCon.get(usr.contactId).AccountId);
        }
        list<AccountShare> delAccShare = new list<AccountShare>();
        for(AccountShare accShare : [select Id,AccountId,UserOrGroupId from AccountShare where UserOrGroupId IN:mapConIdUid.values() and RowCause = 'Manual' and AccountId IN:setAccountId]){
            if(mapUsrAcc.containsKey(accShare.UserOrGroupId+''+accShare.AccountId)){
                delAccShare.add(accShare);
            }
        }
        if(!delAccShare.isEmpty()){
            delete delAccShare;
        }
    }
     public static void EnableOAMOnInsert(List<AccountContactRelation> triggerNew) {
        
        Set<Id> setContactId = new Set<Id>();
        for (AccountContactRelation acr : triggerNew) {
            setContactId.add(acr.ContactId);
        }
        
        Map<Id, Id> mapConIdUid = new Map<Id, Id>();
        for (User usr : [SELECT Id, ContactId FROM User WHERE IsActive = true AND ContactId IN :setContactId]) {
            if (usr.ContactId != null) {
                mapConIdUid.put(usr.ContactId, usr.Id);
            }
        }
        
        Set<Id> accIds = new Set<Id>();
        for (AccountContactRelation acr : triggerNew) {
            if (mapConIdUid.containsKey(acr.ContactId)) {
                accIds.add(acr.AccountId);
            }
        }
        
        if (accIds.isEmpty()){
            return;
        }
        
        List<Account> toUpdate = new List<Account>();
        for (Account acc : [SELECT Id, My_Account__c FROM Account 
                            WHERE Id IN :accIds AND My_Account__c = false WITH SECURITY_ENFORCED]) {
            acc.My_Account__c = true;                    
            toUpdate.add(acc);
        }
        if (!toUpdate.isEmpty()){
        SObjectAccessDecision secureToUpdate = Security.stripInaccessible(AccessType.UPDATABLE,toUpdate);
        update secureToUpdate.getRecords();
        }
    }
     public static void DisableOAMOnDelete(Set<Id> accountIds) {
        if (accountIds.isEmpty()) {
            return;
        }
        if (System.isBatch() || System.isFuture() || System.isQueueable()) {
            // Run synchronously if already in a background job
            ExecuteOAMUpdate(accountIds);
        } else {
            // Run in @future for standard UI/Trigger transactions
            CheckAndUpdateOAM(accountIds);
        }
    }
    
    @future
    private static void CheckAndUpdateOAM(Set<Id> accountIds) {
        ExecuteOAMUpdate(accountIds);
    }
    private static void ExecuteOAMUpdate(Set<Id> accountIds) {
        List<Account> qualAccounts = [SELECT Id, My_Account__c 
                                      FROM Account 
                                      WHERE Id IN :accountIds AND My_Account__c = true];
        
        if (qualAccounts.isEmpty()){
            return;
        }
        
        Set<Id> qualAccIds = new Set<Id>();
        for (Account a : qualAccounts){
            qualAccIds.add(a.Id);
        }
        // Query remaining active ACRs for these accounts
        Map<Id, Set<Id>> accToContacts = new Map<Id, Set<Id>>();
        Set<Id> remainingContactIds = new Set<Id>();
        for (AccountContactRelation acr : [SELECT AccountId, ContactId 
                                           FROM AccountContactRelation 
                                           WHERE AccountId IN :qualAccIds 
                                           AND IsActive = true WITH SECURITY_ENFORCED]) {
            if (!accToContacts.containsKey(acr.AccountId)) {
                accToContacts.put(acr.AccountId, new Set<Id>());
            }
            accToContacts.get(acr.AccountId).add(acr.ContactId);
            remainingContactIds.add(acr.ContactId);
        }
        Set<Id> otherContacts = new Set<Id>();
        for (User u : [SELECT ContactId FROM User WHERE IsActive = true AND ContactId IN :remainingContactIds]) {
            if (u.ContactId != null) {
                otherContacts.add(u.ContactId);
            }
        }
        List<Account> accountsToUpdate = new List<Account>();
        for (Account a : qualAccounts) {
            Set<Id> contacts = accToContacts.get(a.Id);
            if (contacts == null) {
                contacts = new Set<Id>();
            }
            
            Boolean otherActiveUser = false;
            for (Id conId : contacts) {
                if (otherContacts.contains(conId)) {
                    otherActiveUser = true;
                    break;
                }
            }
            if (!otherActiveUser) {
                a.My_Account__c = false;
                System.debug('oam set to false: '+a.Id); 
                accountsToUpdate.add(a);
            }
        } 
        if (!accountsToUpdate.isEmpty()) {
        SObjectAccessDecision secureToUpdate = Security.stripInaccessible(AccessType.UPDATABLE,accountsToUpdate);
        update secureToUpdate.getRecords();
        }
    }
}