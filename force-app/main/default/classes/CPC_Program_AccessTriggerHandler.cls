public with sharing class CPC_Program_AccessTriggerHandler {
    public static void beforeInsertHandler(List<CPC_Program_Access__c> newTriggerList) {
        System.debug('Before Insert Handler');
        //Check for duplicates before record is created
        List<Id> accountIds = new List<Id>();
        set<string> AccuserIds = new set<string>();
        map<string,CPC_Program_Access__c> mapIdVsAccuserIds = new map<string,CPC_Program_Access__c>();
        map<id, CPC_Program_Access__c> mapAccIdBaseRecord = new  map<id, CPC_Program_Access__c>();
        set<string> duplicates = new set<string>();
        for(CPC_Program_Access__c baseRecord : newTriggerList){
            Id AccId = baseRecord.Program__c;
            Id UId = baseRecord.User__c;
            String AccUId = String.valueOf(baseRecord.Program__c) + baseRecord.User__c;
            accountIds.add(baseRecord.Program__c);
            AccuserIds.add(AccUId);
            mapIdVsAccuserIds.put(AccUId,baseRecord);
            mapAccIdBaseRecord.put(baseRecord.Program__c, baseRecord);
        }
        //CPC Check Edit Access on Account
        List<Id> accIdsEditAccess = new List<Id>();
        System.debug('Account Ids: ' + accountIds);
        try{
            for(Account accAccess : [Select Id, UserRecordAccess.hasEditAccess  from Account where Id IN :accountIds]){
                if(accAccess.UserRecordAccess.hasEditAccess == false){
                    mapAccIdBaseRecord.get(accAccess.Id).addError(System.label.CPC_ProgramAccessAccError);
                }
            }
        }Catch(Exception e){
            System.debug('Query error: '+ e.getMessage());
        }

        //CPC Check duplicate record
        for(CPC_Program_Access__c potentialRecord : [Select Id, User__c, Program__c from CPC_Program_Access__c where Program__c IN : accountIds WITH SECURITY_ENFORCED]){
            //loop through potential match
            if(mapIdVsAccuserIds.containsKey(string.valueOf(potentialRecord.Program__c)+potentialRecord.User__c)){
                System.debug('--Duplicate Found--');
                mapIdVsAccuserIds.get(string.valueOf(potentialRecord.Program__c)+potentialRecord.User__c).addError(System.label.CPC_ProgramAccessDupError);
            }
        }
    }

    public static void afterInsertHandler(List<CPC_Program_Access__c> newTriggerList, Map<id, CPC_Program_Access__c> newTriggerMap) {
        System.debug('After Insert Handler');
        //Handle Account Contact Relationship Creation
        Map<Id, Id>  accountContactMap = generateAccountContactMap(newTriggerList);
        if(!accountContactMap.isEmpty()){
            recordsToCreate(accountContactMap);
        }
        //Handle Junction Object Record Sharing for Portal Users
        //Map<id, CPC_Program_Access__c> recordsToShare = grabRecordsToShare(newTriggerList);
        if(!newTriggerMap.isEmpty()){
            createShareRecords(newTriggerMap);
        }
    }
    public static void beforeUpdateHandler(List<CPC_Program_Access__c> newTriggerList, List<CPC_Program_Access__c> oldTriggerList, Map<id, CPC_Program_Access__c> oldTriggerMap, Map<id, CPC_Program_Access__c> newTriggerMap) {
        //Deleting Old Relationship Records
        Map<Id, Id>  oldAccountContactMap = generateAccountContactMap(oldTriggerList);
        if(!oldAccountContactMap.isEmpty()){
            recordsToDelete(oldAccountContactMap);
        }

        //Generating new Relationship Records + Handle Apex Share Records if User has been changed
        Map<Id, Id>  newAccountContactMap = generateAccountContactMap(newTriggerList);
        if(!newAccountContactMap.isEmpty()){
            recordsToCreate(newAccountContactMap);
        }

        //Check if user has been updated
        Map<Id, CPC_Program_Access__c> updatedNewRecords = new Map<Id, CPC_Program_Access__c>();
        Map<Id, CPC_Program_Access__c> updatedOldRecords = new Map<Id, CPC_Program_Access__c>();
        String newUser = '';
        String oldUser = '';
        for(CPC_Program_Access__c obj : newTriggerList){
            newUser = obj.User__c;
            oldUser = oldTriggerMap.get(obj.id).User__c;

            if(newUser != null && newUser != '' && newUser != oldUser){
                updatedNewRecords.put(obj.id, obj);
                updatedOldRecords.put(obj.id, oldTriggerMap.get(obj.id));
            }
        }

        //If User has been changed -> Check for portal users, create new sharing records + Delete Old ones
        //Map<id, CPC_Program_Access__c> recordsToShare = grabRecordsToShare(updatedNewRecords);
        //Map<id, CPC_Program_Access__c> recordsToRemoveShare = grabRecordsToShare(updatedOldRecords);
        if(!updatedOldRecords.isEmpty()){
            deleteShareRecords(updatedOldRecords);
        }
        if(!updatedNewRecords.isEmpty()){
            createShareRecords(updatedNewRecords);
        }
    }
    public static void beforeDeleteHandler(List<CPC_Program_Access__c> newTriggerList, Map<id, CPC_Program_Access__c> oldTriggerMap) {
        System.debug('Before Delete Handler');
        //Handle Account Contact Relationship Deletion
        Map<Id, Id>  accountContactMap = generateAccountContactMap(newTriggerList);
        if(!accountContactMap.isEmpty()){
            recordsToDelete(accountContactMap);
        }
        //Handle Junction Object Record Sharing for Portal Users
        //Map<id, CPC_Program_Access__c> recordsToRemoveShare = grabRecordsToShare(newTriggerList);
        
        if(!oldTriggerMap.isEmpty()){
            deleteShareRecords(oldTriggerMap);
        }
    }

    public static Map<Id, Id> generateAccountContactMap(List<CPC_Program_Access__c> newTriggerList){
        List<Id> userRecords = new List<Id>();
        Map<id, CPC_Program_Access__c>  userMap = new Map<id, CPC_Program_Access__c> ();

        Map<Id, Id>  accountContactMap = new Map<id, Id> ();
        for(CPC_Program_Access__c accessRecord : newTriggerList){
            userRecords.add(accessRecord.user__c);
            userMap.put(accessRecord.user__c, accessRecord);
        }
        System.debug('User Records: ' + userRecords);
        List<User> partnerUserRecords = new List<User>([Select Id,Profile.UserLicense.Name, ContactId, Contact.Account.id from User Where Id IN :userRecords AND Profile.UserLicense.Name='Partner Community']);
        System.debug('Partner Users from initial List: ' + partnerUserRecords);

        //Parter User Portion
        if(!partnerUserRecords.isEmpty()){
            for(User userKey : partnerUserRecords){
                accountContactMap.put(userMap.get(userKey.Id).Program__c, userKey.ContactId);
            }
        }

        return accountContactMap;
    }

    public static void recordsToCreate(Map<Id, Id>  accountContactMap){
        System.debug('================');
        System.debug(accountContactMap);
        System.debug('================');
        List<AccountContactRelation> relationships = new List<AccountContactRelation>();

        for(Id AccountId : accountContactMap.keySet()){
            AccountContactRelation relation = new AccountContactRelation(
                AccountId = AccountId,
                ContactId = accountContactMap.get(AccountId),
                IsActive = true,
                StartDate = system.today()
            );
            relationships.add(relation);
        }
        try{
            if(!relationships.isEmpty()){
                insert relationships;
            }
        } catch(Exception e) {
            System.debug('DML error: '+ e.getMessage());
        }
    }

    public static void recordsToDelete(Map<Id, Id>  accountContactMap){
        System.debug('================');
        System.debug(accountContactMap);
        System.debug('================');
        List<AccountContactRelation> fullRelationships = new List<AccountContactRelation>([Select Id, ContactId, AccountId from AccountContactRelation Where AccountId IN : accountContactMap.keySet() WITH SECURITY_ENFORCED]);
        List<AccountContactRelation> deleteRelationships = new List<AccountContactRelation>();
        for(AccountContactRelation relation : fullRelationships){
            if(relation.ContactId == accountContactMap.get(relation.AccountId)){
                deleteRelationships.add(relation);
            }
        }
        try{
            if(!deleteRelationships.isEmpty()){
                delete deleteRelationships;
            }
        } catch(Exception e) {
            System.debug('DML error: '+ e.getMessage());
        }
    }
    //Grab a list of records which contain a portal user in the lookup relationship for User__c
    /*
    public static Map<id, CPC_Program_Access__c> grabRecordsToShare(List<CPC_Program_Access__c> fullRecords){
        List<Id> userRecords = new List<Id>();
        Map<id, CPC_Program_Access__c>  userMap = new Map<id, CPC_Program_Access__c> ();
        Map<id, CPC_Program_Access__c> recordsToUpdate = new Map<id, CPC_Program_Access__c>();

        Map<Id, Id>  accountContactMap = new Map<id, Id> ();
        for(CPC_Program_Access__c accessRecord : fullRecords){
            userRecords.add(accessRecord.user__c);
            userMap.put(accessRecord.user__c, accessRecord);
        }
        System.debug('User Records: ' + userRecords);
        //Updated to share with all Internal Users as well rather than just Partner Users
        //List<User> partnerUserRecords = new List<User>([Select Id,Profile.UserLicense.Name, ContactId, Contact.Account.id from User Where Id IN :userRecords AND Profile.UserLicense.Name='Partner Community']);
        List<User> partnerUserRecords = new List<User>([Select Id,Profile.UserLicense.Name, ContactId, Contact.Account.id from User Where Id IN :userRecords]);

        for(User partnerUser : partnerUserRecords){
            recordsToUpdate.put(userMap.get(partnerUser.Id).Id,userMap.get(partnerUser.Id));
        }
        System.debug('Records with Portal Users: ' + recordsToUpdate);
        return recordsToUpdate;
    }
    */
    //After insert share the junction object records to Portal Users only
    public static void createShareRecords(Map<id, CPC_Program_Access__c> recordsToShare){
        List<CPC_Program_Access__Share> shareRecords = new List<CPC_Program_Access__Share>();
        for(CPC_Program_Access__c baseRecord : recordsToShare.values()){
            CPC_Program_Access__Share newSharing = new CPC_Program_Access__Share(
                UserOrGroupId = baseRecord.User__c,
                AccessLevel = 'Read',
                ParentId = baseRecord.Id
            );
            shareRecords.add(newSharing);
        }
        try{
            System.debug('Sharing Records: ' + shareRecords);
            if(!shareRecords.isEmpty()){
                insert shareRecords;
            }
        } catch(Exception e) {
            System.debug('DML error: '+ e.getMessage());
        }
    }
    
    public static void deleteShareRecords(Map<id, CPC_Program_Access__c> recordsToRemoveShare){
        //update input to map and remove loop below for recordsToRemoveShare (210)
        List<CPC_Program_Access__Share> shareRecordsToRemove = new List<CPC_Program_Access__Share>();
        List<Id> recordIds = new List<Id>(recordsToRemoveShare.keySet());
        Map<Id, CPC_Program_Access__c>  userRecordMap = recordsToRemoveShare;
        List<CPC_Program_Access__Share> shareRecords = new List<CPC_Program_Access__Share>([Select Id, ParentId, UserOrGroupId from CPC_Program_Access__Share where ParentId IN :recordIds WITH SECURITY_ENFORCED]);

        for(CPC_Program_Access__Share shareRecord : shareRecords){
            if(shareRecord.UserOrGroupId == userRecordMap.get(shareRecord.ParentId).User__c){
                shareRecordsToRemove.add(shareRecord);
            }
        }
        try{
            System.debug('Removing Sharing to records: ' + shareRecordsToRemove);
            if(!shareRecordsToRemove.isEmpty()){
                delete shareRecordsToRemove;
            }
        } catch(Exception e) {
            System.debug('DML error: '+ e.getMessage());
        }
    }
}