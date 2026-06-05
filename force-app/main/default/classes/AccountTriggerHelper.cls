Public class AccountTriggerHelper{

    public static void afterInsert(List<Account> accList){
         
        ID recId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Aftermarket Prospect Account Type').getRecordTypeId();
        ID rec1Id = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Aftermarket Customer Account Type').getRecordTypeId();
     
        Set<Id> accOwnerIds = new Set<Id>();        
        Set<Id> accountIds = new Set<Id>();
        Set<Id> contactIds = new Set<Id>();
         
        for(Account acc: accList){
            if(acc.RecordtypeId == recId || acc.RecordtypeId == rec1Id){ 
                accOwnerIds.add(acc.OwnerId);
            }
        }
        
       for(User usr: [select id,Name,ContactId,contact.AccountId from User where id IN :accOwnerIds]){
           accountIds.add(usr.contact.AccountId);    
       }
       
       for(Contact con: [Select id from contact where AccountId IN :accountIds]){
           contactIds.add(con.Id);
       }
       
       List<User> userToShare = [select id,isActive from User where contactId IN :contactIds and contactId != null];
       list<AccountShare> acctSharesToCreate = new list<AccountShare>(); 
       
       for(Account acc: accList){
            for(User usr :userToShare){
                 if((acc.RecordtypeId == recId || acc.RecordtypeId == rec1Id) && acc.OwnerId != usr.id && usr.IsActive == true){                      
       
                    AccountShare accountShare = new AccountShare();
                    accountShare.AccountId = acc.id;
                    accountShare.AccountAccessLevel = 'Read';
                    accountShare.OpportunityAccessLevel = 'Read'; 
                    accountShare.UserOrGroupId = usr.id;
                    acctSharesToCreate.add(accountShare);
                }
            }
        }
        if(!acctSharesToCreate.isEmpty()){
            insert acctSharesToCreate;
        }
        
    }
    
    //When a prospect is converted to COmmerical account, we will need to uncheck the CommunityUserValidation__c value on the contact
    //
    public static void afterUpdate(Map<Id,Account> mapNewlist,Map<Id,Account> mapOldlist){
     	// ID recId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Commercial Account Type').getRecordTypeId();  
     	// getRecordTypeInfosByName is a bad practice and throwing error, so converted to getRecordTypeInfosByDeveloperName
        Id recId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Commercial_Account_Type').getRecordTypeId();
   		// Need to uncheck the checkbox on account
        set<ID> CommericalrecordTypeChanged = new set<Id>();
        for(account acc:mapNewlist.Values()){
            if((acc.RecordtypeId != mapOldlist.get(acc.Id).RecordtypeId) && acc.RecordtypeId == recId){
                CommericalrecordTypeChanged.add(acc.Id);
            }
        }
        Map<Id,contact> contactsToUpdate = new map<Id,Contact>();
        for(AccountContactRelation Acccon:[select Id,Contact.CommunityUserValidation__c,contactId from AccountContactRelation  where AccountId IN:CommericalrecordTypeChanged and Contact.CommunityUserValidation__c = true ]){
            if(!contactsToUpdate.containsKey(Acccon.contactId)){
                contact conupdate = new contact();
                conupdate.Id = Acccon.contactId;
                conupdate.CommunityUserValidation__c = false;
                contactsToUpdate.put(conupdate.Id,conupdate);
            }
        }
        list<Contact> lstCon = new list<Contact>(contactsToUpdate.values() );
       update lstCon;
            
    }
}