public class LEX_ReleaseLeaseOwnership {
    
    @AuraEnabled
    public static string hasVLAccess() {
        return [select VisionLink_Access__c from user where ID =: UserInfo.getUserId()].VisionLink_Access__c;
    }
    
    @AuraEnabled
    public static void releaseOwnership(Id recordId) {
    	VL_AssetHelper.createVisionHistory(recordId);   
    }

}