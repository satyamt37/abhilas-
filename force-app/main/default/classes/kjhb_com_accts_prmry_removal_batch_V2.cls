global class kjhb_com_accts_prmry_removal_batch_V2 implements 
Database.Batchable<sObject>, Database.Stateful {
    Set<String> userset = new Set<String>();
    string searchVar = 'TSYS';
    // instance member to retain state across transactions
    global Integer recordsProcessed = 0;
    global integer maxcount = 0;
    global List<Contact> Updatedconts = new List<Contact>();
    global string error = '';
    global Database.QueryLocator start(Database.BatchableContext bc) {
        return Database.getQueryLocator(
            'SELECT id, contact.accountId, contact.account.SOURCE__c, ContactId from user where ContactId !=null and contact.account.SOURCE__c like \'%' + searchVar + '%\'' 
        );
    }
    global void execute(Database.BatchableContext bc, List<User> scope){
        
        
        system.debug('kjhb size of UsersWithComAcct SCOPE SIZE list: '+ scope.size()); 
        List<ID> ecustomer_with_ComAccounts_userIds = new List<ID>(); 
        for (user userIdCAcct: scope )    
        {
            ecustomer_with_ComAccounts_userIds.add(userIdCAcct.id);
            recordsProcessed = recordsProcessed + 1;
        }
        
        List<Contract_c__Share> accountID = new List<Contract_c__Share>();
        
        accountID = [SELECT Parent.Account__c, UserOrGroupId
                     from Contract_c__Share 
                     where (UserOrGroupId IN :ecustomer_with_ComAccounts_userIds)];
        
        system.debug('kjhb size of accountID LL list: '+ accountID.size());
        set<ID> uniqueUserIDs = new set<ID>(); 
        map<ID, ID> mapkeyUserID_ValueAccountLL = new map<ID, ID>();  
        integer q;
        integer qq;
        integer qqq;
        integer qqqq;
        integer qqqqQ;
        integer qqqqQq;
        integer qqqqQqa;
        integer qqqqQqaa;
        integer qqqqQqssssss;
        for (Contract_c__Share overlap: accountID )    
        {
            ID accountNeededforSwapID = overlap.Parent.Account__c;
            ID useroverlapid = overlap.UserOrGroupId;
            uniqueUserIDs.add(useroverlapid);
            if (!mapkeyUserID_ValueAccountLL.containsKey(useroverlapid) )
            {
                mapkeyUserID_ValueAccountLL.put(useroverlapid,accountNeededforSwapID);
            }
            
        }
        system.debug('kjhb UNIQUE userID should have both CAcct and LL count where cacct is primary on contact'+ uniqueUserIDs.size()); 
        system.debug('kjhb Mapp size '+ mapkeyUserID_ValueAccountLL.size());
        List<Contact> ContactsToUpdate = new List<Contact>();
        
        for (user UserWithComacct: scope )    
        {
            if (mapkeyUserID_ValueAccountLL.containsKey(UserWithComacct.id) )
            {
                //If (maxcount < 5 )
                //{
                Contact ct = new Contact();
                ct.Id = UserWithComacct.ContactId;
                ct.AccountId = mapkeyUserID_ValueAccountLL.get(UserWithComacct.id);//kjhb new account being added replacing ca with LL
                ContactsToUpdate.add(ct);       
                system.debug('kjhb contact; oldaccount(commerical);  newaccount(LL): '+ ct.Id +' '+UserWithComacct.contact.accountId + ' '+ ct.AccountId);  
                maxcount = maxcount + 1;
                //}
            }
        }
        system.debug('kjhb Contact to update size '+ ContactsToUpdate.size());    
        
        try
        {
            //kjhb(commenting out Update) 
            update ContactsToUpdate;//kjhb changes things
            system.debug('kjhb JUSTED TRIED updateded number of contacts: '+ ContactsToUpdate.size());
        }
        catch (DMLException e)
        {
            
            system.debug('kjhb error message: '+ e.getMessage());
            error = error +';   '+ e.getMessage();
        }
        
        
        
    }    
    
    global void finish(Database.BatchableContext bc){
        System.debug(recordsProcessed + ' records processed. KJHB!');
        
        
        Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
		
        String[] toAddresses = new String[] {'keinon.brooks@cat.com','Smaran.Molugu@cat.com','Rajesh.Meda@cat.com','Matt.Crow@cat.com'};
		//String[] ccAddresses = new String[] {'Rajesh.Meda@cat.com'};
        
        mail.setToAddresses(toAddresses);
		//mail.setCcAddresses(ccAddresses);
        
        mail.setReplyTo('keinon.brooks@cat.com');
        mail.setSenderDisplayName('Keinon Brooks');
        
        mail.setSubject('BATCH JOB COMPLETE: Number of Portal Users with commerical accounts as primary was changed to user related lease/loan: ' + maxcount);
        
        mail.setBccSender(false);

        mail.setUseSignature(false);

        mail.setPlainTextBody('Number of Commerical Accounts Located associated with portal users: '+ recordsProcessed +'.  Portal Users with primary commerical accounts and lease loan that primary accounts was changed to their lease loan: ' + maxcount + '.      Errors In Processing: '+ error);
        
        Messaging.sendEmail(new Messaging.SingleEmailMessage[] { mail });


    }    
}