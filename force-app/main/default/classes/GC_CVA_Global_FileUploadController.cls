public with sharing class GC_CVA_Global_FileUploadController {

    public static final string Harmful_File_Error_Message = System.Label.GBL_FileUpload_Harmful_File_Error_Message;

    @AuraEnabled
    public static void uploadFile(String token) {
        String decryptedString = MCF_EncryptionUtility.decryptAndValidateToken(token);
 		    Boolean error = false;
        // Parse the JSON string back to an object if necessary
        Map<String, Object> payloadMap;
        try {
            payloadMap = (Map<String, Object>) JSON.deserializeUntyped(decryptedString);
        } catch (Exception e) {
            System.debug(Logginglevel.ERROR, e.getMessage());
        }
        // Extract and cast the values
        String uploadFile = (String) payloadMap.get('fileUploadString');
        String currentFile = (String) payloadMap.get('currentFileUpload');

      try {
        FileUploadWrapper fileUploadObj = (FileUploadWrapper) JSON.deserialize(uploadFile, FileUploadWrapper.Class);
        FileUploadWrapper currentFileUploadObj = (FileUploadWrapper) JSON.deserialize(currentFile, FileUploadWrapper.Class);
        list<sobject> oppRecs = AccessControllUtil.AccessCheck(fileUploadObj.oppid);
        if (oppRecs.size() == 0){
            throw new AuraHandledException('Access denied'); 
        }
        Opportunity opp = [SELECT Id, CVA_File_Upload_ID__c, Document_Type__c, StageName FROM Opportunity WHERE Id =: oppRecs[0].Id WITH USER_MODE];
        opp.Document_Type__c = 'Paper';
        opp.StageName = 'Documents Signed';
        opp.CVA_File_Upload_ID__c = currentFileUploadObj.docid;
        Database.update(opp, false, System.AccessLevel.USER_MODE);

        // Retrieve Attached filenames.
        if (fileUploadObj != null && fileUploadObj.oppid != null) {
          Set < String > attchedFiles = getAttachedFileNames(fileUploadObj.oppid);
          System.debug('check getAttachedFileNames--' + attchedFiles);
          if (currentFileUploadObj != null) {
            for (File fileObj: currentFileUploadObj.files) {
              if (fileObj != null && !String.isblank(fileObj.name)) {
                String fileName = fileObj.name.trim();
                // Remove the file extension
                fileName = fileName.substringBeforeLast('.');
                System.debug('check current fileToCheck--' + fileName);
                if (!attchedFiles.contains(fileName)) {
                  error = true;
                  throw new AuraHandledException(Harmful_File_Error_Message);
                }
              }
            }
          }
        }
      } catch (Exception e) {
        String errorMsg = e.getMessage();
        system.debug('Check Error at ' + e.getMessage() + ' at line ' + e.getStackTraceString());
        if (error) {
          throw new AuraHandledException(Harmful_File_Error_Message);
        } else
          throw new AuraHandledException(ErrorMsg);
      }
    }


    Class FileUploadWrapper{
        List<File> files;
        Id oppid;
        List<Id> documentIds;
        Id docid;
    }

    Class File{
        String name;
        Id documentId;
        Id contentVersionId;
        Id contentBodyId;
        String mimeType;
    }

   /* @AuraEnabled
    public static void uploadFileStatus(String fileId) { 
        System.debug('######uploadFileStatus#######'+fileId);
        ContentVersion cversion = [
            SELECT Id,  isCVADocument__c 
            FROM ContentVersion
            WHERE ContentDocumentId = : fileId ];
          
            cversion.isCVADocument__c = true;
            update cversion;
            
            //Database.update(cversion, false, System.AccessLevel.USER_MODE);
             system.debug(cversion.isCVADocument__c);
   ContentVersion cversion1 = [
            SELECT Id,  isCVADocument__c 
            FROM ContentVersion
            WHERE ContentDocumentId = : fileId ];
         system.debug(cversion1);
        
            }
      */

// Method is called in UI upload File LWC to display the list of attachments.
private static Set<String> getAttachedFileNames(String recordId) {
    Set<String> fileNames = new Set<String>();
    // Query ContentDocument and ContentVersion objects to fetch files
    List<ContentVersion> versionList = getContentVersionList(recordId);
    for(ContentVersion version : versionList){
        fileNames.add( version.Title);
     }
    return fileNames;
}

// Method is called in UI upload File LWC to display the list of attachments.
@AuraEnabled
public static List<FileWrapper> getFiles(String recordId) {
    String secRecordId = String.escapeSingleQuotes(recordId);
    list<sobject> recs = AccessControllUtil.AccessCheck(secRecordId);
    if (recs.size() == 0){
        throw new AuraHandledException('Access denied'); 
    }
    List<FileWrapper> fileWrappers = new List<FileWrapper>();
    List<String> contentIds = new List<String>();
    // Query ContentDocument and ContentVersion objects to fetch files
    List<ContentVersion> versionList = getContentVersionList(recs[0].Id);
    for(ContentVersion version : versionList){
         if(!version.FileType.containsIgnorecase('text')){
            fileWrappers.add(new FileWrapper(version.ContentDocumentId, version.Title, version.FileType,'Success'));
      }
     }
     if(fileWrappers.isEmpty()){
        return null; 
    }
    return fileWrappers;
}


private static List<ContentVersion> getContentVersionList(String recordId){
    List<FileWrapper> fileWrappers = new List<FileWrapper>();
    List<String> contentIds = new List<String>();
    List<ContentVersion> versionList =  new  List<ContentVersion>();
    // Query ContentDocument and ContentVersion objects to fetch files
    /*List<ContentDocumentLink> documentLinks = [
        SELECT ContentDocumentId
        FROM ContentDocumentLink
        WHERE LinkedEntityId = :recordId  WITH SECURITY_ENFORCED ];

        system.debug('#######1######'+documentLinks);
        for (ContentDocumentLink link : documentLinks) {
            contentIds.add(link.ContentDocumentId);
        }
        system.debug('#####2########'+contentIds);
        if(!contentIds.isEmpty()){
            */
    String documentLinks = [SELECT id,CVA_File_Upload_ID__c
        FROM Opportunity WHERE Id = :recordId   ].CVA_File_Upload_ID__c;
    if(documentLinks !=null){
        versionList = [
            SELECT Id, Title, FileExtension, FileType, ContentSize,ContentDocumentId,isCVADocument__c 
            FROM ContentVersion
            WHERE ContentDocumentId = :documentLinks  with system_mode
            ORDER BY CreatedDate DESC ];
    }
     return versionList;
}

public class FileWrapper {
    @AuraEnabled
    public String documentId { get; set; }
    @AuraEnabled
    public String name { get; set; }
    @AuraEnabled
    public String type { get; set; }
    @AuraEnabled
    public String status { get; set; }

    public FileWrapper(String documentId, String name, String type, String status) {
        this.documentId = documentId;
        this.name = name;
        this.type = type;
        this.status = status;
    }
}

}