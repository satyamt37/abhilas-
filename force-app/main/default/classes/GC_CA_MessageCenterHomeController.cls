/*<!--
- @author  
- @date    17 FEB 2023
- @group 
-
- @description
- This Component is used in Make a Payment page  
- @log
- =======================================================================================
- Date            Developer                               Description       
- =======================================================================================
- 17 FEB 2023                                              Initial Creation 
- 9 Oct 2024      CAT FI Perficient (Clay Phillips)        Security updates

-->*/
public with sharing class GC_CA_MessageCenterHomeController {
   /* commented this class as part of US:51641 , No references found
    @AuraEnabled
    public static String retriveCurrentUserSecureMessages(){
        //<!--START of US-177847 By Pratyu-->
        try{
            System.debug('GC_CA_MessageCenterHomeController::retriveCurrentUserSecureMessages::GC_Utility.currentUser.ContactId::'+GC_Utility.currentUser.ContactId);
            List<MessageWrapper> mResponse = new List<MessageWrapper>();
            List<MCF_Secure_Message_Center__c> mSMCs = [SELECT id,Name,Account__c,Contact__c,Read__c,Source_Database__c,Message_Sent_Datetime__c,
                                                        Email_Address__c,Date_and_Time_Sent_to_Inbox__c,Date_and_Time_Sent_via_MC__c,
                                                        Marketing_Cloud_Message_Type__c,Message_Subject__c,Message_Read_Date_Time__c,Mobile_Number__c,Secure_Message_Alert__c,Sent_by__c
                                                        FROM MCF_Secure_Message_Center__c
                                                        WHERE Contact__c =: GC_Utility.currentUser.ContactId WITH USER_MODE ORDER BY CREATEDDATE DESC ];
            System.debug('GC_CA_MessageCenterHomeController::retriveCurrentUserSecureMessages::mSMCs::'+mSMCs);

            //lines 31-33 were added for US 51641 10/09/24 Clay Phillips
            if(!mSMCs.isEmpty() || mSMCs == null){
                return null;
            }
            
             TA_Country__c countrySetting = [select GC_Customer_User_Message_Retention_Days__c
        from TA_Country__c
        where Country_Code__c = : GC_Utility.currentUserCountry WITH USER_MODE limit 1];
         
        Integer retentionDays =30;
        if(countrySetting!=null && countrySetting.GC_Customer_User_Message_Retention_Days__c!=null){
            retentionDays = countrySetting.GC_Customer_User_Message_Retention_Days__c.intValue();
        }
            Integer order = 0;
            for(MCF_Secure_Message_Center__c mSMC: mSMCs){
                System.debug('GC_CA_MessageCenterHomeController::retriveCurrentUserSecureMessages::mSMC1::'+mSMC);
                MessageWrapper mMessageWrapper = new MessageWrapper();
                mMessageWrapper.setMessageId(mSMC.id);
                //mMessageWrapper.setMessageContent(mSMC.Message_Body__c);
                mMessageWrapper.setFromName(mSMC.Sent_by__c);
                mMessageWrapper.setSubject(mSMC.Message_Subject__c);
                mMessageWrapper.setTimeText(mSMC.Message_Sent_Datetime__c);
                mMessageWrapper.setOrder(order);
                mMessageWrapper.setReadState(mSMC.Read__c);
                if(mSMC.Date_and_Time_Sent_to_Inbox__c !=null){
                Long dt1Long = mSMC.Date_and_Time_Sent_to_Inbox__c.getTime();
                System.debug('dt1Long'+dt1Long);
                Long dt2Long = DateTime.now().getTime();
                Long milliseconds = dt2Long - dt1Long;
                Long seconds = milliseconds / 1000;
                Long minutes = seconds / 60;
                Long hours = minutes / 60;
                Long days = hours / 24;
                System.debug('Days Test'+days);
                if(days <=retentionDays) {
                mResponse.add(mMessageWrapper);
                System.debug('Test if less than retentionDays');
                }}
                else{
                    mResponse.add(mMessageWrapper);
                }
                order++;
            }
            System.debug('GC_CA_MessageCenterHomeController::retriveCurrentUserSecureMessages::mResoponse::'+mResponse);
            return JSON.serialize(mResponse);
        }catch(Exception e){
       
            throw new AuraHandledException(e.getMessage());
           
         
        }
    }
    //<!--END of US-177847 By Pratyu-->
    
    @AuraEnabled
    public static void setReadState(Id messageId){
        try{
            System.debug('here');
            System.debug('setReadState::messageId::'+messageId);
            List<MCF_Secure_Message_Center__c> updateSMCList = new List<MCF_Secure_Message_Center__c>();
            MCF_Secure_Message_Center__c mSMC = new MCF_Secure_Message_Center__c(Id = messageId);
            mSMC.Read__c = true;
            mSMC.Message_Read_Date_Time__c =DateTime.now();
            updateSMCList.add(mSMC);
            System.debug('setReadStateDateTime::'+mSMC);

            //line 97 was added for US 51641 10/09/24 Clay Phillips
            if(Schema.sObjectType.MCF_Secure_Message_Center__c.isUpdateable()){
                SObjectAccessDecision mSMCupdate = Security.stripInaccessible(
                    AccessType.UPDATABLE,
                    updateSMCList
                );
                update mSMCupdate.getRecords();
                // update mSMC;
            } else{
                System.debug('Access error');
            }
        }catch(Exception e){
            throw new AuraHandledException(e.getMessage());
        }
    }
    
     
    @AuraEnabled
    //<!--START of US-177847 By Pratyu-->
    public static string getContentDocumentLink(Id recID) {
        //added WITH USER_MODE to query below for US 51641 10/09/24 Clay Phillips
        Map<Id,ContentDocumentLink> ContentDocumentLinkMap = new Map<Id, ContentDocumentLink>([SELECT Id, LinkedEntityId, ContentDocumentId FROM ContentDocumentLink WHERE LinkedEntityId = :recID WITH USER_MODE]);

        if (ContentDocumentLinkMap.isEmpty()) {
            return null;
        }

        ContentDocumentLink conDoc = ContentDocumentLinkMap.values()[0];
        ContentDocument conDocument = [SELECT Id, LatestPublishedVersionId FROM ContentDocument WHERE Id = :conDoc.ContentDocumentId WITH USER_MODE];
        //lines 126-128 were added for US 51641 10/09/24 Clay Phillips
        if (conDocument == null) {
            return null;
        }

        //added WITH USER_MODE to query below for US 51641 10/09/24 Clay Phillips
        Map<Id, ContentDistribution> ContentDistributionMap = new Map<Id, ContentDistribution>([SELECT Id, ContentDownloadUrl, DistributionPublicUrl, ContentVersionId FROM ContentDistribution WHERE ContentVersionId = :conDocument.LatestPublishedVersionId WITH USER_MODE]);
     
        if (!ContentDistributionMap.isEmpty()) {
            system.debug('insidedis');
            ContentDistribution condis = ContentDistributionMap.values()[0];
            DocumentIdWrapper documentIdWrapper = new DocumentIdWrapper();
            documentIdWrapper.documentId = conDoc.ContentDocumentId;
            documentIdWrapper.versionId = conDocument.LatestPublishedVersionId;
            documentIdWrapper.publicUrl = condis.DistributionPublicUrl;
            return JSON.serialize(documentIdWrapper);
        } else{
            // Create a new ContentDistribution if one does not exist
            ContentVersion contVerion = [SELECT Id, Title FROM ContentVersion WHERE ContentDocumentId = :conDoc.ContentDocumentId WITH USER_MODE LIMIT 1];
            
            //lines 146-148 were added for US 51641 10/09/24 Clay Phillips
            if (contVerion == null) {
                return null;
            }
            ContentDistribution cont = new ContentDistribution(Name = contverion.Title, ContentVersionId = conDocument.LatestPublishedVersionId, PreferencesAllowViewInBrowser = true, PreferencesLinkLatestVersion = true, PreferencesNotifyOnVisit = true, PreferencesAllowOriginalDownload = true);
            List<ContentDistribution> contList = new List<ContentDistribution>();
            contList.add(cont);

            //lines 154-158, 170-172 were added for US 51641 10/09/24 Clay Phillips
            if(Schema.sObjectType.ContentDistribution.isCreateable()){
                SObjectAccessDecision cdInsert = Security.stripInaccessible(
                    AccessType.CREATABLE,
                    contList
                );
                insert cdInsert.getRecords();
                ContentDistribution Cont1;

                //Replaced cont with cdInsert.getRecords()[0] due to security check and added WITH USER_MODE to query below for US 51641 10/09/24 Clay Phillips
                if(cdInsert.getRecords()[0].Id != null){ 
                    cont1 =[SELECT Id,DistributionPublicUrl from ContentDistribution where id = :cont.ID WITH USER_MODE];
                }
                
                DocumentIdWrapper documentIdWrapper = new DocumentIdWrapper();
                documentIdWrapper.documentId = conDoc.ContentDocumentId;
                documentIdWrapper.versionId = conDocument.LatestPublishedVersionId;
                documentIdWrapper.publicUrl = cont1.DistributionPublicUrl;
                return JSON.serialize(documentIdWrapper);
            } else{
                return null;
            }
        }
    }

    //<!--END of US-177847 By Pratyu-->
    
    public class DocumentIdWrapper{
        @AuraEnabled public Id documentId { get; set; }
        @AuraEnabled public Id versionId { get; set; }
        //@AuraEnabled public Id publicUrl{get;set;}
        @AuraEnabled public String publicUrl {get;set;}
    }
    
    class MessageWrapper{
        String messageId;
        String messageContent;
        String fromName;
        String subject;
        String timeText;
        Integer order;
        Boolean isReaded;
        
        void setMessageId(String messageId) { 
            this.messageId = messageId; 
        } 
        
        void setMessageContent(String messageContent) { 
            this.messageContent = messageContent; 
        } 
        
        void setFromName(String fromName) { 
            this.fromName = fromName; 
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
    }*/
}