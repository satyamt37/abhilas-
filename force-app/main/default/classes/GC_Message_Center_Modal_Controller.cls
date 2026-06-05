public WITH SHARING class GC_Message_Center_Modal_Controller {
    public static final string SEND = 'Send';
    public static final Id parentRecordTypeId = Schema.SObjectType.MCF_Secure_Message_Center__c.getRecordTypeInfosByName().get('Secure Message').getRecordTypeId();
    public static final Id childRecordTypeId = Schema.SObjectType.MCF_Secure_Message_Center__c.getRecordTypeInfosByName().get('SMC Reply').getRecordTypeId();
    public static final boolean isSandbox = [SELECT IsSandbox FROM Organization LIMIT 1].isSandbox;
    @AuraEnabled (cacheable=true)
    public static List<Contact> retrieveContacts(Id accountId){
        List<Contact> contactsList = new List<Contact>();
        Map<Id, String> contactEmailsMap = new Map<Id, String>();
        Set<Id> contactIds = new Set<Id>();
        /*if(String.isNotBlank(accountId)){         
            for(Contact con: [Select id, Account.Name, Email,PC_Email_Alert_13__c from Contact where accountId =:accountId WITH USER_MODE]){
                contactEmailsMap.put(con.id, con.Email);    
            }
        }*/
        for(AccountContactRelation acr: [SELECT account.name, ContactId, contact.name, contact.email, contact.PC_Email_Alert_13__c FROM AccountContactRelation WHERE accountid =:accountId WITH USER_MODE]){
            contactEmailsMap.put(acr.ContactId, acr.contact.email);  
        }
        system.debug ('contact email map= ' + contactEmailsMap);
        if (!isSandbox){
            for(User usr : [Select id,  ContactId from user where Email IN: contactEmailsMap.Values() AND contactId != null WITH USER_MODE]){
                contactIds.add(usr.contactId);       
            }
        }else{
            for(User usr : [Select id,  ContactId from user where contactId IN: contactEmailsMap.keySet() AND contactId != null WITH USER_MODE]){
                contactIds.add(usr.contactId);       
            }
        }
       
        system.debug ('contactIds= ' + contactIds);
        if(!contactIds.isEmpty()){    
            contactsList =  [Select id, Email, Account.Name, Role__c,PC_Email_Alert_13__c, Name from Contact where Id IN: contactIds WITH USER_MODE] ;
        }
        system.debug ('contactsList= ' + contactsList);
        return contactsList;
    }
        
    @AuraEnabled (cacheable=true)
    public static List<Contact> retrieveCaseContacts(Id caseId){
        string accountId = '';
        if(String.isNotBlank(caseId)){   
            accountId = [SELECT id, AccountId FROM Case WHERE id=:caseId WITH USER_MODE].AccountId;        
        }
        List<Contact> contactsList = new List<Contact>();
        Map<Id, String> contactEmailsMap = new Map<Id, String>();
        Set<Id> contactIds = new Set<Id>();
        /*if(String.isNotBlank(accountId)){         
            for(Contact con: [Select id, Account.Name, Email,PC_Email_Alert_13__c from Contact where accountId =:accountId WITH USER_MODE]){
                contactEmailsMap.put(con.id, con.Email);    
            }
        }*/
        for(AccountContactRelation acr: [SELECT account.name, ContactId, contact.name, contact.email, contact.PC_Email_Alert_13__c FROM AccountContactRelation WHERE accountid =:accountId WITH USER_MODE]){
            contactEmailsMap.put(acr.ContactId, acr.contact.email);  
        }
        if (!isSandbox){
            for(User usr : [Select id,  ContactId from user where Email IN: contactEmailsMap.Values() AND contactId != null WITH USER_MODE]){
                contactIds.add(usr.contactId);      
            }
        }
        else{
            for(User usr : [Select id,  ContactId from user where contactId IN: contactEmailsMap.keySet() AND contactId != null WITH USER_MODE]){
                contactIds.add(usr.contactId);       
            }
        }
        
        if(!contactIds.isEmpty()){
            contactsList =  [Select id, Email, Account.Name, Role__c,PC_Email_Alert_13__c, Name from Contact where Id IN: contactIds WITH USER_MODE];
        }
        return contactsList;
    }
    
    @AuraEnabled (cacheable=true)
    public static list<MCF_Secure_Message_Center__c> retrieveSMC(Id smcId){
        try{
            list<MCF_Secure_Message_Center__c> replyToSMC = [SELECT Id, Contact__c, Contact__r.name, Contact__r.email, Account__c, Account__r.Name, Message_Subject__c, Message_Body__c, Latest_Update__c, Contact__r.PC_Email_Alert_13__c, 
                                Email_Address__c, Sent_To__c, Source_Database__c, Secure_Message_Alert__c, Secure_Message_Alert_Subtype__c, Sent_by_Internal_User__c, Requires_Reply__c, Receive_Email_Preferences__c,
                                RecordTypeId, Parent_Message__c, Parent_Message__r.Secure_Message_Alert__c, Parent_Message__r.Latest_Update__c, Parent_Message__r.Requires_Reply__c, Parent_Message__r.Receive_Email_Preferences__c, 
                                Parent_Message__r.Source_Database__c, Parent_Message__r.Secure_Message_Alert_Subtype__c, Parent_Message__r.Contact__c,  Parent_Message__r.Contact__r.name,
                                Parent_Message__r.Contact__r.email, RecordType.name, CREATEDDATE, Parent_Message__r.CREATEDDATE
                        FROM MCF_Secure_Message_Center__c 
                        WHERE Id =:smcId WITH USER_MODE LIMIT 1];
          
            return replyToSMC;
        }catch (Exception e){
            String errorMsg = e.getMessage();
            throw new AuraHandledException(ErrorMsg);
        }
    }

    @AuraEnabled
    public static void sendSecureMessage(String mSecureMessageWrapperString){
        try{
            SecureMessageWrapper mSecureMessageWrapper = (SecureMessageWrapper) JSON.deserialize(mSecureMessageWrapperString,SecureMessageWrapper.Class);

             List<Id> contactIds = mSecureMessageWrapper.recipientIds;
                if (contactIds == null || contactIds.isEmpty()) return;
                Map<Id, User> portalUserByContact = new Map<Id, User>();

            if(mSecureMessageWrapper != null && mSecureMessageWrapper.recipientIds != null && !mSecureMessageWrapper.recipientIds.isEmpty()){
                List<MCF_Secure_Message_Center__c> mSMCInsertArray = new List<MCF_Secure_Message_Center__c>();
                list<Id> parentIdList = new list<id>();

                    for (User u : [SELECT Id, ContactId, Portal_Country__c FROM User WHERE ContactId IN :contactIds WITH USER_MODE]) {
                        portalUserByContact.put(u.ContactId, u);
                    }

                for(Id contactId: contactIds){
                    User portalUser = portalUserByContact.get(contactId);
                
                    MCF_Secure_Message_Center__c mSMC = new MCF_Secure_Message_Center__c();
                    mSMC.Account__c = mSecureMessageWrapper.accountId;
                    mSMC.Contact__c = contactId;
                    mSMC.Date_and_Time_Sent_to_Inbox__c = Datetime.now();
                    mSMC.Source_Database__c = mSecureMessageWrapper.sourceDB;
                    mSMC.Message_Body__c = mSecureMessageWrapper.messageBody;
                    mSMC.Message_Subject__c = mSecureMessageWrapper.subject;
                    mSMC.Secure_Message_Alert__c = mSecureMessageWrapper.notificationType;
                    mSMC.Secure_Message_Alert_Subtype__c = mSecureMessageWrapper.notificationsubtype;
                    mSMC.Secure_Message_Email_Status__c = SEND;
                    mSMC.Receive_Email_Preferences__c = mSecureMessageWrapper.receiveemail.get(contactId) == 'Yes'? 'Yes': 'No';
                    mSMC.Email_Address__c = mSecureMessageWrapper.recepientEmail.get(contactId);
                    mSMC.Sent_To__c = mSecureMessageWrapper.recepientName.get(contactId);                                      
                    mSMC.Requires_Reply__c = mSecureMessageWrapper.requiresReply  == true? true: false;
                    mSMC.Latest_Update__c = Datetime.now();
                    mSMC.Country__c = portalUser.Portal_Country__c;
                    if (mSecureMessageWrapper.parentId == null){
                        mSMC.RecordTypeId = parentRecordTypeId;  
                    }else{
                        mSMC.RecordTypeId = childRecordTypeId;
                        mSMC.Parent_Message__c = mSecureMessageWrapper.parentId;
                        mSMC.read__c = true;
                        parentIdList.add(mSecureMessageWrapper.parentId);
                    }
                    mSMCInsertArray.add(mSMC);       
                    
                }
                    
                if(!mSMCInsertArray.isEmpty()){
                    insert as user mSMCInsertArray;
                    if(mSecureMessageWrapper.documentIds.size()!=0){
                        //added for US link attachment
                        list<ContentDocumentLink> cDeList = new list<ContentDocumentLink>();
                        for(MCF_Secure_Message_Center__c smc: mSMCInsertArray){
                            for(Id doc: mSecureMessageWrapper.documentIds){
                                ContentDocument document  = new ContentDocument();
                                //Create ContentDocumentLink
                                ContentDocumentLink cDe = new ContentDocumentLink();
                                cDe.ContentDocumentId = doc;
                                cDe.LinkedEntityId = smc.id; // you can use objectId,GroupId etc
                                cDe.ShareType = 'V'; // Inferred permission, checkout description of ContentDocumentLink object for more details
                                cDe.Visibility = 'AllUsers';
                                cDeList.add(cDe);                                    
                            }                                                                                   
                        }
                        insert as user cDeList;
                        list<ContentDocument> conDocumentList = [SELECT Id, LatestPublishedVersionId, Title FROM ContentDocument WHERE Id IN:mSecureMessageWrapper.documentIds WITH USER_MODE];                        
                        list<ContentVersion> contVerionList = [SELECT Id, Title, FileType, ContentDocumentId, ContentDocument.LatestPublishedVersionId FROM ContentVersion WHERE ContentDocumentId IN: conDocumentList WITH USER_MODE];
                        if(Schema.sObjectType.contentDistribution.isCreateable()){
                            list<ContentDistribution> cdrList = new list <ContentDistribution>();
                            for(ContentVersion cv: contVerionList){
                                string title =  cv.Title;
                                if (cv.Title.length() > 100){
                                    title = cv.Title.substring(0,99);
                                }
                                ContentDistribution cdr = new ContentDistribution(Name = title, ContentVersionId = cv.ContentDocument.LatestPublishedVersionId, 
                                                                                        PreferencesAllowViewInBrowser = true, PreferencesLinkLatestVersion = true, 
                                                                                        PreferencesNotifyOnVisit = false, PreferencesNotifyRndtnComplete = false,
                                                                                        PreferencesAllowOriginalDownload = true); 
                                cdrList.add(cdr);
                            }
                            Database.insert(cdrList,System.AccessLevel.SYSTEM_MODE);
                        }
                        
                    }
                }
                if (!parentIdList.isEmpty()){
                    List<MCF_Secure_Message_Center__c> parentSMCs = [SELECT Id, Latest_Update__c FROM MCF_Secure_Message_Center__c WHERE Id IN: parentIdList WITH USER_MODE];
                    List<MCF_Secure_Message_Center__c> SMCUpdate = new List<MCF_Secure_Message_Center__c>();
                    for(MCF_Secure_Message_Center__c smc: parentSMCs){
                        smc.Latest_Update__c = Datetime.now();
                        smc.read__c = false;
                        SMCUpdate.add(smc);
                    }
                    update as user SMCUpdate;   
                }
            }
        }catch(Exception e){
            String errorMsg = e.getMessage();
            throw new AuraHandledException(ErrorMsg);
        }
    }

    @AuraEnabled (cacheable=true)
    public static List<string> retrieveAllowedFormat(){
        return GC_Setting__mdt.getInstance('smc_allowed_file_format').Value__c.split(';');
    }

    Class SecureMessageWrapper{
        String subject;
        String messageBody;
        List<File> files;
        List<Id> recipientIds;
        String notificationType;
        String notificationsubtype;
        Id accountId;
        String sourceDB;
        List<Id> documentIds;
        //Boolean receiveemail;
        Map<Id,String> receiveemail;
        Map<Id,String> recepientEmail;
        Map<Id,String> recepientName;
        boolean requiresReply;
        Id parentId;
    }

    Class File{
        String name;
        Id documentId;
        Id contentVersionId;
        Id contentBodyId;
        String mimeType;
    }
    
}