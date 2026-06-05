public without sharing class GC_OCA_Global_GuestFileUpload {
    public static Boolean handleFile(String fileUploadString,String currentFileUpload, String uploadSection){
        
        GC_OCA_Global_FileUploadController.FileUploadWrapper fileUploadObj= (GC_OCA_Global_FileUploadController.FileUploadWrapper) JSON.deserialize(fileUploadString,GC_OCA_Global_FileUploadController.FileUploadWrapper.Class);
        GC_OCA_Global_FileUploadController.FileUploadWrapper currentFileUploadObj= (GC_OCA_Global_FileUploadController.FileUploadWrapper) JSON.deserialize(currentFileUpload,GC_OCA_Global_FileUploadController.FileUploadWrapper.Class);
        
        if(currentFileUploadObj != null && fileUploadObj.ocaId != null){
            List<String> cvIds = new List<String>();
            for(GC_OCA_Global_FileUploadController.File fileObj : currentFileUploadObj.files){
                cvIds.add(fileObj.contentVersionId);
            }
            List<String> contentDocumentIds = getContentDocIds(cvIds);
            insertContentDocForGuest(contentDocumentIds,fileUploadObj.ocaId);
            return GC_OCA_Utils.validateFile(fileUploadObj, currentFileUploadObj, uploadSection);
        }
        return null;
        
    }
    
    private static List<String> getContentDocIds(List<String> cvIds){
        List<ContentVersion> contentVersionList = [SELECT Id, ContentDocumentId FROM ContentVersion WHERE Id IN: cvIds];
        system.debug('~~~~:  contentVersionList: '+contentVersionList);
        List<String> contentDocumentIds = new List<String>();
        for(ContentVersion cv : contentVersionList){
            contentDocumentIds.add(cv.ContentDocumentId);
        }
        system.debug('~~~~:  cvIds: '+cvIds);
        system.debug('~~~~:  contentDocumentIds: '+contentDocumentIds);
        return contentDocumentIds;
    }
    private static void insertContentDocForGuest(List<String> contentDocumentIds, String ocaId){
        List<ContentDocumentLink> cdls = new List<ContentDocumentLink>();
        for(String cdId : contentDocumentIds){
            cdls.add(new ContentDocumentLink(LinkedEntityId = ocaId, ContentDocumentId = cdId));
        }
        system.debug('~~~~:  cdls: '+cdls);
        //////insert cdls;
        GC_OCA_ApplicantInformation_SytemContext.executeDML(cdls, false, true, false);
    }
    public static List<GC_OCA_Global_FileUploadController.FileWrapper> getFiles(String recordId, String uploadSection) {
        return GC_OCA_Utils.getFiles(recordId,uploadSection);
    }
    
    public static void deleteFile(String cvId){
        system.debug('~~~~~ delete File ~~');
        GC_OCA_Utils.deleteFile(cvId);
    }
    
}