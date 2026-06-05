public WITH SHARING class GC_MessageCenterHomeController {
    public static final Id parentRecordTypeId = Schema.SObjectType.MCF_Secure_Message_Center__c.getRecordTypeInfosByName().get('Secure Message').getRecordTypeId();
    public static final Id childRecordTypeId = Schema.SObjectType.MCF_Secure_Message_Center__c.getRecordTypeInfosByName().get('SMC Reply').getRecordTypeId();
    public static final string SEND = 'Send';
    public static final string CatCredits = 'Cat Credits';
    @AuraEnabled
    public static String retriveCurrentUserSecureMessages(){
        //<!--START of US-177847 By Pratyu-->
        try{
            List<MessageWrapper> mResponse = new List<MessageWrapper>();
            List<MCF_Secure_Message_Center__c> mSMCs = [SELECT id,Name,Account__c,Contact__c,Read__c,Source_Database__c,Message_Sent_Datetime__c,Message_Body__c, Sent_by_Internal_User__c, 
                                                        Email_Address__c,Date_and_Time_Sent_to_Inbox__c,Date_and_Time_Sent_via_MC__c, Parent_Message__c, Sent_To__c, Requires_Reply__c, 
                                                        Marketing_Cloud_Message_Type__c,Message_Subject__c,Mobile_Number__c,Secure_Message_Alert__c,Sent_by__c, Contact__r.Name, Latest_Update__c, CREATEDDATE,
                                                        (SELECT id,Name,Account__c,Contact__c,Read__c,Source_Database__c,Message_Sent_Datetime__c,Message_Body__c, CREATEDDATE,
                                                            Email_Address__c,Date_and_Time_Sent_to_Inbox__c,Date_and_Time_Sent_via_MC__c, Parent_Message__c, Sent_by_Internal_User__c, Latest_Update__c,
                                                            Marketing_Cloud_Message_Type__c,Message_Subject__c,Mobile_Number__c,Secure_Message_Alert__c,Sent_by__c, Sent_To__c, Requires_Reply__c, Contact__r.Name
                                                            FROM Parent_Messages__r WHERE RecordTypeId =: childRecordTypeId
                                                            ORDER BY CREATEDDATE DESC) 
                                                        FROM MCF_Secure_Message_Center__c
                                                        WHERE Contact__c =: GC_Utility.currentUser.ContactId and RecordTypeId =: parentRecordTypeId
                                                        WITH USER_MODE ORDER BY Latest_Update__c DESC];
            TA_Country__c countrySetting = [SELECT GC_Customer_User_Message_Retention_Days__c
                                                FROM TA_Country__c
                                                WHERE Country_Code__c = : GC_Utility.currentUserCountry WITH USER_MODE limit 1];

        
            // Get the related accounts 
            List<Account> relatedAccountIds = [SELECT Id 
                                                FROM Account 
                                                    WHERE Id IN (SELECT AccountId 
                                                                    FROM AccountContactRelation 
                                                                        WHERE ContactId =:GC_Utility.currentUser.ContactId) 
                                                        WITH USER_MODE ];
            list<Id> allSmcIdList = new list<Id>();
            for(MCF_Secure_Message_Center__c smc: mSMCs){
                allSmcIdList.add(smc.Id);
                for (MCF_Secure_Message_Center__c cSMC: smc.Parent_Messages__r){
                    allSmcIdList.add(csmc.Id);
                }
            }

            list<ContentDocumentLink> ContentDocumentLinkList = [SELECT Id, LinkedEntityId, ContentDocumentId 
                                                                    FROM ContentDocumentLink 
                                                                    WHERE LinkedEntityId IN: allSmcIdList 
                                                                    WITH USER_MODE];
            system.debug('ALL SMC Id = ' + allSmcIdList);                                                        
            system.debug('ContentDocumentLinkList size ' + ContentDocumentLinkList.size());
            Map <Id, list<documentIdWrapper>> cdMap = new Map <Id, list<documentIdWrapper>>();
            if (!ContentDocumentLinkList.isEmpty()) {
                list<id> conDocIdList = new list<Id>();
                for (ContentDocumentLink cdl: ContentDocumentLinkList){
                    conDocIdList.add(cdl.ContentDocumentId);
                }
                system.debug('conDocIdList = ' + conDocIdList);
                list<ContentDocument> conDocumentList = [SELECT Id, LatestPublishedVersionId, Title FROM ContentDocument WHERE Id IN:conDocIdList WITH USER_MODE];
                list <string> contentVersionList = new list<string>();
                for(ContentDocument cdo: conDocumentList){
                    contentVersionList.add(cdo.LatestPublishedVersionId);
                }
                /*list<ContentDistribution> existingCDL = [SELECT Id, ContentDocumentId, ContentVersionId FROM ContentDistribution WHERE ContentVersionId IN :contentVersionList WITH USER_MODE];
                system.debug('existing cdl = ' + existingCDL);
                if(existingCDL.size() < conDocumentList.size()){
                    list<ContentVersion> contVerionList = [SELECT Id, Title, FileType, ContentDocumentId, ContentDocument.LatestPublishedVersionId FROM ContentVersion WHERE ContentDocumentId IN: conDocumentList WITH USER_MODE];
                    list<Id> lpvIdList = new list<Id>();
                    for(ContentDistribution cdl: existingCDL){
                        lpvIdList.add(cdl.ContentVersionId);
                    }
                    if(Schema.sObjectType.contentDistribution.isCreateable()){
                        list<ContentDistribution> cdrList = new list <ContentDistribution>();
                        for(ContentVersion cv: contVerionList){
                            if(!lpvIdList.contains(cv.ContentDocument.LatestPublishedVersionId)){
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
                        }
                        Database.insert(cdrList,System.AccessLevel.SYSTEM_MODE);
                    }
                }
                */
                list<ContentDistribution> ContentDistributionList = [SELECT Id, ContentDocumentId, DistributionPublicUrl FROM ContentDistribution WHERE ContentVersionId IN :contentVersionList WITH USER_MODE];
                list<ContentVersion> newContVerionList = [SELECT Id, Title, FileType, ContentDocumentId, ContentDocument.LatestPublishedVersionId FROM ContentVersion WHERE Id IN: contentVersionList WITH USER_MODE];
                system.debug('existing cdl again = ' + ContentDistributionList);
                system.debug('new newContVerionList = ' + newContVerionList);
                map<id, list<DocumentIdWrapper>> cdlMap = new map<id, list<DocumentIdWrapper>>();
                for (ContentDistribution cd: ContentDistributionList){
                    list<DocumentIdWrapper> docWrapperList = new list<DocumentIdWrapper>();
                    for (ContentVersion cv: newContVerionList){
                        if (cd.ContentDocumentId == cv.ContentDocumentId){
                            DocumentIdWrapper dpcWrapper = GC_MessageCenterHomeController.buildContentDocumentLink(cd, cv);
                            docWrapperList.add(dpcWrapper);
                        }
                        
                    }
                    if (docWrapperList.size()>0){
                        cdlMap.put(cd.ContentDocumentId, docWrapperList);
                    }
                    
                    
                }
                system.debug('cdl map = ' + cdlMap);
                for(id smcId: allSmcIdList){
                    list <DocumentIdWrapper> cdListForMap = new list<DocumentIdWrapper>();
                    for (ContentDocumentLink cdl: ContentDocumentLinkList)   {
                        system.debug('smcId =' + smcId);
                        system.debug('cdl LEId =' + cdl.LinkedEntityId);
                        system.debug('cdl CDId =' + cdl.ContentDocumentId);
                        if(smcId == cdl.LinkedEntityId){
                            system.debug('match getting cdl' + cdlMap.get(cdl.ContentDocumentId));
                            if (cdlMap.get(cdl.ContentDocumentId)!= null)
                                cdListForMap.addall(cdlMap.get(cdl.ContentDocumentId));                        
                        }
                    }
                    cdMap.put(smcId, cdListForMap);
                }

            }
            system.debug('cd map =' + cdMap);
            Integer retentionDays =30;
            if(countrySetting!=null && countrySetting.GC_Customer_User_Message_Retention_Days__c!=null){
                retentionDays = countrySetting.GC_Customer_User_Message_Retention_Days__c.intValue();
            }
                Integer order = 0;
                //Change for US 48795 starts
                List<ID> contactWithLoyaltyCreditAccs = new List<ID>();
                for (AccountContactRelation rel : [SELECT ContactId FROM AccountContactRelation WHERE Account.RecordType.DeveloperName IN ('Loyalty_Account_Type', 'Prepaid_Credit_Account_Type') AND Account.Id IN :relatedAccountIds WITH USER_MODE]) {
                    contactWithLoyaltyCreditAccs.add(rel.ContactId);
                }
            //Change for US 48795 ends 
                for(MCF_Secure_Message_Center__c mSMC: mSMCs){
                    try{
                    MessageWrapper mMessageWrapper = new MessageWrapper();
                    mMessageWrapper = GC_MessageCenterHomeController.buildMessageWrapper(mSMC, cdMap, order);
                    list<MessageWrapper> childMessageList = new list<MessageWrapper>();                    
                    integer replyOrder = 0;
                    system.debug('mSMC = ' + mSMC.Id);
                    system.debug('mSMC = ' + mSMC.Parent_Messages__r);
                    string replyto = '';
                    string replyMessage = '';
                    for (MCF_Secure_Message_Center__c mSMCReply: mSMC.Parent_Messages__r){
                        MessageWrapper rMessageWrapper = new MessageWrapper();
                        rMessageWrapper = GC_MessageCenterHomeController.buildMessageWrapper(mSMCReply, cdMap, replyOrder); 
                        if(replyOrder == 0){
                            rMessageWrapper.setIsFirst(true);
                        }else{
                            rMessageWrapper.setIsFirst(false);
                        }
                        replyOrder++;
                        childMessageList.add(rMessageWrapper);
                        system.debug('adding child to ' + mSMCReply.Parent_Message__c);
                        if (mSMCReply.Sent_by_Internal_User__c == true){
                            if (replyto == ''){
                                replyto = mSMCReply.Sent_by__c;
                            }
                            if (replyMessage == ''){
                                replyMessage = mSMCReply.Message_Body__c;
                            }
                        }
                        
                    }
                    if ( replyto == ''){
                        replyto = mSMC.Sent_by__c;
                    }
                    if (replyMessage == ''){
                        replyMessage = mSMC.Message_Body__c;
                    }
                    mMessageWrapper.setLatestReplyTo(replyto);
                    mMessageWrapper.setLatestReplyMessage(replyMessage);
                    mMessageWrapper.setChildMessages(childMessageList);
                    if(mSMC.Date_and_Time_Sent_to_Inbox__c !=null){
                        Long dt1Long = mSMC.Date_and_Time_Sent_to_Inbox__c.getTime();
                        Long dt2Long = DateTime.now().getTime();
                        Long milliseconds = dt2Long - dt1Long;
                        Long seconds = milliseconds / 1000;
                        Long minutes = seconds / 60;
                        Long hours = minutes / 60;
                        Long days = hours / 24;
                            //Change for US 48795 starts
                        if(mSMC.Secure_Message_Alert__c == CatCredits){
                            if(contactWithLoyaltyCreditAccs.size() == 0 || (contactWithLoyaltyCreditAccs.size() > 0 && contactWithLoyaltyCreditAccs.contains(mSMC.Contact__c) && days <= retentionDays)) {
                                mResponse.add(mMessageWrapper);
                                order++;
                            }
                        }
                        //Change for US 48795 ends
                        else if(days <=retentionDays) {
                            mResponse.add(mMessageWrapper);
                            order++;
                        }
                    }
                    else{
                        mResponse.add(mMessageWrapper);
                        order++;
                    }
                    
                }
                catch (Exception e) {
                    System.debug('Error processing Message Center ID: ' + mSMC.Id + ' - ' + e.getMessage());
                    continue; 
                }}
                return JSON.serialize(mResponse);
        }catch(Exception e){
       
            throw new AuraHandledException(e.getMessage());
           
         
        }
    }
    //<!--END of US-177847 By Pratyu-->
    @AuraEnabled
    public static GC_Utility.GtmAcctInfo getAccountInfo(){        
        GC_Utility.GtmAcctInfo result = new GC_Utility.GtmAcctInfo();
        result = GC_Utility.getAccountInfo(GC_Utility.currentUser.AccountId);
        return result;
    }
    // Added for US 45734
    @AuraEnabled
    public static Boolean checkforReplyMessage(Id parentId){
        parentId = string.escapeSingleQuotes(parentId);
        try{
        list<sObject> smcAccess = AccessControllUtil.AccessCheck(parentId);
        if(smcAccess.size() == 0){
                throw new AuraHandledException(System.Label.GC_Insufficient_access);
            }
            List<MCF_Secure_Message_Center__c> mSMCs = [SELECT Id,Parent_Message__c from MCF_Secure_Message_Center__c where Parent_Message__c =:parentId WITH USER_MODE];
            if(mSMCs!=null && mSMCs.size()>0){
                return true;
            }
            return false;
        }catch(Exception e){
       
            throw new AuraHandledException(e.getMessage());
           
         
        }
    }
    //End US 45734
    @AuraEnabled
    public static void setReadState(Id messageId){
        messageId = string.escapeSingleQuotes(messageId);
        try{
            list<sObject> smcAccess = AccessControllUtil.AccessCheck(messageId);
        if(smcAccess.size() == 0){
                throw new AuraHandledException(System.Label.GC_Insufficient_access);
            }
            MCF_Secure_Message_Center__c mSMC = new MCF_Secure_Message_Center__c(Id = messageId);
            mSMC.Read__c = true;
            mSMC.Message_Read_Date_Time__c =DateTime.now();
            update as USER mSMC;
        }catch(Exception e){
            throw new AuraHandledException(e.getMessage());
        }
    }
    
    private static DocumentIdWrapper buildContentDocumentLink(ContentDistribution cd, ContentVersion cv) {
        
        DocumentIdWrapper documentIdWrapper = new DocumentIdWrapper();
        documentIdWrapper.documentId = cd.ContentDocumentId;
        documentIdWrapper.versionId = cv.Id;
        documentIdWrapper.publicUrl = cd.DistributionPublicUrl;
        /*if(cv.Title.length()>20){
            documentIdWrapper.docName = cv.Title.substring(0, 16) + '...';
        }else{*/
            documentIdWrapper.docName = cv.Title;
        //}
        switch on cv.FileType {
            when 'JPG', 'JPEG', 'PNG', 'GIF', 'HEIC' {
                documentIdWrapper.docType = 'doctype:image';
            }
            when 'PDF' {
                documentIdWrapper.docType = 'doctype:pdf';
            }
            when 'XML' {
                documentIdWrapper.docType = 'doctype:xml';
            }
            when 'CSV' {
                documentIdWrapper.docType = 'doctype:csv';
            }
            when 'WORD', 'WORD_X' {
                documentIdWrapper.docType = 'doctype:word';
            }
            when 'EXCEL', 'EXCEL_X' {
                documentIdWrapper.docType = 'doctype:excel';
            }
            when else {
                documentIdWrapper.docType = 'doctype:unknown';
            }
        }
        return documentIdWrapper;
    
    }
    
    private static MessageWrapper buildMessageWrapper (MCF_Secure_Message_Center__c mSMC, Map <Id, list<documentIdWrapper>> cdMap, integer order){
        MessageWrapper mMessageWrapper = new MessageWrapper();
        mMessageWrapper.setMessageId(mSMC.id);
        mMessageWrapper.setMessageContent(mSMC.Message_Body__c);
        mMessageWrapper.setMessagePreview(mSMC.Message_Body__c);
        mMessageWrapper.setReply(mSMC.Requires_Reply__c);
        if (mSMC.Sent_by_Internal_User__c == true){
            List<String> name = mSMC.Sent_by__c.split(' ');
            String firstName = name.get(0);
            mMessageWrapper.setFromName(firstName);
            if (mSMC.Contact__c != null && mSMC.Contact__r.name != null){
                mMessageWrapper.setToName(mSMC.Contact__r.name);
            }
        }else{
            mMessageWrapper.setFromName(mSMC.Sent_by__c);
            if (mSMC.Sent_to__c != null){
                list<String> toName = mSMC.Sent_to__c.split(' ');
                String toFirstName = toName.get(0);
                mMessageWrapper.setToName(toFirstName);
            }
        }
       
        
        mMessageWrapper.setSubject(mSMC.Message_Subject__c);
        if (mSMC.Parent_Messages__r.size()>0){
            mMessageWrapper.setHasChildren(true);
        }else{
            mMessageWrapper.setHasChildren(false);
        }
        
        String dateTimeString = mSMC.CREATEDDATE.format();
        if (mSMC.Date_and_Time_Sent_to_Inbox__c != null){
            dateTimeString = mSMC.Date_and_Time_Sent_to_Inbox__c.format(); //Change for US 48430
        }       
        mMessageWrapper.setTimeText(dateTimeString);
        String latestDateTimeString = '';
        if (mSMC.Latest_Update__c != null){
            latestDateTimeString = mSMC.Latest_Update__c.format();
        }else{
            latestDateTimeString = mSMC.Date_and_Time_Sent_to_Inbox__c.format();
        }
        mMessageWrapper.setLatestUpdate(latestDateTimeString);
        mMessageWrapper.setOrder(order);
        mMessageWrapper.setReadState(mSMC.Read__c);
        mMessageWrapper.setParent(mSMC.Parent_Message__c);
        mMessageWrapper.setAccount(mSMC.Account__c);
        if(cdMap!= null && cdMap.get(mSMC.Id) != null && cdMap.get(mSMC.Id).size() > 0){
            mMessageWrapper.setDocList(cdMap.get(mSMC.Id));
        }
        return mMessageWrapper;
    }
    
    public class DocumentIdWrapper{
        @AuraEnabled public Id documentId { get; set; }
        @AuraEnabled public Id versionId { get; set; }
        //@AuraEnabled public Id publicUrl{get;set;}
        @AuraEnabled public String publicUrl{get;set;}
        @AuraEnabled public string docName{get;set;}
        @AuraEnabled public string docType{get;set;}
        
    }
    
    class MessageWrapper{
        String messageId;
        String messageContent;
        String fromName;
        String toName;
        String subject;
        String timeText;
        Integer order;
        Boolean isReaded;
        Boolean hasChildren;
        Boolean needsReply;
        String parentId;
        String accountId;
        String messagePreview;
        String latestReplyTo;
        String latestUpdate;
        String latestReplyMessage;
        Boolean isFirst;

        list<DocumentIdWrapper> docList;
        list<MessageWrapper> childMessages;

        void setMessageId(String messageId) { 
            this.messageId = messageId; 
        } 
        
        void setMessageContent(String messageContent) { 
            this.messageContent = messageContent; 
        } 
        
        void setMessagePreview(String messageContent) { 
            this.messagePreview = messageContent.stripHtmlTags();
        } 
        
        void setFromName(String fromName) { 
            this.fromName = fromName; 
        } 

        void setToName(String toName) { 
            this.toName = toName; 
        } 
        
        void setSubject(String subject) { 
            this.subject = subject; 
        } 
        
        void setTimeText(String timeText) { 
            this.timeText = timeText; 
        }
        void setOrder(Integer order){
            this.order = order;
        }
        
        void setReadState(Boolean isReaded){
            this.isReaded = isReaded;
        }
        void setHasChildren(Boolean hasChildren){
            this.hasChildren = hasChildren;
        }
        void setParent(string parentId){
            this.parentId = parentId;
        }
        void setAccount(string accountId){
            this.accountId = accountId;
        }
        void setDocList(list<DocumentIdWrapper> docList){
            this.docList = docList;
        }
        void setChildMessages(list<MessageWrapper> messageList){
            this.childMessages = messageList;
        }
        void setLatestReplyTo(string replyTo){
            this.latestReplyTo = replyTo;
        }
        void setLatestUpdate(string timeText){
            this.latestUpdate = timeText;
        }
        void setLatestReplyMessage(string latestReplyMessage){
            this.latestReplyMessage = latestReplyMessage;
        }
        void setReply(Boolean requiresReply){
            this.needsReply = requiresReply;
        }
        void setIsFirst(Boolean isFirst){
            this.isFirst = isFirst;
        }
    }
    @AuraEnabled
    public static void sendSecureReply(String mSecureMessageWrapperString){
        //try{
           SecureMessageWrapper mSecureMessageWrapper = (SecureMessageWrapper) JSON.deserialize(mSecureMessageWrapperString,SecureMessageWrapper.Class);
            MCF_Secure_Message_Center__c mSMC = new MCF_Secure_Message_Center__c();
            List<MCF_Secure_Message_Center__c> mSMCInsertArray = new List<MCF_Secure_Message_Center__c>();
            mSMC.Account__c = mSecureMessageWrapper.accountId;
            mSMC.Date_and_Time_Sent_to_Inbox__c = Datetime.now();
            mSMC.Message_Body__c = mSecureMessageWrapper.messageBody;
            mSMC.Message_Subject__c = mSecureMessageWrapper.subject;
            mSMC.Secure_Message_Alert__c = mSecureMessageWrapper.notificationType;
            mSMC.Secure_Message_Email_Status__c = SEND;
            mSMC.Receive_Email_Preferences__c = 'No';
            mSMC.RecordTypeId = childRecordTypeId;
            mSMC.Parent_Message__c = mSecureMessageWrapper.parentId;
            mSMC.Sent_To__c = mSecureMessageWrapper.replyTo;
        	if (mSecureMessageWrapper.parentId != null) {
       			 MCF_Secure_Message_Center__c parentRec = [SELECT Id, Country__c FROM MCF_Secure_Message_Center__c WHERE Id = :mSecureMessageWrapper.parentId  LIMIT 1];
            mSMC.Country__c = parentRec.Country__c;  
            	}
            mSMCInsertArray.add(mSMC);
            if(!mSMCInsertArray.isEmpty()){
                try{
                    insert as user mSMCInsertArray;
                }catch(Exception e){
                    String errorMsg = e.getMessage();
                    throw new AuraHandledException(ErrorMsg);
                }
            
                if(mSecureMessageWrapper.documentIds.size()!=0){
                    integer cdListSize = [SELECT count() FROM ContentDocument WHERE Id IN: mSecureMessageWrapper.documentIds WITH USER_MODE];
                    if (cdListSize != mSecureMessageWrapper.documentIds.size()){
                        throw new AuraHandledException(System.Label.GBL_FileUpload_Harmful_File_Error_Message);
                    }
                    try{
                        boolean result = GC_MessageCenterHomeController.uploadFiles(mSMCInsertArray, mSecureMessageWrapper);
                    }catch(Exception e){
                        String errorMsg = e.getMessage();
                        throw new AuraHandledException(ErrorMsg);
                    }
                }
            }
    }

    private static boolean uploadFiles(list<MCF_Secure_Message_Center__c> SMCInsertArray, SecureMessageWrapper SMW){
        boolean result = false;
        list<ContentDocumentLink> cDeList = new list<ContentDocumentLink>();
        for(MCF_Secure_Message_Center__c smc: SMCInsertArray){
            for(Id doc: SMW.documentIds){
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
        try{
            insert as user cDeList;
            result = true;
        }catch (Exception e){
            String errorMsg = e.getMessage();
            throw new AuraHandledException(ErrorMsg);
        }
        return result;
    }
    @TestVisible 
    class SecureMessageWrapper{
        @TestVisible 
        String subject;
        @TestVisible 
        String messageBody;
        @TestVisible 
        List<File> files;
        @TestVisible 
        List<Id> recipientIds;
        @TestVisible 
        String notificationType;
        @TestVisible 
        Id accountId;
        @TestVisible 
        String sourceDB;
        @TestVisible 
        List<Id> documentIds;
        @TestVisible 
        String parentId;
        @TestVisible 
        String replyTo;
        //Boolean receiveemail;
        //Map<Id,String> receiveemail;
        //Map<Id,String> recepientEmail;
        @TestVisible 
        boolean requiresReply;
    }
    class File{
        String name;
        Id documentId;
        Id contentVersionId;
        Id contentBodyId;
        String mimeType;
    }
}