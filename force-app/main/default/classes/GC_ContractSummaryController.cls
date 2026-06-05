global with sharing class GC_ContractSummaryController {
    @AuraEnabled
    public static List<Asset__c> getEquipmentList(String contractId) {    
		List<Contract_c__c> contractList = [SELECT Id FROM Contract_c__c WHERE Id = :contractId WITH USER_MODE];
		CreateAssetSharing assetShares  = new CreateAssetSharing();
		assetShares.createAssetShare(UserInfo.getUserId(), contractList);
        List<Asset__c> assets = [SELECT Id, SerialNumber__c, SerialNumber_Unformatted__c, Model__c, Description__c, Account__r.Name, Account__r.RR_CCID__c   
                                from Asset__c where 
                                Contract_Number__c =: contractId WITH USER_MODE];        

       return assets;
    }
    @AuraEnabled
    public static GC_Utility.userInfoWrapper getUserInfo() {
        GC_Utility.userInfoWrapper result = new  GC_Utility.userInfoWrapper();
        boolean isDealer = GC_Utility.isDealerPortalUser();
        if(isDealer){
            result = GC_Utility.getUserInfo();
        }
        return result;
    }
    private without sharing class CreateAssetSharing{
        private void createAssetShare(Id userId, list<Contract_c__c> contractList) {
            list<Asset__c> assetList = [select Id from Asset__c where Contract_Number__c IN: contractList];
            map<Id, Asset__Share> existingShareMap = new map<Id, Asset__Share>();
            list<Asset__Share> existingShareList = [select parentId, UserorGroupId from Asset__Share where parentId IN: assetList and UserorGroupId =: userId];
            for (Asset__Share a: existingShareList){
                existingShareMap.put(a.parentId, a);
            }
            list<Asset__Share> AssetShares = new list<Asset__Share> ();
            for (Asset__c a: assetList) {
                if(existingShareMap.get(a.Id) == null){
                    Asset__Share AssetShare = new Asset__Share();
                    AssetShare.ParentId = a.Id;
                    AssetShare.UserOrGroupId = userId;
                    AssetShare.AccessLevel = 'Read';
                    AssetShares.add(AssetShare);    
                }                            
            }
            if(AssetShares.size()>0){
                insert AssetShares;
            }
        }
    }
}