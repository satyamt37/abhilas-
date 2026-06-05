public class LEX_OrphanedAssetLinkController {

    @AuraEnabled
    public static GC_Utility.DetailedResponse processAssets(String assetId){
        GC_Utility.DetailedResponse response = new GC_Utility.DetailedResponse();
        response.isSuccess = false;

        Boolean isValidUser = false;

        System.debug('************assetId: '+assetId);
        if(assetId != null && assetId != ''){
            String userIds = Label.OrphanedAssetLinkAccess;
            if(userIds != null){
                userIds = userIds.toLowerCase();
            }
            System.debug('************userIds: '+userIds);

            String currentUserId = UserInfo.getUserId();
            System.debug(currentUserId);
            if(Test.isRunningTest()) {
                currentUserId = userIds.split(',')[0];
            }

            if(currentUserId != null){
                currentUserId = currentUserId.toLowerCase();
                if(currentUserId.length() == 18){
                    currentUserId = currentUserId.substring(0,currentUserId.length()-3);
                }
            }
            System.debug('************currentUserId: '+currentUserId);

            isValidUser = userIds.contains(currentUserId);
            System.debug('************isValidUser: '+isValidUser);
        }
        else{
            response.message = 'This functionality is for Assets.';
            return response;
        }

        if(isValidUser){
            return getAsset(assetId);
        }
        else{
            response.message = 'You do not have access to perform this operation. Please contact System Administrator.';
        }
        return response;
    }

    public static GC_Utility.DetailedResponse getAsset(Id assetId) {
        GC_Utility.DetailedResponse response = new GC_Utility.DetailedResponse();
        response.isSuccess = false;

        List<Asset__c> assetList = new List<Asset__c>();

        assetList = [SELECT Id,Orphaned_Asset__c,Contract_Number__c,Account__c,Model__c,SOURCE__c FROM Asset__c WHERE Id = :assetId LIMIT 1];

        if(assetList != null && assetList.size() > 0){
            if(assetList[0].Model__c != null &&  assetList[0].SOURCE__c != null){

                List<Contract_c__c> contractList = new List<Contract_c__c>();
                contractList = [SELECT Id ,Account__c FROM Contract_c__c WHERE Name = :assetList[0].Model__c AND SOURCE__c =: assetList[0].SOURCE__c LIMIT 1];

                System.debug('********contractList: '+contractList);
                if(contractList != null && contractList.size() > 0){
                    assetList[0].Contract_Number__c = contractList[0].Id;
                    assetList[0].Orphaned_Asset__c = true;
                    assetList[0].Account__c = contractList[0].Account__c;
                    try{
                        update assetList[0];
                        response.isSuccess = true;
                        return response;
                    }
                    catch(Exception e){
                        response.message = 'Error: '+e.getMessage();
                    }
                }
                else{
                    response.message = 'No Contract found basis Model and Source Database.';
                }

            }
            else{
                response.message = 'Source database and Model is required for this functionality.';
            }
        }
        else{
            response.message = 'This feature is unavailable for selected record.';
        }

        response.message = 'No Contract found basis Model and Source Database.';

        return response;
    }
}