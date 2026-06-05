// Apex class to handle deletion of ContentDocument based on ContentVersion ID
public without sharing class GC_TransferDocExpressHelper {
   
    public static void deleteFile(String cvId){
        ID docId = [SELECT Id,ContentDocumentId FROM ContentVersion WHERE Id =: cvId WITH SECURITY_ENFORCED].ContentDocumentId;
        delete new ContentDocument(Id=docId);
    }
}