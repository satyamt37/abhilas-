/***
*  Created by Santoshi (Perficient) 10/10/2023
**/

public with sharing class GC_OCA_Global_FileUploadController {
    
    public static final string Harmful_File_Error_Message = System.Label.GBL_FileUpload_Harmful_File_Error_Message;
    
    


    @AuraEnabled
    public static String uploadFile(String token) {//String fileUploadString,String currentFileUpload, String uploadSection){
        String decryptedString = MCF_EncryptionUtility.decryptAndValidateToken(token);
  System.debug('decryptedString:'+ decryptedString);
    System.debug('token:'+ token);
        //Removed the system debug on decryptedString for security as part of UserStory#52553 also in the GC_OCA_Utils class for the deleteFile method usermode is added.
        
        
        // Parse the JSON string back to an object if necessary
        Map<String, Object> payloadMap;
        try {
            payloadMap = (Map<String, Object>) JSON.deserializeUntyped(decryptedString);
        } catch (Exception e) {
            System.debug('~~~ : '+e.getStackTraceString());
            System.debug(Logginglevel.ERROR, e.getMessage());
            return null;
        }
        system.debug(payloadMap + 'payloadMap');

        // Extract and cast the values
        String fileUploadString = (String) payloadMap.get('fileUploadString');
        String currentFileUpload = (String) payloadMap.get('currentFileUpload');
        String uploadSection = (String) payloadMap.get('uploadSection');
        

        Boolean error = false;
        try{
            FileUploadWrapper fileUploadObj= (FileUploadWrapper) JSON.deserialize(fileUploadString,FileUploadWrapper.Class);
            FileUploadWrapper currentFileUploadObj= (FileUploadWrapper) JSON.deserialize(currentFileUpload,FileUploadWrapper.Class);
            /*  Guest user does not file upload feature so commenting the following code */
           /* if(Auth.CommunitiesUtil.isGuestUser()){
                error = GC_OCA_Global_GuestFileUpload.handleFile(fileUploadString, currentFileUpload, uploadSection);
                if(error == true)
                    throw new AuraHandledException(Harmful_File_Error_Message);
                return 'Success';
            } */
            
            
            //System.debug('check current file--'+currentFileUploadObj);
            error = GC_OCA_Utils.validateFile(fileUploadObj, currentFileUploadObj, uploadSection);
            if(error == true)
                throw new AuraHandledException(Harmful_File_Error_Message);
            return 'Success';
            // Retrieve Attached filenames.
            // if (fileUploadObj != null && fileUploadObj.ocaId != null) {
            //     Set<String> attchedFiles = getAttachedFileNames(fileUploadObj.ocaId);
            //     Set<Id> uploadedFileVersionIdSet = new Set<Id>();
            //     // System.debug('check getAttachedFileNames--'+attchedFiles);
            
            //     if(currentFileUploadObj != null){
            //         for(File fileObj : currentFileUploadObj.files){
            //             if(fileObj != null && !String.isblank(fileObj.name)){
            //                 // System.debug('check current fileObj name--'+fileObj.name);
            //                 // System.debug('check current contain--'+attchedFiles.contains(fileObj.name));
            
            //                 String fileName = fileObj.name.trim();
            //                 // Remove the file extension
            //                 fileName = fileName.substringBeforeLast('.'); 
            //                 if(!attchedFiles.contains(fileName)){
            //                     // if(!attchedFiles.contains(fileObj.name)){
            //                     error = true;
            //                     throw new AuraHandledException(Harmful_File_Error_Message);
            //                 } else {
            //                     uploadedFileVersionIdSet.add(fileObj.ContentVersionId);
            //                 }
            
            //             }
            //         }
            //         if(!uploadedFileVersionIdSet.isEmpty()) {
            //             updateAttachedFileVersions(uploadedFileVersionIdSet, uploadSection);
            //         }
            //     }
            // }
        }catch(Exception e){
            String errorMsg = e.getMessage();
            system.debug('Check Error at '+e.getMessage()+' at line '+e.getStackTraceString());
            if(error){
                return Harmful_File_Error_Message;
                //throw new AuraHandledException(Harmful_File_Error_Message);
            }
            else
                return errorMsg;
                //throw new AuraHandledException(ErrorMsg);
        }
    }
    
    @AuraEnabled
    public static void deleteFile(String cvId, String ocaId){
        // system.debug('~~~~~ delete File ~~');
       /*** This feature is disabled for guest user hence commenting the code as well Oct7, 2024.
       if(Auth.CommunitiesUtil.isGuestUser()){
            GC_OCA_Global_GuestFileUpload.deleteFile(cvId);
        }
        else{
            GC_OCA_Utils.deleteFile(cvId);
        }

       *****/
 /*** Added a check to make sure that logged user have access to record to delete the document  
      Oct 7, 2024
 */
        List<ContentDocumentLink>  cdLink =  [SELECT ContentDocumentId FROM ContentDocumentLink WHERE LinkedEntityId=: ocaId
                                                with USER_MODE
                                            ];

        if(!cdLink.isempty()){
            GC_OCA_Utils.deleteFile(cvId);  
        }

    }
    


    // Method is called in UI upload File LWC to display the list of attachments.
    @AuraEnabled
    public static List<FileWrapper> getFiles(String recordId, String uploadSection) {
        /*** This feature is disabled for guest user hence commenting the code as well Oct8, 2024.  **/
      /*  if(Auth.CommunitiesUtil.isGuestUser()){
            return GC_OCA_Global_GuestFileUpload.getFiles(recordId,uploadSection);
        } */
       
        List<ContentDocumentLink>  cdLink =  [SELECT ContentDocumentId FROM ContentDocumentLink WHERE LinkedEntityId=: recordId
                                                with USER_MODE
                                            ];

        if(!cdLink.isempty()){
            return GC_OCA_Utils.getFiles(recordId,uploadSection);
        }
        
        return null;
    }
    
    


    
    @AuraEnabled
    public static List<FileDataWrapper> getFilesToUpload(Id ocaId){
        try {
            Set<Id> contentDocIdSet = new Set<Id>();
            List<FileDataWrapper> uploadedFilesList = new List<FileDataWrapper>();
            for(ContentDocumentLink cdLink: [SELECT ContentDocumentId FROM ContentDocumentLink WHERE LinkedEntityId=: ocaId
                                                with USER_MODE
                                            ]) {
                contentDocIdSet.add(cdLink.ContentDocumentId);
            }
            
            if(!contentDocIdSet.isEmpty()) {
                for(ContentVersion cvObj: [SELECT Id, Title, FileExtension, ContentSize FROM ContentVersion WHERE ContentDocumentId IN: contentDocIdSet AND Uploaded_to_DocExpress__c= false AND OCA_Category__c != null
                                                with USER_MODE
                                          ]) {
                    FileDataWrapper fileWrapperObj = new FileDataWrapper();
                    fileWrapperObj.Id = cvObj.Id;
                    fileWrapperObj.title = cvObj.Title;
                    fileWrapperObj.extension = cvObj.FileExtension;
                    fileWrapperObj.size = fileSizeToString(cvObj.ContentSize);
                    uploadedFilesList.add(fileWrapperObj);
                }
            }
            return uploadedFilesList;
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }
    
    
        @AuraEnabled
        public static List<FileDataWrapper> sendFileToDocExpress(String token) {
            String decryptedString = MCF_EncryptionUtility.decryptAndValidateToken(token);
        
            Map<String, Object> payloadMap;
            try {
                payloadMap = (Map<String, Object>) JSON.deserializeUntyped(decryptedString);
            } catch (Exception e) {
                System.debug(Logginglevel.ERROR, e.getMessage());
                return null;
            }
        
            String ocaId = (String) payloadMap.get('ocaId');
            String cvId = (String) payloadMap.get('cvId');
            String existingFilesList = (String) payloadMap.get('existingFilesList');
        
            try {
                List<FileDataWrapper> fileList = (List<FileDataWrapper>) JSON.deserialize(existingFilesList, List<FileDataWrapper>.class);
                String documentType;
                String documentFolder;
        
                Online_Credit_Application__c ocaObj = [
                    SELECT Id, Name, OwnerId, OCA_Locale__c, CreatedDate, Account__r.Name 
                    FROM Online_Credit_Application__c 
                    WHERE Id = :ocaId 
                    WITH USER_MODE 
                    LIMIT 1
                ];
                String countryName = GC_OCA_Utils.getLanguageLocale(ocaObj.OCA_Locale__c);
        
                List<GC_OCA_Callout_Mapping__mdt> staticValues = [
                    SELECT DeveloperName, Country_Name__c, CallOut__c, 
                           (SELECT Attribute_Value__c, Attribute_Name__c FROM Callout_Static_Values__r)
                    FROM GC_OCA_Callout_Mapping__mdt 
                    WHERE Inactive__c = false AND Country_Name__c = :countryName AND CallOut__c = 'DocExpress' 
                    WITH USER_MODE
                ];
        
                Map<String, String> mapNameValue = new Map<String, String>();
                if (!staticValues.isEmpty()) {
                    for (GC_OCA_Callout_Static_Value__mdt staticValue : staticValues[0].Callout_Static_Values__r) {
                        mapNameValue.put(staticValue.Attribute_Name__c, staticValue.Attribute_Value__c);
                    }
                }
        
                for (FileDataWrapper fdObj : fileList) {
                    if (fdObj.Id == cvId) {
                        fdObj.sentToDocExpress = true;
                        documentFolder = mapNameValue.get('Folder');
                        documentType = fdObj.documentType != null ? fdObj.documentType : mapNameValue.get('Document Type');
                        break;
                    }
                }
        
                ContentVersion cvObj = [
                    SELECT Id, VersionData, PathOnClient, Title, FileExtension, ContentDocumentId, OCA_Category__c, CurrencyIsoCode
                    FROM ContentVersion 
                    WHERE Id = :cvId 
                    LIMIT 1
                ];
        
                // Upload file to DocExpress and get back the Document ID
                String docExpressId = GC_OCA_GBL_FileDocExp.uploadFileToDocExpress(
                    cvObj.VersionData, 
                    cvObj.PathOnClient, 
                    ocaObj, 
                    documentFolder, 
                    documentType
                );
        
                System.debug('@@@ Received DocExpress ID: ' + docExpressId);
        
               if (String.isNotBlank(docExpressId)) {
                    if (cvObj.OCA_Category__c == 'OCA ID') {
                        // Create new cloned ContentVersion
                        ContentVersion clonedCV = new ContentVersion();
                        clonedCV.Title = cvObj.Title;
                        clonedCV.PathOnClient = cvObj.PathOnClient;
                        clonedCV.FirstPublishLocationId = ocaId;
                        clonedCV.VersionData = Blob.valueOf('dummy');
                        clonedCV.Uploaded_to_DocExpress__c = true;
                        clonedCV.Doc_Express_Id__c = docExpressId;
                        clonedCV.ContentLocation = 'S';
                        clonedCV.Origin = 'H';
                        clonedCV.OCA_Category__c = 'OCA ID';
                        clonedCV.CurrencyIsoCode = cvObj.CurrencyIsoCode; // Added for 74080 story 
        
                        insert clonedCV;
                        
                    ContentDocument insertedDoc = [ SELECT Id FROM ContentDocument WHERE Id IN (
                       							    SELECT ContentDocumentId FROM ContentVersion WHERE Id = :clonedCV.Id
                    							 )  WITH USER_MODE LIMIT 1
                ];

                   // Always upsert the ContentDocumentLink to ensure correct visibility
                    List<ContentDocumentLink> docLinksToUpdate = [
                        SELECT Id, Visibility 
                        FROM ContentDocumentLink 
                        WHERE ContentDocumentId = :insertedDoc.Id AND LinkedEntityId = :ocaId
                    ];
                    
                    if (!docLinksToUpdate.isEmpty()) {
                        for (ContentDocumentLink link : docLinksToUpdate) {
                            link.Visibility = 'AllUsers';
                        }
                        update docLinksToUpdate;
                    } else {
                        ContentDocumentLink cdl = new ContentDocumentLink();
                        cdl.ContentDocumentId = insertedDoc.Id;
                        cdl.LinkedEntityId = ocaId;
                        cdl.ShareType = 'V';
                        cdl.Visibility = 'AllUsers';
                        insert cdl;
                    }

                        // Delete the original ContentDocument (deletes all versions)
                        delete [SELECT Id FROM ContentDocument WHERE Id = :cvObj.ContentDocumentId WITH USER_MODE LIMIT 1];
                    } else {
                        // For other files, delete normally
                        deleteFile(cvId, ocaId);
                    }
                } 
             else {
                    throw new AuraHandledException('Failed to upload file to DocExpress. No Document ID returned.');
                }
        
                return fileList;
        
            } catch (Exception e) {
                system.debug('~~~ h:vv '+e.getMessage() +' '+e.getStackTraceString());
                throw new AuraHandledException('Error in sending file to DocExpress: ' + e.getMessage());
            }
        }

    
    @future
    public static void updateContentVersion(Id cvId){   
         ContentVersion cvUpdateObj = new ContentVersion(Id= cvId, Uploaded_to_DocExpress__c=true);
         if(Schema.sObjectType.ContentVersion.isCreateable() || Schema.sObjectType.ContentVersion.isUpdateable()){
            update cvUpdateObj;
         }
    }
    
    public static String fileSizeToString(Long Value) {
        /* string representation if a file's size, such as 2 KB, 4.1 MB, etc */
        if (Value < 1024) {
            return string.valueOf(Value) + ' Bytes';
        } else if (Value >= 1024 && Value < (1024*1024)) {
            //KB
            Decimal kb = Decimal.valueOf(Value);
            kb = kb.divide(1024,2);
            return string.valueOf(kb) + ' KB';
        } else if (Value >= (1024*1024) && Value < (1024*1024*1024)) {
            //MB
            Decimal mb = Decimal.valueOf(Value);
            mb = mb.divide((1024*1024),2);
            return string.valueOf(mb) + ' MB';
        } else {
            //GB
            Decimal gb = Decimal.valueOf(Value);
            gb = gb.divide((1024*1024*1024),2);
            
            return string.valueOf(gb) + ' GB';
        }    
    }


    
    public class FileDataWrapper{
        @AuraEnabled public String Id;
        @AuraEnabled public String title;
        @AuraEnabled public String extension;
        @AuraEnabled public String size;
        @AuraEnabled public Boolean sentToDocExpress;
        @AuraEnabled public String documentFolder;
        @AuraEnabled public String documentType;
        
        public FileDataWrapper() {
            sentToDocExpress = false;
        }
    }
    
    public class FileWrapper {
        @AuraEnabled
        public String documentId { get; set; }
        @AuraEnabled
        public String contentVersionId { get; set; }
        @AuraEnabled
        public String name { get; set; }
        @AuraEnabled
        public String type { get; set; }
        @AuraEnabled
        public String status { get; set; }
        
        public FileWrapper(String documentId, String contentVersionId, String name, String type, String status) {
            this.documentId = documentId;
            this.contentVersionId = contentVersionId;
            this.name = name;
            this.type = type;
            this.status = status;
        }
    }
    


    public Class FileUploadWrapper{
        public List<File> files;
        public Id ocaId;
        public List<Id> documentIds;
        
    }
    
    public Class File{
        public  String name;
        public  Id documentId;
        public Id contentVersionId;
        public  Id contentBodyId;
        public  String mimeType;
    }
    
    
}