public with sharing class GC_CPC_AttachmentListController {
        //Update
    @AuraEnabled (cacheable = true)
    public static WrapAttachmentList getData(String token) {
        WrapAttachmentList attachmentsData = new WrapAttachmentList();
        
        //Getting the program info to query the attachments
        Map<String, Object> paramMap = (Map<String, Object>) JSON.deserializeUntyped(MCF_EncryptionUtility.decryptAndValidateToken(token));
        Id recordId = paramMap.get('accountId')!=null? String.valueOf(paramMap.get('accountId')):null;
        if(recordId == null ){
            return attachmentsData;
        }
        // check for recordid ->  Id of Account record 
        if(Schema.Account.SObjectType == recordId.getSObjectType()){
            List<Account> accounts = [SELECT Id, Name FROM Account WHERE Id =: recordId WITH USER_MODE LIMIT 1];
        	if(!accounts.isEmpty()){
           		attachmentsData = new WrapAttachmentList(accounts[0]);   
            }
        }else if(Schema.CPC_Prepaid_Program__c.SObjectType == recordId.getSObjectType()){  // check for recordid ->  Id of CPC_Prepaid_Program__c record 
            List<CPC_Prepaid_Program__c> programs = [SELECT Id, Name FROM CPC_Prepaid_Program__c WHERE Id =: recordId WITH USER_MODE LIMIT 1];
           	if(!programs.isEmpty()){
           		attachmentsData = new WrapAttachmentList(programs[0]);   
            }
        }
        
        return attachmentsData;
    }

    public without sharing class WrapAttachmentList {
        @AuraEnabled
        public String prgmId {get; set;}
        @AuraEnabled
        public String programName {get; set;}
        @AuraEnabled
        public List<ContentVersion> lstContentVersion {get; set;}

        public WrapAttachmentList(){
            this.lstContentVersion = new List<ContentVersion>();
        }
        
        public WrapAttachmentList(SObject record) {
            // Sharing not enforced due to funtionality
            Boolean isSandBox = [SELECT IsSandbox FROM Organization LIMIT 1].isSandbox;
            prgmId = (String)record.get('Id');
            String notAvailable = System.Label.GC_CPC_ProgramSummaryNonData;
            programName = (record.get('Name') != null) ? (String)record.get('Name') : notAvailable;
            //Getting the Attachments related to the selected Program
            List<ContentDocumentLink> lstCDLs = [SELECT ContentDocumentId FROM ContentDocumentLink WHERE LinkedEntityId =: prgmId WITH USER_MODE];
            List<Id> lstContDocumentId = new List<Id>();
            for (ContentDocumentLink cdl : lstCDLs) {
                lstContDocumentId.add(cdl.ContentDocumentId);
            }
            lstContentVersion = [SELECT Id, VersionData, Title, ContentDocumentId, Description FROM ContentVersion WHERE ContentDocumentId IN : lstContDocumentId AND IsLatest = true WITH USER_MODE];
            //Forming the Download URL for the attachment
            String baseURL = System.URL.getSalesforceBaseUrl().toExternalForm();
            System.debug('baseURL =  ' + baseURL);
            String downloadURL = System.Label.gc_CPC_DownloadDocumentURL;
            System.debug('downloadURL =  ' + downloadURL);
            if(isSandBox){
                for (ContentVersion contVer : lstContentVersion) {
                    contVer.Description = baseURL + '/mycatfinancial' + downloadURL + contVer.Id;
                }
            } else{
                for (ContentVersion contVer : lstContentVersion) {
                    contVer.Description = baseURL + downloadURL + contVer.Id;
                }
            }
        }
        
    }
}