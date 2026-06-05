public class GC_TransferDocExpressQueueable implements Queueable, Database.AllowsCallouts {
    private String token;
  
    public GC_TransferDocExpressQueueable(String token) {
        this.token = token;
    }

    public void execute(QueueableContext context) {
      
        String decryptedString = MCF_EncryptionUtility.decryptAndValidateToken(token);
        // Parse the JSON string back to an object if necessary
        Map<String, Object> payloadMap;
        try {
            payloadMap = (Map<String, Object>) JSON.deserializeUntyped(decryptedString);
        } catch (Exception e) {
            System.debug(Logginglevel.ERROR, e.getMessage());
        }

        // Extract and cast the values
        String fileId = (String) payloadMap.get('secureMessageId');
        String cvId = (String) payloadMap.get('cvId');
        String existingFilesList = (String) payloadMap.get('existingFilesList');

        try {
            List<GC_TransferDocExpressController.FileDataWrapper> fileList = (List<GC_TransferDocExpressController.FileDataWrapper>)JSON.deserialize(existingFilesList, List<GC_TransferDocExpressController.FileDataWrapper>.class);
            String documentType;
            String documentFolder;
            
            MCF_Secure_Message_Center__c secureMessageObj = [SELECT Id, Name, OwnerId, Account_Country__c,Account__c,Account__r.Name FROM MCF_Secure_Message_Center__c WHERE Id=:fileId ][0];
            String countryName = secureMessageObj.Account_Country__c;
            
            List<SMC_DocExpress__mdt> docExpressConfig = [Select Folder_Name__c,Path__c FROM SMC_DocExpress__mdt WHERE developerName =: GC_TransferDocExpressController.DOC_EXPRESS ]; 
                    
            // Map<String,String> mapNameValue = new Map<String,String>();
            if(!docExpressConfig.isEmpty()){
               documentFolder = docExpressConfig[0].Folder_Name__c;
            } else {
                throw new AuraHandledException('DocExpress custom Metadata not found');
            }
            
            ContentVersion cvObj = [SELECT Id, VersionData, PathOnClient FROM ContentVersion WHERE Id=: cvId][0];
            
            String response = GC_TransferDocExpressController.uploadFileToDocExpress(cvObj.VersionData, cvObj.PathOnClient, secureMessageObj, documentFolder);
            if(response == 'SUCCESS'){
                System.debug('File uploaded to DocExpress successfully');
                for(GC_TransferDocExpressController.FileDataWrapper fileObj: fileList){
                    if(fileObj.Id == cvId){
                        fileObj.sentToDocExpress = true;
                    }
                }
                // The transactions as been completed so we don't need to keep the file in Salesforce
                GC_TransferDocExpressHelper.deleteFile(cvId);
            } else {
                throw new AuraHandledException(response);
            }
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }
}